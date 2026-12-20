# Gera o instalador Inno Setup do TarginoLauncher (mesmo procedimento do
# TarginoRetroStation) sem substituir o instalador atual, que continua
# como reserva. Reaproveita o payload do Build-Distribution.ps1
# (-PayloadOnly), troca o icone pela logo nova, gera a arte do assistente
# (fundo branco, logo centralizada) e chama o compilador do Inno Setup 6.
param([string]$OutputDirectory,[string]$Version)
$ErrorActionPreference='Stop'
$installer=Split-Path $PSScriptRoot -Parent
$work=Split-Path $installer -Parent
$workspace=Split-Path $work -Parent
if(-not $Version){$Version=([IO.File]::ReadAllText((Join-Path $work 'project.json'))|ConvertFrom-Json).version}
if($Version -notmatch '^\d+\.\d+\.\d+$'){throw 'Versao do projeto invalida para o instalador Inno: '+$Version}
$assets=Join-Path $work 'distribution-assets'
foreach($needed in @('TarginoLauncher.ico','avatar.png','banner.png','logo-targinolauncher.png.b64')){
    if(-not(Test-Path -LiteralPath (Join-Path $assets $needed))){throw ('Recurso de distribuicao ausente: work\distribution-assets\'+$needed+' (extraia do Fontes.zip da release)')}
}
$out=if($OutputDirectory){[IO.Path]::GetFullPath($OutputDirectory)}else{Join-Path $workspace 'outputs'}
[void][IO.Directory]::CreateDirectory($out)
$setup=Join-Path $out ('TarginoLauncher-Recompilados-'+$Version+'-SetupInno.exe')
if([IO.File]::Exists($setup)){throw 'Build ja existe. Preserve a release anterior ou altere a versao: '+$setup}

# Payload identico ao do instalador atual (exe, src, Recursos, manifesto).
$payloadOutput=& (Join-Path $installer 'Build-Distribution.ps1') -PayloadOnly -Workspace $workspace -Version $Version
$payloadLine=@($payloadOutput|Where-Object {$_ -like 'PAYLOAD=*'})|Select-Object -First 1
if(-not $payloadLine){throw 'Build-Distribution.ps1 nao informou a pasta do payload.'}
$payload=$payloadLine.Substring(8)
$stage=Join-Path $work ('dist-build-inno-'+[Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($stage)
Copy-Item -Path (Join-Path $payload '*') -Destination $stage -Recurse -Force

# Logo nova: decodifica do base64 versionado.
$logoPng=Join-Path $stage 'Recursos\logo-targinolauncher.png'
if(-not(Test-Path -LiteralPath $logoPng)){throw 'Payload sem a logo nova (Recursos\logo-targinolauncher.png).'}

Add-Type -AssemblyName System.Drawing
$logo=[Drawing.Image]::FromFile($logoPng)
try{
    # Esfera TR: recorte quadrado da esquerda da logo (1266x414: esfera em
    # x=10..400, y=12..402) com mascara circular, para nao pegar a placa
    # escura que fica atras dela. Sem redesenho, so recorte da arte original.
    $sphereSide=[int]($logo.Height*390/414)
    $sphereX=[int]($logo.Width*10/1266);$sphereY=[int]($logo.Height*12/414)
    $sphere=New-Object Drawing.Bitmap($sphereSide,$sphereSide)
    $g=[Drawing.Graphics]::FromImage($sphere)
    $g.Clear([Drawing.Color]::Transparent)
    $g.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $inset=[int]($sphereSide*2/390)
    $clip=New-Object Drawing.Drawing2D.GraphicsPath
    $clip.AddEllipse($inset,$inset,($sphereSide-2*$inset),($sphereSide-2*$inset))
    $g.SetClip($clip)
    $g.DrawImage($logo,(New-Object Drawing.Rectangle(0,0,$sphereSide,$sphereSide)),(New-Object Drawing.Rectangle($sphereX,$sphereY,$sphereSide,$sphereSide)),[Drawing.GraphicsUnit]::Pixel)
    $clip.Dispose();$g.Dispose()

    # Icone novo: so a esfera, preenchendo o canvas (a logo larga ficava
    # minuscula). Formato ICO com PNG embutido.
    $iconBmp=New-Object Drawing.Bitmap(256,256)
    $g=[Drawing.Graphics]::FromImage($iconBmp)
    $g.Clear([Drawing.Color]::Transparent)
    $g.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($sphere,4,4,248,248)
    $g.Dispose()
    $pngStream=New-Object IO.MemoryStream
    $iconBmp.Save($pngStream,[Drawing.Imaging.ImageFormat]::Png)
    $pngBytes=$pngStream.ToArray();$pngStream.Dispose();$iconBmp.Dispose()
    $icoStream=New-Object IO.MemoryStream
    $writer=New-Object IO.BinaryWriter($icoStream)
    $writer.Write([uint16]0);$writer.Write([uint16]1);$writer.Write([uint16]1)
    $writer.Write([byte]0);$writer.Write([byte]0);$writer.Write([byte]0);$writer.Write([byte]0)
    $writer.Write([uint16]1);$writer.Write([uint16]32)
    $writer.Write([uint32]$pngBytes.Length);$writer.Write([uint32]22)
    $writer.Write($pngBytes);$writer.Flush()
    $icoBytes=$icoStream.ToArray();$writer.Dispose();$icoStream.Dispose()
    [IO.File]::WriteAllBytes((Join-Path $PSScriptRoot 'SetupIcon.ico'),$icoBytes)
    # O icone instalado tambem passa a ser a logo nova.
    [IO.File]::WriteAllBytes((Join-Path $stage 'Recursos\TarginoLauncher.ico'),$icoBytes)

    # Arte do assistente (fundo branco, como no RetroStation).
    # Tela inicial/final (164x314): esfera grande no topo + logo completa
    # abaixo, para nao ficar perdida no meio do branco.
    $bmp=New-Object Drawing.Bitmap(164,314)
    $g=[Drawing.Graphics]::FromImage($bmp)
    $g.Clear([Drawing.Color]::White)
    $g.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($sphere,12,42,140,140)
    $scale=[Math]::Min(152/$logo.Width,50/$logo.Height)
    $w=[int]($logo.Width*$scale);$h=[int]($logo.Height*$scale)
    $g.DrawImage($logo,[int]((164-$w)/2),206,$w,$h)
    $g.Dispose()
    $bmp.Save((Join-Path $PSScriptRoot 'WizardImage.bmp'),[Drawing.Imaging.ImageFormat]::Bmp)
    $bmp.Dispose()

    # Imagem pequena das telas internas (55x55): so a esfera, preenchendo
    # o canvas (a logo completa larga virava ~43x14, ilegivel).
    $bmp=New-Object Drawing.Bitmap(55,55)
    $g=[Drawing.Graphics]::FromImage($bmp)
    $g.Clear([Drawing.Color]::White)
    $g.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($sphere,1,1,53,53)
    $g.Dispose()
    $bmp.Save((Join-Path $PSScriptRoot 'WizardSmallImage.bmp'),[Drawing.Imaging.ImageFormat]::Bmp)
    $bmp.Dispose()
    $sphere.Dispose()
}finally{$logo.Dispose()}

# O icone mudou depois do manifesto: refaz os hashes no mesmo formato.
$hashes=@(Get-ChildItem -LiteralPath $stage -Recurse -File|Where-Object {$_.Name -ne 'file-hashes.txt'}|Sort-Object FullName|ForEach-Object {(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash+'  '+$_.FullName.Substring($stage.Length+1)})
[IO.File]::WriteAllLines((Join-Path $stage 'file-hashes.txt'),$hashes,[Text.UTF8Encoding]::new($false))

# Nada pessoal pode entrar no pacote.
foreach($f in Get-ChildItem -LiteralPath $stage -Recurse -File){
    $rel=$f.FullName.Substring($stage.Length+1).Replace('\','/')
    if($rel -match '(?i)^(Dados|Biblioteca|Cache|Capas|BackupsFrontend)/'){throw ('Arquivo pessoal fora do escopo: '+$rel)}
}

$iscc=$null
foreach($candidate in @(
    (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'),
    (Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'))){
    if($candidate -and [IO.File]::Exists($candidate)){$iscc=$candidate;break}
}
if(-not $iscc){throw 'Inno Setup 6 nao encontrado. Instale de https://jrsoftware.org/isdl.php e rode de novo. A pasta de arquivos ficou preparada em: '+$stage}
& $iscc ('/DStageDir='+$stage) ('/DMyAppVersion='+$Version) ('/O'+$out) (Join-Path $PSScriptRoot 'TarginoLauncher.iss')
if($LASTEXITCODE -ne 0){throw 'Falha ao compilar o instalador Inno Setup'}
[pscustomobject]@{Installer=$setup;Stage=$stage;Version=$Version}|ConvertTo-Json
