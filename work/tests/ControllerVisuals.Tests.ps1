$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
Add-Type -AssemblyName PresentationFramework,PresentationCore,WindowsBase
. (Join-Path $PSScriptRoot '..\src\Catalog.ps1')
. (Join-Path $PSScriptRoot '..\src\Input.ps1')
. (Join-Path $PSScriptRoot '..\src\ControllerVisuals.ps1')
Add-Type -Path (Join-Path $PSScriptRoot '..\src\ControllerNative.cs')
$states=@(
    @{state=[pscustomobject]@{Device='Xbox';Kind='XInput'};expected='Xbox'},
    @{state=[pscustomobject]@{Device='Sony DualSense';Kind='WinMM'};expected='Sony'},
    @{state=[pscustomobject]@{Device='USB PS2 Adapter';Kind='WinMM'};expected='PS2'},
    @{state=[pscustomobject]@{Device='SNES USB';Kind='WinMM'};expected='SNES'},
    @{state=[pscustomobject]@{Device='Mega Drive USB';Kind='WinMM'};expected='MegaDrive'},
    @{state=[pscustomobject]@{Device='Microsoft PC joystick';Kind='WinMM'};expected='Generic'}
)
foreach($test in $states){if((Get-ControllerVisualStyle $test.state) -ne $test.expected){throw 'Deteccao incorreta.'}}
$script:AppRoot=Join-Path $PSScriptRoot ('controller-fixture-'+[Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path (Join-Path $script:AppRoot 'Recursos')|Out-Null
Copy-Item -LiteralPath (Join-Path $PSScriptRoot '..\distribution-assets\Controles') -Destination (Join-Path $script:AppRoot 'Recursos\Controles') -Recurse
# Foto real do Xbox Series: versionada em base64, decodifica para PNG valido.
$xboxB64=Join-Path $PSScriptRoot '..\distribution-assets\Controles\XboxSeries.png.b64'
if(-not(Test-Path -LiteralPath $xboxB64)){throw 'XboxSeries.png.b64 ausente do repositorio.'}
$xboxBytes=[Convert]::FromBase64String([IO.File]::ReadAllText($xboxB64))
if($xboxBytes.Length -lt 8 -or $xboxBytes[0] -ne 0x89 -or $xboxBytes[1] -ne 0x50){throw 'XboxSeries.png.b64 nao decodifica para PNG.'}
[IO.File]::WriteAllBytes((Join-Path $script:AppRoot 'Recursos\Controles\XboxSeries.png'),$xboxBytes)
$buildText=[IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\installer\Build-Distribution.ps1'))
if(-not $buildText.Contains('XboxSeries.png.b64') -or -not $buildText.Contains('CREDITOS.txt')){throw 'Build nao decodifica a foto do Xbox nem garante o credito.'}
$visuals=@(Get-ControllerActionVisuals)
if($visuals.Count -ne 8 -or $visuals[0].Key -ne 'Confirm' -or $visuals[0].Chip -ne 'A'){throw 'Visuais das acoes incorretos.'}
foreach($style in 'Xbox','Sony','PS2','SNES','MegaDrive','Generic'){
    $art=New-ControllerIllustration $style
    if(-not $art.Tag.image -or -not $art.Tag.image.Source){throw ('Foto ausente: '+$style)}
    if($style -in @('Xbox','Generic') -and ($art.Tag.photo -ne 'XboxSeries' -or -not $art.Tag.ring)){throw ('Foto Xbox com anel ausente: '+$style)}
    $art.Measure([Windows.Size]::new(440,170));$art.Arrange([Windows.Rect]::new(0,0,440,170));$art.UpdateLayout()
}
$script:ControlMap=Read-ControlMap;$Verify=$true;$window=New-Object Windows.Window
$dialog=Show-ControlSettings
if(-not(Test-ControlMappingWindow $dialog)){throw 'Janela de mapeamento nao isolada.'}
# Mesmo o comando Voltar ja convertido nao pode fechar a janela de captura.
function Get-ActiveLauncherWindow {return $dialog}
$closed=@{value=$false}
$dialog.Add_Closed({$closed.value=$true}.GetNewClosure())
Invoke-LauncherCommand 'Back'
Invoke-LauncherCommand 'Confirm'
if($closed.value){throw 'Comando do controle fechou a janela de mapeamento.'}
$capture=$dialog.Tag.capture
$capture.target=$capture.fields.Confirm
$original=$capture.fields.Confirm.Text
$state=[pscustomobject]@{Device='USB';Kind='WinMM';Buttons=[uint32]8}
Update-ControlMappingCapture $dialog.Tag $state
if($capture.fields.Confirm.Text -ne $original){throw 'Capturou botao ja segurado ao entrar no campo.'}
$state.Buttons=0;Update-ControlMappingCapture $dialog.Tag $state
$state.Buttons=8;Update-ControlMappingCapture $dialog.Tag $state
if($capture.fields.Confirm.Text -ne '4' -or $capture.fields.Details.Text -ne $original){throw 'Captura ou troca de atribuicoes falhou.'}
$state.Buttons=2;Update-ControlMappingCapture $dialog.Tag $state
if($capture.fields.Confirm.Text -ne '4'){throw 'Repetiu captura sem soltar.'}
$state.Buttons=0;Update-ControlMappingCapture $dialog.Tag $state
$state.Buttons=3;Update-ControlMappingCapture $dialog.Tag $state
if($capture.fields.Confirm.Text -ne '4'){throw 'Capturou multiplos botoes.'}
$capture.target=$null
if($capture.cards.Count -ne 8 -or $capture.fields.Count -ne 8){throw 'Cartoes de acao incompletos.'}
# Layout: janela cabe os 8 cartoes, linhas do topo/rodape fixas (Auto) e
# corpo elastico; rodape com altura normal, sem blocos gigantes.
if([Windows.SystemParameters]::WorkArea.Width -ge 1120 -and ($dialog.Width -lt 1040 -or $dialog.Height -lt 780)){throw 'Janela de controle pequena demais para os 8 cartoes.'}
$rootGrid=$dialog.Content
if($rootGrid.RowDefinitions.Count -ne 3 -or -not $rootGrid.RowDefinitions[0].Height.IsAuto -or -not $rootGrid.RowDefinitions[1].Height.IsStar -or -not $rootGrid.RowDefinitions[2].Height.IsAuto){throw 'Linhas do layout nao sao Auto/Star/Auto.'}
$footerGrid=@($rootGrid.Children | Where-Object {[Windows.Controls.Grid]::GetRow($_) -eq 2})[0]
if($footerGrid.Height -ne 48){throw 'Rodape sem altura fixa de 48.'}
foreach($button in @($footerGrid.Children | Where-Object {$_ -is [Windows.Controls.Button]})){if($button.Height -ne 48){throw 'Botao do rodape sem altura fixa de 48.'}}
$inputText=[IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\src\Input.ps1'))
if(-not $inputText.Contains('Restaurar padrao') -or -not $inputText.Contains('Salvar controle')){throw 'Rodape da tela de controle incompleto.'}
if(-not $dialog.Tag.status.Text -or $dialog.Tag.ContainsKey('selector')){throw 'Preview nao inicializou ou ainda possui seletor.'}
$dialog.Tag.status.Text='aguardando tick'
$frame=New-Object Windows.Threading.DispatcherFrame
$stopTimer=New-Object Windows.Threading.DispatcherTimer;$stopTimer.Interval=[TimeSpan]::FromMilliseconds(500)
$stopTimer.Add_Tick({$frame.Continue=$false}.GetNewClosure());$stopTimer.Start()
[Windows.Threading.Dispatcher]::PushFrame($frame);$stopTimer.Stop()
if($dialog.Tag.status.Text -eq 'aguardando tick'){throw 'Estado do controle nao foi atualizado pelo timer.'}
Update-ControllerPreview $dialog
if($dialog.Tag.current -ne (Get-ControllerVisualStyle ([CentralInput.Native]::Poll()))){throw 'Foto nao segue identificacao automatica.'}
$dialog.Content.Measure([Windows.Size]::new(820,600));$dialog.Content.Arrange([Windows.Rect]::new(0,0,820,600));$dialog.Content.UpdateLayout()
$bitmap=New-Object Windows.Media.Imaging.RenderTargetBitmap 860,640,96,96,([Windows.Media.PixelFormats]::Pbgra32)
$background=New-Object Windows.Media.DrawingVisual;$drawing=$background.RenderOpen();$drawing.DrawRectangle($dialog.Background,$null,[Windows.Rect]::new(0,0,860,640));$drawing.Close();$bitmap.Render($background);$bitmap.Render($dialog.Content)
$encoder=New-Object Windows.Media.Imaging.PngBitmapEncoder;$encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
$path=Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'outputs\Controle-ilustrado-preview.png'
$stream=[IO.File]::Create($path);try{$encoder.Save($stream)}finally{$stream.Dispose()}
$dialog.Tag.timer.Stop();$dialog.Close();$window.Close()
Write-Output 'PASS: deteccao automatica, foto Xbox real com anel, cartoes de acao, ausencia de seletor e estado de conexao ao vivo.'
