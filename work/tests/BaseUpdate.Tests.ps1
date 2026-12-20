$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot '..\src\Catalog.ps1')
. (Join-Path $PSScriptRoot '..\src\BaseUpdate.ps1')
if((Compare-BasePackage '"abc"' '"abc"') -ne 'current'){throw 'Igualdade falhou'}
if((Compare-BasePackage '"abc"' '"def"') -ne 'changed'){throw 'Mudanca falhou'}
if((Compare-BasePackage '' '"def"') -ne 'unknown'){throw 'Sem registro nao pode afirmar atualizacao'}
if((Compare-BasePackage '"abc"' '') -ne 'unknown'){throw 'Sem identificador remoto nao pode afirmar atualizacao'}
Write-Output 'PASS: pacote igual, pacote alterado e identificadores ausentes.'
# Fixtures sinteticas da base: formato atual (.exe), antigo (Launcher.ps1), ambos e nenhum.
function New-BaseFixture([bool]$ComExe,[bool]$ComScript){
    $root=Join-Path ([IO.Path]::GetTempPath()) ('targino-base-'+[Guid]::NewGuid().ToString('N'))
    $dados=Join-Path $root 'Arquivismo\Dados'
    [void][IO.Directory]::CreateDirectory($dados)
    [IO.File]::WriteAllText((Join-Path $dados 'layout.json'),'{"UpdUrl":"https://exemplo.invalid/pacote.zip"}')
    [IO.File]::WriteAllText((Join-Path $dados 'atualizacao.json'),'{"ETag":"\"abc\""}')
    if($ComExe){[IO.File]::WriteAllBytes((Join-Path $root 'Central Arquivista.exe'),[byte[]]@(0x4D,0x5A))}
    if($ComScript){[IO.File]::WriteAllText((Join-Path $root 'Arquivismo\Launcher.ps1'),"`$AppVer = '9.9.9'")}
    return $root
}
$fixtures=@()
try{
    $soExe=New-BaseFixture $true $false;$fixtures+=$soExe
    $ctx=Get-BaseUpdateContext $soExe
    if($ctx.programKind -ne 'exe' -or $ctx.programPath -ne (Join-Path $soExe 'Central Arquivista.exe')){throw 'Base so com .exe nao foi aceita'}
    if([string]::IsNullOrWhiteSpace($ctx.version)){throw 'Versao do .exe nao pode vir vazia (fallback esperado)'}
    if($ctx.url -ne 'https://exemplo.invalid/pacote.zip' -or $ctx.marker -ne '"abc"'){throw 'URL/marcador da base .exe incorretos'}

    $soScript=New-BaseFixture $false $true;$fixtures+=$soScript
    $ctx=Get-BaseUpdateContext $soScript
    if($ctx.programKind -ne 'script' -or $ctx.version -ne '9.9.9'){throw 'Base antiga com Launcher.ps1 quebrou'}

    $ambos=New-BaseFixture $true $true;$fixtures+=$ambos
    $ctx=Get-BaseUpdateContext $ambos
    if($ctx.programKind -ne 'exe'){throw 'Com .exe e Launcher.ps1, o formato atual (.exe) deve vencer'}

    $nenhum=New-BaseFixture $false $false;$fixtures+=$nenhum
    $lancou=$false
    try{[void](Get-BaseUpdateContext $nenhum)}catch{if($_.Exception.Message -eq 'Instalacao base nao encontrada.'){$lancou=$true}}
    if(-not $lancou){throw 'Base sem programa oficial deve continuar dando erro claro'}
}finally{
    foreach($fixture in $fixtures){if(Test-Path -LiteralPath $fixture){Remove-Item -LiteralPath $fixture -Recurse -Force}}
}
Write-Output 'PASS: base .exe, base Launcher.ps1, preferencia pelo .exe e base ausente.'
