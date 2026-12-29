<?php
declare(strict_types = 1);

namespace Slothsoft\Server\Slothsoft\Assets;

use Slothsoft\Core\IO\Writable\Delegates\DOMWriterFromDocumentDelegate;
use Slothsoft\Core\IO\Writable\DOMWriterInterface;
use Slothsoft\Core\IO\Writable\Traits\DOMWriterDocumentFromElementTrait;
use Slothsoft\Farah\FarahUrl\FarahUrlArguments;
use Slothsoft\Farah\Module\Asset\AssetArgumentsInterface;
use Slothsoft\Farah\Module\Asset\AssetInterface;
use Slothsoft\Farah\Module\Asset\ExecutableBuilderStrategy\ExecutableBuilderStrategyInterface;
use Slothsoft\Farah\Module\Executable\ExecutableStrategies;
use Slothsoft\Farah\Module\Executable\ResultBuilderStrategy\DOMWriterResultBuilder;
use DOMDocument;
use DOMElement;

class MelnicsTestBuilder implements ExecutableBuilderStrategyInterface, DOMWriterInterface {
    use DOMWriterDocumentFromElementTrait;
    
    public function buildExecutableStrategies(AssetInterface $context, FarahUrlArguments $args, AssetArgumentsInterface $typedArgs): ExecutableStrategies {
        $url = (string) $context->createRealUrl($args);
        $writer = new DOMWriterFromDocumentDelegate(function () use ($url): DOMDocument {
            $document = new DOMDocument();
            $document->documentURI = $url;
            $document->appendChild($this->toElement($document));
            return $document;
        });
        return new ExecutableStrategies(new DOMWriterResultBuilder($writer));
    }
    
    public function toElement(DOMDocument $targetDoc): DOMElement {
        $abc = [
            'a',
            'b',
            'c',
            'd',
            'e',
            'f',
            'g',
            'h',
            'i',
            'j',
            'k',
            'l',
            'm',
            'n',
            'o',
            'p',
            'q',
            'r',
            's',
            't',
            'u',
            'v',
            'w',
            'x',
            'y',
            'z'
        ];
        
        $kanaList = [];
        foreach ($abc as $c) {
            $kanaList[] = $c;
        }
        $kanaList = array_merge($kanaList, range(0, 9));
        $kanaList = array_merge($kanaList, [
            ',',
            '.',
            '!',
            '?'
        ]);
        $randLimit = 10;
        
        $dataRoot = $targetDoc->createElement('test');
        
        foreach ($kanaList as $c) {
            $node = $targetDoc->createElement('character');
            $node->setAttribute('name', (string) $c);
            $dataRoot->appendChild($node);
        }
        
        if (isset($_REQUEST['testOutput'], $_REQUEST['testInput'])) {
            $testKana = $_REQUEST['testOutput'];
            $testLatin = $_REQUEST['testInput'];
            $testKana = explode(' ', $testKana);
            $testLatin = explode(' ', $testLatin);
            
            $resNode = $targetDoc->createElement('testResult');
            $dataRoot->appendChild($resNode);
            
            for ($i = 0; $i < count($testKana); $i++) {
                $kana = $testKana[$i];
                $latin = (isset($testLatin[$i]) and strlen($testLatin[$i])) ? $testLatin[$i] : '-';
                $node = $targetDoc->createElement('character');
                $node->setAttribute('name', $kana);
                $node->setAttribute('input', $latin);
                $node->setAttribute('latin', $kana);
                $resNode->appendChild($node);
            }
        }
        
        if ($kanaList) {
            $randList = [];
            $lastKana = null;
            while (count($randList) < $randLimit) {
                $kana = array_rand($kanaList);
                if ($kana !== $lastKana) {
                    $randList[] = $kanaList[$kana];
                    $lastKana = $kana;
                }
            }
            
            $kanaNode = $targetDoc->createElement('testOutput');
            $kanaNode->setAttribute('text', implode(' ', $randList));
            $dataRoot->appendChild($kanaNode);
        }
        
        return $dataRoot;
    }
}

