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
final class BestiaryTest extends TestCase {
    public function testAbilityEffectsAndEnemyCrossReferences(): void {
        $this->requireRom();
        $xpath = $this->loadPage('Abilities');
        self::assertSame(26.0, $xpath->evaluate('count(//h:tr[starts-with(@id, "ability-")])'));
        self::assertSame(1.0, $xpath->evaluate('count(//h:tr[@id="ability-13"][h:th="CREMATE"]//h:a[@href="/FinalFantasy/I/Enemies/#enemy-102"]/h:img[@alt="JIMERA"][@width="48"][@height="48"])'));
        self::assertSame(1.0, $xpath->evaluate('count(//h:tr[@id="ability-1"]//h:a[@href="/FinalFantasy/I/Enemies/#enemy-7"]/h:img[@alt="AGAMA"][@src="/slothsoft@final-fantasy/i/gfx/enemy/7"])'));
        self::assertSame(2.0, $xpath->evaluate('count(//h:tr[@id="ability-11"]//h:img[@alt="TIAMAT"])'));
        self::assertSame('Inflicts Stone on each party member.', $xpath->evaluate('string(//h:tr[@id="ability-14"][h:th="POISON"]/h:td/h:p)'));
        self::assertSame('Deals 68-136 Poison, Stone damage to each party member.', $xpath->evaluate('string(//h:tr[@id="ability-16"][h:th="POISON"]/h:td/h:p)'));
    }
    
    public function testEnemyCardsHaveSpritesEscapeChecksAndInlineRotations(): void {
        $this->requireRom();
        $xpath = $this->loadPage('Enemies');
        self::assertSame(128.0, $xpath->evaluate('count(//h:fieldset[starts-with(@id, "enemy-")]/h:legend)'));
        self::assertSame(0.0, $xpath->evaluate('count(//h:article//h:details | //h:article//h:ol | //h:article//h:input[@type="search"])'));
        for ($id = 0; $id < 128; $id++) {
            $image = '//h:fieldset[@id="enemy-' . $id . '"]//h:img[@loading="lazy"]/@src';
            self::assertSame('/slothsoft@final-fantasy/i/gfx/enemy/' . $id, $xpath->evaluate('string(' . $image . ')'));
        }
        $phantom = '//h:fieldset[@id="enemy-51"]';
        self::assertSame('PHANTOM', $xpath->evaluate('string(' . $phantom . '/h:legend)'));
        self::assertSame(2.0, $xpath->evaluate('count(//h:fieldset[@id="enemy-119" or @id="enemy-120"]/h:legend[.="LICH"])'));
        self::assertSame('level 14', $xpath->evaluate('normalize-space(//h:fieldset[@id="enemy-0"]//h:tr[h:th="Escape check"]/h:td)'));
        self::assertSame('morale', $xpath->evaluate('normalize-space(' . $phantom . '//h:tr[h:th="Escape check"]/h:td)'));
        self::assertSame('Fire', $xpath->evaluate('string(' . $phantom . '//h:h2[.="Weak to"]/following-sibling::h:ul/h:li)'));
        self::assertSame('Status', $xpath->evaluate('string(' . $phantom . '//h:h2[.="Resists"]/following-sibling::h:ul/h:li[1])'));
        $moves = $phantom . '//h:div[@class="ff-enemy-moves"][h:div[@class="ff-enemy-sprite"]]';
        $spells = $moves . '/h:div[h:h2="Spells"]/h:ul[@class="ff-inline-list"]';
        self::assertSame('XFER', $xpath->evaluate('string(' . $spells . '/h:li[3]/h:a[@href="/FinalFantasy/I/Spells/#spell-60"])'));
        self::assertSame('BRAK', $xpath->evaluate('string(' . $spells . '/h:li[4]/h:a)'));
        self::assertSame(1.0, $xpath->evaluate('count(' . $moves . '//h:a[@href="/FinalFantasy/I/Abilities/#ability-9"][.="GLARE"])'));
        self::assertSame(1.0, $xpath->evaluate('count(//h:fieldset[@id="enemy-7"]//h:a[@href="/FinalFantasy/I/Abilities/#ability-1"][.="HEAT"])'));
        $jimera = '//h:fieldset[@id="enemy-102"]//h:div[h:h2="Abilities"]/h:ul[@class="ff-inline-list"]/h:li/h:a';
        self::assertSame(['CREMATE', 'POISON', 'CREMATE', 'POISON'], array_map(
            static fn($link): string => $link->textContent,
            iterator_to_array($xpath->query($jimera))
        ));
    }
    
    public function testNewReferencePagesShowUnavailableStatusWithoutRom(): void {
        Configuration::setRomPath('i', null, Configuration::getDefaultRomVersion('i'));
        foreach (['Abilities', 'Enemies'] as $page) {
            $xpath = $this->loadPage($page);
            self::assertSame('Game data is currently unavailable.', $xpath->evaluate('normalize-space(//h:article/h:p[@role="status"])'));
            self::assertSame(0.0, $xpath->evaluate('count(//h:article//h:img | //h:article//h:table)'));
        }
    }
    
    private function loadPage(string $page): DOMXPath {
        $_SERVER['REQUEST_METHOD'] = 'GET';
        $response = (new LookupPageStrategy())->process(new ServerRequest('GET', 'https://slothsoft.net/FinalFantasy/I/' . $page . '/'));
        self::assertSame(200, $response->getStatusCode());
        self::assertStringContainsString('html', $response->getHeaderLine('content-type'));
        $document = new DOMDocument();
        self::assertTrue($document->loadXML((string) $response->getBody()));
        $xpath = new DOMXPath($document);
        $xpath->registerNamespace('h', 'http://www.w3.org/1999/xhtml');
        return $xpath;
    }
    
    private function requireRom(): void {
        $rom = Configuration::getRomPath('i');
        if ($rom === null || ! is_readable($rom)) {
            self::markTestSkipped('Requires a locally supplied original US ROM.');
        }
    }
}
