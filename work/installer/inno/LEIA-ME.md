# Instalador Inno Setup — TarginoLauncher

Mesmo procedimento do TarginoRetroStation: embalagem profissional sem
trocar o programa por dentro. O instalador atual (`Setup.cs` + Bootstrap)
continua existindo como reserva até este passar no checklist abaixo, no
PC do autor. Nenhuma release sai só por causa deste instalador.

## Como gerar

1. Instale o Inno Setup 6: https://jrsoftware.org/isdl.php
2. Tenha os recursos de distribuição em `work/distribution-assets`
   (extraídos do `Fontes.zip` da release, como no build atual) e a chave
   pública em `work/src/UpdatePublicKey.xml`.
3. Na raiz do projeto, rode no PowerShell:
   `powershell -ExecutionPolicy Bypass -File work\installer\inno\Build-InnoSetup.ps1`
4. Sai em `outputs\TarginoLauncher-Recompilados-<versao>-SetupInno.exe`.

O build reaproveita o payload do `Build-Distribution.ps1` (`-PayloadOnly`),
decodifica a logo nova de `work/distribution-assets/logo-targinolauncher.png.b64`
(o repositório só aceita texto; o PNG de verdade nasce no build), gera o
ícone do setup e a arte do assistente (fundo branco, logo centralizada) e
refaz `file-hashes.txt` depois de trocar o ícone instalado pela logo nova.

## O que ele faz

- Assistente em português (inglês como alternativa), sem pedir administrador.
- Página de Termo de Uso (`TermoDeUso.txt`) para aceitar antes de continuar;
  o mesmo termo é instalado como `TERMO-DE-USO.txt`.
- Mesma pasta padrão do instalador atual
  (`%LOCALAPPDATA%\Programs\TarginoLauncher-Recompilados`), aceita outra
  pasta, mas recusa pasta dentro da instalação do Central Arquivista
  original e pasta com arquivos de outra coisa. A pasta escolhida é
  exatamente a pasta de instalação (`AppendDefaultDirName=no`): para
  atualizar, escolha a pasta da instalação atual e ele instala por cima,
  sem criar subpasta.
- Logo nova no assistente, no ícone do setup, nos atalhos e no cabeçalho
  do launcher (`Recursos\logo-targinolauncher.png`, com retorno ao avatar
  antigo se o arquivo não existir).
- Atalho opcional na Área de Trabalho, atalho no Menu Iniciar e
  `Abrir Launcher` na pasta; página final com opção de abrir o launcher.
- Desinstalador nas Configurações do Windows, com **registro único**:
  instalar ou desinstalar por qualquer um dos instaladores limpa a
  entrada do outro quando ela aponta para a mesma pasta (sem entrada
  duplicada nem órfã). A atualização automática continua pelo pacote
  `-Setup.exe` do instalador atual; este Inno é instalador extra.
- As proteções de pasta (dentro do Central Arquivista, pasta de outro
  programa, manifesto de outro produto, links/junctions, pasta do
  sistema, launcher aberto) valem também na instalação silenciosa
  (`/SILENT /DIR=...`), não só na tela de escolha de pasta.
- **Preserva dados de quem já usa:** `Dados`, `Biblioteca`, `Cache`,
  `Capas` e `BackupsFrontend` não são sobrescritos na instalação por cima
  nem apagados na desinstalação. Desinstalar remove o programa e os
  atalhos e deixa dados e jogos na pasta — junto com o
  `frontend.manifest`, para reinstalar na mesma pasta voltar com os
  dados (pasta só com as pastas de dados também é aceita).

## Checklist de teste no PC do autor (antes de qualquer release)

- [ ] Gerar o SetupInno e conferir nome/versão do arquivo gerado.
- [ ] Instalar numa pasta de teste vazia, sem administrador: termo de uso
      aparece, logo no assistente, atalhos criados, página final abre o
      launcher e o cabeçalho mostra a logo nova.
- [ ] Tentar pasta dentro do Central Arquivista original: precisa recusar.
- [ ] Tentar pasta com arquivos de outra coisa: precisa recusar.
- [ ] Instalar por cima da instalação atual (com backup antes), escolhendo
      a pasta dela no assistente: instala naquela pasta mesmo, sem criar
      subpasta `TarginoLauncher-Recompilados`; dados, biblioteca, capas e
      configurações continuam iguais e o launcher abre com os 623 jogos.
- [ ] Ciclo completo numa pasta de teste descartável (nunca na pasta
      real): instalar → desinstalar pelo Windows → conferir que
      **nenhuma** entrada do TarginoLauncher sobrou nas Configurações
      apontando para a pasta de teste → `Dados`, `Biblioteca`, `Capas`,
      `Cache` e `frontend.manifest` continuam na pasta → reinstalar na
      **mesma** pasta: aceita sem recusar e volta com os dados.
- [ ] Instalação silenciosa em pasta proibida
      (`SetupInno.exe /SILENT /DIR=<pasta dentro do Central Arquivista>`
      e numa pasta com arquivos de outra coisa): precisa recusar sem
      copiar nada.
- [ ] Com o launcher aberto a partir da pasta de teste, tentar instalar
      por cima dela: precisa recusar pedindo para fechar o launcher.
- [ ] Instalar por cima da instalação real (feita pelo instalador
      antigo): no Windows sobra **uma** entrada só do TarginoLauncher,
      apontando para a pasta real.
- [ ] Conferir o aviso do SmartScreen/antivírus e anotar o comportamento
      (instalador sem assinatura digital de editor, como o atual).
