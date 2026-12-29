<?php
declare(strict_types = 1);

namespace Slothsoft\Server\Slothsoft;

use Slothsoft\Core\DBMS\Authority;
use Slothsoft\Core\DBMS\Client;
use Slothsoft\Core\ServerEnvironment;
use Slothsoft\Farah\Dictionary;
use Slothsoft\Farah\Kernel;
use Slothsoft\Farah\Module\Module;
use Slothsoft\FinalFantasy\Configuration;
$root = dirname(__DIR__);

ServerEnvironment::setRootDirectory($root);
ServerEnvironment::setCacheDirectory($root . DIRECTORY_SEPARATOR . 'cache');
ServerEnvironment::setLogDirectory($root . DIRECTORY_SEPARATOR . 'log');
ServerEnvironment::setDataDirectory($root . DIRECTORY_SEPARATOR . 'data');

Kernel::setCurrentSitemap('farah://slothsoft@slothsoft.net/sitemap');
Kernel::setTrackingEnabled(false);
Dictionary::setSupportedLanguages('en-us', 'de-de');

Module::registerWithXmlManifestAndDefaultAssets('slothsoft@slothsoft.net', $root . DIRECTORY_SEPARATOR . 'assets');

$isDdev = getenv('IS_DDEV_PROJECT') === 'true';
if ($isDdev) {
    $ff1Path = Configuration::getRomPath('i') ?? 'data/private/final-fantasy-i-us.nes';
    if (! str_starts_with($ff1Path, '/')) {
        $local = "$root/$ff1Path";
        if (is_file($local) && is_readable($local)) {
            Configuration::setRomPath('i', $local);
        }
    }
}

$ff1Path = Configuration::getRomPath('i');
if ($ff1Path !== null && is_readable($ff1Path)) {
    Configuration::setRomPath('i', $ff1Path, 'US');
    Configuration::setDefaultRomVersion('US', title: 'i');
}

Configuration::setDefaultRomVersion('NeoDemiforce');
foreach ([
             'NeoDemiforce' => ['FF2_NEODEMIFORCE_ROM_PATH', 'ff2-demiforce.zip'],
             'ChaosRush' => ['FF2_CHAOSRUSH_ROM_PATH', 'ff2-chaosrush.zip'],
         ] as $version => [$variable, $fixture]) {
    $path = getenv($variable);
    if ($path === false && is_file($root . '/data/private/' . $fixture)) {
        $path = $root . '/data/private/' . $fixture;
    }
    if ($path === false && $isDdev) {
        $local = "$root/test-files/$fixture";
        $path = is_file($local) ? $local : "$root/vendor/slothsoft/final-fantasy/test-files/$fixture";
    }
    if ($path !== false && $path !== '' && is_readable($path)) {
        try {
            Configuration::setRomPath('ii', $path, $version);
        } catch (\InvalidArgumentException|\RuntimeException $exception) {
            error_log('Final Fantasy II configuration: ' . $exception->getMessage());
        }
    }
}

if ($file = getenv('MYSQL_ROOT_PASSWORD_FILE') and $password = file_get_contents($file)) {
    Client::setDefaultAuthority(new Authority('mysql', 'root', $password));
}
