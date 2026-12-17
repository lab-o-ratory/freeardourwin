#ifndef AppVersion
  #if GetEnv("ARDOUR_VERSION") != ""
    #define AppVersion GetEnv("ARDOUR_VERSION")
  #else
    #define AppVersion "9.11"
  #endif
#endif

#ifndef MajorVersion
  #if GetEnv("ARDOUR_MAJOR_VERSION") != ""
    #define MajorVersion GetEnv("ARDOUR_MAJOR_VERSION")
  #else
    #define MajorVersion "9"
  #endif
#endif

#ifndef PayloadDir
  #if GetEnv("ARDOUR_INSTALL_DIR") != ""
    #define PayloadDir GetEnv("ARDOUR_INSTALL_DIR")
  #else
    #define PayloadDir "..\bundle"
  #endif
#endif

[Setup]
AppId={{8F3D9E24-7C1B-4A6F-B5E2-91D4C8A3E701}}
AppName=Ardour
AppVersion={#AppVersion}
AppPublisher=lab-o-ratory
AppPublisherURL=https://ardour.org/
DefaultDirName={autopf}\Ardour{#MajorVersion}
DefaultGroupName=Ardour {#MajorVersion}
AllowNoIcons=yes
LicenseFile={#PayloadDir}\share\COPYING
SetupIconFile={#PayloadDir}\share\Ardour.ico
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=admin
UninstallDisplayName=Ardour {#AppVersion}
UninstallDisplayIcon={app}\bin\Ardour.exe
OutputBaseFilename=ardour-setup-{#AppVersion}-x86_64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ChangesAssociations=yes

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked
Name: "associate"; Description: "Associate .ardour session files with Ardour"; GroupDescription: "File associations:"

[Files]
Source: "{#PayloadDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Ardour {#MajorVersion}"; Filename: "{app}\bin\Ardour.exe"; IconFilename: "{app}\bin\Ardour.exe"
Name: "{group}\{cm:UninstallProgram,Ardour {#MajorVersion}}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Ardour {#MajorVersion}"; Filename: "{app}\bin\Ardour.exe"; IconFilename: "{app}\bin\Ardour.exe"; Tasks: desktopicon

[Registry]
Root: HKLM64; Subkey: "Software\Ardour\v{#MajorVersion}\w64"; ValueType: string; ValueName: "Install_Dir"; ValueData: "{app}"; Flags: uninsdeletekey
Root: HKCR; Subkey: ".ardour"; ValueType: string; ValueName: ""; ValueData: "Ardour.Session"; Flags: uninsdeletevalue; Tasks: associate
Root: HKCR; Subkey: "Ardour.Session"; ValueType: string; ValueName: ""; ValueData: "Ardour Session"; Flags: uninsdeletekey; Tasks: associate
Root: HKCR; Subkey: "Ardour.Session\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\bin\Ardour.exe,0"; Tasks: associate
Root: HKCR; Subkey: "Ardour.Session\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\bin\Ardour.exe"" ""%1"""; Tasks: associate

[Run]
Filename: "{app}\bin\Ardour.exe"; Description: "{cm:LaunchProgram,Ardour}"; Flags: nowait postinstall skipifsilent unchecked
