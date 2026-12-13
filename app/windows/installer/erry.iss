; Installationsprogramm für Erry unter Windows (PHASE-1.md, Schritt 10).
; Wird in GitHub Actions gebaut (ci.yml, Windows-Build mit Ziel „app“).
; Installiert nur für den aktuellen Nutzer, ohne Administratorrechte.

#define Name "Erry"
#ifndef Version
  #define Version "0.1.0"
#endif

[Setup]
AppId={{7E3B4E8A-5C2F-4B1D-9F6A-1E2D3C4B5A69}
AppName={#Name}
AppVersion={#Version}
AppPublisher=Erry
DefaultDirName={localappdata}\Programs\{#Name}
DefaultGroupName={#Name}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\..\build\windows\installer
OutputBaseFilename=Erry-Setup-{#Version}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\Erry.exe
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "de"; MessagesFile: "compiler:Languages\German.isl"

[Tasks]
Name: "desktop"; Description: "Symbol auf dem Schreibtisch"; Flags: unchecked

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{group}\{#Name}"; Filename: "{app}\Erry.exe"
Name: "{userdesktop}\{#Name}"; Filename: "{app}\Erry.exe"; Tasks: desktop

[Run]
; Ohne „skipifsilent“: Nach einem Update aus der App (unsichtbar,
; /VERYSILENT) startet Erry von selbst wieder.
Filename: "{app}\Erry.exe"; Description: "Erry jetzt öffnen"; Flags: nowait postinstall
