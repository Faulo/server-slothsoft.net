<?php
declare(strict_types = 1);

namespace Slothsoft\Server\Slothsoft\Assets\WhatTheHell;

use Slothsoft\Farah\FarahUrl\FarahUrlArguments;
use Slothsoft\Farah\Module\Asset\AssetArgumentsInterface;
use Slothsoft\Farah\Module\Asset\AssetInterface;
use Slothsoft\Farah\Module\Asset\ExecutableBuilderStrategy\ExecutableBuilderStrategyInterface;
use Slothsoft\Farah\Module\Executable\ExecutableStrategies;
use Slothsoft\Farah\Module\Executable\ResultBuilderStrategy\NullResultBuilder;

class PushBuilder implements ExecutableBuilderStrategyInterface {
    
    public function buildExecutableStrategies(AssetInterface $context, FarahUrlArguments $args, AssetArgumentsInterface $typedArgs): ExecutableStrategies {
        return new ExecutableStrategies(new NullResultBuilder());
    }
    /*
     * if (! isset($_REQUEST['type'])) {
     * $_REQUEST['type'] = 'message';
     * }
     * if (! isset($_REQUEST['handle'])) {
     * header('HTTP/1.1 400 Bad Request');
     * die('400 Bad Request');
     * }
     *
     * $handle = $_REQUEST['handle'];
     *
     * $insert = array(
     * 'time' => $_SERVER['REQUEST_TIME_FLOAT'],
     * 'data' => file_get_contents('php://input'),
     * 'type' => $_REQUEST['type']
     * );
     * // $insert['data'] = 'Hallo Welt ' . $_SERVER['REQUEST_TIME'];
     *
     * if (strlen($insert['data'])) {
     * DB::setDatabase('whatthehell');
     * DB::insert($handle, $insert);
     * }
     *
     * header("HTTP/1.1 204 No Content");
     * die();
     *
     * //
     */
}

