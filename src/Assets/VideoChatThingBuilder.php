<?php
declare(strict_types = 1);

namespace Slothsoft\Server\Slothsoft\Assets;

use Slothsoft\Core\IO\Writable\Delegates\DOMWriterFromDocumentDelegate;
use Slothsoft\Farah\FarahUrl\FarahUrlArguments;
use Slothsoft\Farah\Module\Asset\AssetArgumentsInterface;
use Slothsoft\Farah\Module\Asset\AssetInterface;
use Slothsoft\Farah\Module\Asset\ExecutableBuilderStrategy\ExecutableBuilderStrategyInterface;
use Slothsoft\Farah\Module\Executable\ExecutableStrategies;
use Slothsoft\Farah\Module\Executable\ResultBuilderStrategy\DOMWriterResultBuilder;
use DOMDocument;
use DOMElement;

class VideoChatThingBuilder implements ExecutableBuilderStrategyInterface {
    
    public function buildExecutableStrategies(AssetInterface $context, FarahUrlArguments $args, AssetArgumentsInterface $typedArgs): ExecutableStrategies {
        $url = (string) $context->createRealUrl($args);
        $name = $args->get('name');
        if (! $name) {
            $name = $this->inventName();
        }
        
        $args = $args->withArgument('chat-database', "vct.$name"); // TOOD: where should this go?
        
        $toElement = function (DOMDocument $targetDoc) use ($name): DOMElement {
            $retNode = $targetDoc->createElement('vct');
            $retNode->setAttribute('room', $name);
            
            return $retNode;
        };
        
        $writer = new DOMWriterFromDocumentDelegate(static function () use ($url, $toElement): DOMDocument {
            $document = new DOMDocument();
            $document->documentURI = $url;
            $document->appendChild($toElement($document));
            return $document;
        });
        $resultBuilder = new DOMWriterResultBuilder($writer);
        return new ExecutableStrategies($resultBuilder);
    }
    
    private function inventName(): string {
        return uniqid();
    }
}
