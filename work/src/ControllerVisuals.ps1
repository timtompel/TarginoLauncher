function Get-ControllerVisualStyle($State) {
    if(-not $State.Device){return 'Generic'}
    if($State.Kind -eq 'XInput' -or $State.Device -match '(?i)\bxbox\b'){return 'Xbox'}
    if($State.Device -match '(?i)\bps2\b|dualshock\s*2'){return 'PS2'}
    if($State.Device -match '(?i)dualshock|dualsense|sony|playstation'){return 'Sony'}
    if($State.Device -match '(?i)\bsnes\b|super nintendo'){return 'SNES'}
    if($State.Device -match '(?i)mega.?drive|genesis'){return 'MegaDrive'}
    return 'Generic'
}
function Get-ControllerActionVisuals {
    # Ordem, rotulos e posicao do anel sobre a foto do Xbox Series
    # (fracoes da largura/altura da foto, conforme a previa aprovada).
    return @(
        @{Key='Confirm';Chip='A';Color='#3AA655';Label='Confirmar / Jogar';Description='Abrir plataforma e iniciar o jogo';RingX=0.74;RingY=0.47;RingSize=0.11},
        @{Key='Back';Chip='B';Color='#C63B3B';Label='Voltar';Description='Retornar a tela anterior';RingX=0.815;RingY=0.36;RingSize=0.11},
        @{Key='Details';Chip='X';Color='#2F6FD0';Label='Detalhes';Description='Ver informacoes do jogo';RingX=0.665;RingY=0.36;RingSize=0.11},
        @{Key='Platforms';Chip='Y';Color='#D9A51F';Label='Plataformas (Y)';Description='Alternar a lista de plataformas';RingX=0.74;RingY=0.25;RingSize=0.11},
        @{Key='Actions';Chip=[char]0x25A6;Color='#3A4540';Label='Acoes (Select)';Description='Menu de acoes do jogo';RingX=0.415;RingY=0.34;RingSize=0.08},
        @{Key='Start';Chip=[char]0x2630;Color='#3A4540';Label='Start';Description='Iniciar / confirmar';RingX=0.53;RingY=0.34;RingSize=0.08},
        @{Key='PageLeft';Chip='LB';Color='#3A4540';Label='Pagina anterior (L)';Description='Voltar uma pagina da lista';RingX=0.21;RingY=0.09;RingSize=0.16},
        @{Key='PageRight';Chip='RB';Color='#3A4540';Label='Proxima pagina (R)';Description='Avancar uma pagina da lista';RingX=0.79;RingY=0.09;RingSize=0.16}
    )
}
function New-ControllerBitmap([string]$Path,[int]$DecodeWidth) {
    $bitmap=New-Object Windows.Media.Imaging.BitmapImage;$bitmap.BeginInit();$bitmap.CacheOption='OnLoad'
    if($DecodeWidth -gt 0){$bitmap.DecodePixelWidth=$DecodeWidth}
    $bitmap.UriSource=[Uri]$Path;$bitmap.EndInit();$bitmap.Freeze();return $bitmap
}
function New-ControllerIllustration([string]$Style) {
    if($Style -notin @('Xbox','Sony','PS2','SNES','MegaDrive','Generic')){$Style='Generic'}
    # Xbox e generico/desconectado usam a foto real do Xbox Series com anel;
    # familias identificadas mantem a foto propria. Sem a foto nova, cai
    # para a foto antiga do estilo, sem quebrar a tela.
    $xboxPath=Join-Path $script:AppRoot 'Recursos\Controles\XboxSeries.png'
    if($Style -in @('Xbox','Generic') -and (Test-Path -LiteralPath $xboxPath)){
        $card=New-Object Windows.Controls.Border;$card.CornerRadius='14';$card.Padding='14';$card.Margin='0,0,0,8'
        $card.BorderBrush='#274A36';$card.BorderThickness='1'
        $stage=New-Object Windows.Media.RadialGradientBrush
        $stage.Center=[Windows.Point]::new(0.5,0.4);$stage.GradientOrigin=[Windows.Point]::new(0.5,0.4);$stage.RadiusX=0.75;$stage.RadiusY=0.75
        foreach($stop in @(@(0.0,'#2E5F42'),@(0.62,'#16281D'),@(1.0,'#0E1A13'))){
            $gradientStop=New-Object Windows.Media.GradientStop
            $gradientStop.Color=[Windows.Media.ColorConverter]::ConvertFromString($stop[1]);$gradientStop.Offset=[double]$stop[0]
            [void]$stage.GradientStops.Add($gradientStop)
        }
        $card.Background=$stage
        $grid=New-Object Windows.Controls.Grid;$grid.Width=392;$grid.Height=268;$grid.HorizontalAlignment='Center'
        $image=New-Object Windows.Controls.Image;$image.Width=392;$image.Height=268;$image.Stretch='Uniform'
        $image.Source=New-ControllerBitmap $xboxPath 784
        $shadow=New-Object Windows.Media.Effects.DropShadowEffect;$shadow.BlurRadius=22;$shadow.ShadowDepth=10;$shadow.Opacity=0.55;$image.Effect=$shadow
        [void]$grid.Children.Add($image)
        $canvas=New-Object Windows.Controls.Canvas;$canvas.Width=392;$canvas.Height=268
        $ring=New-Object Windows.Shapes.Ellipse;$ring.Stroke='#35D465';$ring.StrokeThickness=3;$ring.Fill='#2235D465';$ring.Visibility='Collapsed'
        $glow=New-Object Windows.Media.Effects.DropShadowEffect;$glow.Color=[Windows.Media.ColorConverter]::ConvertFromString('#35D465');$glow.BlurRadius=16;$glow.ShadowDepth=0;$glow.Opacity=0.9;$ring.Effect=$glow
        [void]$canvas.Children.Add($ring);[void]$grid.Children.Add($canvas)
        $card.Child=$grid
        $card.Tag=@{photo='XboxSeries';ring=$ring;canvasWidth=392.0;canvasHeight=268.0;image=$image}
        $pulse=New-Object Windows.Media.Animation.DoubleAnimation
        $pulse.From=1.0;$pulse.To=0.35;$pulse.Duration=[Windows.Duration]::new([TimeSpan]::FromMilliseconds(550))
        $pulse.AutoReverse=$true;$pulse.RepeatBehavior=[Windows.Media.Animation.RepeatBehavior]::Forever
        $ring.BeginAnimation([Windows.UIElement]::OpacityProperty,$pulse)
        return $card
    }
    $path=Join-Path $script:AppRoot ('Recursos\Controles\'+$Style+'.jpg')
    $card=New-Object Windows.Controls.Border;$card.Background='White';$card.CornerRadius='8';$card.Padding='10';$card.Margin='0,0,0,8'
    if(Test-Path -LiteralPath $path){
        $image=New-Object Windows.Controls.Image;$image.Height=215;$image.Stretch='Uniform';$image.StretchDirection='DownOnly'
        $image.Source=New-ControllerBitmap $path 640;$card.Child=$image
        $card.Tag=@{photo=$Style;ring=$null;canvasWidth=0.0;canvasHeight=0.0;image=$image}
    }else{
        $text=New-Object Windows.Controls.TextBlock;$text.Text='Foto de referencia indisponivel';$text.Foreground='Black';$text.TextWrapping='Wrap';$card.Child=$text
        $card.Tag=@{photo='';ring=$null;canvasWidth=0.0;canvasHeight=0.0;image=$null}
    }
    return $card
}
function Update-ControllerRing($Dialog) {
    $ui=$Dialog.Tag
    if(-not $ui.ContainsKey('ring') -or -not $ui.ring){return}
    $key=$null
    if($ui.ContainsKey('capture') -and $ui.capture.target){$key=[string]$ui.capture.target.Tag}
    $visual=@(Get-ControllerActionVisuals | Where-Object {$_.Key -eq $key}) | Select-Object -First 1
    if($ui.photo -ne 'XboxSeries' -or -not $visual){$ui.ring.Visibility='Collapsed';return}
    $diameter=[double]$visual.RingSize*[double]$ui.canvasWidth
    $height=if($key -in @('PageLeft','PageRight')){$diameter/2.6}else{$diameter}
    $ui.ring.Width=$diameter;$ui.ring.Height=$height
    [Windows.Controls.Canvas]::SetLeft($ui.ring,([double]$visual.RingX*[double]$ui.canvasWidth)-($diameter/2))
    [Windows.Controls.Canvas]::SetTop($ui.ring,([double]$visual.RingY*[double]$ui.canvasHeight)-($height/2))
    $ui.ring.Visibility='Visible'
}
function Update-ControlMappingCapture($Ui,$State) {
    if(-not $Ui.ContainsKey('capture') -or -not $Ui.capture.target){return}
    $capture=$Ui.capture
    if(-not $State.Device){$capture.armed=$false;return}
    if($State.Kind -eq 'XInput'){$capture.hint.Text='Xbox usa o mapeamento automatico A/B/X/Y. Estes campos sao para controles USB/WinMM.';return}
    if([uint32]$State.Buttons -eq 0){$capture.armed=$true;return}
    if(-not $capture.armed){return}
    $pressed=@(0..31 | Where-Object {([uint32]$State.Buttons -band ([uint32]1 -shl $_)) -ne 0})
    if($pressed.Count -ne 1){$capture.hint.Text='Pressione apenas um botao por vez.';return}
    $box=$capture.target;$number=[string]($pressed[0]+1);$old=$box.Text
    # Trocar atribuicoes evita duplicidade quando o usuario remapeia dois botoes.
    foreach($other in $capture.fields.Values){if($other -ne $box -and $other.Text -eq $number){$other.Text=$old}}
    $box.Text=$number;$box.SelectAll();$capture.armed=$false
    $capture.hint.Text='Botao '+$number+' atribuido. Selecione outra acao ou clique em Salvar controle.'
}
function Update-ControllerPreview($Dialog) {
    $ui=$Dialog.Tag;$state=[CentralInput.Native]::Poll()
    Update-ControlMappingCapture $ui $state
    $style=Get-ControllerVisualStyle $state;$connected=[bool]$state.Device
    $ui.status.Text=if($connected){'Controle conectado'}else{'Nenhum controle conectado'}
    $ui.status.Foreground=if($connected){'#B9F0C8'}else{'#9DB5A4'}
    if($ui.ContainsKey('statusDot') -and $ui.statusDot){$ui.statusDot.Fill=if($connected){'#35D465'}else{'#5A6B60'}}
    $ui.note.Text=if($connected -and $style -eq 'Generic'){'Conectado: '+$state.Device+' ('+$state.Kind+'). Modelo nao identificado pelo driver; a foto do Xbox e apenas referencia.'}elseif($connected){'Conectado: '+$state.Device+' ('+$state.Kind+'). Familia identificada automaticamente pelo driver; o modelo fisico pode variar.'}else{'Conecte um controle. A foto e apenas uma referencia visual.'}
    if($ui.current -ne $style){
        $art=New-ControllerIllustration $style;$ui.image.Content=$art;$ui.current=$style
        $ui.photo=$art.Tag.photo;$ui.ring=$art.Tag.ring;$ui.canvasWidth=$art.Tag.canvasWidth;$ui.canvasHeight=$art.Tag.canvasHeight
    }
    $ui.image.Opacity=if($connected){1.0}else{0.88}
    $pressed=@();for($button=0;$button -lt $(if($state.Kind -eq 'XInput'){16}else{32});$button++){if(($state.Buttons -band ([uint32]1 -shl $button)) -ne 0){$pressed+=($button+1)}}
    $ui.buttons.Text=if($connected){'Botoes (indices do driver): '+$(if($pressed.Count){$pressed -join ', '}else{'nenhum'})+' | Direcional: '+$(if($state.Direction){$state.Direction}else{'neutro'})}else{''}
    Update-ControllerRing $Dialog
}
function Add-ControllerPreview($Dialog,$Panel,$HeaderPanel) {
    $ui=@{current='';photo='';ring=$null;canvasWidth=0.0;canvasHeight=0.0}
    $pill=New-Object Windows.Controls.Border;$pill.Background='#173325';$pill.BorderBrush='#2C5A3E';$pill.BorderThickness='1';$pill.CornerRadius='16';$pill.Padding='12,7,12,7';$pill.VerticalAlignment='Top';$pill.HorizontalAlignment='Right'
    $pillRow=New-Object Windows.Controls.StackPanel;$pillRow.Orientation='Horizontal'
    $ui.statusDot=New-Object Windows.Shapes.Ellipse;$ui.statusDot.Width=9;$ui.statusDot.Height=9;$ui.statusDot.Fill='#5A6B60';$ui.statusDot.VerticalAlignment='Center'
    $glow=New-Object Windows.Media.Effects.DropShadowEffect;$glow.Color=[Windows.Media.ColorConverter]::ConvertFromString('#35D465');$glow.BlurRadius=10;$glow.ShadowDepth=0;$glow.Opacity=0.8;$ui.statusDot.Effect=$glow
    [void]$pillRow.Children.Add($ui.statusDot)
    $ui.status=New-Object Windows.Controls.TextBlock;$ui.status.Margin='7,0,0,0';$ui.status.FontSize=12.5;$ui.status.VerticalAlignment='Center';[void]$pillRow.Children.Add($ui.status)
    $pill.Child=$pillRow
    if($HeaderPanel){[void]$HeaderPanel.Children.Add($pill)}else{$pill.Margin='0,0,0,8';$pill.HorizontalAlignment='Left';[void]$Panel.Children.Add($pill)}
    $ui.image=New-Object Windows.Controls.ContentControl;[void]$Panel.Children.Add($ui.image)
    $ui.note=New-Object Windows.Controls.TextBlock;$ui.note.TextWrapping='Wrap';$ui.note.FontSize=12;$ui.note.Foreground='#9FC3AB';$ui.note.Margin='0,6,0,10';[void]$Panel.Children.Add($ui.note)
    $ui.buttons=New-Object Windows.Controls.TextBlock;$ui.buttons.TextWrapping='Wrap';$ui.buttons.FontSize=12;$ui.buttons.Foreground='#9FC3AB';$ui.buttons.Margin='0,0,0,10';[void]$Panel.Children.Add($ui.buttons)
    $credits=New-Object Windows.Controls.TextBlock;$credits.Text='Fotos: Wikimedia Commons e Console Variations. Creditos em Recursos/Controles/CREDITOS.txt';$credits.FontSize=10;$credits.Foreground='#9DB5A4';$credits.TextWrapping='Wrap';[void]$Panel.Children.Add($credits)
    $Dialog.Tag=$ui
    $ui.timer=New-Object Windows.Threading.DispatcherTimer;$ui.timer.Interval=[TimeSpan]::FromMilliseconds(50)
    $ui.timer.Add_Tick({Update-ControllerPreview $Dialog}.GetNewClosure())
    $Dialog.Add_Closed({$Dialog.Tag.timer.Stop()}.GetNewClosure())
    Update-ControllerPreview $Dialog;$ui.timer.Start()
}
