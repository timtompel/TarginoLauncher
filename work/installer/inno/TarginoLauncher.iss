; TarginoLauncher - instalador Inno Setup (mesmo procedimento do TarginoRetroStation)
; Inno Setup 6. O programa instalado e o mesmo de hoje; muda so a embalagem:
; assistente em portugues, termo de uso, logo, atalhos e desinstalador.
; O instalador atual (Setup.cs/Bootstrap) continua existindo como reserva.
;
; Compilar com work\installer\inno\Build-InnoSetup.ps1, que prepara a pasta
; de arquivos (stage) e chama o ISCC passando StageDir e MyAppVersion.

#ifndef MyAppVersion
  #define MyAppVersion "0.1.12"
#endif
#ifndef StageDir
  #error Compile pelo Build-InnoSetup.ps1 (StageDir nao definido)
#endif

#define MyAppName "TarginoLauncher - Recompilados by Central Arquivista"
#define MyAppPublisher "Targino Social Media"
#define MyAppURL "https://github.com/timtompel/TarginoLauncher"
#define MyAppExeName "TarginoLauncher-Recompilados.exe"

[Setup]
; AppId fixo: nao mudar entre versoes, senao o Windows trata como outro programa.
AppId={{2178DA09-42BF-4F3E-9D6A-63894E7B41F8}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
; Mesma pasta padrao do instalador atual (Setup.cs), sem administrador.
DefaultDirName={localappdata}\Programs\TarginoLauncher-Recompilados
; A pasta escolhida no assistente e exatamente a pasta de instalacao:
; sem isto o Inno acrescenta "TarginoLauncher-Recompilados" ao caminho
; navegado e instalar por cima da instalacao atual vira uma subpasta.
AppendDefaultDirName=no
DisableDirPage=no
DirExistsWarning=no
UsePreviousAppDir=yes
DefaultGroupName=TarginoLauncher - Recompilados
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputBaseFilename=TarginoLauncher-Recompilados-{#MyAppVersion}-SetupInno
SetupIconFile=SetupIcon.ico
WizardImageFile=WizardImage.bmp
WizardSmallImageFile=WizardSmallImage.bmp
WizardStyle=modern
UninstallDisplayIcon={app}\Recursos\TarginoLauncher.ico
Compression=lzma2
SolidCompression=yes
ShowLanguageDialog=no
LicenseFile=TermoDeUso.txt

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[CustomMessages]
brazilianportuguese.SelectInstallDir=Escolha a pasta do TarginoLauncher (separada da instalacao do Central Arquivista original). Instala somente a interface: jogos, saves, catalogos pessoais e contas nao fazem parte deste pacote. Se ja tiver o TarginoLauncher instalado, escolha a mesma pasta: seus dados e sua biblioteca serao preservados.
english.SelectInstallDir=Choose the TarginoLauncher folder (separate from the original Central Arquivista install). This installs only the interface: games, saves, personal catalogs and accounts are not included. If TarginoLauncher is already installed, choose the same folder: your data and library will be preserved.
brazilianportuguese.InsideBase=Esta pasta fica dentro da instalacao do Central Arquivista original:%n%n%1%n%nEscolha uma pasta separada para o TarginoLauncher.
english.InsideBase=This folder is inside the original Central Arquivista install:%n%n%1%n%nChoose a separate folder for TarginoLauncher.
brazilianportuguese.NotOurFolder=Esta pasta ja possui outros arquivos e nao parece ser uma instalacao do TarginoLauncher:%n%n%1%n%nEscolha uma pasta vazia ou a pasta de uma instalacao feita por este instalador.
english.NotOurFolder=This folder already contains other files and does not look like a TarginoLauncher install:%n%n%1%n%nChoose an empty folder or an existing TarginoLauncher install folder.
brazilianportuguese.CreateDesktopIcon=Criar atalho na Area de Trabalho
english.CreateDesktopIcon=Create a desktop shortcut
brazilianportuguese.LaunchNow=Abrir o TarginoLauncher agora
english.LaunchNow=Launch TarginoLauncher now

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Dirs]
; Pastas do usuario: criadas se nao existirem, nunca apagadas na desinstalacao.
Name: "{app}\Dados"; Flags: uninsneveruninstall
Name: "{app}\Biblioteca"; Flags: uninsneveruninstall
Name: "{app}\Cache"; Flags: uninsneveruninstall
Name: "{app}\Capas"; Flags: uninsneveruninstall

[Files]
; Arquivos do programa (mesmo payload do instalador atual). As pastas do
; usuario ficam fora para nao sobrescrever dados, biblioteca e capas de
; quem ja usa; desinstalar tambem nao apaga essas pastas.
Source: "{#StageDir}\*"; DestDir: "{app}"; Excludes: "Dados\*,Biblioteca\*,Cache\*,Capas\*,BackupsFrontend\*"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\TarginoLauncher - Recompilados"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; IconFilename: "{app}\Recursos\TarginoLauncher.ico"
Name: "{autodesktop}\TarginoLauncher - Recompilados"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; IconFilename: "{app}\Recursos\TarginoLauncher.ico"; Tasks: desktopicon
Name: "{app}\Abrir Launcher"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; IconFilename: "{app}\Recursos\TarginoLauncher.ico"

[Run]
Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; Description: "{cm:LaunchNow}"; Flags: nowait postinstall skipifsilent

[Code]
procedure InitializeWizard;
begin
  WizardForm.SelectDirLabel.Caption := ExpandConstant('{cm:SelectInstallDir}');
end;

function IsInsideBase(Dir: String): Boolean;
var
  Parent: String;
begin
  Result := False;
  Parent := Dir;
  while Parent <> '' do
  begin
    if DirExists(Parent + '\Arquivismo') and DirExists(Parent + '\Jogos') then
    begin
      Result := True;
      Exit;
    end;
    if ExtractFileDir(Parent) = Parent then
      Break;
    Parent := ExtractFileDir(Parent);
  end;
end;

function DirHasEntries(Dir: String): Boolean;
var
  FindRec: TFindRec;
begin
  Result := False;
  if FindFirst(Dir + '\*', FindRec) then
  begin
    try
      repeat
        if (FindRec.Name <> '.') and (FindRec.Name <> '..') then
        begin
          Result := True;
          Break;
        end;
      until not FindNext(FindRec);
    finally
      FindClose(FindRec);
    end;
  end;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Dir: String;
  Manifest: String;
begin
  Result := True;
  if CurPageID = wpSelectDir then
  begin
    Dir := ExpandConstant('{app}');
    if IsInsideBase(Dir) then
    begin
      MsgBox(FmtMessage(ExpandConstant('{cm:InsideBase}'), [Dir]), mbError, MB_OK);
      Result := False;
      Exit;
    end;
    Manifest := Dir + '\frontend.manifest';
    if DirExists(Dir) and not FileExists(Manifest) and DirHasEntries(Dir) then
    begin
      { Pasta com arquivos de outra coisa: so aceita se estiver vazia. }
      MsgBox(FmtMessage(ExpandConstant('{cm:NotOurFolder}'), [Dir]), mbError, MB_OK);
      Result := False;
    end;
  end;
end;
