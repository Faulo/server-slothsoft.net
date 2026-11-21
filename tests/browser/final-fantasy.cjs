// Run inside DDEV against a host configured with the private US ROM and save.
const assert = require('node:assert/strict');
const {readFile} = require('node:fs/promises');
const {firefox} = require(process.env.FF_PLAYWRIGHT_MODULE || 'playwright');

(async () => {
    const browser = await firefox.launch({headless: true});
    try {
        const page = await browser.newPage({ignoreHTTPSErrors: true, viewport: {width: 1500, height: 1000}});
        const errors = [];
        page.on('pageerror', error => errors.push(error.message));
        const url = process.env.FF_EDITOR_URL || 'https://slothsoft.ddev.site/FinalFantasy/I/SaveEditor/';
        const checkCommands = async (target, uploading) => {
            assert.deepEqual(await target.locator('#ff-commands button').evaluateAll(nodes => nodes.map(node => node.disabled)), [!uploading, uploading, uploading]);
        };
        // Playwright's input helpers compare tagName, which rejects prefixed XHTML
        // elements even though Firefox correctly exposes native HTML controls.
        const setUploadFile = async (target, buffer) => {
            const input = target.locator('#ff-save');
            if (await input.evaluate(node => Boolean(node.prefix))) {
                await input.evaluate((node, bytes) => {
                    const transfer = new DataTransfer();
                    if (bytes !== null) {
                        transfer.items.add(new File([new Uint8Array(bytes)], 'test.sav', {type: 'application/octet-stream'}));
                    }
                    node.files = transfer.files;
                    node.dispatchEvent(new Event('change', {bubbles: true}));
                }, buffer === null ? null : [...buffer]);
            } else {
                await input.setInputFiles(buffer === null ? [] : {name: 'test.sav', mimeType: 'application/octet-stream', buffer});
            }
        };
        const uploadSave = async (target, buffer) => {
            await setUploadFile(target, buffer);
            await checkCommands(target, true);
            await Promise.all([target.waitForNavigation(), target.locator('#ff-commands button[value=upload]').click()]);
            await checkCommands(target, false);
        };
        const selectItem = async (select, value) => {
            const index = await select.evaluate((node, value) => [...node.options].findIndex(option => option.value === value), value);
            assert.ok(index >= 0);
            await select.focus();
            await select.press('Home');
            for (let i = 0; i < index; i++) {
                await select.press('ArrowDown');
            }
            await select.press('Enter');
        };
        const setEquipped = async (checkbox, checked) => {
            if (await checkbox.evaluate(node => node.checked) !== checked) {
                await checkbox.click();
            }
        };
        const loadSave = async (target, waitForFont = true) => {
            await target.goto(url);
            await checkCommands(target, false);
            await uploadSave(target, await readFile(process.env.FF_SAVE_PATH));
            if (waitForFont) {
                await target.evaluate(() => document.fonts.ready);
            }
        };
        const waitForStats = async () => {
            await page.waitForFunction(() => [...document.querySelectorAll('[data-stats]')].every(node => node.getAttribute('aria-busy') === 'false'));
            assert.equal(await page.locator('#ff-preview-error').isVisible(), false);
        };
        const readStats = () => page.locator('[data-character="0"] [data-stat]').evaluateAll(nodes => Object.fromEntries(nodes.map(node => [node.dataset.stat, Number(node.textContent)])));
        await loadSave(page);
        await waitForStats();
        const initialStats = await readStats();
        const initialModified = await page.locator('#ff-metadata time').getAttribute('datetime');
        const initialAction = await page.locator('#ff-editor').getAttribute('action');
        await setEquipped(page.locator('[data-character="0"] .ff-equipped').first(), false);
        await waitForStats();
        const unarmedStats = await readStats();
        assert.notEqual(unarmedStats.damage, initialStats.damage);
        await selectItem(page.locator('#ff-0-weapons-0'), '2');
        await waitForStats();
        assert.deepEqual(await readStats(), unarmedStats, 'Carried items must not change combat stats');
        await setEquipped(page.locator('[data-character="0"] .ff-equipped').first(), true);
        await waitForStats();
        assert.notEqual((await readStats()).damage, unarmedStats.damage);
        const withArmor = await readStats();
        await setEquipped(page.locator('[data-character="0"] .ff-equipped').nth(4), false);
        await waitForStats();
        const withoutArmor = await readStats();
        assert.notEqual(withoutArmor.absorb, withArmor.absorb);
        assert.notEqual(withoutArmor.evade, withArmor.evade);
        // Invalid equipment must not leave an apparently valid preview behind.
        await selectItem(page.locator('#ff-0-weapons-0'), '0');
        await page.waitForFunction(() => document.querySelector('[data-stats]').getAttribute('aria-busy') === 'false');
        assert.equal(await page.locator('#ff-preview-error').isVisible(), true);
        const errorPanel = await page.locator('#ff-errors').evaluate(node => ({
            previous: node.previousElementSibling.id,
            background: getComputedStyle(node).backgroundColor,
            foreground: getComputedStyle(node).color,
            below: node.getBoundingClientRect().top >= node.previousElementSibling.getBoundingClientRect().bottom
        }));
        assert.deepEqual(errorPanel, {previous: 'ff-commands', background: 'rgb(168, 16, 0)', foreground: 'rgb(252, 252, 252)', below: true});
        if (process.env.FF_ERROR_SCREENSHOT) {
            await page.locator('#ff-editor').screenshot({path: process.env.FF_ERROR_SCREENSHOT});
        }
        assert.deepEqual(await page.locator('[data-character="0"] [data-stat]').allTextContents(), ['-', '-', '-', '-']);
        await page.locator('#ff-editor').evaluate(form => form.reset());
        await page.waitForTimeout(200);
        await waitForStats();
        assert.deepEqual(await readStats(), initialStats, 'Reset restores the saved combat stats');
        assert.equal(await page.locator('#ff-errors').isVisible(), false);
        assert.ok(await page.locator('[data-character] h3').evaluateAll(nodes => nodes.every(node => getComputedStyle(node).marginBottom === '0px')));
        // Hold an older preview until a newer selection has already been sent.
        await page.route('**/slothsoft@final-fantasy/i/api/editor?*', async route => {
            const response = await route.fetch();
            await new Promise(resolve => setTimeout(resolve, 500));
            await route.fulfill({response});
        }, {times: 1});
        const olderPreview = page.waitForRequest(request => request.method() === 'POST' && new URL(request.url()).pathname.endsWith('/i/api/editor'));
        await setEquipped(page.locator('[data-character="0"] .ff-equipped').first(), false);
        await olderPreview;
        await setEquipped(page.locator('[data-character="0"] .ff-equipped').first(), true);
        await waitForStats();
        await page.waitForTimeout(600);
        assert.deepEqual(await readStats(), initialStats, 'An older preview must not overwrite newer equipment');
        await page.goto(new URL(initialAction, url).href);
        await waitForStats();
        assert.deepEqual(await readStats(), initialStats, 'Preview must not persist equipment edits');
        assert.equal(await page.locator('#ff-metadata time').getAttribute('datetime'), initialModified);
        assert.equal(await page.locator('[data-stats]').count(), 4);
        const statLayouts = await page.locator('[data-character]').evaluateAll(characters => characters.map(character => {
            const stats = character.querySelector('[data-stats]');
            const cells = [...stats.children].map(node => node.getBoundingClientRect().toJSON());
            for (const number of stats.querySelectorAll('.ff-number')) {
                const css = getComputedStyle(number);
                if (css.textAlign !== 'right' || number.getBoundingClientRect().width !== 3 * parseFloat(css.fontSize)) {
                    throw new Error('Stats require right-aligned 3ch values');
                }
            }
            const equipment = character.querySelector('.ff-grid:has(select)');
            const casts = character.querySelector('[data-casts]');
            return {cells, inset: [stats, equipment, casts].map(node => node.getBoundingClientRect().left)};
        }));
        for (const {cells, inset} of statLayouts) {
            assert.equal(cells.length, 8);
            assert.equal(cells[0].top, cells[3].top);
            assert.equal(cells[4].top, cells[7].top);
            for (let column = 0; column < 4; column++) {
                assert.equal(cells[column].left, cells[column + 4].left);
            }
            assert.deepEqual(inset, [inset[0], inset[0], inset[0]]);
        }
        const castCheck = await page.locator('[data-character="0"]').evaluate(character => {
            const selects = [...character.querySelectorAll('select')];
            const original = selects.map(select => select.value);
            const change = (select, value) => {
                select.value = value;
                select.dispatchEvent(new Event('change', {bubbles: true}));
            };
            selects.forEach(select => change(select, '0'));
            const empty = character.querySelector('[data-casts]').textContent;
            const weapon = selects[0].querySelector('option[data-spell]');
            const armor = selects[4].querySelector('option[data-spell]');
            change(selects[0], weapon.value);
            change(selects[1], weapon.value);
            change(selects[4], armor.value);
            const actual = [...character.querySelectorAll('[data-casts] a')].map(link => [link.getAttribute('href'), link.textContent]);
            const expected = [...new Map([weapon, armor].map(option => [Number(option.dataset.spell), [option.dataset.spellUrl, option.dataset.spellName]])).entries()]
                .sort(([a], [b]) => a - b).map(([, spell]) => spell);
            const separator = getComputedStyle(character.querySelector('[data-casts] li'), '::after').content;
            selects.forEach((select, index) => change(select, original[index]));
            return {empty, actual, expected, separator};
        });
        assert.equal(castCheck.empty, '-');
        assert.deepEqual(castCheck.actual, castCheck.expected);
        if (castCheck.actual.length > 1) {
            assert.equal(castCheck.separator, '", "');
        }
        assert.equal(await page.locator('link[href*="/final-fantasy/css/"]').count(), 0);
        const publicClasses = new Set(['ff-contain', 'ff-ui', 'ff-panel', 'ff-fit', 'ff-row', 'ff-grid',
            'ff-scroll', 'ff-number', 'ff-prose', 'ff-inline-list', 'ff-class-sprite', 'ff-portrait', 'ff-select', 'ff-equipped']);
        const checkContract = async target => {
            const classes = await target.locator('article.ff-contain, article.ff-contain [class]').evaluateAll(nodes => nodes.flatMap(node => [...node.classList]));
            classes.forEach(name => assert.ok(publicClasses.has(name), `Undocumented class ${name}`));
            const declarations = await target.locator('article.ff-contain [style]').evaluateAll(nodes => nodes.flatMap(node => [...node.style]));
            declarations.forEach(name => assert.ok(name.startsWith('--ff-'), `Non-utility styling ${name}`));
        };
        await checkContract(page);
        const downloadSave = async () => {
            const [download] = await Promise.all([
                page.waitForEvent('download'),
                page.locator('#ff-commands button[value=download]').click()
            ]);
            const chunks = [];
            for await (const chunk of await download.createReadStream()) {
                chunks.push(chunk);
            }
            return Buffer.concat(chunks);
        };
        assert.deepEqual(await downloadSave(), await readFile(process.env.FF_SAVE_PATH), 'An unchanged save must round-trip byte for byte');
        const originalItem = await page.locator('#ff-0-weapons-0').evaluate(node => node.value);
        const changedItem = originalItem === '40' ? '1' : '40';
        await selectItem(page.locator('#ff-0-weapons-0'), changedItem);
        const editedSave = await downloadSave();
        await uploadSave(page, editedSave);
        assert.equal(await page.locator('#ff-0-weapons-0').evaluate(node => node.value), changedItem, 'Downloaded equipment changes must survive re-upload');
        await loadSave(page);
        assert.equal(await page.locator('.ff-combobox, .ff-choice').count(), 0);
        assert.equal(await page.locator('select.ff-select:visible').count(), 32);
        assert.equal(await page.locator('.ff-selected-icon, script[src*="item-icons"]').count(), 0);
        assert.equal(await page.locator('fieldset.ff-panel:not(.ff-ui) legend .ff-class-sprite[aria-label]').count(), 4);
        assert.equal(await page.locator('.ff-grid:has(> select) > label').count(), 0);
        const optionWidths = await page.locator('select.ff-select').evaluateAll(selects => selects.map(select => {
            const longest = Math.max(...[...select.options].map(option => [...option.text].length));
            return [select.style.getPropertyValue('--ff-option-width'), `${longest}ch`, select.options[0].text];
        }));
        optionWidths.forEach(([actual, expected, empty]) => {
            assert.equal(actual, expected);
            assert.equal(empty, '');
        });
        const gridShapes = await page.locator('fieldset .ff-scroll > .ff-grid:has(select)').evaluateAll(grids => grids.map(grid => {
            const slots = [...grid.children].map(slot => slot.getBoundingClientRect());
            return [slots.length, new Set(slots.map(slot => slot.left)).size, new Set(slots.map(slot => slot.top)).size,
                slots.every(slot => slot.height === 24), slots[2].top - slots[0].top,
                [...grid.querySelectorAll('select')].every(select => select.getBoundingClientRect().height === 24)];
        }));
        assert.equal(gridShapes.length, 8);
        gridShapes.forEach(shape => assert.deepEqual(shape, [4, 2, 2, true, 24, true]));
        const legendStyles = await page.locator('fieldset.ff-panel:not(.ff-ui)').evaluateAll(characters => characters.map(character => {
            const legend = character.querySelector('legend');
            const css = getComputedStyle(legend);
            return [legend.getBoundingClientRect().left - character.getBoundingClientRect().left, css.borderTopWidth, css.borderTopStyle];
        }));
        legendStyles.forEach(style => assert.deepEqual(style, [0, '2px', 'solid']));
        const party = await page.locator('#ff-editor fieldset').evaluateAll(nodes => nodes.map(node => node.getBoundingClientRect().toJSON()));
        assert.equal(party[0].top, party[1].top, 'Character fieldsets should fill each row before wrapping');
        assert.ok(party[1].left >= party[0].right);
        const commands = await page.locator('#ff-commands button').evaluateAll(nodes => nodes.map(node => node.getBoundingClientRect().toJSON()));
        assert.equal(commands[0].left, commands[1].left);
        assert.ok(commands[1].top >= commands[0].bottom, 'Menu commands should stack vertically');
        const panels = await page.locator('#ff-metadata, #ff-bookmark, #ff-commands, #ff-party').evaluateAll(nodes => nodes.map(node => node.getBoundingClientRect().toJSON()));
        assert.equal(panels[0].left, panels[1].left);
        assert.equal(panels[0].left, panels[2].left);
        assert.ok(panels[1].top >= panels[0].bottom);
        assert.ok(panels[2].top >= panels[1].bottom);
        assert.ok(panels[3].left >= panels[0].right, 'Party should appear to the right of the sidebar');
        assert.equal(panels[3].top, panels[0].top);
        const bookmark = page.locator('#ff-bookmark a');
        const action = await page.locator('#ff-editor').getAttribute('action');
        assert.equal(await bookmark.getAttribute('href'), action);
        assert.equal(await page.locator('[name=ff-source]').count(), 0);
        assert.deepEqual(await page.locator('#ff-commands button').evaluateAll(nodes => nodes.map(node => node.form.id)), ['ff-editor', 'ff-editor', 'ff-editor']);
        // Save works without choosing a file and persists equipment at the same URL.
        assert.equal(await page.locator('article.ff-contain form').count(), 1);
        assert.equal(await page.locator('#ff-editor').getAttribute('enctype'), 'multipart/form-data');
        assert.equal(await page.locator('#ff-save').evaluate(node => node.required), false);
        const modified = await page.locator('#ff-metadata time').getAttribute('datetime');
        assert.match(modified, /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/);
        assert.match(await page.locator('#ff-metadata time').textContent(), /^\d{2}\.\d{2}\.\d{2} \d{2}:\d{2}:\d{2} \S+$/);
        await page.goto(new URL(action, url).href);
        assert.equal(await page.locator('#ff-metadata time').getAttribute('datetime'), modified, 'Viewing must not update disk metadata');
        await checkCommands(page, false);
        await setUploadFile(page, await readFile(process.env.FF_SAVE_PATH));
        await checkCommands(page, true);
        await page.locator('#ff-save').dispatchEvent('cancel');
        await checkCommands(page, true);
        await setUploadFile(page, null);
        await checkCommands(page, false);
        await setUploadFile(page, await readFile(process.env.FF_SAVE_PATH));
        await page.locator('#ff-editor').evaluate(form => form.reset());
        await page.waitForFunction(() => document.querySelector('#ff-commands button[value=upload]').disabled);
        await checkCommands(page, false);
        const savedItem = await page.locator('#ff-0-weapons-0').evaluate(node => node.value);
        await setEquipped(page.locator('.ff-equipped').first(), false);
        await selectItem(page.locator('#ff-0-weapons-0'), savedItem === '1' ? '2' : '1');
        await waitForStats();
        const previewStats = await readStats();
        const expectedItem = await page.locator('#ff-0-weapons-0').evaluate(node => node.value);
        await Promise.all([page.waitForNavigation(), page.locator('#ff-commands button[value=save]').click()]);
        await page.goto(new URL(action, url).href);
        await waitForStats();
        assert.deepEqual(await readStats(), previewStats, 'Preview and saved combat values must agree');
        assert.equal(await page.locator('#ff-0-weapons-0').evaluate(node => node.value), expectedItem);
        await loadSave(page);
        const equipped = page.locator('.ff-equipped').first();
        const originallyEquipped = await equipped.evaluate(node => node.checked);
        await setEquipped(equipped, false);
        const markerStyle = () => equipped.evaluate(node => {
            const css = getComputedStyle(node, '::after');
            return [css.content, css.opacity, new FormData(node.form).get(node.name)];
        });
        assert.deepEqual(await markerStyle(), ['"E"', '0.25', null]);
        await equipped.focus();
        await equipped.press('Space');
        assert.deepEqual(await markerStyle(), ['"E"', '1', '1']);
        await setEquipped(equipped, originallyEquipped);
        const select = page.locator('#ff-0-weapons-0');
        assert.equal(await select.locator('option').count(), 41);
        await selectItem(select, '1');
        const font = await select.locator('option[value="1"]').evaluate(node => ({
            family: getComputedStyle(node).fontFamily,
            background: getComputedStyle(node).backgroundColor,
            text: node.textContent,
            loaded: document.fonts.check('16px "Final Fantasy I"')
        }));
        assert.match(font.family, /Final Fantasy I/);
        assert.equal(font.background, 'rgb(0, 0, 252)');
        assert.equal(font.text, 'Wooden\u{1F962}');
        assert.equal(font.loaded, true);
        // Browser rasterization must use the original tile for every Unicode alias,
        // including emoji that could otherwise fall back to a color emoji font.
        const aliasesMatch = await page.evaluate(() => {
            const aliases = [[0x1F5E1, 0xD4], [0x1F528, 0xD5], [0x1F52A, 0xD6],
                [0x1FA93, 0xD7], [0x1FA84, 0xD8], [0x1F962, 0xD9],
                [0x1F9BA, 0xDA], [0x26E8, 0xDB], [0x1FA96, 0xDC],
                [0x1F9E4, 0xDD], [0x1F48D, 0xDE], [0x1F455, 0xDF], [0x1F9F4, 0xE1], [0x2E, 0xC0]];
            const canvas = document.createElement('canvas');
            canvas.width = canvas.height = 64;
            const context = canvas.getContext('2d');
            context.font = '32px "Final Fantasy I"';
            const pixels = code => {
                context.clearRect(0, 0, 64, 64);
                context.fillText(String.fromCodePoint(code), 0, 32);
                return Array.from(context.getImageData(0, 0, 64, 64).data);
            };
            return aliases.every(([code, tile]) => {
                const expected = pixels(0xE000 + tile);
                const actual = pixels(code);
                return expected.some(value => value !== 0) && actual.every((value, index) => value === expected[index]);
            });
        });
        assert.equal(aliasesMatch, true, 'Unicode icons must render the same pixels as their ROM tiles');
        await select.click();
        if (process.env.FF_SCREENSHOT) {
            await page.screenshot({path: process.env.FF_SCREENSHOT});
        }
        await select.press('Escape');
        await selectItem(select, '4');
        assert.equal(await select.evaluate(node => node.value), '4');
        assert.equal(await select.evaluate(node => new FormData(node.form).get(node.name)), '4');
        await select.focus();
        await select.press('End');
        await select.press('Enter');
        assert.equal(await select.evaluate(node => node.value), '40');
        const fallback = await browser.newPage({ignoreHTTPSErrors: true, javaScriptEnabled: false});
        await fallback.goto(new URL(action, url).href);
        assert.equal(await fallback.locator('#ff-commands button[value=upload]').isDisabled(), true);
        assert.equal(await fallback.locator('#ff-commands button[value=download]').isEnabled(), true);
        assert.equal(await fallback.locator('#ff-0-weapons-0').isVisible(), true);
        assert.equal(await fallback.locator('#ff-0-weapons-0 option[value="1"]').textContent(), 'Wooden\u{1F962}');
        const fallbackEquipped = fallback.locator('.ff-equipped').first();
        await setEquipped(fallbackEquipped, false);
        await fallbackEquipped.press('Space');
        assert.equal(await fallbackEquipped.evaluate(node => node.checked), true);
        // Site copy must stay outside the themed panels; every panel control uses FF typography.
        await page.locator('article.ff-contain > h2').click();
        assert.equal(await page.locator('article.ff-contain > header').count(), 0);
        const controlStyles = await page.locator('.ff-ui').first().evaluate(panel => {
            const nodes = [panel, ...panel.querySelectorAll('label, input, button, select, option')];
            return nodes.map(node => {
                const css = getComputedStyle(node);
                return {font: css.fontFamily, size: css.fontSize, color: css.color, background: css.backgroundColor, shadow: css.textShadow};
            });
        });
        for (const css of controlStyles) {
            assert.match(css.font, /Final Fantasy I/);
            assert.equal(css.size, '16px');
            assert.equal(css.color, 'rgb(252, 252, 252)');
            assert.equal(css.shadow, 'rgb(0, 0, 0) 2px 2px 0px');
        }
        await page.setViewportSize({width: 390, height: 1000});
        assert.ok((await select.boundingBox()).width >= 128, 'The narrow editor must leave room for item names');
        assert.equal(await page.evaluate(() => document.body.scrollWidth <= innerWidth), true);
        assert.equal(await page.locator('fieldset .ff-scroll > .ff-grid:has(select)').first().evaluate(grid => {
            const slots = [...grid.children].map(slot => slot.getBoundingClientRect());
            return new Set(slots.map(slot => slot.left)).size === 2 && new Set(slots.map(slot => slot.top)).size === 2;
        }), true);
        if (process.env.FF_MOBILE_SCREENSHOT) {
            await page.locator('#ff-editor').screenshot({path: process.env.FF_MOBILE_SCREENSHOT});
        }
        const references = await browser.newPage({ignoreHTTPSErrors: true, viewport: {width: 1500, height: 1000}});
        for (const route of ['Weapons', 'Armor', 'Spells']) {
            await references.goto(new URL(`../${route}/`, url).href);
            await references.evaluate(() => document.fonts.ready);
            await checkContract(references);
            assert.equal(await references.evaluate(() => document.body.scrollWidth <= innerWidth), true);
            const panels = references.locator('fieldset.ff-ui.ff-panel');
            const legends = await references.locator('fieldset.ff-ui.ff-panel > legend').allTextContents();
            assert.deepEqual(legends, route === 'Armor' ? ['Body', 'Shield', 'Helmet', 'Gloves'] : route === 'Spells' ? ['White Magic', 'Black Magic'] : ['Weapons']);
            if (process.env.FF_REFERENCE_SCREENSHOT) {
                await references.screenshot({path: process.env.FF_REFERENCE_SCREENSHOT.replace(/\.png$/, `-${route}.png`), fullPage: true});
            }
            for (const panel of await panels.all()) {
                const expectedClasses = route === 'Spells'
                    ? (await panel.locator('legend').textContent()) === 'White Magic' ? [0, 6, 3, 9, 4, 10] : [1, 7, 3, 9, 5, 11]
                    : [0, 6, 1, 7, 2, 8, 3, 9, 4, 10, 5, 11];
                const metrics = await panel.evaluate(node => {
                    const css = getComputedStyle(node);
                    const sprite = getComputedStyle(node.querySelector('.ff-class-sprite'));
                    const cells = [...node.querySelectorAll('th, td, caption, a')];
                    const table = node.querySelector('table');
                    const tableStyle = getComputedStyle(table);
                    const portraits = [...node.querySelector('.ff-row:has(> .ff-portrait)').children];
                    return {
                        size: css.fontSize, line: css.lineHeight, border: css.borderTopWidth,
                        spriteWidth: sprite.width, spriteHeight: sprite.height,
                        spriteBackground: sprite.backgroundSize,
                        classesHeight: node.querySelector('.ff-row:has(> .ff-portrait)').getBoundingClientRect().height,
                        portraitRows: new Set(portraits.map(face => face.getBoundingClientRect().top)).size,
                        portraitCount: portraits.length,
                        cellPadding: [...table.querySelectorAll('th, td')].every(cell => {
                            const style = getComputedStyle(cell);
                            return style.paddingTop === '0px' && style.paddingBottom === '0px' && style.paddingLeft === '0px'
                                && style.paddingRight === (cell.matches(':last-child') ? '0px' : '32px');
                        }),
                        classOrder: portraits.map(face => Number(face.dataset.class)),
                        borderCollapse: tableStyle.borderCollapse,
                        numberAlignment: [...table.querySelectorAll('td.ff-number')].map(cell => getComputedStyle(cell).textAlign),
                        headerStyles: [...table.querySelectorAll('thead th')].map(cell => {
                            const style = getComputedStyle(cell);
                            return [style.fontSize, style.lineHeight, style.textAlign, style.verticalAlign, style.color];
                        }),
                        nameStyles: [...table.querySelectorAll('tbody th')].map(cell => {
                            const style = getComputedStyle(cell);
                            return [style.fontSize, style.textAlign, style.color];
                        }),
                        columnGap: tableStyle.borderSpacing,
                        legendOffset: node.querySelector('legend') ? node.querySelector('legend').getBoundingClientRect().left - node.getBoundingClientRect().left : 0,
                        fieldsetWidth: node.matches('fieldset') ? css.width : null,
                        tableWidth: table.getBoundingClientRect().width,
                        fieldsetInset: parseFloat(css.paddingLeft) + parseFloat(css.paddingRight) + parseFloat(css.borderLeftWidth) + parseFloat(css.borderRightWidth),
                        inlineResists: [...node.querySelectorAll('.ff-inline-list li')].every(item => getComputedStyle(item).display === 'inline'),
                        themedCells: cells.every(cell => {
                            const style = getComputedStyle(cell);
                            const color = cell.matches('thead th') ? 'rgb(164, 228, 252)' : cell.matches('a') ? 'rgb(248, 184, 0)' : 'rgb(252, 252, 252)';
                            return style.fontFamily.includes('Final Fantasy I') && style.color === color && style.textShadow === 'rgb(0, 0, 0) 2px 2px 0px';
                        }),
                        unexpectedShadows: cells.filter(cell => getComputedStyle(cell).textShadow !== 'rgb(0, 0, 0) 2px 2px 0px').map(cell => [cell.tagName, cell.className, getComputedStyle(cell).textShadow]),
                        outsideFont: getComputedStyle(node.closest('article')).fontFamily,
                        outsideBackground: getComputedStyle(node.closest('article')).backgroundColor
                    };
                });
                assert.deepEqual([metrics.size, metrics.line, metrics.border, metrics.spriteWidth, metrics.spriteHeight],
                    ['16px', '24px', '2px', '32px', '24px']);
                assert.equal(metrics.spriteBackground, '256px 48px');
                assert.equal(metrics.classesHeight, 24);
                assert.equal(metrics.portraitRows, 1);
                assert.equal(metrics.portraitCount, expectedClasses.length);
                assert.equal(metrics.cellPadding, true);
                assert.deepEqual(metrics.classOrder, expectedClasses);
                assert.ok(metrics.numberAlignment.length > 0 && metrics.numberAlignment.every(alignment => alignment === 'right'));
                for (const header of metrics.headerStyles) {
                    assert.deepEqual(header, ['16px', '24px', 'center', 'middle', 'rgb(164, 228, 252)']);
                }
                for (const name of metrics.nameStyles) {
                    assert.deepEqual(name, ['16px', 'left', 'rgb(252, 252, 252)']);
                }
                assert.equal(metrics.columnGap, '0px');
                assert.equal(metrics.borderCollapse, 'collapse');
                assert.equal(metrics.legendOffset, 0);
                if (metrics.fieldsetWidth !== null) {
                    assert.ok(parseFloat(metrics.fieldsetWidth) <= metrics.tableWidth + metrics.fieldsetInset + 1);
                }
                assert.equal(metrics.inlineResists, true);
                assert.equal(metrics.themedCells, true, JSON.stringify(metrics.unexpectedShadows));
                assert.doesNotMatch(metrics.outsideFont, /Final Fantasy I/);
                assert.notEqual(metrics.outsideBackground, 'rgb(0, 0, 252)');
                assert.equal(await references.locator('article.ff-contain > header').count(), 0);
                assert.equal(await references.locator('.ff-class-tooltip, .ff-row:has(> .ff-portrait) [tabindex]').count(), 0);
                assert.equal(await references.locator('tbody th > *').count(), 0);
                // Panel typography, cropped portraits and borders scale together.
                await panel.evaluate(node => node.style.setProperty('--ff-scale', '1'));
                const scaled = await panel.evaluate(node => {
                    const css = getComputedStyle(node);
                    const sprite = getComputedStyle(node.querySelector('.ff-class-sprite'));
                    return [css.fontSize, css.lineHeight, css.borderTopWidth, sprite.width, sprite.height, css.textShadow, getComputedStyle(node.querySelector('tbody th')).textShadow];
                });
                assert.deepEqual(scaled, ['8px', '12px', '1px', '16px', '12px', 'rgb(0, 0, 0) 1px 1px 0px', 'rgb(0, 0, 0) 1px 1px 0px']);
            }
            const link = references.locator('.ff-ui a').first();
            if (await link.count()) {
                const linkStyle = () => link.evaluate(node => {
                    const css = getComputedStyle(node);
                    return {color: css.color, decoration: css.textDecorationLine, outline: css.outlineStyle, focus: node.matches(':focus-visible')};
                });
                assert.equal((await linkStyle()).color, 'rgb(248, 184, 0)');
                assert.equal((await linkStyle()).decoration, 'none');
                await link.focus();
                await references.keyboard.press('Tab');
                await references.keyboard.press('Shift+Tab');
                const focused = await linkStyle();
                assert.equal(focused.focus, true);
                assert.equal(focused.color, 'rgb(0, 252, 252)');
                assert.equal(focused.outline, 'solid');
                assert.equal(focused.decoration, 'none');
                await references.locator('fieldset.ff-ui.ff-panel > legend').first().click();
                await link.hover();
                assert.equal((await linkStyle()).color, 'rgb(0, 252, 252)');
                await references.mouse.down();
                assert.equal((await linkStyle()).color, 'rgb(252, 252, 252)');
                await references.mouse.move(0, 0);
                await references.mouse.up();
            }
        }
        if (process.env.FF_REFERENCE_SCREENSHOT) {
            await references.goto(new URL('../Weapons/', url).href);
            await references.evaluate(() => document.fonts.ready);
            await references.screenshot({path: process.env.FF_REFERENCE_SCREENSHOT});
        }
        assert.deepEqual(errors, []);
        console.log('Firefox: save round-trips, native editor, ROM glyphs, form values, no-JavaScript behavior, panel boundaries, palette and scaling passed.');
    } finally {
        await browser.close();
    }
})().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
