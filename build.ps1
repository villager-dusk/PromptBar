$ErrorActionPreference = 'Stop'
$framework = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319'
$compiler = Join-Path $framework 'csc.exe'
if (!(Test-Path -LiteralPath $compiler)) {
    throw 'Install .NET Framework 4.8 on 64-bit Windows first.'
}
$bin = Join-Path $PSScriptRoot 'bin'
New-Item -ItemType Directory -Force -Path $bin | Out-Null
$output = Join-Path $bin 'PromptBar.exe'
$source = Join-Path $PSScriptRoot 'src\PromptBar.cs'
& $compiler /nologo /r:System.Security.dll /target:winexe "/out:$output" /r:System.Web.Extensions.dll /r:Microsoft.CSharp.dll "/r:$framework\WPF\UIAutomationClient.dll" "/r:$framework\WPF\UIAutomationTypes.dll" "/r:$framework\WPF\WindowsBase.dll" $source
if ($LASTEXITCODE -ne 0) { throw "Build failed ($LASTEXITCODE)" }
Write-Output $output
