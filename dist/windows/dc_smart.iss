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
UninstallDisplayIcon={app}\dc-smart-municipal.ico
CloseApplications=yes

[Files]
Source: "E:\github\DC Smart\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

Source: "E:\github\DC Smart\windows\runner\resources\app_icon.ico"; DestDir: "{app}"; DestName: "dc-smart-municipal.ico"; Flags: ignoreversion

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"

[Icons]
Name: "{group}\dc_smart"; Filename: "{app}\dc_smart.exe"; WorkingDir: "{app}"; IconFilename: "{app}\dc-smart-municipal.ico"
Name: "{group}\Uninstall dc_smart"; Filename: "{uninstallexe}"
Name: "{commondesktop}\dc_smart"; Filename: "{app}\dc_smart.exe"; WorkingDir: "{app}"; IconFilename: "{app}\dc-smart-municipal.ico"; Tasks: desktopicon

[Run]
Filename: "{app}\dc_smart.exe"; Description: "Launch dc_smart"; WorkingDir: "{app}"; Flags: nowait postinstall skipifsilent
