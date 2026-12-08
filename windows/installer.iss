[Setup]
AppId={{8D4F3B2E-9A1C-4E7B-B5D2-3F8A6C1E9D40}
AppName=Living Aquarium
AppVersion=1.0
AppPublisher=Living Aquarium
DefaultDirName={localappdata}\LivingAquarium
DefaultGroupName=Living Aquarium
PrivilegesRequired=lowest
DisableProgramGroupPage=yes
OutputDir=installer
OutputBaseFilename=LivingAquarium-Setup
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Tasks]
Name: "autostart"; Description: "Start Living Aquarium automatically when Windows starts"; GroupDescription: "Additional options:"

[Files]
Source: "dist\LivingAquarium.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\Aquarium_Wallpaper.html"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\Living Aquarium"; Filename: "{app}\LivingAquarium.exe"
Name: "{group}\Uninstall Living Aquarium"; Filename: "{uninstallexe}"
Name: "{userstartup}\Living Aquarium"; Filename: "{app}\LivingAquarium.exe"; Tasks: autostart

[Run]
Filename: "{app}\LivingAquarium.exe"; Description: "Launch Living Aquarium now"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "taskkill"; Parameters: "/F /IM LivingAquarium.exe"; Flags: runhidden; RunOnceId: "KillLivingAquarium"
