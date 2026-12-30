<?php
declare(strict_types = 1);

namespace Slothsoft\Server\Slothsoft;

use Slothsoft\Core\DBMS\Authority;
use Slothsoft\Core\DBMS\Client;
use Slothsoft\Core\ServerEnvironment;
use Slothsoft\Farah\Module\Module;
use Slothsoft\FinalFantasy\Configuration;
$root = dirname(__DIR__);

ServerEnvironment::setRootDirectory($root);
ServerEnvironment::setCacheDirectory($root . DIRECTORY_SEPARATOR . 'cache');
ServerEnvironment::setLogDirectory($root . DIRECTORY_SEPARATOR . 'log');
ServerEnvironment::setDataDirectory($root . DIRECTORY_SEPARATOR . 'data');

Module::registerWithXmlManifestAndDefaultAssets('slothsoft@slothsoft.net', $root . DIRECTORY_SEPARATOR . 'assets');

$roms = $root . DIRECTORY_SEPARATOR . 'data' . DIRECTORY_SEPARATOR . 'private' . DIRECTORY_SEPARATOR;
foreach ([
             ['i', null, 'final-fantasy-i-us.nes'],
             ['i', 'US', 'final-fantasy-i-us.nes'],
             ['ii', 'NeoDemiforce', 'ff2-demiforce.zip'],
             ['ii', 'ChaosRush', 'ff2-chaosrush.zip'],
         ] as [$title, $version, $file]) {
    if (is_readable($roms . $file)) {
        try {
            Configuration::setRomPath($title, $roms . $file, $version);
        } catch (\InvalidArgumentException|\RuntimeException $exception) {
            error_log("Final Fantasy $title configuration: " . $exception->getMessage());
        }
    }
}
Configuration::setDefaultRomVersion('US', title: 'i');
Configuration::setDefaultRomVersion('NeoDemiforce');

if ($file = getenv('MYSQL_ROOT_PASSWORD_FILE') and $password = file_get_contents($file)) {
    Client::setDefaultAuthority(new Authority('mysql', 'root', $password));
}
