<?php

declare(strict_types=1);

/**
 * Converte Markdown em PDF (CommonMark + GFM → Dompdf).
 *
 * Uso:
 *   php gerar-pdf.php
 *   php gerar-pdf.php ../Evidencia_Detalhar_Usuario.md ../Evidencia_Detalhar_Usuario.pdf
 *
 * Sem argumentos: gera a evidência de Localidades (compatibilidade).
 */

require __DIR__ . '/vendor/autoload.php';

use Dompdf\Dompdf;
use Dompdf\Options;
use League\CommonMark\Environment\Environment;
use League\CommonMark\Extension\CommonMark\CommonMarkCoreExtension;
use League\CommonMark\Extension\GithubFlavoredMarkdownExtension;
use League\CommonMark\MarkdownConverter;

$evidenciasDir = dirname(__DIR__);

$resolve = static function (string $p): string {
    if ($p === '') {
        return $p;
    }
    if (str_starts_with($p, '/') || preg_match('#^[A-Za-z]:[/\\\\]#', $p)) {
        return $p;
    }
    $cwd = getcwd() ?: '.';

    return $cwd . DIRECTORY_SEPARATOR . str_replace(['/', '\\'], DIRECTORY_SEPARATOR, $p);
};

if (isset($argv[1]) && $argv[1] !== '') {
    $mdPath = realpath($resolve($argv[1])) ?: $resolve($argv[1]);
} else {
    $mdPath = $evidenciasDir . DIRECTORY_SEPARATOR . 'Evidencia_API_Localidades_UF_Municipios.md';
}

if (isset($argv[2]) && $argv[2] !== '') {
    $outPath = $resolve($argv[2]);
} else {
    $outPath = preg_replace('/\.md$/i', '.pdf', $mdPath);
}

if (!is_readable($mdPath)) {
    fwrite(STDERR, "Arquivo não encontrado: {$mdPath}\n");
    exit(1);
}

$markdown = file_get_contents($mdPath);
if ($markdown === false) {
    fwrite(STDERR, "Falha ao ler Markdown.\n");
    exit(1);
}

$environment = new Environment(['html_input' => 'strip', 'allow_unsafe_links' => false]);
$environment->addExtension(new CommonMarkCoreExtension());
$environment->addExtension(new GithubFlavoredMarkdownExtension());

$converter = new MarkdownConverter($environment);
$bodyHtml = $converter->convert($markdown)->getContent();

$html = '<!DOCTYPE html><html lang="pt-BR"><head><meta charset="UTF-8"/><style>
@page { margin: 22mm 18mm; }
body {
  font-family: DejaVu Sans, sans-serif;
  font-size: 10.5pt;
  line-height: 1.35;
  color: #222;
}
h1 { font-size: 17pt; margin: 0 0 0.6em 0; }
h2 { font-size: 12.5pt; margin: 1.1em 0 0.4em 0; border-bottom: 1px solid #bbb; padding-bottom: 0.15em; }
h3 { font-size: 11pt; margin: 0.9em 0 0.35em 0; }
p { margin: 0.35em 0; }
ul, ol { margin: 0.35em 0; padding-left: 1.4em; }
li { margin: 0.2em 0; }
table { border-collapse: collapse; width: 100%; margin: 0.6em 0; font-size: 9.5pt; }
th, td { border: 1px solid #444; padding: 5px 7px; vertical-align: top; }
th { background: #f0f0f0; font-weight: bold; }
code { font-family: DejaVu Sans Mono, monospace; font-size: 9pt; background: #f5f5f5; padding: 1px 4px; }
pre { background: #f5f5f5; padding: 8px; font-size: 9pt; overflow: wrap; }
hr { border: none; border-top: 1px solid #ccc; margin: 1em 0; }
blockquote { margin: 0.5em 0; padding-left: 0.8em; border-left: 3px solid #ccc; color: #444; }
</style></head><body>'
    . $bodyHtml
    . '</body></html>';

$options = new Options();
$options->set('isRemoteEnabled', false);
$options->set('defaultFont', 'DejaVu Sans');

$dompdf = new Dompdf($options);
$dompdf->loadHtml($html);
$dompdf->setPaper('A4', 'portrait');
$dompdf->render();

$bytes = file_put_contents($outPath, $dompdf->output());
if ($bytes === false) {
    fwrite(STDERR, "Falha ao gravar: {$outPath}\n");
    exit(1);
}

echo "PDF gerado: {$outPath} ({$bytes} bytes)\n";
