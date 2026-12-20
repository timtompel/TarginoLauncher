# Testes estaticos do instalador Inno e da logo nova: conferem o contrato
# sem compilar o setup (a compilacao e o teste real sao no PC do autor).
$ErrorActionPreference='Stop'
$work=Split-Path $PSScriptRoot -Parent
$inno=Join-Path $work 'installer\inno'
foreach($file in @('TarginoLauncher.iss','Build-InnoSetup.ps1','TermoDeUso.txt','LEIA-ME.md')){
    if(-not(Test-Path -LiteralPath (Join-Path $inno $file))){throw ('Arquivo do instalador Inno ausente: '+$file)}
}
$iss=[IO.File]::ReadAllText((Join-Path $inno 'TarginoLauncher.iss'))
foreach($expected in @('LicenseFile=TermoDeUso.txt','WizardImageFile=WizardImage.bmp','SetupIconFile=SetupIcon.ico','PrivilegesRequired=lowest','AppendDefaultDirName=no','postinstall','Excludes: "Dados\*,Biblioteca\*,Cache\*,Capas\*,BackupsFrontend\*"','uninsneveruninstall')){
    if(-not $iss.Contains($expected)){throw ('TarginoLauncher.iss sem: '+$expected)}
}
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
