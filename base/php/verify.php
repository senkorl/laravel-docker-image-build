<?php

declare(strict_types=1);

function verify(bool $condition, string $description): void
{
    if (!$condition) {
        throw new RuntimeException($description);
    }
}

$expectedVersion = $argv[1] ?? '';
verify(strpos(PHP_VERSION, $expectedVersion.'.') === 0, 'Unexpected PHP version');

$extensions = [
    'bcmath', 'ctype', 'curl', 'dom', 'exif', 'fileinfo', 'filter', 'ftp', 'gd',
    'gettext', 'gmp', 'hash', 'iconv', 'imagick', 'intl', 'json', 'libxml',
    'mbstring', 'memcached', 'mysqli', 'openssl', 'pcntl', 'pcre', 'PDO',
    'pdo_mysql', 'pdo_pgsql', 'pdo_sqlite', 'pgsql', 'posix', 'redis', 'session',
    'SimpleXML', 'soap', 'sockets', 'sodium', 'sqlite3', 'tokenizer',
    'xml', 'xmlreader', 'xmlwriter', 'Zend OPcache', 'zip', 'zlib',
];
foreach ($extensions as $extension) {
    verify(extension_loaded($extension), 'Missing extension: '.$extension);
}

$gbk = iconv('UTF-8', 'GBK', '中文');
verify($gbk === "\xd6\xd0\xce\xc4" && iconv('GBK', 'UTF-8', $gbk) === '中文', 'iconv UTF-8/GBK conversion failed');
$ascii = iconv('UTF-8', 'ASCII//TRANSLIT', 'café');
verify($ascii !== false && $ascii !== '', 'iconv ASCII transliteration failed');
verify(iconv('UTF-8', 'ASCII//IGNORE', 'A😀B') === 'AB', 'iconv ASCII ignore failed');

$drivers = PDO::getAvailableDrivers();
verify(array_diff(['mysql', 'pgsql', 'sqlite'], $drivers) === [], 'Missing PDO driver');
verify((int) (new PDO('sqlite::memory:'))->query('SELECT 42')->fetchColumn() === 42, 'SQLite query failed');

$dateFormatter = new IntlDateFormatter('zh_CN', IntlDateFormatter::LONG, IntlDateFormatter::NONE, 'UTC');
verify(strpos((string) $dateFormatter->format(0), '年') !== false, 'Missing Chinese ICU locale data');

foreach (['FreeType Support', 'JPEG Support', 'PNG Support', 'WebP Support'] as $feature) {
    verify(gd_info()[$feature] ?? false, 'GD feature missing: '.$feature);
}
foreach (['PNG', 'JPEG', 'WEBP'] as $format) {
    $picture = new Imagick();
    $picture->newImage(1, 1, 'red', $format);
    verify($picture->getImageBlob() !== '', 'Imagick could not encode '.$format);
}

$zipPath = tempnam(sys_get_temp_dir(), 'smoke-');
$zip = new ZipArchive();
verify($zip->open($zipPath, ZipArchive::OVERWRITE) === true, 'Could not open ZIP archive');
verify($zip->addFromString('test.txt', 'Laravel') && $zip->close(), 'Could not write ZIP archive');
verify($zip->open($zipPath) === true && $zip->getFromName('test.txt') === 'Laravel', 'Could not read ZIP archive');
$zip->close();
unlink($zipPath);

verify(!extension_loaded('xdebug'), 'Xdebug belongs in the Laravel development image');
foreach (explode(PATH_SEPARATOR, (string) getenv('PATH')) as $directory) {
    verify(!is_executable($directory.'/composer'), 'Composer belongs in the Laravel development image');
}
printf("PHP %s: %d runtime extensions, iconv, PDO (%s), GD, Imagick and ZIP verified\n", PHP_VERSION, count($extensions), implode(', ', $drivers));
