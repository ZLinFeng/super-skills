# Run in PowerShell on Windows. Installs only into the current user's profile.
$ErrorActionPreference = 'Stop'
$prefix = Join-Path $env:LOCALAPPDATA 'ts-template'
$env:Path = "$prefix;$env:Path"

function Get-PinnedPnpm {
    $catalog = Join-Path $PSScriptRoot 'catalog.mjs'
    $version = & node.exe -e 'import(require(`node:url`).pathToFileURL(process.argv[1])).then(({catalog}) => console.log(catalog.pnpm))' $catalog
    if ($LASTEXITCODE -ne 0 -or -not $version) { throw 'Could not read the pnpm version from catalog.mjs.' }
    return "$version".Trim()
}

function Test-Node {
    if (-not (Get-Command node.exe -ErrorAction SilentlyContinue)) { return $false }
    try {
        & node.exe -e 'const [major, minor] = process.versions.node.split(`.`).map(Number); process.exit(major > 24 || (major === 24 && minor >= 15) ? 0 : 1)' 2>$null
        return ($LASTEXITCODE -eq 0)
    } catch { return $false }
}

function Get-PnpmCommand {
    Get-Command -Name pnpm.cmd,pnpm.exe,pnpm.ps1 -ErrorAction SilentlyContinue | Select-Object -First 1
}

function Test-Pnpm {
    $command = Get-PnpmCommand
    if (-not $command) { return $false }
    try {
        $version = & $command --version 2>$null
        return ($LASTEXITCODE -eq 0 -and "$version".Trim() -eq (Get-PinnedPnpm))
    } catch { return $false }
}

function Install-Node {
    $version = (Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'bootstrap-node-version.txt')).Trim()
    $processor = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) { $processor = $env:PROCESSOR_ARCHITEW6432 }
    switch ($processor) {
        'AMD64' { $arch = 'x64' }
        'ARM64' { $arch = 'arm64' }
        default { throw 'No bundled Node.js installation command for this CPU; install Node.js 24.15+ and npm first.' }
    }
    $directory = "node-v$version-win-$arch"
    $artifact = "$directory.zip"
    $baseUrl = "https://nodejs.org/dist/v$version"
    $temp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
    New-Item -Path $temp -ItemType Directory | Out-Null
    try {
        Write-Host "Downloading Node.js $version (Windows/$arch) ..."
        $sums = Join-Path $temp 'SHASUMS256.txt'
        $archive = Join-Path $temp $artifact
        Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/SHASUMS256.txt" -OutFile $sums
        Invoke-WebRequest -UseBasicParsing -Uri "$baseUrl/$artifact" -OutFile $archive
        $pattern = '^([a-f0-9]{64})\s+' + [regex]::Escape($artifact) + '$'
        $checksum = Select-String -LiteralPath $sums -Pattern $pattern | Select-Object -First 1
        if (-not $checksum -or ($checksum.Matches[0].Groups[1].Value -ne (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash)) {
            throw "SHA-256 check failed for $artifact."
        }
        Expand-Archive -LiteralPath $archive -DestinationPath $temp
        New-Item -Path $prefix -ItemType Directory -Force | Out-Null
        Copy-Item -Path (Join-Path $temp "$directory\*") -Destination $prefix -Recurse -Force
    } finally {
        Remove-Item -LiteralPath $temp -Recurse -Force
    }
}

if (-not (Test-Node)) {
    Install-Node
    $env:Path = "$prefix;$env:Path"
}

if (-not (Test-Node)) { throw 'Node.js 24.15+ is required. Install Node.js 24.15+ with npm and rerun this script.' }

if (-not (Test-Pnpm)) {
    if (-not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) {
        throw 'npm is required to install pnpm 11.20.0. Install Node.js 24.15+ with npm and rerun this script.'
    }
    $pnpmVersion = Get-PinnedPnpm
    & npm.cmd install --global --prefix $prefix "pnpm@$pnpmVersion"
    if ($LASTEXITCODE -ne 0) { throw 'Could not install pnpm.' }
    $env:Path = "$prefix;$env:Path"
}

if (-not (Test-Pnpm)) { throw 'pnpm 11.20.0 could not be activated. Open a new PowerShell session and rerun this script.' }

$nodeVersion = & node.exe --version
if ($LASTEXITCODE -ne 0) { throw 'Node.js is not available after setup.' }
$pnpm = Get-PnpmCommand
if (-not $pnpm) { throw 'pnpm is not available after setup.' }
$pnpmVersion = & $pnpm --version
if ($LASTEXITCODE -ne 0) { throw 'pnpm is not available after setup.' }
Write-Output "Node.js $nodeVersion" "pnpm $pnpmVersion" "Local bin (add to PATH in a new shell if needed): $prefix"
