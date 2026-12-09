param([Parameter(Mandatory = $true)][string]$AppPath)

$ErrorActionPreference = 'Stop'
$identityName = 'Jarlex.3DConverter.Sparse'
$package = Get-AppxPackage -Name $identityName -ErrorAction SilentlyContinue
if ($package) {
    Remove-AppxPackage -Package $package.PackageFullName -ErrorAction Stop
}

# Remove only the legacy cascade owned by this application, including installs from v0.1.1.
foreach ($extension in @('.3mf', '.3ds', '.obj')) {
    $key = "HKCU:\Software\Classes\SystemFileAssociations\$extension\shell\3DConverter"
    if (Test-Path $key) {
        Remove-Item -Path $key -Recurse -Force
    }
}

# Remove every release certificate owned by this app, without touching unrelated trust.
Get-ChildItem 'Cert:\CurrentUser\TrustedPeople' | Where-Object { $_.Subject -eq 'CN=3DConverter Personal' } |
    Remove-Item -Force
