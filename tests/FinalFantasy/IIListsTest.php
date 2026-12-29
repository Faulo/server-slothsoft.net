<?php
declare(strict_types = 1);

namespace Slothsoft\Server\Slothsoft\FinalFantasy;

use DOMDocument;
use DOMXPath;
use GuzzleHttp\Psr7\ServerRequest;
use PHPUnit\Framework\Attributes\RunTestsInSeparateProcesses;
use PHPUnit\Framework\TestCase;
use Slothsoft\Farah\RequestStrategy\LookupPageStrategy;
use Slothsoft\FinalFantasy\Configuration;

#[RunTestsInSeparateProcesses]
final class IIListsTest extends TestCase {
    public function testVersionPagesInheritTheirOwnRomSelection(): void {
        foreach (['NeoDemiforce' => 'BOLT', 'ChaosRush' => "T\u{E0E6}\u{E0E7}\u{E0E8}"] as $edition => $spell) {
            if (Configuration::getRomPath('ii', $edition) === null) {
                self::markTestSkipped('Requires both local Final Fantasy II ROM fixtures.');
            }
            $base = "/FinalFantasy/II/$edition/";
            $redirect = (new LookupPageStrategy())->process(new ServerRequest('GET', 'https://slothsoft.net' . rtrim($base, '/')));
            self::assertSame(308, $redirect->getStatusCode());
            self::assertSame($base, $redirect->getHeaderLine('location'));
            $home = $this->loadPage($base);
            self::assertSame(1.0, $home->evaluate('count(//h:article//h:a[@href="' . $base . 'Spells/"])'));
            foreach (['Weapons' => 'weapon-', 'Armor' => 'piece-', 'Spells' => 'spell-', 'Abilities' => 'ability-', 'Items' => 'item-'] as $page => $prefix) {
                $xpath = $this->loadPage($base . $page . '/');
                $rows = '//h:fieldset[@data-ff-version="' . $edition . '"]//h:tr[starts-with(@id, "' . $prefix . '")]';
                self::assertGreaterThan(0, $xpath->evaluate("count($rows)"));
            }
            $items = $this->loadPage($base . 'Items/');
            self::assertSame(31.0, $items->evaluate('count(//h:fieldset[h:legend = "Consumables"]//h:tbody/h:tr)'));
            self::assertSame(14.0, $items->evaluate('count(//h:fieldset[h:legend = "Key Items"]//h:tbody/h:tr)'));
            self::assertStringContainsString('Break roll: 20 or less', (string) $items->evaluate('normalize-space(//h:tr[@id="item-28"])'));
            self::assertStringContainsString('outdoors', (string) $items->evaluate('normalize-space(//h:tr[@id="item-27"])'));
            $spells = $this->loadPage($base . 'Spells/');
            self::assertSame($spell, $spells->evaluate('normalize-space(//h:tr[@id="spell-2"]/h:th)'));
            self::assertSame(40.0, $spells->evaluate('count(//h:tr[starts-with(@id, "spell-")])'));
            $weapons = $this->loadPage($base . 'Weapons/');
            self::assertSame(7.0, $weapons->evaluate('count(//h:article//h:fieldset)'));
            foreach (['Unarmed' => 1, 'Knives' => 7, 'Staves' => 9, 'Spears' => 9, 'Swords' => 14, 'Axes' => 7, 'Bows' => 8] as $category => $count) {
                $panel = '//h:fieldset[h:legend = "' . $category . '"]';
                self::assertSame((float) $count, $weapons->evaluate("count($panel//h:tbody/h:tr)"), $category);
            }
            self::assertSame(0.0, $weapons->evaluate('count(//h:article//h:th[. = "Type"])'));
            self::assertSame('7', $weapons->evaluate('normalize-space(//h:fieldset[h:legend = "Knives"]//h:tr[@id="weapon-59"]/h:td[2])'));
            self::assertSame("\u{E070}", $weapons->evaluate('substring(normalize-space(//h:tr[@id="weapon-59"]/h:th), 1, 1)'));
            self::assertSame(0.0, $weapons->evaluate('count(//h:article//h:img)'));
            $armor = $this->loadPage($base . 'Armor/');
            self::assertSame(40.0, $armor->evaluate('count(//h:tr[starts-with(@id, "piece-")])'));
            self::assertSame(1.0, $armor->evaluate('count(//h:fieldset[h:legend = "Body"]//h:th[@scope="col"][. = "Sell value"])'));
            $body = '//h:fieldset[h:legend = "Body"]//h:tbody/h:tr';
            self::assertSame("\u{E0CA}Diamond", $armor->evaluate('normalize-space(' . $body . '[h:td[2] = "43"][h:td[3] = "47"][contains(h:th, "Diamond")]/h:th)'));
            $lightArmorIcon = $edition === 'ChaosRush' ? "\u{E0D0}" : "\u{E0CA}";
            self::assertSame($lightArmorIcon . 'Diamond', $armor->evaluate('normalize-space(' . $body . '[h:td[2] = "43"][h:td[3] = "5"][contains(h:th, "Diamond")]/h:th)'));
            self::assertSame(0.0, $armor->evaluate('count(//h:article//h:img)'));
            self::assertSame(1.0, $armor->evaluate('count(' . $body . '[contains(h:th, "Clothes")][h:td[1] = "10"][h:td[2] = "1"][h:td[3] = "5"][h:td[4] = "0"][h:td[5] = "2"])'));
            self::assertStringContainsString('agility +10', (string) $armor->evaluate('normalize-space(//h:tr[@id="piece-120"])'));
            self::assertStringContainsString('Castle Fynn B1 (29, 18)', (string) $armor->evaluate('normalize-space(//h:tr[@id="piece-122"])'));
            $abilities = $this->loadPage($base . 'Abilities/');
            self::assertSame(28.0, $abilities->evaluate('count(//h:tr[starts-with(@id, "ability-")])'));
            self::assertSame(0.0, $abilities->evaluate('count(//h:tr[@id="ability-89"])'));
            self::assertSame(1.0, $abilities->evaluate('count(//h:tr[@id="ability-133"]//h:a[@href="' . $base . 'Enemies/#enemy-127"])'));
            $enemies = $this->loadPage($base . 'Enemies/');
            $cards = '//h:fieldset[@data-ff-version="' . $edition . '"][starts-with(@id, "enemy-")]';
            self::assertSame(128.0, $enemies->evaluate("count($cards)"));
            self::assertSame(128.0, $enemies->evaluate("count($cards//h:img[@loading='lazy'])"));
            self::assertSame('LegEater', $enemies->evaluate('string(//h:fieldset[@id="enemy-0"]/h:legend)'));
            self::assertSame('6', $enemies->evaluate('string(//h:fieldset[@id="enemy-0"]//h:tr[h:th = "HP"]/h:td)'));
            self::assertSame('/slothsoft@final-fantasy/ii/gfx/enemy?version=' . $edition . '&id=127',
                $enemies->evaluate('string(//h:fieldset[@id="enemy-127"]//h:img/@src)'));
            self::assertSame(1.0, $enemies->evaluate('count(//h:fieldset[@id="enemy-127"]//h:div[h:h2 = "Spells"]//h:a[@href="' . $base . 'Spells/#spell-7"])'));
            self::assertSame(1.0, $enemies->evaluate('count(//h:fieldset[@id="enemy-127"]//h:div[h:h2 = "Abilities"]//h:a[@href="' . $base . 'Abilities/#ability-133"])'));
        }
    }
    
    private function loadPage(string $path): DOMXPath {
        $_SERVER['REQUEST_METHOD'] = 'GET';
        $response = (new LookupPageStrategy())->process(new ServerRequest('GET', 'https://slothsoft.net' . $path));
        self::assertSame(200, $response->getStatusCode());
        self::assertStringContainsString('html', $response->getHeaderLine('content-type'));
        $document = new DOMDocument();
        self::assertTrue($document->loadXML((string) $response->getBody()));
        $xpath = new DOMXPath($document);
        $xpath->registerNamespace('h', 'http://www.w3.org/1999/xhtml');
        return $xpath;
    }
}
