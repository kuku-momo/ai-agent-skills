param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$TargetDir
)

$ErrorActionPreference = 'Stop'

$skillRoot = [System.IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) '..'))
$target = [System.IO.Path]::GetFullPath($TargetDir)
if (-not (Test-Path -LiteralPath $target -PathType Container)) {
    throw "Target directory does not exist: $target"
}

$anchor = Join-Path $target 'AGENTS.md'
$templatePath = Join-Path $skillRoot 'templates\target-agents-md-template.md'
$template = Get-Content -Raw -LiteralPath $templatePath
$targetName = Split-Path -Leaf $target
$managed = $template.Replace('xiaotao-win-flow target anchor', "xiaotao-win-flow target anchor: $targetName")

$start = '<!-- xiaotao-win-flow:managed:start -->'
$end = '<!-- xiaotao-win-flow:managed:end -->'
$existing = ''
if (Test-Path -LiteralPath $anchor -PathType Leaf) {
    $existing = Get-Content -Raw -LiteralPath $anchor
}

if ($existing -match [regex]::Escape($start) -and $existing -match [regex]::Escape($end)) {
    $pattern = '(?s)' + [regex]::Escape($start) + '.*?' + [regex]::Escape($end)
    $result = [regex]::Replace($existing, $pattern, $managed)
} elseif ([string]::IsNullOrWhiteSpace($existing)) {
    $result = $managed + [Environment]::NewLine
} else {
    $result = $existing.TrimEnd() + [Environment]::NewLine + [Environment]::NewLine + $managed + [Environment]::NewLine
}

if ($result -ne $existing) {
    if (Test-Path -LiteralPath $anchor -PathType Leaf) {
        Copy-Item -LiteralPath $anchor -Destination ($anchor + '.bak') -Force
    }
    Set-Content -LiteralPath $anchor -Value $result -Encoding UTF8
    Write-Output "[OK] Codex anchor updated: $anchor"
} else {
    Write-Output "[OK] Codex anchor already current: $anchor"
}
