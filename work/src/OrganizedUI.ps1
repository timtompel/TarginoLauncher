. (Join-Path $PSScriptRoot 'GameRemoval.ps1')
function Show-LauncherAbout {
    $about=New-Object Windows.Window;$about.Title='Sobre o TarginoLauncher';$about.Width=540;$about.SizeToContent='Height';$about.MaxHeight=650;$about.WindowStartupLocation='CenterOwner';$about.ResizeMode='NoResize';$about.Background='#1B2428';$about.Foreground='White';$about.FontFamily='Segoe UI'
    if(-not $Verify){$about.Owner=$window}
    Enable-ModalKeyboard $about
    $scroll=New-Object Windows.Controls.ScrollViewer;$scroll.VerticalScrollBarVisibility='Auto';$about.Content=$scroll
    $panel=New-Object Windows.Controls.StackPanel;$panel.Margin='24';$scroll.Content=$panel
    $brand=New-Object Windows.Controls.StackPanel;$brand.Orientation='Horizontal';$brand.Margin='0,0,0,16'
    $icon=Join-Path $script:AppRoot 'Recursos\TarginoLauncher.ico'
    if(Test-Path -LiteralPath $icon){
        $decoder=[Windows.Media.Imaging.BitmapDecoder]::Create([Uri]$icon,[Windows.Media.Imaging.BitmapCreateOptions]::PreservePixelFormat,[Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
        $frame=$decoder.Frames|Sort-Object PixelWidth -Descending|Select-Object -First 1
        $frame.Freeze();$about.Icon=$frame
        $avatar=New-Object Windows.Controls.Image;$avatar.Source=$frame;$avatar.Width=56;$avatar.Height=56;$avatar.Stretch='Uniform';$avatar.Margin='0,0,14,0'
        [Windows.Media.RenderOptions]::SetBitmapScalingMode($avatar,[Windows.Media.BitmapScalingMode]::HighQuality)
        [void]$brand.Children.Add($avatar)
    }
    $logoPath=Join-Path $script:AppRoot 'Recursos\logo-targinolauncher.png'
    if(Test-Path -LiteralPath $logoPath){
        $brand.Children.Clear()
        $logoImage=New-Object Windows.Controls.Image;$logoImage.Source=[Windows.Media.Imaging.BitmapFrame]::Create([Uri]$logoPath);$logoImage.Height=84;$logoImage.Stretch='Uniform';$logoImage.HorizontalAlignment='Left'
        [Windows.Media.RenderOptions]::SetBitmapScalingMode($logoImage,[Windows.Media.BitmapScalingMode]::HighQuality)
        [void]$brand.Children.Add($logoImage)
    }else{
        $heading=New-Object Windows.Controls.TextBlock;$heading.Text='TarginoLauncher';$heading.FontSize=25;$heading.FontWeight='SemiBold';$heading.VerticalAlignment='Center';[void]$brand.Children.Add($heading)
    }
    [void]$panel.Children.Add($brand)
    $version='nao informada';$channel='nao informado'
    $versionFile=Join-Path $script:AppRoot 'versao.json'
    if(Test-Path -LiteralPath $versionFile){try{$release=Read-CentralJson $versionFile;$version=[string]$release.version;if($release.PSObject.Properties['channel']){$channel=[string]$release.channel}}catch{$version='indisponivel'}}
    $info=New-Object Windows.Controls.TextBlock;$info.Text="Versao instalada: $version`nCanal: $channel`n`nRecompilados by Central Arquivista`n`nInterface comunitaria independente por Targino Social Media.`nCreditos da base: projeto Central Arquivista.`nCria uma biblioteca propria na pasta Biblioteca para os jogos baixados por ele, separada do Central original.`nEste frontend nao substitui a autoria do programa original e nao inclui jogos.`n`nCreditos e licencas das imagens: Recursos\Controles\CREDITOS.txt e Recursos\Plataformas\CREDITOS.txt.";$info.TextWrapping='Wrap';$info.FontSize=14;$info.Margin='0,0,0,18';[void]$panel.Children.Add($info)
    foreach($entry in @(@{label='Projeto no GitHub';url='https://github.com/timtompel/TarginoLauncher'},@{label='Canal no Telegram';url='https://t.me/TarginoLauncher'})){
        $link=New-Object Windows.Controls.Button;$link.Content=$entry.label;$link.Tag=$entry.url;$link.Padding='12,9';$link.Margin='0,0,0,8'
        $link.Add_Click({param($sender,$eventArgs) $open=New-Object Diagnostics.ProcessStartInfo;$open.FileName=[string]$sender.Tag;$open.UseShellExecute=$true;try{[void][Diagnostics.Process]::Start($open)}catch{[void][Windows.MessageBox]::Show($_.Exception.Message,'Abrir link')}});[void]$panel.Children.Add($link)
    }
    $close=New-Object Windows.Controls.Button;$close.Content='Fechar';$close.IsCancel=$true;$close.Padding='12,9';$close.Add_Click({$about.Close()}.GetNewClosure());[void]$panel.Children.Add($close)
    $about.Add_ContentRendered({[void]$close.Focus()}.GetNewClosure())
    if($Verify){return $about}
    [void]$about.ShowDialog()
}
function Show-LauncherActionList([string]$MenuTitle,$Actions) {
    $dialog=New-Object Windows.Window;if(-not $Verify){$dialog.Owner=$window};$dialog.Title=$MenuTitle;$dialog.Width=460;$dialog.SizeToContent='Height';$dialog.MaxHeight=650;$dialog.WindowStartupLocation='CenterOwner';$dialog.Background='#1B2428';$dialog.Foreground='White';$dialog.FontFamily='Segoe UI';$dialog.ResizeMode='NoResize'
    Enable-ModalKeyboard $dialog
    $scroll=New-Object Windows.Controls.ScrollViewer;$scroll.VerticalScrollBarVisibility='Auto'
    $panel=New-Object Windows.Controls.StackPanel;$panel.Margin='22';$scroll.Content=$panel;$dialog.Content=$scroll
    $heading=New-Object Windows.Controls.TextBlock;$heading.Text=$MenuTitle;$heading.FontSize=21;$heading.TextWrapping='Wrap';$heading.Margin='0,0,0,18';[void]$panel.Children.Add($heading)
    foreach($action in $Actions){
        $button=New-Object Windows.Controls.Button;$button.Content=$action.label;$button.Tag=$action.source;$button.IsEnabled=[bool]$action.enabled;$button.Padding='14,10';$button.Margin='0,0,0,8';$button.HorizontalContentAlignment='Left'
        $button.Add_Click({param($sender,$e) $dialog.Tag=$sender.Tag;$dialog.DialogResult=$true}.GetNewClosure());[void]$panel.Children.Add($button)
    }
    $back=New-Object Windows.Controls.Button;$back.Content='Voltar';$back.Padding='14,10';$back.Margin='0,10,0,0';$back.IsCancel=$true;$back.Add_Click({$dialog.Close()}.GetNewClosure());[void]$panel.Children.Add($back)
    $dialog.Add_ContentRendered({if($panel.Children.Count -gt 1){[void]$panel.Children[1].Focus()}}.GetNewClosure())
    if($Verify){return $dialog}
    $result=$dialog.ShowDialog();$source=$dialog.Tag
    if($result -eq $true -and $source){
        try{$source.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Primitives.ButtonBase]::ClickEvent))}
        catch{Write-LauncherLog 'ui.action' $_.Exception.ToString();[void][Windows.MessageBox]::Show($window,('Nao foi possivel executar a opcao: '+$_.Exception.Message),'TarginoLauncher')}
    }
}
function Show-LauncherSettings($Groups) {
    $dialog=New-Object Windows.Window;if(-not $Verify){$dialog.Owner=$window};$dialog.Title='Configuracoes'
    $workArea=[Windows.SystemParameters]::WorkArea
    $dialog.Width=[Math]::Min(620,[Math]::Max(520,$workArea.Width-40));$dialog.MinWidth=520
    $dialog.SizeToContent='Height';$dialog.MaxHeight=[Math]::Max(480,$workArea.Height-40)
    $dialog.WindowStartupLocation='CenterOwner';$dialog.Background='#0B1512';$dialog.Foreground='#EEF6F0';$dialog.FontFamily='Segoe UI';$dialog.ResizeMode='CanResizeWithGrip'
    Enable-ModalKeyboard $dialog
    # Grupos/itens sao hashtables e nem todo item tem badge (so o de jogos
    # instalados). Com Set-StrictMode, acessar chave ausente lanca
    # PropertyNotFoundException e a tela nem abre; completa os opcionais.
    foreach($group in $Groups){
        foreach($key in @('icon','summary')){if(-not $group.ContainsKey($key)){$group[$key]=''} }
        if(-not $group.ContainsKey('expanded')){$group['expanded']=$false}
        if(-not $group.ContainsKey('items')){$group['items']=@()}
        foreach($item in $group.items){
            foreach($key in @('description','badge')){if(-not $item.ContainsKey($key)){$item[$key]=''} }
        }
    }
    $state=@{chosen=$null;groups=@()}
    $dialog.Tag=$state
    $root=New-Object Windows.Controls.Grid;$root.Margin='20,18,20,16'
    # Linhas Auto/Star/Auto: cabecalho e rodape fixos, corpo elastico com
    # rolagem apenas como reserva (mesma correcao da tela de controle).
    $headerRow=New-Object Windows.Controls.RowDefinition;$headerRow.Height=[Windows.GridLength]::Auto;[void]$root.RowDefinitions.Add($headerRow)
    $bodyRow=New-Object Windows.Controls.RowDefinition;$bodyRow.Height=[Windows.GridLength]::new(1,[Windows.GridUnitType]::Star);[void]$root.RowDefinitions.Add($bodyRow)
    $footerRow=New-Object Windows.Controls.RowDefinition;$footerRow.Height=[Windows.GridLength]::Auto;[void]$root.RowDefinitions.Add($footerRow)
    $header=New-Object Windows.Controls.StackPanel;$header.Margin='0,0,0,14'
    $heading=New-Object Windows.Controls.TextBlock;$heading.Text='Configuracoes';$heading.FontSize=22;$heading.FontWeight='SemiBold';[void]$header.Children.Add($heading)
    $subtitle=New-Object Windows.Controls.TextBlock;$subtitle.Text='Biblioteca, controle, Telegram e atualizacoes do TarginoLauncher. Toque num grupo para expandir.';$subtitle.FontSize=12.5;$subtitle.Foreground='#9FC3AB';$subtitle.TextWrapping='Wrap';$subtitle.Margin='0,3,0,0';[void]$header.Children.Add($subtitle)
    [void]$root.Children.Add($header)
    $panel=New-Object Windows.Controls.StackPanel
    foreach($group in $Groups){
        $section=New-Object Windows.Controls.Border;$section.Background='#0F2117';$section.BorderBrush='#1F4630';$section.BorderThickness='1';$section.CornerRadius='12';$section.Margin='0,0,0,10'
        $sectionPanel=New-Object Windows.Controls.StackPanel;$section.Child=$sectionPanel
        $head=New-Object Windows.Controls.Button;$head.Background='Transparent';$head.BorderThickness='0';$head.Padding='14,12';$head.HorizontalContentAlignment='Stretch';$head.Cursor='Hand';$head.Foreground='#EEF6F0'
        $headGrid=New-Object Windows.Controls.Grid
        $iconColumn=New-Object Windows.Controls.ColumnDefinition;$iconColumn.Width=[Windows.GridLength]::new(48);[void]$headGrid.ColumnDefinitions.Add($iconColumn)
        [void]$headGrid.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition))
        $arrowColumn=New-Object Windows.Controls.ColumnDefinition;$arrowColumn.Width=[Windows.GridLength]::new(28);[void]$headGrid.ColumnDefinitions.Add($arrowColumn)
        $iconBox=New-Object Windows.Controls.Border;$iconBox.Width=36;$iconBox.Height=36;$iconBox.CornerRadius='10';$iconBox.Background='#1C3D28';$iconBox.HorizontalAlignment='Left';$iconBox.VerticalAlignment='Center'
        $iconText=New-Object Windows.Controls.TextBlock;$iconText.Text=[string]$group.icon;$iconText.FontSize=17;$iconText.Foreground='#9FE8B4';$iconText.HorizontalAlignment='Center';$iconText.VerticalAlignment='Center';$iconBox.Child=$iconText
        [void]$headGrid.Children.Add($iconBox)
        $headTexts=New-Object Windows.Controls.StackPanel;$headTexts.VerticalAlignment='Center'
        $groupTitle=New-Object Windows.Controls.TextBlock;$groupTitle.Text=[string]$group.title;$groupTitle.FontSize=15.5;$groupTitle.FontWeight='SemiBold';[void]$headTexts.Children.Add($groupTitle)
        if($group.summary){$groupSummary=New-Object Windows.Controls.TextBlock;$groupSummary.Text=[string]$group.summary;$groupSummary.FontSize=11.5;$groupSummary.Foreground='#9FC3AB';$groupSummary.TextWrapping='Wrap';[void]$headTexts.Children.Add($groupSummary)}
        [Windows.Controls.Grid]::SetColumn($headTexts,1);[void]$headGrid.Children.Add($headTexts)
        $arrow=New-Object Windows.Controls.TextBlock;$arrow.Text=[char]0x25B8;$arrow.FontSize=15;$arrow.Foreground='#57D977';$arrow.HorizontalAlignment='Center';$arrow.VerticalAlignment='Center';$arrow.RenderTransformOrigin='0.5,0.5'
        $arrow.RenderTransform=New-Object Windows.Media.RotateTransform 0
        [Windows.Controls.Grid]::SetColumn($arrow,2);[void]$headGrid.Children.Add($arrow)
        $head.Content=$headGrid;[void]$sectionPanel.Children.Add($head)
        $body=New-Object Windows.Controls.StackPanel;$body.Margin='12,2,12,5'
        foreach($item in $group.items){
            $card=New-Object Windows.Controls.Button;$card.Tag=$item.source;$card.IsEnabled=[bool]$item.enabled
            $card.Background='#12271A';$card.BorderBrush='#1F4630';$card.BorderThickness='1';$card.Padding='13,10';$card.Margin='0,0,0,7'
            $card.HorizontalContentAlignment='Stretch';$card.Foreground='#EEF6F0';$card.Cursor='Hand'
            if(-not $item.enabled){$card.Opacity=0.55;$card.Cursor='Arrow'}
            $cardGrid=New-Object Windows.Controls.Grid
            [void]$cardGrid.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition))
            $tailColumn=New-Object Windows.Controls.ColumnDefinition;$tailColumn.Width=[Windows.GridLength]::Auto;[void]$cardGrid.ColumnDefinitions.Add($tailColumn)
            $texts=New-Object Windows.Controls.StackPanel;$texts.VerticalAlignment='Center'
            $label=New-Object Windows.Controls.TextBlock;$label.Text=[string]$item.label;$label.FontSize=14;$label.FontWeight='SemiBold';[void]$texts.Children.Add($label)
            if($item.description){$description=New-Object Windows.Controls.TextBlock;$description.Text=[string]$item.description;$description.FontSize=11.5;$description.Foreground='#9FC3AB';$description.TextWrapping='Wrap';[void]$texts.Children.Add($description)}
            [void]$cardGrid.Children.Add($texts)
            if($null -ne $item.badge -and [string]$item.badge -ne ''){
                $badge=New-Object Windows.Controls.Border;$badge.Background='#1C3D28';$badge.CornerRadius='10';$badge.Padding='10,3';$badge.VerticalAlignment='Center';$badge.Margin='10,0,0,0'
                $badgeText=New-Object Windows.Controls.TextBlock;$badgeText.Text=[string]$item.badge;$badgeText.FontSize=11.5;$badgeText.Foreground='#9FE8B4';$badge.Child=$badgeText
                [Windows.Controls.Grid]::SetColumn($badge,1);[void]$cardGrid.Children.Add($badge)
            }elseif($item.enabled){
                $chevron=New-Object Windows.Controls.TextBlock;$chevron.Text=[char]0x203A;$chevron.FontSize=17;$chevron.Foreground='#57D977';$chevron.VerticalAlignment='Center';$chevron.Margin='10,0,0,0'
                [Windows.Controls.Grid]::SetColumn($chevron,1);[void]$cardGrid.Children.Add($chevron)
            }
            $card.Content=$cardGrid
            $card.Add_Click({param($sender,$e) $state.chosen=$sender.Tag;$dialog.DialogResult=$true}.GetNewClosure())
            [void]$body.Children.Add($card)
        }
        [void]$sectionPanel.Children.Add($body)
        $entry=@{title=[string]$group.title;head=$head;body=$body;arrow=$arrow;expanded=[bool]$group.expanded}
        $body.Visibility=if($entry.expanded){'Visible'}else{'Collapsed'}
        $arrow.RenderTransform.Angle=if($entry.expanded){90}else{0}
        $head.Add_Click({
            $entry.expanded=-not $entry.expanded
            $body.Visibility=if($entry.expanded){'Visible'}else{'Collapsed'}
            $arrow.RenderTransform.Angle=if($entry.expanded){90}else{0}
        }.GetNewClosure())
        $state.groups+=@($entry)
        [void]$panel.Children.Add($section)
    }
    $scroll=New-Object Windows.Controls.ScrollViewer;$scroll.Content=$panel;$scroll.VerticalScrollBarVisibility='Auto';$scroll.HorizontalScrollBarVisibility='Disabled';$scroll.Padding='0,0,4,0'
    [Windows.Controls.Grid]::SetRow($scroll,1);[void]$root.Children.Add($scroll)
    $footer=New-Object Windows.Controls.Grid;$footer.Margin='0,6,0,0';$footer.Height=48
    [void]$footer.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition))
    $backColumn=New-Object Windows.Controls.ColumnDefinition;$backColumn.Width=[Windows.GridLength]::new(180);[void]$footer.ColumnDefinitions.Add($backColumn)
    $back=New-Object Windows.Controls.Button;$back.Content='Voltar';$back.Height=48;$back.Padding='12,0';$back.FontSize=14;$back.Background='#1A2B21';$back.Foreground='#CFE8D6';$back.BorderBrush='#2C5A3E';$back.IsCancel=$true;$back.Add_Click({$dialog.Close()}.GetNewClosure())
    [Windows.Controls.Grid]::SetColumn($back,1);[void]$footer.Children.Add($back)
    [Windows.Controls.Grid]::SetRow($footer,2);[void]$root.Children.Add($footer)
    $dialog.Content=$root
    $dialog.Add_ContentRendered({if($state.groups.Count){[void]$state.groups[0].head.Focus()}}.GetNewClosure())
    if($Verify){return $dialog}
    $result=$dialog.ShowDialog();$source=$state.chosen
    if($result -eq $true -and $source){
        try{$source.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Primitives.ButtonBase]::ClickEvent))}
        catch{Write-LauncherLog 'ui.action' $_.Exception.ToString();[void][Windows.MessageBox]::Show($window,('Nao foi possivel executar a opcao: '+$_.Exception.Message),'TarginoLauncher')}
    }
}
function Show-GameRemovalDialog {
    if(-not $script:Selected){return}
    if($script:ActiveInstall -or $script:DownloadQueue.Count -or ($script:FrontendProcess -and -not $script:FrontendProcess.HasExited)){throw 'Aguarde as operacoes em andamento antes de desinstalar.'}
    $game=$script:Selected;$plan=Get-GameRemovalPlan $game $script:AppRoot
    $dialog=New-Object Windows.Window;$dialog.Title='Desinstalar jogo';$dialog.Owner=$window;$dialog.Width=510;$dialog.SizeToContent='Height';$dialog.WindowStartupLocation='CenterOwner';$dialog.ResizeMode='NoResize'
    Enable-ModalKeyboard $dialog
    $panel=New-Object Windows.Controls.StackPanel;$panel.Margin='24';$dialog.Content=$panel
    $text=New-Object Windows.Controls.TextBlock;$text.Text='Desinstalar '+$game.title+"?`n`nA pasta sera enviada a Lixeira do Windows. O jogo continuara no catalogo para baixar novamente. Esvazie a Lixeira manualmente se quiser liberar o espaco.`n`nSomente esta pasta sera removida:`n"+$plan.root;$text.TextWrapping='Wrap';[void]$panel.Children.Add($text)
    $preserve=New-Object Windows.Controls.CheckBox;$preserve.Content='Salvar backup dos saves e configuracoes reconhecidos';$preserve.IsChecked=$true;$preserve.Margin='0,20,0,8';[void]$panel.Children.Add($preserve)
    $notice=New-Object Windows.Controls.TextBlock;$notice.Text='Saves fora da pasta do jogo nao sao tocados. Nem todos os formatos podem ser identificados.';$notice.TextWrapping='Wrap';$notice.Margin='0,0,0,16';[void]$panel.Children.Add($notice)
    $cancel=New-Object Windows.Controls.Button;$cancel.Content='Cancelar';$cancel.IsCancel=$true;$cancel.Padding='12,8';$cancel.Margin='0,0,0,8';$cancel.Add_Click({$dialog.Close()}.GetNewClosure());[void]$panel.Children.Add($cancel)
    $yes=New-Object Windows.Controls.Button;$yes.Content='Confirmar desinstalacao';$yes.Padding='12,8';$yes.Add_Click({$dialog.DialogResult=$true}.GetNewClosure());[void]$panel.Children.Add($yes)
    $dialog.Add_ContentRendered({[void]$cancel.Focus()}.GetNewClosure())
    if($dialog.ShowDialog() -ne $true){return}
    try{
        $window.Cursor=[Windows.Input.Cursors]::Wait
        $result=Remove-ManagedGame $game $script:AppRoot ([bool]$preserve.IsChecked)
        Load-Catalog
        $message='Jogo enviado a Lixeira. Pode ser baixado novamente.'
        if($result.saveBackup){$message+="`nBackup dos saves/configuracoes: "+$result.saveBackup}
        [void][Windows.MessageBox]::Show($window,$message,'Desinstalacao concluida')
    }finally{$window.Cursor=$null}
}
$script:UninstallGameButton=New-Object Windows.Controls.Button
$UninstallGameButton.Add_Click({try{Show-GameRemovalDialog}catch{[void][Windows.MessageBox]::Show($window,$_.Exception.Message,'Desinstalar jogo')}})
$script:GameOptionsButton=New-Object Windows.Controls.Button;$GameOptionsButton.Content='Opcoes do jogo';$GameOptionsButton.FontSize=15
[void]$Play.Parent.Children.Add($GameOptionsButton)
# Acoes principais fixas: nao ficam escondidas abaixo da sinopse.
$primaryActions=$Play.Parent;[void]$primaryActions.Parent.Children.Remove($primaryActions)
$primaryActions.Margin='0,12,0,0'
foreach($control in @($Play,$GameOptionsButton,$cancelButton)){$control.FontSize=14;$control.Padding='12,9'}
$detailBorder.Child=$null
$detailDock=New-Object Windows.Controls.DockPanel
[Windows.Controls.DockPanel]::SetDock($primaryActions,'Bottom');[void]$detailDock.Children.Add($primaryActions);[void]$detailDock.Children.Add($detailScroll);$detailBorder.Child=$detailDock
$GameOptionsButton.Add_Click({
    if(-not $script:Selected){return}
    $installed=[IO.File]::Exists((Resolve-CatalogPath (Get-GameRoot $script:Selected) $script:Selected.executable))
    $canRemove=$false;try{[void](Get-GameRemovalPlan $script:Selected $script:AppRoot);$canRemove=$true}catch{}
    Show-LauncherActionList $script:Selected.title @(
        @{label='Ficha do jogo';source=$Details;enabled=$true},
        @{label='Atualizar jogo';source=$UpdateButton;enabled=$installed},
        @{label='Renderizador';source=$GraphicsButton;enabled=$GraphicsButton.IsEnabled},
        @{label='Editar jogo adicional';source=$editButton;enabled=[bool]$script:Selected.PSObject.Properties['libraryRoot']},
        @{label=$(if($canRemove){'Desinstalar jogo'}else{'Desinstalar (somente baixados aqui)'});source=$UninstallGameButton;enabled=$canRemove}
    )
})
# Os controles originais permanecem como destinos dos atalhos e eventos.
foreach($control in @($Details,$UpdateButton,$GraphicsButton,$editButton)){
    if($control.Parent -is [Windows.Controls.Panel]){[void]$control.Parent.Children.Remove($control)}
    $control.Visibility='Collapsed'
}
$Games.Add_SelectionChanged({foreach($control in @($Details,$UpdateButton,$GraphicsButton,$editButton)){$control.Visibility='Collapsed'};$GameOptionsButton.IsEnabled=($null -ne $script:Selected)})
$GraphicsInfo.Visibility='Collapsed'
$headerActions=$Reload.Parent;$Reload.Visibility='Collapsed';$connectButton.Visibility='Collapsed';$ChooseRoot.Content='Biblioteca'
$settings=New-Object Windows.Controls.Button;$settings.Content='Configuracoes';$settings.Height=40;$settings.MinWidth=130;$settings.Padding='14,0';$settings.Margin='0';[void]$headerActions.Children.Add($settings)
$script:ControllerSettingsSource=New-Object Windows.Controls.Button;$ControllerSettingsSource.Add_Click({Show-ControlSettings})
$script:InstalledUpdatesSource=New-Object Windows.Controls.Button;$InstalledUpdatesSource.Add_Click({Show-InstalledGamesUpdate})
$script:AboutButton=New-Object Windows.Controls.Button;$AboutButton.Content='Sobre';$AboutButton.Add_Click({Show-LauncherAbout})
$script:CopyErrorButton=New-Object Windows.Controls.Button;$CopyErrorButton.Add_Click({try{[Windows.Clipboard]::SetText([string]$Status.Text);[void][Windows.MessageBox]::Show('Mensagem copiada para a area de transferencia.','TarginoLauncher')}catch{}})
$script:QueueButton=New-Object Windows.Controls.Button;$QueueButton.Add_Click({Show-DownloadQueue})
$settings.Add_Click({
    $gameCount=@($script:Catalog).Count
    $centralVersion=''
    if($script:BaseLatestResult -and $script:BaseLatestRoot -eq $script:GamesRoot -and $script:BaseLatestResult.version){$centralVersion='Central v'+$script:BaseLatestResult.version}
    $launcherVersion=''
    $versionFile=Join-Path $script:AppRoot 'versao.json'
    if(Test-Path -LiteralPath $versionFile){try{$launcherVersion=[string](Read-CentralJson $versionFile).version}catch{}}
    $librarySummary=if($gameCount -gt 0){([string]$gameCount+' jogos')}elseif($script:GamesRoot){'Catalogo vazio'}else{'Nenhuma biblioteca conectada'}
    if($centralVersion){$librarySummary+=' - '+$centralVersion}
    $updatesSummary=@()
    if($launcherVersion){$updatesSummary+=@('Launcher '+$launcherVersion)}
    if($centralVersion){$updatesSummary+=@($centralVersion)}
    $telegramConnected=Test-Path -LiteralPath (Join-Path $script:AppRoot 'Dados\Telegram\session.json')
    $updateCandidates=@(Get-InstalledUpdateCandidates).Count
    $queueWaiting=$script:DownloadQueue.Count
    $queueTotal=$queueWaiting+$(if($script:ActiveInstall){1}else{0})
    $queueSummary=if($queueTotal -gt 0){([string]$queueTotal+' na fila - '+$queueWaiting+' aguardando')}else{'Fila vazia'}
    $cancelEnabled=([bool]$script:FrontendProcess -and -not $script:FrontendProcess.HasExited)
    $baseUpdateEnabled=([bool]$script:BaseLatestResult -and $script:BaseLatestResult.state -eq 'changed' -and $script:BaseLatestRoot -eq $script:GamesRoot)
    $baseUpdateDescription=if($baseUpdateEnabled){'Nova versao do Central disponivel'}elseif($script:BaseLatestResult -and $script:BaseLatestRoot -eq $script:GamesRoot){'Pacote confere com o ultimo aplicado'}else{'Verifique a Central original primeiro'}
    Show-LauncherSettings @(
        @{title='Biblioteca';icon=[char]0x25A6;summary=$librarySummary;expanded=$true;items=@(
            @{label='Escolher biblioteca';description=$(if($script:GamesRoot){[string]$script:GamesRoot}else{'Pasta da Central Arquivista'});source=$ChooseRoot;enabled=$true},
            @{label='Recarregar catalogo';description=$(if($gameCount -gt 0){([string]$gameCount+' jogos na ultima leitura')}else{'Ler o catalogo novamente'});source=$Reload;enabled=$true},
            @{label='Adicionar jogo';description='Cadastrar um recompilado manualmente';source=$homeAdd;enabled=$true}
        )},
        @{title='Controle e Telegram';icon=[char]0x25CE;summary=$(if($telegramConnected){'Telegram conectado'}else{'Botoes do launcher - downloads pelo tdl'});expanded=$false;items=@(
            @{label='Configurar controle';description='Botoes do launcher';source=$ControllerSettingsSource;enabled=$true},
            @{label='Conectar Telegram';description=$(if($telegramConnected){'Conta conectada neste PC'}else{'Downloads pelo tdl'});source=$connectButton;enabled=$true}
        )},
        @{title='Atualizacoes';icon=[char]0x21BB;summary=($updatesSummary -join ' - ');expanded=$false;items=@(
            @{label='Verificar / atualizar launcher';description=$(if($launcherVersion){'Versao atual '+$launcherVersion}else{'Consultar a versao mais recente'});source=$FrontendButton;enabled=$FrontendButton.IsEnabled},
            @{label='Cancelar atualizacao do launcher';description=$(if($cancelEnabled){'Interromper a atualizacao em andamento'}else{'Nenhuma atualizacao em andamento'});source=$CancelFrontendButton;enabled=$cancelEnabled},
            @{label='Verificar Central original';description=$(if($centralVersion){$centralVersion}else{'Consultar a versao da base'});source=$baseCheckButton;enabled=$baseCheckButton.IsEnabled},
            @{label='Atualizar Central original (oficial)';description=$baseUpdateDescription;source=$OfficialBaseUpdateButton;enabled=$baseUpdateEnabled},
            @{label='Atualizar jogos instalados';description=$(if($updateCandidates -gt 0){'Versoes novas disponiveis'}else{'Nenhum jogo com versao nova'});badge=[string]$updateCandidates;source=$InstalledUpdatesSource;enabled=($updateCandidates -gt 0)}
        )},
        @{title='Downloads e suporte';icon=[char]0x2B07;summary=$queueSummary;expanded=$false;items=@(
            @{label='Fila de downloads';description=([string]($queueTotal-$queueWaiting)+' baixando - '+$queueWaiting+' aguardando');source=$QueueButton;enabled=($queueWaiting -gt 0)},
            @{label='Copiar ultima mensagem / erro';description=$(if([string]::IsNullOrWhiteSpace($Status.Text)){'Nenhuma mensagem no momento'}else{'Para pedir ajuda'});source=$CopyErrorButton;enabled=(-not [string]::IsNullOrWhiteSpace($Status.Text))},
            @{label='Sobre';description='Versao, creditos e links do projeto';source=$AboutButton;enabled=$true}
        )}
    )
})
foreach($child in $PlatformHome.Children){if($child -is [Windows.Controls.Button]){$child.Visibility='Collapsed'}}
$addButton.Visibility='Collapsed'
$baseCheckButton.Visibility='Collapsed';$FrontendButton.Visibility='Collapsed'
$baseUpdateBar.Visibility='Collapsed';$frontendBar.Visibility='Collapsed'
$script:CompactUpdateText=New-Object Windows.Controls.TextBlock;$CompactUpdateText.Margin='22,6';$CompactUpdateText.Foreground='#BDCEBF';$CompactUpdateText.FontSize=12;$CompactUpdateText.TextWrapping='Wrap'
$headerRoot=$window.FindName('ClockTime');while($headerRoot.Parent -ne $window.Content){$headerRoot=$headerRoot.Parent}
$afterHeader=$window.Content.Children.IndexOf($headerRoot)+1
[Windows.Controls.DockPanel]::SetDock($CompactUpdateText,'Top');$window.Content.Children.Insert($afterHeader,$CompactUpdateText)
$script:CompactProgress=New-Object Windows.Controls.ProgressBar;$CompactProgress.Height=6;$CompactProgress.Margin='22,0,22,4';$CompactProgress.Visibility='Collapsed'
[Windows.Controls.DockPanel]::SetDock($CompactProgress,'Top');$window.Content.Children.Insert(($afterHeader+1),$CompactProgress)
$cleanTimer=New-Object Windows.Threading.DispatcherTimer;$cleanTimer.Interval=[TimeSpan]::FromMilliseconds(350)
function Update-CompactStatus {
    $text=$FrontendText.Text
    if($script:BaseCheck){$text='Consultando atualizacao do Central original...'}
    elseif($script:BaseLatestResult -and $script:BaseLatestRoot -eq $script:GamesRoot){$text='Central v'+$script:BaseLatestResult.version+': '+$script:BaseLatestResult.message+' | '+$FrontendText.Text}
    if($script:OfficialBaseUpdate){$text='Atualizacao do Central original em andamento; acompanhe a janela oficial.'}
    elseif($script:BaseLatestResult -and $script:BaseLatestRoot -eq $script:GamesRoot -and $script:BaseLatestResult.state -eq 'changed'){$text='Atualizacao do Central disponivel — Configuracoes > Atualizar Central original (oficial)'}
    if($script:FrontendPending){$text+=' — Configuracoes > Verificar / atualizar launcher'}
    $CompactUpdateText.Text=$text;$CompactUpdateText.ToolTip=$BaseUpdateText.Text
    $CompactProgress.Visibility=$FrontendProgress.Visibility;$CompactProgress.IsIndeterminate=$FrontendProgress.IsIndeterminate;$CompactProgress.Value=$FrontendProgress.Value
    foreach($control in @($GraphicsButton,$editButton,$UpdateButton)){$control.Visibility='Collapsed'}
    Update-LauncherFooter
}
$cleanTimer.Add_Tick({Update-CompactStatus})
$cleanTimer.Start();$window.Add_Closed({$cleanTimer.Stop()})
$iconPath=Join-Path $script:AppRoot 'Recursos\TarginoLauncher.ico'
$headerLogoPath=Join-Path $script:AppRoot 'Recursos\logo-targinolauncher.png'
if((Test-Path -LiteralPath $iconPath) -or (Test-Path -LiteralPath $headerLogoPath)){
    if(Test-Path -LiteralPath $iconPath){$window.Icon=[Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconPath)}
    $brand=$window.FindName('ClockTime');while($brand.Parent -ne $window.Content){$brand=$brand.Parent}
    $brandGrid=$brand.Child;$brandText=$brandGrid.Children[0]
    [void]$brandGrid.Children.Remove($brandText)
    $brandRow=New-Object Windows.Controls.StackPanel;$brandRow.Orientation='Horizontal';$brandRow.VerticalAlignment='Center'
    $logoPath=Join-Path $script:AppRoot 'Recursos\logo-targinolauncher.png'
    if(Test-Path -LiteralPath $logoPath){
        $brandLogo=New-Object Windows.Controls.Image;$brandLogo.Source=[Windows.Media.Imaging.BitmapFrame]::Create([Uri]$logoPath);$brandLogo.Height=70;$brandLogo.Stretch='Uniform';$brandLogo.VerticalAlignment='Center'
        [Windows.Media.RenderOptions]::SetBitmapScalingMode($brandLogo,[Windows.Media.BitmapScalingMode]::HighQuality)
        [void]$brandRow.Children.Add($brandLogo)
    }else{
        $brandFrames=[Windows.Media.Imaging.BitmapDecoder]::Create([Uri]$iconPath,[Windows.Media.Imaging.BitmapCreateOptions]::PreservePixelFormat,[Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
        $brandAvatar=New-Object Windows.Controls.Image;$brandAvatar.Source=($brandFrames.Frames|Sort-Object PixelWidth -Descending|Select-Object -First 1);$brandAvatar.Width=62;$brandAvatar.Height=62;$brandAvatar.Stretch='Uniform';$brandAvatar.Margin='0,0,14,0'
        [void]$brandRow.Children.Add($brandAvatar);[void]$brandRow.Children.Add($brandText)
    }
    [void]$brandGrid.Children.Add($brandRow)
}
$InputHint.Visibility='Collapsed'
$footer=New-Object Windows.Controls.Border;$footer.Background='#172520';$footer.BorderBrush='#526258';$footer.BorderThickness='0,1,0,0';$footer.Padding='20,10'
[Windows.Controls.DockPanel]::SetDock($footer,'Bottom');$window.Content.Children.Insert(0,$footer)
$footerGrid=New-Object Windows.Controls.Grid
$column=New-Object Windows.Controls.ColumnDefinition;$column.Width=[Windows.GridLength]::new(1,[Windows.GridUnitType]::Star);[void]$footerGrid.ColumnDefinitions.Add($column)
$column=New-Object Windows.Controls.ColumnDefinition;$column.Width=[Windows.GridLength]::Auto;[void]$footerGrid.ColumnDefinitions.Add($column)
$footer.Child=$footerGrid
$footerKeys=New-Object Windows.Controls.WrapPanel;$footerKeys.VerticalAlignment='Center';[void]$footerGrid.Children.Add($footerKeys)
foreach($pair in @(@('Setas','Navegar'),@('Enter / A','Confirmar'),@('Esc / B','Voltar'),@('D / X','Detalhes'),@('F','Buscar'),@('F11','Tela cheia'))){
    $group=New-Object Windows.Controls.StackPanel;$group.Orientation='Horizontal';$group.Margin='0,3,16,3'
    $badge=New-Object Windows.Controls.Border;$badge.Background='#33463C';$badge.CornerRadius='4';$badge.Padding='7,4';$badge.Margin='0,0,6,0'
    $label=New-Object Windows.Controls.TextBlock;$label.Text=$pair[0];$label.FontWeight='SemiBold';$label.Foreground='White';$label.FontSize=12;$badge.Child=$label
    [void]$group.Children.Add($badge)
    $label=New-Object Windows.Controls.TextBlock;$label.Text=$pair[1];$label.Foreground='#CAD7CE';$label.VerticalAlignment='Center';$label.FontSize=12;[void]$group.Children.Add($label);[void]$footerKeys.Children.Add($group)
}
$script:FooterController=New-Object Windows.Controls.Button;$FooterController.Background='Transparent';$FooterController.Padding='8,6';$FooterController.Margin='12,0,0,0';$FooterController.FontSize=13;$FooterController.VerticalAlignment='Center';[Windows.Controls.Grid]::SetColumn($FooterController,1);[void]$footerGrid.Children.Add($FooterController)
$FooterController.Add_Click({Show-ControlSettings})
function Update-LauncherFooter {
    $pad=[CentralInput.Native]::Poll()
    if($pad.Device){
        $style=Get-ControllerVisualStyle $pad
        $label=switch($style){Xbox{'Xbox / XInput'}Sony{'Sony'}PS2{'PS2'}SNES{'SNES'}MegaDrive{'Mega Drive'}default{'Generico'}}
        $FooterController.Content='Controle conectado  |  '+$label
        $FooterController.Foreground='#94DE92'
        $FooterController.ToolTip=$pad.Device+"`nClique para configurar e testar os botoes."
    }else{
        $FooterController.Content='Controle desconectado';$FooterController.Foreground='#B4BDB8';$FooterController.ToolTip='Clique para configurar o controle. O teclado continua disponivel.'
    }
}
Update-LauncherFooter
