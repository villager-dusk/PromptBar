$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'build.ps1')
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$bin = Join-Path $PSScriptRoot 'bin'
$zip = Join-Path $bin 'PromptBar-win-x64.zip'
$files = @('bin/PromptBar.exe','LICENSE','README.md','README.zh-CN.md','CHANGELOG.md','docs/preview.png','docs/progress.png','docs/banner.svg')
foreach ($folder in 'docs/', 'docs/en/') {
    $files += $folder + 'hover.png'
    foreach ($stem in 'baseInstructions','context-limits','engine','menu','shortcuts','support') {
        $files += $folder + $stem + '.png'
        $files += $folder + $stem + '-dark.png'
    }
}
$temp = Join-Path $bin ([guid]::NewGuid().ToString('N') + '.zip')
try {
    $archive = [IO.Compression.ZipFile]::Open($temp, 'Create')
    try {
        foreach ($file in $files) {
            $name = $file -replace '^bin/', ''
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, (Join-Path $PSScriptRoot $file), $name)
        }
    } finally { $archive.Dispose() }
    Move-Item -LiteralPath $temp -Destination $zip -Force
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
}
$hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  PromptBar-win-x64.zip" | Set-Content (Join-Path $bin 'SHA256SUMS.txt') -Encoding ASCII
Write-Output $zip
