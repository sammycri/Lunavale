# Controle por sequências do benchmark de Stardew Valley

O adaptador 1.1.0 é para Stardew Valley 1.6.15 com SMAPI 4.5.2. A partida de teste fica no perfil isolado criado para o comparativo. O adaptador encaminha botões pela API do SMAPI na atualização do jogo. Os comandos chegam por um canal local restrito à conta do processo. O cliente de linha de comando envia a sequência sem tomar o foco da janela. [Diário do comparativo](../../docs/evidence/e7_comparativo_stardew/rodada-10-dias.md)

## Compilar sem abrir o jogo

Aponte para a pasta da cópia que contém `StardewModdingAPI.dll` e use um SDK .NET 6. O comando abaixo grava a DLL e o manifesto numa pasta de preparação. As referências do jogo não entram no resultado.

```powershell
dotnet build tools/stardew_benchmark/Adapter/LunavalePlaytestInput.csproj -c Release "-p:GameDir=$copia" -o "$preparo/mod"
dotnet run --project tools/stardew_benchmark/Checks/Checks.csproj -c Release
```

A validação usa um simulador local da fila e do canal. O carregamento da 1.1.0 e a cadência dos ataques no Stardew ainda precisam de um teste em jogo depois da liberação da sessão. A 1.0.0 já instalada na cópia conserva o painel por clique.

## Tela privada no WSL 2

O adaptador Windows depende do foco, e o perfil de teste está ajustado para pausar quando o perde. Para testar em paralelo ao uso normal do computador, uma sonda no Ubuntu do WSL 2 abriu uma tela Xvfb de 960 × 540 em um ambiente com sockets e rede próprios. A sonda desenhou um fundo e consultou a tela sem abrir uma janela no Windows. Os binários do servidor foram extraídos em uma pasta temporária. A sonda foi encerrada após a verificação.

Após a liberação de Sammy, Stardew Valley 1.6.15 carregou nessa tela com o SMAPI 4.5.2 para Linux e o adaptador 1.1.0. O teste usou a mesma DLL gerenciada do jogo, a cópia dos arquivos de conteúdo e um runtime .NET 6 Linux. A lista mostrou só a partida Ensaio. O cliente no WSL enviou 36 atualizações de caminhada, oito neutras e o comando de mochila. Luna andou aproximadamente 190 px, ficou parada nas oito atualizações neutras e abriu o menu. A aplicação e a captura ficaram no ambiente virtual. O jogo rodou com prioridade reduzida e dois threads do renderizador por software. A mesma base registrou acertos, arcos no vazio, recuo e abate em combate, chegou ao save do dia 10 e encerrou pelo menu do jogo. [Diário e evidência](../../docs/evidence/e7_comparativo_stardew/rodada-10-dias.md)

O cliente Linux oferece `status PID`, `request PID` com a sequência JSON na entrada padrão, `capture CAMINHO.png` e `stream DIRETÓRIO --fps 10 --seconds 6`. O último salva quadros e tempos monotônicos para comparar o golpe com a reação do inimigo. Use o PID Linux da bancada e caminhos dentro de `/var/tmp/lunavale-stardew-bench`. O script de entrada verifica o isolamento antes de acessar o display. [Cliente Linux](wsl/private_x11.py) · [Entrada no ambiente privado](wsl/enter-wsl-private.sh)

## Operar depois da liberação da sessão

Em uma sessão iniciada com a 1.1.0, use o PID da cópia isolada. Consulte primeiro a localização e o menu para preencher os campos esperados. Localização, menu e estado de cena são conferidos antes de aceitar o comando.

```powershell
$entrada = './tools/stardew_benchmark/Send-Input.ps1'
& $entrada -GameProcessId $jogo
& $entrada -GameProcessId $jogo -Operation run -SequencePath $arquivo -Wait
& $entrada -GameProcessId $jogo -Operation cancel -SequenceId $sequencia
```

Este exemplo serve para conferir movimento simultâneo e duas pressões separadas. O intervalo é o da sonda inicial, a ser calibrado na partida.

```json
{
  "expectedLocation": "Farm",
  "expectedMenu": "",
  "steps": [
    { "keys": ["W", "D"], "ticks": 30 },
    { "keys": [], "ticks": 2 },
    { "keys": ["C"], "ticks": 1 },
    { "keys": [], "ticks": 24 },
    { "keys": ["C"], "ticks": 1 },
    { "keys": ["S"], "ticks": 15 }
  ]
}
```

Cada etapa mantém até quatro botões durante seu número de atualizações. Um intervalo vazio solta os botões antes de uma nova ação. Uma sequência aceita até 32 etapas e 1.200 atualizações, com prazo de 25 segundos. A fila para ao perder o foco, mudar de local, entrar ou sair de um menu ou trocar de dia. Use `F8` para liberar a fila no jogo. O cliente também aceita cancelamento pelo ID da sequência.

Ao terminar, o recibo traz o motivo da parada, as atualizações executadas e a posição, hora, vida e energia do jogador no início, no fim e depois de cada etapa completa. Use trechos longos para travessia e trechos curtos para aproximação, golpe e recuo. Para avaliar a reação de um inimigo, confronte o recibo com a gravação da luta. A fila reproduz as decisões do operador, enquanto colisões, calendário e combate pertencem à simulação original.
