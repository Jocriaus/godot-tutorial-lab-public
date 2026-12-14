; SPDX-License-Identifier: MIT
; Inno Setup script for Dungeon Dash's installer. Export the game to
; build/Dungeon Dash.exe first, then compile this file in Inno Setup (or run
; ISCC.exe installer\dungeon_dash.iss): the installer is written to build/.
; It installs for the player alone, with no administrator needed, and makes
; a Start menu entry; Settings > Apps can uninstall it. The installed game
; keeps its files in %APPDATA%, so no ._sc_ goes with it.

[Setup]
AppName=Dungeon Dash
AppVersion=1.0.0
AppPublisher=Your Name
DefaultDirName={autopf}\Dungeon Dash
DefaultGroupName=Dungeon Dash
PrivilegesRequired=lowest
OutputDir=..\build
OutputBaseFilename=Dungeon Dash 1.0.0 Setup
UninstallDisplayIcon={app}\Dungeon Dash.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "..\build\Dungeon Dash.exe"; DestDir: "{app}"

[Icons]
Name: "{group}\Dungeon Dash"; Filename: "{app}\Dungeon Dash.exe"
Name: "{autodesktop}\Dungeon Dash"; Filename: "{app}\Dungeon Dash.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Run]
Filename: "{app}\Dungeon Dash.exe"; Description: "{cm:LaunchProgram,Dungeon Dash}"; Flags: nowait postinstall skipifsilent
