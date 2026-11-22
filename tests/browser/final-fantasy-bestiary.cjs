// Run inside DDEV with the US ROM configured and Playwright Firefox installed.
const assert = require('node:assert/strict');
const {firefox} = require(process.env.FF_PLAYWRIGHT_MODULE || 'playwright');

(async () => {
    const browser = await firefox.launch({headless: true});
    try {
        const base = process.env.FF_BASE_URL || 'https://slothsoft.ddev.site/FinalFantasy/I/';
        const page = await browser.newPage({ignoreHTTPSErrors: true, viewport: {width: 1440, height: 1000}});
        const errors = [];
        page.on('pageerror', error => errors.push(error.message));
        await page.goto(new URL('Abilities/', base).href);
        assert.equal(await page.locator('tr[id^="ability-"]').count(), 26);
        const phantomLink = page.locator('#ability-9').getByRole('link', {name: 'PHANTOM', exact: true});
        for (const image of [phantomLink.locator('img'), page.locator('#ability-6 img[alt="CHAOS"]')]) {
            await image.scrollIntoViewIfNeeded();
            const {width, height} = await image.boundingBox();
            assert.deepEqual({width, height}, {width: 48, height: 48});
        }
        await phantomLink.click();
        await page.waitForURL('**/Enemies/#enemy-51');
        const phantom = page.locator('#enemy-51');
        await phantom.locator('img').scrollIntoViewIfNeeded();
        await page.waitForFunction(() => document.querySelector('#enemy-51 img').naturalWidth === 48);
        assert.equal((await phantom.locator('legend').textContent()).trim(), 'PHANTOM');
        assert.equal((await phantom.getByRole('row', {name: 'Escape check morale'}).getByRole('cell').textContent()).trim(), 'morale');
        const spellList = phantom.locator('h2:text-is("Spells") + ul');
        const spells = await spellList.locator('a').allTextContents();
        assert.deepEqual(spells.slice(2, 4), ['XFER', 'BRAK']);
        assert.match(await spellList.locator('li').first().evaluate(item => getComputedStyle(item, '::after').content), /,/);
        assert.equal(await phantom.locator('a[href$="#ability-9"]').count(), 1);
        const fire = phantom.locator('h2', {hasText: 'Weak to'});
        const tableBounds = await phantom.locator('.ff-enemy-stats').boundingBox();
        const moves = phantom.locator('.ff-enemy-moves');
        const movesBounds = await moves.boundingBox();
        const spriteBounds = await phantom.locator('.ff-enemy-sprite').boundingBox();
        const extrasBounds = await fire.boundingBox();
        assert.ok(tableBounds.x + tableBounds.width <= movesBounds.x, 'The sprite and moves should sit to the right of the stats');
        assert.ok(movesBounds.y < tableBounds.y + tableBounds.height, 'The stats and sprite should share a row on desktop');
        for (const heading of ['Spells', 'Abilities']) {
            const bounds = await moves.getByRole('heading', {name: heading, exact: true}).boundingBox();
            assert.ok(bounds.y >= spriteBounds.y + spriteBounds.height);
        }
        assert.ok(extrasBounds.y >= Math.max(tableBounds.y + tableBounds.height, movesBounds.y + movesBounds.height));
        const headingBottom = await fire.evaluate(heading => heading.getBoundingClientRect().bottom);
        const valueTop = await phantom.locator('h2:text-is("Weak to") + ul').evaluate(list => list.getBoundingClientRect().top);
        assert.ok(valueTop >= headingBottom);
        assert.equal(await page.locator('.ff-bestiary input[type="search"]').count(), 0);
        const spriteDimensions = async id => {
            const card = page.locator('#enemy-' + id);
            await card.locator('.ff-enemy-sprite').scrollIntoViewIfNeeded();
            return card.locator('img').evaluate(async image => {
                await image.decode();
                const {width, height} = image.getBoundingClientRect();
                return [width, height];
            });
        };
        for (const [id, dimensions] of [[0, [64, 64]], [51, [96, 96]], [119, [128, 128]], [127, [224, 192]]]) {
            assert.deepEqual(await spriteDimensions(id), dimensions, 'Enemy ' + id);
        }
        await page.setViewportSize({width: 390, height: 844});
        assert.ok(await phantom.isVisible());
        assert.deepEqual(await spriteDimensions(127), [224, 192]);
        const {clientWidth, scrollWidth} = await page.locator('#ff-enemy-grid').evaluate(grid => ({clientWidth: grid.clientWidth, scrollWidth: grid.scrollWidth}));
        assert.ok(scrollWidth <= clientWidth, 'The mobile enemy grid should fit without horizontal scrolling');
        assert.deepEqual(errors, []);
        const noScript = await browser.newPage({ignoreHTTPSErrors: true, javaScriptEnabled: false});
        await noScript.goto(new URL('Enemies/', base).href);
        assert.equal(await noScript.locator('.ff-enemy-card:visible').count(), 128);
        assert.ok(await noScript.locator('#enemy-51 .ff-enemy-stats').isVisible());
        console.log('Firefox: fixed-size ability thumbnails, 2× enemy sprites, move columns and mobile layout passed.');
    } finally {
        await browser.close();
    }
})().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
