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
        "stage=$Stage" | Set-Content -LiteralPath $logPath -Encoding utf8 -ErrorAction Stop
    } catch {
        # Diagnostics must not change registration behavior.
    }
}
try {
    'stage=script-started' | Set-Content -LiteralPath $logPath -Encoding utf8 -ErrorAction Stop
} catch {
    # Diagnostics must not change registration behavior.
}
$certificate = $null
$trustedPeople = $null
$certificateWasTrusted = $false
$registrationStage = 'certificate-store-open'

try {
    $trustedPeople = [System.Security.Cryptography.X509Certificates.X509Store]::new(
        [System.Security.Cryptography.X509Certificates.StoreName]::TrustedPeople,
        [System.Security.Cryptography.X509Certificates.StoreLocation]::LocalMachine)
    $trustedPeople.Open([System.Security.Cryptography.X509Certificates.OpenFlags]::ReadWrite)
    $registrationStage = 'certificate-load'
    Write-RegistrationStage $registrationStage
    $certificate = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($CertificatePath)
    $registrationStage = 'certificate-store-check'
    Write-RegistrationStage $registrationStage
    $certificateWasTrusted = @($trustedPeople.Certificates | Where-Object Thumbprint -eq $certificate.Thumbprint).Count -gt 0
    $registrationStage = 'certificate-import'
    if (-not $certificateWasTrusted) {
        $trustedPeople.Add($certificate)
    }
    try {
        $registrationStage = 'package-registration'
        Write-RegistrationStage $registrationStage
        Add-AppxPackage -Path $packagePath -ExternalLocation $AppPath -ErrorAction Stop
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
    Write-RegistrationStage 'package-registration-complete'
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
    if ($certificate -and -not $certificateWasTrusted) {
        try { $trustedPeople.Remove($certificate) } catch { }
    }
    if ($trustedPeople) {
        try { $trustedPeople.Close() } catch { }
    }
    exit 1
}

# Retire stale per-release certificates owned by this app after registration succeeds.
foreach ($storedCertificate in @($trustedPeople.Certificates)) {
    if ($storedCertificate.Subject -eq 'CN=3DConverter Personal' -and $storedCertificate.Thumbprint -ne $certificate.Thumbprint) {
        $trustedPeople.Remove($storedCertificate)
    }
}
$trustedPeople.Close()

# Replace the static cascade installed by v0.1.1 only after package registration succeeds.
foreach ($extension in @('.3mf', '.3ds', '.obj')) {
    $legacyKey = "HKCU:\Software\Classes\SystemFileAssociations\$extension\shell\3DConverter"
    if (Test-Path $legacyKey) {
        Remove-Item -Path $legacyKey -Recurse -Force
    }
}
