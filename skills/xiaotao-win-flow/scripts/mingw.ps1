[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('gcc', 'g++', 'gdb', 'make', 'objdump', 'objcopy', 'windres', 'ar', 'nm', 'strings', 'ld', 'as')]
    [string]$Tool,

    [string[]]$ToolArgs = @()
)

$skillRoot = Split-Path -Parent $PSScriptRoot
$packageRoot = Split-Path -Parent (Split-Path -Parent $skillRoot)
if ($env:XIAOTAO_TOOLKIT_ROOT) { $packageRoot = $env:XIAOTAO_TOOLKIT_ROOT }
$bundleBinDir = Join-Path $packageRoot 'software\msys64\ucrt64\bin'
$installedBinDir = Join-Path $env:USERPROFILE '.codex\tools\msys64\ucrt64\bin'
$binDir = if (Test-Path -LiteralPath (Join-Path $bundleBinDir 'gcc.exe')) { $bundleBinDir } else { $installedBinDir }
$exeName = if ($Tool -eq 'make') { 'mingw32-make.exe' } else { "$Tool.exe" }
$exePath = Join-Path $binDir $exeName

# GCC/GDB launch sibling executables and DLLs; make this work in already-open shells too.
if (-not (($env:Path -split ';') | Where-Object { $_.TrimEnd('\') -ieq $binDir.TrimEnd('\') })) {
    $env:Path = "$binDir;$env:Path"
}

if (-not (Test-Path -LiteralPath $exePath -PathType Leaf)) {
    Write-Error "MinGW tool not found: $exePath. Run scripts/bootstrap-tools.ps1 to check the installation." -ErrorAction Continue
    exit 127
}

& $exePath @ToolArgs
exit $LASTEXITCODE
