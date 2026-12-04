#ifndef AppVersion
  #define AppVersion "2.1.0"
#endif
#ifndef AppNumericVersion
  #define AppNumericVersion "2.1.0"
#endif

[Setup]
AppId={{D1425C20-71F4-4D5C-AC85-CA4BF11646F1}
AppName=QuizMaster
AppVersion={#AppVersion}
AppVerName=QuizMaster {#AppVersion}
AppPublisher=Ilya Suponev
AppPublisherURL=https://github.com/IlyaSuponev/quiz_master
DefaultDirName={autopf}\QuizMaster
DefaultGroupName=QuizMaster
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\quiz_master.exe
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
OutputDir=..\..\build\installer
OutputBaseFilename=QuizMaster-Setup-x64
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
VersionInfoVersion={#AppNumericVersion}
VersionInfoCompany=Ilya Suponev
VersionInfoDescription=QuizMaster setup
VersionInfoProductName=QuizMaster
VersionInfoProductVersion={#AppVersion}

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional icons:"; Flags: unchecked

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\..\build\installer\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{group}\QuizMaster"; Filename: "{app}\quiz_master.exe"
Name: "{autodesktop}\QuizMaster"; Filename: "{app}\quiz_master.exe"; Tasks: desktopicon

[Run]
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Microsoft Visual C++ Runtime..."; Flags: waituntilterminated; Check: not IsVCRedistInstalled
Filename: "{app}\quiz_master.exe"; Description: "Launch QuizMaster"; Flags: nowait postinstall skipifsilent

[Code]
function IsVCRedistInstalled: Boolean;
var
  Installed: Cardinal;
begin
  Result := RegQueryDWordValue(HKLM64, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed', Installed) and (Installed = 1);
end;
