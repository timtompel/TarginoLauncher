function Resolve-BaseProgram([string]$Root){
    # Formato atual da base: programa oficial e o executavel na raiz.
    $exePath=Join-Path $Root 'Central Arquivista.exe'
    if([IO.File]::Exists($exePath)){
        $version='nao identificada'
        try{
            $info=[Diagnostics.FileVersionInfo]::GetVersionInfo($exePath)
            foreach($candidate in @($info.ProductVersion,$info.FileVersion)){
                if(-not [string]::IsNullOrWhiteSpace([string]$candidate)){$version=([string]$candidate).Trim();break}
            }
        }catch{}
        return [pscustomobject]@{kind='exe';path=$exePath;version=$version}
    }
    # Formato antigo: script dentro de Arquivismo, versao declarada em $AppVer.
    $scriptPath=Join-Path $Root 'Arquivismo\Launcher.ps1'
    if([IO.File]::Exists($scriptPath)){
        $source=[IO.File]::ReadAllText($scriptPath)
        $versionMatch=[regex]::Match($source,'(?m)^\s*\$AppVer\s*=\s*[''"]([^''"]+)[''"]')
        $version=if($versionMatch.Success){$versionMatch.Groups[1].Value}else{'nao identificada'}
        return [pscustomobject]@{kind='script';path=$scriptPath;version=$version}
    }
    throw 'Instalacao base nao encontrada.'
}
function Get-BaseUpdateContext([string]$Root){
    $program=Resolve-BaseProgram $Root
    $version=$program.version
    $layout=Read-CentralJson (Join-Path $Root 'Arquivismo\Dados\layout.json')
    $url=if($layout.PSObject.Properties['UpdUrl']){[string]$layout.UpdUrl}else{''}
    $marker=''
    $state=Join-Path $Root 'Arquivismo\Dados\atualizacao.json'
    if([IO.File]::Exists($state)){$saved=Read-CentralJson $state;if($saved.PSObject.Properties['ETag']){$marker=[string]$saved.ETag}}
    [pscustomobject]@{version=$version;url=$url;marker=$marker;programKind=$program.kind;programPath=$program.path}
}
function Compare-BasePackage([string]$Installed,[string]$Remote){
    if([string]::IsNullOrWhiteSpace($Installed) -or [string]::IsNullOrWhiteSpace($Remote)){return 'unknown'}
    if($Installed -ceq $Remote){return 'current'}
    return 'changed'
}
