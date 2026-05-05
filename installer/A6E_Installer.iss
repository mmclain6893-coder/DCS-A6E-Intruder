#define AppName "A-6E Intruder Mod"
#define AppVersion "0.1.0"
#define AppPublisher "Indigo Simulation"

[Setup]
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
AppId={{A6E-INTRUDER-MOD-INDIGO}}
DefaultDirName={commonappdata}\A6E-Intruder-Mod
DisableDirPage=yes
OutputDir=..\dist
OutputBaseFilename=A6E_Intruder_Mod_Setup_{#AppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Code]

var
  SavedGamesPage: TInputDirWizardPage;
  HBPathPage: TInputDirWizardPage;

function GetDefaultSavedGames(): String;
var
  Base: String;
begin
  Base := ExpandConstant('{userappdata}');
  Base := ExtractFilePath(ExcludeTrailingPathDelimiter(Base));
  Result := Base + 'Saved Games\DCS.openbeta\Mods\aircraft\A-6E-Intruder';
  if not DirExists(ExtractFilePath(ExcludeTrailingPathDelimiter(Result))) then
    Result := Base + 'Saved Games\DCS\Mods\aircraft\A-6E-Intruder';
end;

function GetDefaultHBPath(): String;
var
  Drives: Array of String;
  i: Integer;
  Path: String;
begin
  Result := '';
  SetArrayLength(Drives, 6);
  Drives[0] := 'C:'; Drives[1] := 'D:'; Drives[2] := 'E:';
  Drives[3] := 'F:'; Drives[4] := 'G:'; Drives[5] := 'H:';
  for i := 0 to 5 do begin
    Path := Drives[i] + '\DCS World OpenBeta\CoreMods\aircraft\A-6E';
    if DirExists(Path) then begin
      Result := Path;
      Exit;
    end;
    Path := Drives[i] + '\DCS World\CoreMods\aircraft\A-6E';
    if DirExists(Path) then begin
      Result := Path;
      Exit;
    end;
  end;
end;

procedure InitializeWizard;
begin
  SavedGamesPage := CreateInputDirPage(
    wpWelcome,
    'DCS Saved Games Location',
    'Where should the mod be installed?',
    'The mod will be placed inside your DCS Saved Games Mods folder. '
    + 'The path below was auto-detected — change it only if DCS uses a different profile.',
    False, '');
  SavedGamesPage.Add('');
  SavedGamesPage.Values[0] := GetDefaultSavedGames();

  HBPathPage := CreateInputDirPage(
    SavedGamesPage.ID,
    'Heatblur A-6E Location',
    'Where is your Heatblur A-6E installed?',
    'Browse to the Heatblur A-6E folder inside your DCS CoreMods. '
    + 'This is usually DCS World OpenBeta\CoreMods\aircraft\A-6E. '
    + 'You must own this module for the mod to work.',
    False, '');
  HBPathPage.Add('');
  HBPathPage.Values[0] := GetDefaultHBPath();
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = HBPathPage.ID then begin
    if not DirExists(HBPathPage.Values[0]) then begin
      MsgBox('The Heatblur A-6E folder was not found at the path you entered. '
        + 'Please check the path and try again.', mbError, MB_OK);
      Result := False;
    end;
  end;
end;

function GetInstallDir(Param: String): String;
begin
  Result := SavedGamesPage.Values[0];
end;

function GetHBPath(Param: String): String;
begin
  Result := StringReplace(HBPathPage.Values[0], '\', '/', [rfReplaceAll]);
end;

[Files]
; --- Lua entry points ---
Source: "..\A-6E-Intruder\entry.lua";        DestDir: "{code:GetInstallDir}"; Flags: ignoreversion
Source: "..\A-6E-Intruder\A-6E.lua";         DestDir: "{code:GetInstallDir}"; Flags: ignoreversion
Source: "..\A-6E-Intruder\sensors.lua";      DestDir: "{code:GetInstallDir}"; Flags: ignoreversion
Source: "..\A-6E-Intruder\custom_weapons.lua"; DestDir: "{code:GetInstallDir}"; Flags: ignoreversion
Source: "..\A-6E-Intruder\Views.lua";        DestDir: "{code:GetInstallDir}"; Flags: ignoreversion
Source: "..\A-6E-Intruder\comm.lua";         DestDir: "{code:GetInstallDir}"; Flags: ignoreversion
Source: "..\A-6E-Intruder\suspension.lua";   DestDir: "{code:GetInstallDir}"; Flags: ignoreversion

; --- Cockpit scripts and display textures (all ours) ---
Source: "..\A-6E-Intruder\Cockpit\*"; DestDir: "{code:GetInstallDir}\Cockpit"; \
  Flags: recursesubdirs createallsubdirs ignoreversion

; --- Custom cockpit model and LOD definition only (no HB EDMs) ---
Source: "..\A-6E-Intruder\Shapes\a6e_intruder_cockpit.edm"; DestDir: "{code:GetInstallDir}\Shapes"; Flags: ignoreversion
Source: "..\A-6E-Intruder\Shapes\A-6E.lods";                DestDir: "{code:GetInstallDir}\Shapes"; Flags: ignoreversion
Source: "..\A-6E-Intruder\Shapes\Loads\aero_1d.edm";        DestDir: "{code:GetInstallDir}\Shapes\Loads"; Flags: ignoreversion

; --- Our custom textures (no HBLoose, no zip archives) ---
Source: "..\A-6E-Intruder\Textures\A-6E\*";        DestDir: "{code:GetInstallDir}\Textures\A-6E";        Flags: recursesubdirs ignoreversion
Source: "..\A-6E-Intruder\Textures\A-6E-CPT\*";    DestDir: "{code:GetInstallDir}\Textures\A-6E-CPT";    Flags: recursesubdirs ignoreversion
Source: "..\A-6E-Intruder\Textures\A-6E-WEAPON\*"; DestDir: "{code:GetInstallDir}\Textures\A-6E-WEAPON"; Flags: recursesubdirs ignoreversion

; --- Input profiles ---
Source: "..\A-6E-Intruder\Input\*"; DestDir: "{code:GetInstallDir}\Input"; \
  Flags: recursesubdirs createallsubdirs ignoreversion

; --- UI images ---
Source: "..\A-6E-Intruder\imagesGUI\*"; DestDir: "{code:GetInstallDir}\imagesGUI"; Flags: ignoreversion
Source: "..\A-6E-Intruder\Theme\ME\*";  DestDir: "{code:GetInstallDir}\Theme\ME";  Flags: ignoreversion
Source: "..\A-6E-Intruder\Encyclopedia\*"; DestDir: "{code:GetInstallDir}\Encyclopedia"; \
  Flags: recursesubdirs ignoreversion

[Run]
; Write config.lua with the user-selected HB path after install
Filename: "{cmd}"; Parameters: "/c echo HB_A6E_ROOT = ""{code:GetHBPath}"" > ""{code:GetInstallDir}\config.lua"""; \
  Flags: runhidden

[UninstallDelete]
Type: files; Name: "{code:GetInstallDir}\config.lua"
