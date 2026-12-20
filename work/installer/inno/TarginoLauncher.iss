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
brazilianportuguese.WrongManifest=Esta pasta tem um manifesto de outro programa e nao pertence ao TarginoLauncher:%n%n%1%n%nEscolha uma pasta vazia ou a pasta de uma instalacao do TarginoLauncher.
english.WrongManifest=This folder has another program's manifest and does not belong to TarginoLauncher:%n%n%1%n%nChoose an empty folder or a TarginoLauncher install folder.
brazilianportuguese.LauncherOpen=O TarginoLauncher esta aberto nesta pasta. Feche o launcher e tente de novo:%n%n%1
english.LauncherOpen=TarginoLauncher is running from this folder. Close the launcher and try again:%n%n%1
brazilianportuguese.UnsafeFolder=Esta pasta nao e segura para instalar o TarginoLauncher (pasta do sistema, raiz do disco ou caminho com links):%n%n%1%n%nEscolha uma pasta propria para o launcher.
english.UnsafeFolder=This folder is not safe for installing TarginoLauncher (system folder, drive root or a path containing links):%n%n%1%n%nChoose a dedicated folder for the launcher.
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
Source: "{#StageDir}\*"; DestDir: "{app}"; Excludes: "Dados\*,Biblioteca\*,Cache\*,Capas\*,BackupsFrontend\*,frontend.manifest"; Flags: ignoreversion recursesubdirs createallsubdirs
; O manifesto fica na desinstalacao (como no desinstalador antigo): e ele
; que marca a pasta como instalacao do TarginoLauncher e permite
; reinstalar na mesma pasta reaproveitando os dados preservados.
Source: "{#StageDir}\frontend.manifest"; DestDir: "{app}"; Flags: ignoreversion uninsneveruninstall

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

{ Pasta que sobrou de uma desinstalacao: as quatro pastas de dados que
  este instalador cria e preserva. Aceitar permite reinstalar e voltar
  com os dados mesmo se o manifesto tiver sumido. }
function IsOurLeftover(Dir: String): Boolean;
begin
  Result := DirExists(Dir + '\Dados') and DirExists(Dir + '\Biblioteca') and
    DirExists(Dir + '\Cache') and DirExists(Dir + '\Capas');
end;

function CreateFileW(lpFileName: String; dwDesiredAccess, dwShareMode,
  lpSecurityAttributes, dwCreationDisposition, dwFlagsAndAttributes,
  hTemplateFile: Cardinal): Cardinal;
  external 'CreateFileW@kernel32.dll stdcall';
function CloseHandle(hObject: Cardinal): Boolean;
  external 'CloseHandle@kernel32.dll stdcall';
function GetLastError: Cardinal;
  external 'GetLastError@kernel32.dll stdcall';
function GetFileAttributesW(lpFileName: String): Cardinal;
  external 'GetFileAttributesW@kernel32.dll stdcall';

{ O launcher aberto segura Dados\launcher.lock sem compartilhar
  (mesma checagem do Setup.cs): tentar abrir e falhar com erro 32
  significa launcher rodando a partir desta pasta. }
function LauncherIsOpen(Dir: String): Boolean;
var
  LockFile: String;
  Handle: Cardinal;
begin
  Result := False;
  LockFile := Dir + '\Dados\launcher.lock';
  if not FileExists(LockFile) then
    Exit;
  Handle := CreateFileW(LockFile, $C0000000, 0, 0, 3, 0, 0);
  if Handle = $FFFFFFFF then
    Result := GetLastError = 32
  else
    CloseHandle(Handle);
end;

{ Caminho com link/junction em qualquer nivel existente (mesma regra do
  Setup.cs): instalar atraves de link pode cair em outra pasta. }
function PathHasLink(Dir: String): Boolean;
var
  Parent: String;
  Attrs: Cardinal;
begin
  Result := False;
  Parent := Dir;
  while Parent <> '' do
  begin
    if DirExists(Parent) then
    begin
      Attrs := GetFileAttributesW(Parent);
      if (Attrs <> $FFFFFFFF) and ((Attrs and $400) <> 0) then
      begin
        Result := True;
        Exit;
      end;
    end;
    if ExtractFileDir(Parent) = Parent then
      Break;
    Parent := ExtractFileDir(Parent);
  end;
end;

function IsUnderFolder(Dir, Folder: String): Boolean;
begin
  Dir := RemoveBackslashUnlessRoot(Dir);
  Folder := RemoveBackslashUnlessRoot(Folder);
  Result := (CompareText(Dir, Folder) = 0) or
    (CompareText(Copy(Dir, 1, Length(Folder) + 1), Folder + '\') = 0);
end;

{ Todas as protecoes de pasta num lugar so, espelhando o Setup.cs.
  Retorna '' se pode instalar ou a mensagem do motivo. Vale no
  assistente (NextButtonClick) e no silencioso (PrepareToInstall). }
function CheckInstallDir(Dir: String): String;
var
  Manifest: String;
  Lines: TArrayOfString;
begin
  Result := '';
  if (Length(RemoveBackslashUnlessRoot(Dir)) < 5) or
     IsUnderFolder(Dir, ExpandConstant('{win}')) or PathHasLink(Dir) then
  begin
    Result := FmtMessage(ExpandConstant('{cm:UnsafeFolder}'), [Dir]);
    Exit;
  end;
  if IsInsideBase(Dir) then
  begin
    Result := FmtMessage(ExpandConstant('{cm:InsideBase}'), [Dir]);
    Exit;
  end;
  Manifest := Dir + '\frontend.manifest';
  if FileExists(Manifest) then
  begin
    if (not LoadStringsFromFile(Manifest, Lines)) or
       (GetArrayLength(Lines) < 1) or
       (CompareText(Trim(Lines[0]), 'TarginoLauncher.Recompilados') <> 0) then
    begin
      Result := FmtMessage(ExpandConstant('{cm:WrongManifest}'), [Dir]);
      Exit;
    end;
  end
  else if DirExists(Dir) and DirHasEntries(Dir) and not IsOurLeftover(Dir) then
  begin
    { Pasta com arquivos de outra coisa: so aceita se estiver vazia. }
    Result := FmtMessage(ExpandConstant('{cm:NotOurFolder}'), [Dir]);
    Exit;
  end;
  if LauncherIsOpen(Dir) then
    Result := FmtMessage(ExpandConstant('{cm:LauncherOpen}'), [Dir]);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
var
  Problem: String;
begin
  Result := True;
  if CurPageID = wpSelectDir then
  begin
    Problem := CheckInstallDir(ExpandConstant('{app}'));
    if Problem <> '' then
    begin
      MsgBox(Problem, mbError, MB_OK);
      Result := False;
    end;
  end;
end;

{ Instalacao silenciosa (/SILENT /DIR=...) nao passa pela tela de
  pasta: as mesmas protecoes rodam aqui antes de copiar qualquer
  arquivo. }
function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := CheckInstallDir(ExpandConstant('{app}'));
end;

{ Registro de desinstalacao unico: o instalador antigo (Setup.cs)
  registra a entrada TarginoLauncherRecompilados e este registra a
  dele. Quem instala/desinstala por ultimo limpa a entrada do outro
  quando ela aponta para a mesma pasta, para o Windows nao mostrar
  duas entradas nem sobrar orfa. }
procedure RemoveLegacyUninstallEntry;
var
  Location: String;
begin
  if RegQueryStringValue(HKCU,
       'Software\Microsoft\Windows\CurrentVersion\Uninstall\TarginoLauncherRecompilados',
       'InstallLocation', Location) then
    if CompareText(RemoveBackslashUnlessRoot(Location),
         RemoveBackslashUnlessRoot(ExpandConstant('{app}'))) = 0 then
      RegDeleteKeyIncludingSubkeys(HKCU,
        'Software\Microsoft\Windows\CurrentVersion\Uninstall\TarginoLauncherRecompilados');
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
    RemoveLegacyUninstallEntry;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usPostUninstall then
    RemoveLegacyUninstallEntry;
end;
