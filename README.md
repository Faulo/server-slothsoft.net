slothsoft.net
=============

## Final Fantasy II (NES)

`/FinalFantasy/II/NeoDemiforce/` and `/FinalFantasy/II/ChaosRush/` each have
Weapons, Armor, Spells, Abilities and Enemies pages. The sitemap passes an
inherited `version` parameter to the shared catalog asset. Links between
spells, abilities and enemies stay in the selected edition.
The site registers these names as ROM aliases and uses NeoDemiforce for
requests that omit the alias.

Weapons are grouped into separate panels by ROM weapon category. Shields
have their own panel on the Armor page.
Equipment labels use each edition's font and render the full ROM names.
Their leading pictograms are private-use characters keyed by ROM tile ID.
Both editions have two body pieces named Diamond with different stats.

Abilities lists enemy-only moves. The Enemies page uses illustrated cards
with FF II stats and elemental affinities. Each card links separately to
the learnable spells and enemy-only moves that the enemy uses, with the
level of each action shown next to its name.
The Spells page uses the learned spell labels stored in the ROM.

Set `FF2_NEODEMIFORCE_ROM_PATH` and `FF2_CHAOSRUSH_ROM_PATH` to private ROM
files or ZIPs in the PHP runtime. In DDEV the site also checks `test-files/`
for `ff2-demiforce.zip` and `ff2-chaosrush.zip`, then looks in the installed
package's fixture directory. The web document root is `html/`.

To develop both repositories together, use the ignored
`.ddev/docker-compose.final-fantasy.local.yaml` configuration to bind mount
the package checkout over the installed vendor directory. Restart DDEV after
adding it. If the project uses Mutagen, exclude `/vendor/slothsoft/final-fantasy`
from synchronization in `.ddev/mutagen/mutagen.yml`. Docker supplies that directory
through the bind mount.

```yaml
services:
  web:
    volumes:
      - type: bind
        source: /absolute/path/to/slothsoft-final-fantasy
        target: /var/www/html/vendor/slothsoft/final-fantasy
        read_only: true
```

## Final Fantasy (NES, US)

The `/FinalFantasy/I/` section consumes XML and assets from the reusable
[`slothsoft/final-fantasy`](https://github.com/Faulo/slothsoft-final-fantasy)
Farah module. The overview is at `/FinalFantasy/`, and `/FinalFantasy/I/` redirects
to the editor. It provides `/FinalFantasy/I/SaveEditor/`, `/FinalFantasy/I/Weapons/`,
`/FinalFantasy/I/Armor/`, `/FinalFantasy/I/Spells/`, `/FinalFantasy/I/Abilities/`
and `/FinalFantasy/I/Enemies/`. The editor currently edits
weapons, armor and equipped flags; reference pages read names, stats and class
permissions from the original US ROM through savegame XML specifications.

Weapons and armor show a **Loot** column after Price: `**` when any placed shop
sells the item, otherwise the number of distinct chest and NPC rewards per
playthrough. Shared chest flags count once. The package supplies the counts;
asterisks use the font fallback. Spells have no Loot column.

Maps are available at `/FinalFantasy/I/WorldMap/`, `/FinalFantasy/I/Settlements/`
and `/FinalFantasy/I/Dungeons/`. Every location has one page with a separate FF
panel for each floor; Temple of Fiends has separate `Present/` and `Past/` pages.
Pravoka and Northwest Castle belong to Settlements. Coneria and Elfland include
their castle maps on the town's page. Single-floor legends use the location name;
all map panels use 2x scale and show images without padding.
Map panels wrap into rows at their natural width when space permits. Maps and
reference lists use the editor's .5em outer inset and 1em panel gap.
`assets/final-fantasy/maps.xml` is
the shared catalog for the sitemap, indexes and floor panels, covering all 61
standard map IDs once. Cardia includes the shared Dragon Caves map and both
Bahamut floors. Map images come from the package's `i/gfx/map` asset; the site
only supplies names and grouping.

The editor gives each character a framed legend with the name above `L` and the
level, and the class sprite to their right. Weapons
and armor each use a 2×2 grid, with native checkboxes rendered as E markers that
dim when unequipped. Slot numbers remain in accessible control names only.
Above Weapons, a read-only Stats band displays Attack/Defense on the first row
and Accuracy/Evasion on the second, with shared label columns and right-aligned
3ch value columns. Empty names use a nonbreaking space to preserve the name row.
Stats and Casts use the same .25em inset as the equipment rows. Combat values
update live after dropdown or equipped-checkbox changes through the package's
read-only preview action. Requests are debounced and superseded results ignored;
the preview never saves or updates the disk timestamp. Invalid equipment displays
an error and unavailable stats until corrected. Without JavaScript, stats refresh
after saving. Below Armor, Casts lists distinct spells
from all carried equipment, including unequipped items, with links to the spell
reference page and the standard comma separator. The list updates immediately
when inventory selections change, and also renders without JavaScript.
Section headings have no bottom margin. Save and preview errors appear in a
separate FF panel below the commands, with white text on the NES dark-red
background. The panel is hidden when there are no errors.
Equipment rows are 24px tall at 2×, including the select borders, with no vertical
gap between rows. Item glyphs appear only within the option text. Select widths
use the longest rendered option in ch, plus padding, borders and space for the
native dropdown arrow. The empty equipment option has no text.
The editor uses one multipart form. Server-file metadata, a full user-ID bookmark
link, and all commands form the left column; character panels form a two-by-two
block on the right. Metadata shows the actual disk modification time, formatted
by Farah's `lio:date_format` as `d.m.y H:i:s T` in PHP's configured timezone.
The `time` element retains the original ISO timestamp in its `datetime` attribute.
The chooser, Load, Save and Download share the bottom-left panel.
Uploading is optional; only Upload consumes the selected file. Upload starts
disabled. Selecting a file enables Upload and disables Save/Download; clearing
the selection restores them. The editor's script also synchronizes these states
after form resets and history restoration. The columns and
character panels wrap on narrow screens.
The ROM hand floats over the command panel border on hover/focus without
indenting command text. The native file chooser uses a label wrapper for the
same overlay. The outer menu reserves .5em to keep floating hands visible.
Narrow screens scroll each equipment grid horizontally to keep item names legible.
Scroll containers reserve .25em for native control focus outlines.

Equipment tables show every class sprite, dimming classes without equip
permission. Magic tables show only class/upgrade pairs with at least one learner
in that school, determined from the ROM. This keeps Fighter/Knight for White Magic
and Thief/Ninja for Black Magic; each row still dims classes unable to learn that
particular spell. The package generates transparent eight-pose PNG sheets from the ROM
at `/slothsoft@final-fantasy/i/gfx/class/0` (class IDs 0–11); CSS selects the
standing pose. No extracted graphics are bundled with either project.
Item names are plain Unicode text; the editor does not add separate icon previews.
ROM/save names use the original menu font, generated as TrueType at
`/slothsoft@final-fantasy/i/font`. This includes equipment options, character and
class names, spells and cast links. All text and controls inside FF panels use
the same white-on-blue ROM typography; surrounding headings and prose retain
the site styling.

The package owns the extraction specifications, domain schema, save editing,
PHP classes, utility CSS and standalone HTML examples. This project owns the
HTML templates under `assets/final-fantasy/xsl/`, the links and form actions,
layout composition and private ROM configuration. Its manifest
transforms the package's catalog XML directly. The manifest's document names
select the reference views, and the editor uses the separate `i/api/editor`
endpoint for state and previews. The templates use the package's FF utilities
and documented custom properties. The bestiary stylesheet handles the enemy
cards and the ability table’s thumbnails. The retired
`/final-fantasy/css/default` asset remains as an empty compatibility resource.
See the package's `doc/design-system.md` for the utility contract.
`ff-contain` bounds the outer article without theming it.

The package CSS uses base sizes of 8px for text and 24px for sprite height; the
site sets `--ff-scale: 2` on each panel for 16px text and 48px sprite height.
Column headings keep the panel's 2× (16px) text, centered horizontally and
vertically, in pale blue (NES $31) to distinguish them from gold links. Body name
cells remain white and left-aligned.
The Classes column uses 2× sprites cropped to their top half, arranged in one
24px row of 12 faces (six for magic) to match the text's line height, pairing each class with
its upgrade. Tables fit their content, with no vertical cell padding, 2ch spacing
between columns, continuous row borders, and right-aligned numbers. Spells are
grouped into White Magic and Black Magic fieldsets; armor into Body, Shield,
Helmet, and Gloves fieldsets; weapons into a Weapons fieldset. Armor's Resists
column follows Classes at the right edge. Each group fits its table and has an aligned bordered
label like the game menu. Class portraits have accessible labels without tooltips.
Spell tables include an Effect column from the package's ROM-derived descriptions,
including damage ranges, field-healing ranges, targets, buffs, debuffs and utility
spells. Target restrictions get their own paragraph; cancellation notes are omitted.
Accuracy and Element follow Effect. Accuracy shows the raw ROM hit bonus for
damage, status, slow and morale effects; spells that ignore accuracy display "-".
For damage spells, Accuracy affects the double-damage roll.
Element decodes the ROM element mask, displaying "-" for non-elemental spells.
Spells labeled "No effect." link directly to the relevant US NES disassembly
comments. The footnote uses the package's `sf1:effect-description/@source`.
Multiword column headings wrap at spaces. Resistances appear inline, separated by
the ROM font's comma glyph; the combined resistance reads "Poison, Stone".
Borders and spacing scale with the font, and line height is 150%. The domain namespace is
`http://schema.slothsoft.net/final-fantasy/i`; the schema is published at
`farah://slothsoft@final-fantasy/schema/i/1.0`.

Abilities lists all 26 enemy moves with their effects, accuracy and elements.
The Used by column links 48×48 sprite thumbnails to the corresponding enemy
cards. All 128 cards show the original ROM names in their legends. The stat
table sits on the left. The right column shows the sprite at exactly twice
its original pixel dimensions, followed by the spell and ability lists.
Weaknesses and resistances appear below both columns. On narrow cards, the
sprite and its lists wrap beneath the table. Spell and ability links follow
the original slot order, with a single link for a rotation
whose slots all contain the same move. The Escape check row shows the earliest
party leader level at which the enemy can flee at starting morale, or
`morale` when its morale must be lowered first.

Set `FF1_ROM_PATH` to a private readable original US ROM in the PHP runtime.
In DDEV, the site defaults to `data/private/final-fantasy-i-us.nes` when no
explicit path is configured. Use an absolute path inside the web container
for an override. Keep the ROM under the private data directory or elsewhere
outside the public document root. Without a readable ROM the overview remains
accessible and reference and editor pages display an unavailable message.
The site registers that path as the `US` alias. Existing page URLs use it by
default. Adding `?version=US` selects it explicitly and keeps the alias in
navigation, graphics requests, and editor form URLs.

Production stores the private ROM at `/var/www/data/private/final-fantasy-i-us.nes`
in the persistent `slothsoft_farah-data` volume. Set `FF1_ROM_PATH` on the
`slothsoft_frontend` service to that path, including when redeploying the stack.
The web document root is `/var/www/html`; the ROM is outside it and is not part
of the application image or Jenkins publication.

The site requires the stable `slothsoft/final-fantasy` 2.0 and
`slothsoft/savegame` 1.6 releases. The Final Fantasy package is resolved through
its Git repository, and `composer.lock` records the deployed release revisions.

Run `ddev exec vendor/bin/phpunit` for site and public-page integration checks,
and `ddev exec vendor/bin/phpstan analyse --configuration=phpstan.neon.dist --no-progress --error-format=json`
for the integration bootstrap. ROM-dependent tests skip when a local ROM is
absent. Binary parser, editor, schema and asset tests live in the package.

The Firefox integration check is `tests/browser/final-fantasy.cjs`. Run it in
DDEV with Playwright's Firefox installed (`ddev exec npx --yes --package=playwright playwright install --with-deps firefox`). Set
`FF_PLAYWRIGHT_MODULE` to the installed module, `FF_SAVE_PATH` to a private save,
and optionally `FF_EDITOR_URL` and `FF_SCREENSHOT`. It checks the native editor,
Unicode ROM glyphs, panel boundaries, palette and scaling. Screenshots omit
native dropdown popups; those still require visual confirmation in Firefox.
The check also supports production's XHTML output and verifies unchanged saves
round-trip byte for byte, and equipment changes survive download and re-upload.
The companion `tests/browser/final-fantasy-bestiary.cjs` checks the two reference
pages, sprite thumbnails, cross-links and narrow-screen layout.

The FF editor creates a random user ID on opening a fresh page. Its form actions
and bookmark link retain `?user=...`; revisiting that URL loads the stored save.
Save changes and downloads persist edits, while uploads replace that user's save.
Files live privately under `ServerEnvironment::getDataDirectory()` at
`slothsoft/final-fantasy/i/users`. The URL is the access key; no account is required.
A fresh editor starts with the ROM's default party (Fighter, Thief, Black Belt,
Red Mage), blank names, initial stats, flags, gold and empty inventory. These
initial tables are extracted through the savegame manifest; no save is bundled.
