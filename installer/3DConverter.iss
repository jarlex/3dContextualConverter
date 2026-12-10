#define AppName "3DConverter"
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef StageDir
  #define StageDir "..\stage"
#endif

[Setup]
AppId={{C47B4AE5-827A-41EE-9C15-9AB8E4B22E91}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=3DConverter
DefaultDirName={localappdata}\Programs\3DConverter
DefaultGroupName=3DConverter
PrivilegesRequired=admin
Uninstallable=yes
UninstallDisplayName=3DConverter
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
MinVersion=10.0.22000
ChangesAssociations=yes
OutputDir=output
OutputBaseFilename=3DConverter-Setup-{#AppVersion}-x64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "{#StageDir}\*"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\THIRD-PARTY-NOTICES.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Uninstall 3DConverter"; Filename: "{uninstallexe}"

[UninstallDelete]
Type: files; Name: "{app}\modern-menu-registration.log"

[Code]
const
  IdentityName = 'Jarlex.3DConverter.Sparse';

var
  TrustCertificate: Boolean;

function InitializeSetup(): Boolean;
begin
  Result := True;
  if GetEnv('3DCONVERTER_CI_TRUST') = '1' then
  begin
    TrustCertificate := True;
    Exit;
  end;
  TrustCertificate := MsgBox(
    '3DConverter needs administrator permission to add its public self-signed signing certificate to this PC''s Trusted People store so Windows can verify the Windows 11 Explorer menu package.' + #13#10 + #13#10 +
    'This trusts this specific certificate for all users of this PC. It does not add it as a trusted root authority. The installer remains self-signed and Windows SmartScreen may still show a warning. Continue?',
    mbConfirmation, MB_YESNO) = IDYES;
  if not TrustCertificate then Result := False;
end;

function RunPowerShell(const ScriptName, Arguments: String; Wait: Boolean): Boolean;
var
  ExitCode: Integer;
  ScriptPath: String;
begin
  ScriptPath := ExpandConstant('{app}\' + ScriptName);
  Result := Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
    '-NoProfile -ExecutionPolicy Bypass -File "' + ScriptPath + '" ' + ExpandConstant(Arguments),
    ExpandConstant('{app}'), SW_HIDE, ewWaitUntilTerminated, ExitCode) and (ExitCode = 0);
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
    if not RunPowerShell('Register-ExplorerMenu.ps1', '-AppPath "{app}" -CertificatePath "{app}\3DConverter.cer"', True) then
      RaiseException('Could not register the signed 3DConverter Windows 11 Explorer menu. See the installation log for details.');
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    if not RunPowerShell('Unregister-ExplorerMenu.ps1', '-AppPath "{app}"', True) then
      RaiseException('Could not unregister the 3DConverter Explorer package. The application files were kept.');
  end;
end;
