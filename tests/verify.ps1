# Run in Windows PowerShell 5.1 after package.ps1. No UI or network requests.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
Set-Location (Split-Path $PSScriptRoot)
Add-Type -AssemblyName System.Windows.Forms, UIAutomationClient, UIAutomationTypes
$binary = (Resolve-Path bin/PromptBar.exe).Path
$type = [Reflection.Assembly]::Load([IO.File]::ReadAllBytes($binary)).GetType('PromptBar', $true)
$static = [Reflection.BindingFlags]'NonPublic,Static'
function Assert-Check([bool]$condition, [string]$name) {
    if (!$condition) { throw "Failed: $name" }
    Write-Host "PASS $name"
}

$needs = $type.GetMethod('NeedsHistory', $static)
foreach ($draft in '大幅度完善Github，全力完成', 'Update README.md without publishing a release.') {
    Assert-Check (!$needs.Invoke($null, @($draft))) "Omit unrelated history for $draft"
}
foreach ($draft in '把它改成黑色，不要改文字。', 'Continue with the previous step.') {
    Assert-Check ($needs.Invoke($null, @($draft))) "Resolve reference for $draft"
}
$limit = $type.GetMethod('LimitHistory', $static)
$log = [Collections.Generic.List[string]]::new()
$log.Add('U: old')
$log.Add('A: second')
$log.Add('U: 😀 new')
function Get-HistorySample([int]$count, [int]$budget) {
    $limit.Invoke($null, @($log, $count, $budget))
}
Assert-Check ((Get-HistorySample 2 200) -ceq ($log[1]+[char]10+$log[2])) 'Newest messages in chat order'
Assert-Check ((Get-HistorySample 0 80) -eq '' -and (Get-HistorySample 2 0) -eq '') 'Disable either cap'
foreach ($n in 1,2,3) {
    foreach ($budget in 1..32) {
        $history = Get-HistorySample $n $budget
        if ($history.Length -gt $budget -or ($history.Split([char]10)).Count -gt $n) { throw 'History caps exceeded' }
        [void][Text.UTF8Encoding]::new($false,$true).GetBytes($history)
    }
}
Write-Host 'PASS 96 history cap and UTF-16 checks'
$endpoint = $type.GetMethod('Endpoint', $static)
foreach ($base in 'https://example.org/v1','http://127.0.0.1:8181/v1') {
    Assert-Check ($endpoint.Invoke($null,@($base)).AbsoluteUri -eq "$base/chat/completions") "API base $base"
}
foreach ($bad in 'http://example.org/v1','https://example.org/v1?key=sample','file:///example') {
    $blocked = $false
    try { [void]$endpoint.Invoke($null,@($bad)) } catch { $blocked = $_.Exception.GetBaseException() -is [ArgumentException] }
    Assert-Check $blocked 'Reject invalid endpoint'
}
$text = "Review only:" + [char]10 + "~~~cs" + [char]10 + ('x' * 170) + [char]10 + '~~~'
$packed = [Activator]::CreateInstance($type.GetNestedType('ProtectedDraft','NonPublic'),@($text))
Assert-Check ($packed.Packed -and $packed.Restore($packed.text) -ceq $text) 'Fenced code round trip'
$rejected = $false
try { [void]$packed.Restore('missing') } catch { $rejected = $true }
Assert-Check $rejected 'Reject missing placeholder'

$zip = 'bin/PromptBar-win-x64.zip'
$expected = (Get-Content bin/SHA256SUMS.txt -Raw).Trim()
Assert-Check ($expected -eq ((Get-FileHash $zip).Hash + '  PromptBar-win-x64.zip')) 'Published checksum'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead((Resolve-Path $zip).Path)
$sha = [Security.Cryptography.SHA256]::Create()
try {
    $entries = @{}
    foreach ($entry in $archive.Entries) {
        $rel = $entry.FullName
        if ($entries.ContainsKey($rel)) { throw "Duplicate entry $rel" }
        $entries[$rel] = $entry
        if ($rel -cnotmatch '^(PromptBar\.exe|LICENSE|README(\.zh-CN)?\.md|CHANGELOG\.md|docs/(en/)?[a-zA-Z0-9_-]+\.(png|svg|gif))$') { throw "Unexpected file $rel" }
        $original = if ($rel -eq 'PromptBar.exe') { $binary } else { $rel }
        $stream = $entry.Open()
        try { $digest = [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-', '') }
        finally { $stream.Dispose() }
        if ((Get-FileHash $original).Hash -ne $digest) { throw "Mismatch $rel" }
    }
    foreach ($name in 'PromptBar.exe','LICENSE','README.md','README.zh-CN.md','CHANGELOG.md') {
        if ($entries.Keys -cnotcontains $name) { throw "Missing $name" }
        if ($name.EndsWith('.md')) {
            foreach ($link in [regex]::Matches((Get-Content $name -Raw -Encoding UTF8),'\]\(([^)]+)\)')) {
                $href = $link.Groups[1].Value
                if ($href -notmatch '^(https://|#)' -and $entries.Keys -cnotcontains $href) { throw "Broken link $href" }
            }
        }
    }
    Write-Host "PASS archive contents and documentation links ($($entries.Count) files)"
} finally {
    $sha.Dispose()
    $archive.Dispose()
}
