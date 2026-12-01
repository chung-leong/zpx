<?php declare(strict_types=1);

require_once __DIR__ . '/../ExtensionTestCase.php';

final class NanoUITest extends ExtensionTestCase
{   
    public function testUserInterface(): void
    {
        $lines = $this->runTest("nanoui", "test.php");
        $this->assertSame(<<<OUTPUT
        stdClass Object
        (
            [project_name] => Hello world
            [mode] => Balanced
            [options] => Array
                (
                    [0] => Use mutant power
                )

        )
        OUTPUT, implode(PHP_EOL, $lines));
    }

    public function testWebView(): void
    {
        $lines = $this->runTest("nanoui", "webview.php");
        $this->assertStringContainsString(<<<OUTPUT
        exit
        OUTPUT, implode(PHP_EOL, $lines));
    }
}
