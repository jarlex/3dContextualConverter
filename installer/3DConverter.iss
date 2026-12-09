#define AppName "3DConverter"
#define AppId "{C47B4AE5-827A-41EE-9C15-9AB8E4B22E91}"
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef StageDir
  #define StageDir "..\stage"
#endif

[Setup]
AppId={#AppId}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=3DConverter
DefaultDirName={localappdata}\Programs\3DConverter
DefaultGroupName=3DConverter
PrivilegesRequired=lowest
Uninstallable=yes
UninstallDisplayName=3DConverter
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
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

[Registry]
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.3mf\shell\3DConverter"; ValueType: string; ValueName: "MUIVerb"; ValueData: "3DConverter"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.3mf\shell\3DConverter\ExtendedSubCommandsKey\Shell\ConvertToSTL"; ValueType: string; ValueName: "MUIVerb"; ValueData: "Convert to STL"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.3mf\shell\3DConverter\ExtendedSubCommandsKey\Shell\ConvertToSTL\command"; ValueType: string; ValueName: ""; ValueData: """{app}\3DConverter.exe"" ""%1"""; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.3ds\shell\3DConverter"; ValueType: string; ValueName: "MUIVerb"; ValueData: "3DConverter"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.3ds\shell\3DConverter\ExtendedSubCommandsKey\Shell\ConvertToSTL"; ValueType: string; ValueName: "MUIVerb"; ValueData: "Convert to STL"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.3ds\shell\3DConverter\ExtendedSubCommandsKey\Shell\ConvertToSTL\command"; ValueType: string; ValueName: ""; ValueData: """{app}\3DConverter.exe"" ""%1"""; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.obj\shell\3DConverter"; ValueType: string; ValueName: "MUIVerb"; ValueData: "3DConverter"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.obj\shell\3DConverter\ExtendedSubCommandsKey\Shell\ConvertToSTL"; ValueType: string; ValueName: "MUIVerb"; ValueData: "Convert to STL"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\Classes\SystemFileAssociations\.obj\shell\3DConverter\ExtendedSubCommandsKey\Shell\ConvertToSTL\command"; ValueType: string; ValueName: ""; ValueData: """{app}\3DConverter.exe"" ""%1"""; Flags: uninsdeletekey
