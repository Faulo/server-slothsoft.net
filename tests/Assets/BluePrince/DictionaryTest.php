<?php
declare(strict_types = 1);

namespace Slothsoft\Server\Slothsoft\Assets\BluePrince;

use Ds\Set;
use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PHPUnit\Framework\Constraint\IsEqual;
use Slothsoft\Server\Slothsoft\Assets\BluePrince\Dictionary;

/**
 * DictionaryTest
 *
 * @see Dictionary
 */
final class DictionaryTest extends TestCase {
    
    public function testClassExists(): void {
        $this->assertTrue(class_exists(Dictionary::class), "Failed to load class 'Slothsoft\Server\Slothsoft\Assets\BluePrince\Dictionary'!");
    }
    
    #[DataProvider('dictionaryProvider')]
    public function test_dictionary(array $words, array $letters, array $expected): void {
        $sut = new Dictionary(new Set($words));
        
        $actual = $sut->getWords(...$letters);
        
        $this->assertThat(iterator_to_array($actual), new IsEqual($expected));
    }
    
    public static function dictionaryProvider(): iterable {
        yield 'letters' => [
            [
                'a'
            ],
            [
                'ai'
            ],
            [
                'a'
            ]
        ];
        
        yield 'words' => [
            [
                'one',
                'two',
                'too'
            ],
            [
                'ot',
                'wo',
                'o'
            ],
            [
                'two',
                'too'
            ]
        ];
    }
}