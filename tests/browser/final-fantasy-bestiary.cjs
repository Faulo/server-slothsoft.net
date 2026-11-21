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
        await page.locator('#ability-9 a[href$="#enemy-51"]').click();
        await page.waitForURL('**/Enemies/#enemy-51');
        const phantom = page.locator('#enemy-51');
        await phantom.locator('img').scrollIntoViewIfNeeded();
        await page.waitForFunction(() => document.querySelector('#enemy-51 img').naturalWidth === 48);
        assert.match(await phantom.textContent(), /Requires lower morale/);
        await phantom.locator('summary').click();
        const spells = await phantom.locator('ol:first-of-type a').allTextContents();
        assert.deepEqual(spells.slice(2, 4), ['XFER', 'BRAK']);
        assert.equal(await phantom.locator('a[href$="#ability-9"]').count(), 4);
        const search = page.locator('#ff-enemy-search');
        await search.fill('imP');
        assert.ok(await page.locator('#enemy-0').isVisible());
        assert.equal(await phantom.isVisible(), false);
        await search.fill('xyzzy');
        assert.equal(await page.locator('#ff-enemy-count').textContent(), 'No matching enemies.');
        await search.fill('');
        assert.equal(await page.locator('#ff-enemy-count').textContent(), '128 of 128 enemies');
        await page.setViewportSize({width: 390, height: 844});
        await search.fill('phantom');
        assert.ok(await phantom.isVisible());
        const {clientWidth, scrollWidth} = await page.locator('#ff-enemy-grid').evaluate(grid => ({clientWidth: grid.clientWidth, scrollWidth: grid.scrollWidth}));
        assert.ok(scrollWidth <= clientWidth, 'The mobile enemy grid should fit without horizontal scrolling');
        assert.deepEqual(errors, []);
        const noScript = await browser.newPage({ignoreHTTPSErrors: true, javaScriptEnabled: false});
        await noScript.goto(new URL('Enemies/', base).href);
        assert.equal(await noScript.locator('.ff-enemy-card:visible').count(), 128);
        assert.equal(await noScript.locator('#ff-enemy-filter').isVisible(), false);
        console.log('Firefox: ability cross-links, enemy art, rotations, filtering, mobile layout and no-JavaScript browsing passed.');
    } finally {
        await browser.close();
    }
})().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
