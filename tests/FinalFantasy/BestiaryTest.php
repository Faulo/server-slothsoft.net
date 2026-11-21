<?php
declare(strict_types = 1);

namespace Slothsoft\Server\Slothsoft\FinalFantasy;

use DOMDocument;
use DOMXPath;
use GuzzleHttp\Psr7\ServerRequest;
use PHPUnit\Framework\TestCase;
use Slothsoft\Farah\RequestStrategy\LookupPageStrategy;
use Slothsoft\FinalFantasy\Configuration;

/** @runTestsInSeparateProcesses */
final class BestiaryTest extends TestCase {
    public function testAbilityEffectsAndEnemyCrossReferences(): void {
        $this->requireRom();
        $xpath = $this->loadPage('Abilities');
        self::assertSame(26.0, $xpath->evaluate('count(//h:tr[starts-with(@id, "ability-")])'));
        self::assertSame(1.0, $xpath->evaluate('count(//h:tr[@id="ability-13"][h:th="CREMATE"][h:td/h:ul/h:li/h:a[@href="/FinalFantasy/I/Enemies/#enemy-102"][.="JIMERA"]])'));
        self::assertSame(1.0, $xpath->evaluate('count(//h:tr[@id="ability-1"]//h:a[@href="/FinalFantasy/I/Enemies/#enemy-7"][.="AGAMA"])'));
        self::assertSame('Inflicts Stone on each party member.', $xpath->evaluate('string(//h:tr[@id="ability-14"][h:th="POISON"]/h:td/h:p)'));
        self::assertSame('Deals 68-136 Poison, Stone damage to each party member.', $xpath->evaluate('string(//h:tr[@id="ability-16"][h:th="POISON"]/h:td/h:p)'));
    }
    
    public function testEnemyCardsHaveSpritesFleeInfoAndOrderedRotations(): void {
        $this->requireRom();
        $xpath = $this->loadPage('Enemies');
        self::assertSame(128.0, $xpath->evaluate('count(//h:section[starts-with(@id, "enemy-")])'));
        for ($id = 0; $id < 128; $id++) {
            $image = '//h:section[@id="enemy-' . $id . '"]//h:img[@loading="lazy"]/@src';
            self::assertSame('/slothsoft@final-fantasy/i/gfx/enemy/' . $id, $xpath->evaluate('string(' . $image . ')'));
        }
        self::assertSame('PHANTOM', $xpath->evaluate('string(//h:section[@id="enemy-51"]/h:h2)'));
        self::assertSame('Possible from leader level 14', $xpath->evaluate('normalize-space(substring-after(//h:section[@id="enemy-0"]/h:p, "·"))'));
        self::assertSame('Requires lower morale', $xpath->evaluate('normalize-space(substring-after(//h:section[@id="enemy-51"]/h:p, "·"))'));
        self::assertSame('XFER', $xpath->evaluate('string(//h:section[@id="enemy-51"]//h:ol[1]/h:li[3]/h:a[@href="/FinalFantasy/I/Spells/#spell-60"])'));
        self::assertSame('BRAK', $xpath->evaluate('string(//h:section[@id="enemy-51"]//h:ol[1]/h:li[4]/h:a)'));
        self::assertSame(4.0, $xpath->evaluate('count(//h:section[@id="enemy-51"]//h:a[@href="/FinalFantasy/I/Abilities/#ability-9"][.="GLARE"])'));
    }
    
    public function testNewReferencePagesShowUnavailableStatusWithoutRom(): void {
        Configuration::setRomPath('i', null);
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
