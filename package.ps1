$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'build.ps1')
$bin = Join-Path $PSScriptRoot 'bin'
$stage = Join-Path $bin ('package-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
foreach ($file in 'bin/PromptBar.exe', 'LICENSE', 'README.md', 'README.zh-CN.md', 'docs') {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination $stage -Recurse
}
$zip = Join-Path $bin 'PromptBar-win-x64.zip'
Compress-Archive -Path "$stage/*" -DestinationPath $zip -Force
$hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  PromptBar-win-x64.zip" | Set-Content (Join-Path $bin 'SHA256SUMS.txt') -Encoding ASCII
Write-Output $zip
