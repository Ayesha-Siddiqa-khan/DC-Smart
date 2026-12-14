[Setup]
SetupIconFile=E:\github\DC Smart\windows\runner\resources\app_icon.ico
AppId=dc_smart
AppName=dc_smart
AppVersion=1.0.0
DefaultDirName={autopf}\dc_smart
DefaultGroupName=dc_smart
OutputDir=E:\github\DC Smart\dist\windows
OutputBaseFilename=dc_smart-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
UninstallDisplayName=dc_smart
UninstallDisplayIcon={app}\dc_smart.exe
CloseApplications=yes

[Files]
Source: "E:\github\DC Smart\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\dc_smart"; Filename: "{app}\dc_smart.exe"; WorkingDir: "{app}"
Name: "{group}\Uninstall dc_smart"; Filename: "{uninstallexe}"

[Run]
Filename: "{cmd}"; Parameters: "/C exit 0"; Description: "Create a desktop shortcut"; Flags: postinstall runhidden skipifsilent; AfterInstall: CreateDesktopShortcut
Filename: "{app}\dc_smart.exe"; Description: "Launch dc_smart"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent

[Code]
procedure CreateDesktopShortcut;
begin
  CreateShellLink(
    ExpandConstant('{commondesktop}\dc_smart.lnk'),
    'dc_smart',
    ExpandConstant('{app}\dc_smart.exe'),
    '',
    ExpandConstant('{app}'),
    ExpandConstant('{app}\dc_smart.exe'),
    0,
    SW_SHOWNORMAL
  );
end;

[UninstallDelete]
Type: files; Name: "{commondesktop}\dc_smart.lnk"
