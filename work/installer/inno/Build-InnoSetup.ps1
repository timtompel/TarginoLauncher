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
    # Icone novo (logo sobre fundo transparente), formato ICO com PNG embutido.
    $iconBmp=New-Object Drawing.Bitmap(256,256)
    $g=[Drawing.Graphics]::FromImage($iconBmp)
    $g.Clear([Drawing.Color]::Transparent)
    $g.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $scale=[Math]::Min(248/$logo.Width,248/$logo.Height)
    $w=[int]($logo.Width*$scale);$h=[int]($logo.Height*$scale)
    $g.DrawImage($logo,[int]((256-$w)/2),[int]((256-$h)/2),$w,$h)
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

    # Arte do assistente: fundo branco, logo centralizada (como no RetroStation).
    foreach($spec in @(@('WizardImage.bmp',164,314),@('WizardSmallImage.bmp',55,55))){
        $bmp=New-Object Drawing.Bitmap($spec[1],$spec[2])
        $g=[Drawing.Graphics]::FromImage($bmp)
        $g.Clear([Drawing.Color]::White)
        $g.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $scale=[Math]::Min(($spec[1]-12)/$logo.Width,($spec[2]-12)/$logo.Height)
        $w=[int]($logo.Width*$scale);$h=[int]($logo.Height*$scale)
        $g.DrawImage($logo,[int](($spec[1]-$w)/2),[int](($spec[2]-$h)/2),$w,$h)
        $g.Dispose()
        $bmp.Save((Join-Path $PSScriptRoot $spec[0]),[Drawing.Imaging.ImageFormat]::Bmp)
        $bmp.Dispose()
    }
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
