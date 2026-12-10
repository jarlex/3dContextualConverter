param(
    [Parameter(Mandatory = $true)][string]$AppPath,
    [Parameter(Mandatory = $true)][string]$CertificatePath
)

$ErrorActionPreference = 'Stop'
$identityName = 'Jarlex.3DConverter.Sparse'
$packagePath = Join-Path $AppPath '3DConverter-Identity.msix'
$logPath = Join-Path $AppPath 'modern-menu-registration.log'
function Write-RegistrationStage([string]$Stage) {
    try {
        "stage=$Stage" | Add-Content -LiteralPath $logPath -Encoding utf8 -ErrorAction Stop
    } catch {
        # Diagnostics must not change registration behavior.
    }
}
try {
    'stage=script-started' | Set-Content -LiteralPath $logPath -Encoding utf8 -ErrorAction Stop
} catch {
    # Diagnostics must not change registration behavior.
}
$certificate = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($CertificatePath)
$trustedPeople = 'Cert:\CurrentUser\TrustedPeople'
$certificateWasTrusted = @(Get-ChildItem $trustedPeople | Where-Object Thumbprint -eq $certificate.Thumbprint).Count -gt 0
$registrationStage = 'certificate-import'

try {
    if (-not $certificateWasTrusted) {
        Import-Certificate -FilePath $CertificatePath -CertStoreLocation $trustedPeople | Out-Null
    }
    try {
        $registrationStage = 'package-registration'
        Write-RegistrationStage $registrationStage
        Add-AppxPackage -Path $packagePath -ExternalLocation $AppPath -ErrorAction Stop
        Write-RegistrationStage 'package-registration-complete'
    } catch {
        if ($_.Exception.HResult.ToString('X8') -ne '80073CFB') {
            throw
        }

        # Windows reports ERROR_PACKAGE_ALREADY_EXISTS for the existing sparse identity.
        # Preserve every existing registration for all other deployment failures.
        $existing = Get-AppxPackage -Name $identityName -ErrorAction SilentlyContinue
        if (-not $existing) {
            throw
        }
        Remove-AppxPackage -Package $existing.PackageFullName -ErrorAction Stop
        Add-AppxPackage -Path $packagePath -ExternalLocation $AppPath -ErrorAction Stop
    }
} catch {
    $exceptionType = $_.Exception.GetType().Name
    $exceptionMessage = $_.Exception.Message -replace '(?i)[a-z]:\\[^\r\n]*', '[path]' -replace '\\\\[^\r\n]*', '[path]'
    $exceptionMessage = ($exceptionMessage -replace '[\r\n]+', ' ')
    if ($exceptionMessage.Length -gt 300) { $exceptionMessage = $exceptionMessage.Substring(0, 300) }
    try {
        "stage=$registrationStage`ntype=$exceptionType`nmessage=$exceptionMessage" |
            Set-Content -LiteralPath $logPath -Encoding utf8 -ErrorAction Stop
    } catch {
        # Preserve the registration failure if diagnostics cannot be written.
    }
    if (-not $certificateWasTrusted) {
        Get-ChildItem $trustedPeople | Where-Object Thumbprint -eq $certificate.Thumbprint |
            Remove-Item -Force -ErrorAction SilentlyContinue
    }
    throw
}

# Retire stale per-release certificates owned by this app after registration succeeds.
Get-ChildItem $trustedPeople | Where-Object { $_.Subject -eq 'CN=3DConverter Personal' -and $_.Thumbprint -ne $certificate.Thumbprint } |
    Remove-Item -Force

# Replace the static cascade installed by v0.1.1 only after package registration succeeds.
foreach ($extension in @('.3mf', '.3ds', '.obj')) {
    $legacyKey = "HKCU:\Software\Classes\SystemFileAssociations\$extension\shell\3DConverter"
    if (Test-Path $legacyKey) {
        Remove-Item -Path $legacyKey -Recurse -Force
    }
}
