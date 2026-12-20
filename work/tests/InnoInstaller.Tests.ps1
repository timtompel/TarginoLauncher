# Testes estaticos do instalador Inno e da logo nova: conferem o contrato
# sem compilar o setup (a compilacao e o teste real sao no PC do autor).
$ErrorActionPreference='Stop'
$work=Split-Path $PSScriptRoot -Parent
$inno=Join-Path $work 'installer\inno'
foreach($file in @('TarginoLauncher.iss','Build-InnoSetup.ps1','TermoDeUso.txt','LEIA-ME.md')){
    if(-not(Test-Path -LiteralPath (Join-Path $inno $file))){throw ('Arquivo do instalador Inno ausente: '+$file)}
}
$iss=[IO.File]::ReadAllText((Join-Path $inno 'TarginoLauncher.iss'))
foreach($expected in @('LicenseFile=TermoDeUso.txt','WizardImageFile=WizardImage.bmp','SetupIconFile=SetupIcon.ico','PrivilegesRequired=lowest','AppendDefaultDirName=no','postinstall','Excludes: "Dados\*,Biblioteca\*,Cache\*,Capas\*,BackupsFrontend\*,frontend.manifest"','uninsneveruninstall')){
    if(-not $iss.Contains($expected)){throw ('TarginoLauncher.iss sem: '+$expected)}
}
# Fase A da revisao completa: os tres defeitos nao podem voltar.
# I2: manifesto preservado na desinstalacao + pasta com dados aceita.
if(-not $iss.Contains('Source: "{#StageDir}\frontend.manifest"; DestDir: "{app}"; Flags: ignoreversion uninsneveruninstall')){throw 'frontend.manifest precisa sobreviver a desinstalacao (reinstalar na mesma pasta).'}
if(-not $iss.Contains('function IsOurLeftover')){throw 'Falta aceitar pasta com dados preservados na reinstalacao.'}
# I3: protecoes tambem na instalacao silenciosa, com manifesto e lock.
foreach($expected in @('function PrepareToInstall','function CheckInstallDir','TarginoLauncher.Recompilados','launcher.lock','function PathHasLink')){
    if(-not $iss.Contains($expected)){throw ('Protecao de pasta ausente no .iss: '+$expected)}
}
# I1: registro unico nos dois sentidos (Inno limpa o antigo e vice-versa).
foreach($expected in @('RemoveLegacyUninstallEntry','CurUninstallStepChanged','Uninstall\TarginoLauncherRecompilados')){
    if(-not $iss.Contains($expected)){throw ('Limpeza cruzada de registro ausente no .iss: '+$expected)}
}
foreach($file in @('installer\Setup.cs','installer\Uninstall.cs')){
    $text=[IO.File]::ReadAllText((Join-Path $work $file))
    if(-not $text.Contains('{2178DA09-42BF-4F3E-9D6A-63894E7B41F8}_is1')){throw ($file+' nao limpa a entrada do instalador Inno da mesma pasta.')}
}
$setup=[IO.File]::ReadAllText((Join-Path $work 'installer\Setup.cs'))
if(-not $setup.Contains('bool leftover=')){throw 'Setup.cs nao aceita pasta com dados preservados na reinstalacao.'}
$termo=[IO.File]::ReadAllText((Join-Path $inno 'TermoDeUso.txt'))
foreach($expected in @('TERMO DE USO','Central Arquivista','SEM GARANTIA','DESINSTALACAO')){
    if(-not $termo.Contains($expected)){throw ('TermoDeUso.txt sem: '+$expected)}
}
$logoB64=Join-Path $work 'distribution-assets\logo-targinolauncher.png.b64'
if(-not(Test-Path -LiteralPath $logoB64)){throw 'Logo versionada em base64 ausente.'}
$logoBytes=[Convert]::FromBase64String([IO.File]::ReadAllText($logoB64))
if($logoBytes.Length -lt 8 -or $logoBytes[0] -ne 0x89 -or $logoBytes[1] -ne 0x50 -or $logoBytes[2] -ne 0x4E -or $logoBytes[3] -ne 0x47){throw 'Logo decodificada nao e um PNG valido.'}
$ui=[IO.File]::ReadAllText((Join-Path $work 'src\OrganizedUI.ps1'))
if(-not $ui.Contains('logo-targinolauncher.png')){throw 'Cabecalho nao usa a logo nova.'}
foreach($file in @('installer\Setup.cs','installer\Uninstall.cs')){
    $text=[IO.File]::ReadAllText((Join-Path $work $file))
    if(-not $text.Contains('logo-targinolauncher.png') -or -not $text.Contains('TERMO-DE-USO.txt')){throw ($file+' nao aceita logo/termo no pacote.')}
}
$build=[IO.File]::ReadAllText((Join-Path $work 'installer\Build-Distribution.ps1'))
if(-not $build.Contains('logo-targinolauncher.png') -or -not $build.Contains('TERMO-DE-USO.txt')){throw 'Build-Distribution nao inclui logo/termo no payload.'}
Write-Output 'PASS: instalador Inno, termo de uso, logo no cabecalho e listas do pacote consistentes.'
