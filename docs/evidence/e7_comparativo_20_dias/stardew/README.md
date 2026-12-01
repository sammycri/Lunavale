# Stardew Valley · Rodada privada de vinte dias

A bancada usa Stardew Valley 1.6.15 com SMAPI 4.5.2 e o adaptador de entrada 1.1.0. A tela Xvfb de 1280 × 720 roda no Ubuntu do WSL, com namespaces próprios de montagem e rede. Cada sessão tem cópias, progresso, canal de comandos e registros próprios. O ensaio utilizou uma cópia do save fictício da rodada anterior. A Fazenda Rosa começou em um perfil vazio e o diário registra os dias efetivamente jogados. [Lançador isolado](sessao-privada.sh) · [Ferramenta de referência](../../../../tools/stardew_benchmark/README.md) · [Comparativo anterior](../../e7_comparativo_stardew/rodada-10-dias.md) · [Diário da Fazenda Rosa](diario.md)

## Resultado da rodada

Lina jogou os dias 1 a 20 da primavera na Fazenda Rosa. A rodada terminou às 6h da manhã 21 do ano 1, com 458 ouros e profundidade máxima 3 na mina. O sono nativo encerrou cada dia. A auditoria conferiu os dois arquivos do save e reuniu 1.283 sequências e 124.823 atualizações de jogo. As capturas registram pesca concluída no lago, pesca sem captura, venda, compra, abate, recuo, derrota, socorro, cultivo e a mudança na leitura do Centro Comunitário após o encontro com o Mago. [Diário](diario.md) · [Manhã final](capturas/D21-manha.png) · [Mochila e calendário](capturas/D21-mochila.png) · [Pacote de recibos](recibos-nativos.zip)

A amostra chegou ao terceiro piso da mina e viu o elevador ainda indisponível. O episódio com o lodo registrou recuo e retorno entre rochas, mas não isolou a colisão junto à parede. A ponte da praia permaneceu fechada e seu requisito ficou documentado. A operação remota mede o jogo e o adaptador de entrada. Observação de tempo de reação humano, áudio e outras estações requer amostras próprias.

## Verificação da bancada

O ensaio técnico abriu somente a cópia fictícia do dia 10. A sequência moveu a personagem na casa de X576 a X417,6, soltou o movimento e abriu a mochila. O adaptador registrou 41 atualizações e interrompeu a fila ao entrar no menu. Vida, energia e dia continuaram iguais. A tela de título e a mochila couberam em 1280 × 720. A sondagem de gravação produziu 12 quadros em 1 s. O ensaio encerrou pelo próprio menu de saída e os quatro hashes tanto da origem quanto da cópia de teste permaneceram iguais. [Recibo do ensaio](ensaio-recibo.json) · [Título](ensaio-titulo.png) · [Mochila](ensaio-menu.png) · [Tempos dos quadros](ensaio-cadencia.csv)

## Iniciar depois da liberação

Dentro do WSL Ubuntu, ajuste `repo` para a pasta do projeto e mantenha a sessão em um terminal. O comando `preparar` só copia os arquivos para o perfil e dá o caminho. Ele pode ser repetido sem reiniciar o progresso.

```sh
repo='/mnt/c/Users/Sammy/Documents/ChatGPT/Lunavale Game'
sessao="$repo/docs/evidence/e7_comparativo_20_dias/stardew/sessao-privada.sh"
sh "$sessao" rodada preparar
sh "$sessao" rodada iniciar
```

Em outro terminal WSL, use o mesmo `repo` e `sessao`. As capturas são gravadas na pasta da rodada. Os comandos usam o alias interno que o adaptador já verifica.

```sh
rodada=/var/tmp/lunavale-stardew-20-rodada
alias_privado=/var/tmp/lunavale-stardew-bench
cliente="$repo/tools/stardew_benchmark/wsl/private_x11.py"
pid=$(cat "$rodada/game.pid")
grep 'Benchmark profile verified' "$rodada/game.log"
sh "$sessao" rodada entrar python3 "$cliente" status "$pid"
sh "$sessao" rodada entrar python3 "$cliente" capture "$alias_privado/evidencia/titulo.png"
```

Na primeira sessão, selecione **New** pela imagem capturada e crie uma **Fazenda Padrão**. Use nome fictício e anote as opções, a resolução e o idioma. Para indicar a posição do cursor e acionar botões na tela privada, execute `sh "$sessao" rodada entrar xdotool mousemove X Y mousedown 1 sleep 0.12 mouseup 1`. Use as coordenadas da captura atual, mantenha a pressão por um intervalo que o jogo consiga ler e reveja o estado após cada menu. Este comando entra no display privado verificado. Depois de salvar pela primeira vez, use **Load** para retomar a mesma partida. Encerre pelo comando nativo de saída e aguarde o encerramento da sessão no primeiro terminal.

## Sequências e evidências

A leitura `status` devolve local, menu, cena, posição, data, energia e vida. Prepare a sequência com os valores atuais. O exemplo abaixo é uma travessia curta sem menus na fazenda. Use arquivos diferentes para pedido, resposta inicial, recibo final e capturas.

O [registrador](registrar-sequencia.py) faz essa leitura, aguarda o fim e salva pedido e recibo juntos. Exemplo: `sh "$sessao" rodada entrar python3 -B "$repo/docs/evidence/e7_comparativo_20_dias/stardew/registrar-sequencia.py" -- D01-fazenda-passos D:30 -:8`. Com `--pontos` antes de `--`, use coordenadas X,Y já reconhecidas como pontos de passagem. A execução usa caminhada original, confere cada ponto e para se houver obstáculo ou transição. O [diário jogado](diario.md) aponta os registros que sustentam cada observação.

```sh
caso=D01-fazenda-travessia
dest="$rodada/evidencia"
cat > "$dest/$caso-pedido.json" <<'EOF'
{"operation":"run","expectedLocation":"Farm","expectedMenu":"","expectedEvent":false,"steps":[{"keys":["D"],"ticks":30},{"keys":[],"ticks":8}]}
EOF
sh "$sessao" rodada entrar python3 "$cliente" request "$pid" \
    < "$dest/$caso-pedido.json" > "$dest/$caso-inicio.json"
# Consulte status até activeId ficar nulo e confirme que last.id corresponde ao pedido.
sh "$sessao" rodada entrar python3 "$cliente" status "$pid" > "$dest/$caso-recibo.json"
sh "$sessao" rodada entrar python3 "$cliente" capture "$alias_privado/evidencia/$caso.png"
```

- Divida travessias no momento em que o jogo entra em outra área, menu, evento ou dia. Uma parada por transição pede nova leitura de estado e novo comando. Mantenha períodos longos de caminhada separados das aproximações e golpes.
- Para luta, pesca ou queda de árvore, inicie em paralelo o comando `sh "$sessao" rodada entrar python3 "$cliente" stream "$alias_privado/evidencia/$caso-quadros" --fps 12 --seconds 5`. O caminho precisa ser novo. Compare os tempos dos quadros com a entrada e o resultado original do jogo.
- Registre estratégia, tentativa, bloqueio, resultado e não observado como estados distintos. A fila reproduz movimentos escolhidos pelo operador. Calendário, encontros, transições e recompensas pertencem ao jogo. Tempo de reação humano e áudio ficam fora da medição da bancada.
- Salve dormindo no jogo. Ao fechar cada bloco, conserve o recibo e um registro do dia no save nativo. Para comprovar as ações do dia 20, registre seu percurso e durma para gravar a manhã seguinte. Apenas avançar o calendário confirma a data.

## Conferência do pacote de recibos

Depois de gravar a manhã 21, o auditor lê o save da Fazenda Rosa e o `SaveGameInfo`. Os dois precisam concordar na data e na identificação da partida. O auditor inclui o recibo do retorno à cama do dia 20, as capturas da manhã e da mochila do dia 21, o índice das sequências efetivamente executadas e os recibos brutos. O índice exige uma sequência iniciada em cada dia de 1 a 20. A gravação fica no destino indicado pelo comando. O pacote guarda os hashes de origem dos dois arquivos nativos e os hashes dos arquivos reunidos. [Auditor](auditar-rodada.py) · [Índice passivo](indexar-recibos.py)

O pacote fechado reuniu 1.283 sequências e 124.823 atualizações. Todos os dias de 1 a 20 têm ações registradas. O D21 tem uma sequência de conferência, além das duas capturas em 1280 × 720. Os dois arquivos nativos confirmam Lina na Fazenda Rosa no dia 21 da primavera do ano 1. As capturas confirmam 6h e saldo de 458 ouros. Nenhum recibo ficou incompleto. O índice separa uma solicitação de comando rejeitada no D05. [Pacote verificado](recibos-nativos.zip)

```sh
pasta="$repo/docs/evidence/e7_comparativo_20_dias/stardew"
python3 "$pasta/auditar-rodada.py" "$rodada/evidencia" \
    "$rodada/Profile/Saves/Rosa_455425077" "$pasta/recibos-nativos.zip"
```

## Percurso de vinte dias

O dia da coluna é o momento planejado para buscar as evidências. Horário, clima, cartas, progresso, condições aleatórias e disponibilidade observados no jogo podem remarcar uma visita para outro dia. Registre o motivo e use a próxima janela compatível.

| Dia | Ação dirigida | O que observar | Evidência esperada |
| --- | --- | --- | --- |
| 1 | Começar pela casa, comparar mochila/mapa/diário e cultivar o primeiro trecho. Chegar à praça pelo ônibus e retornar pela floresta se der tempo. | Como ferramentas iniciais, chão, ação bloqueada e passagem se explicam; função dos marcos na rota. | Saída de casa, terra antes/depois, inventário e duas transições. |
| 2 | Seguir a carta de Willy, receber ou obter a vara pela rota do jogo e pescar no cais. | Sinal de mordida, intervalo de fisgada, controle do minijogo e retorno de falha ou captura. | Conversa, boia, vídeo de tentativa e item resultante. |
| 3 | Percorrer as abas de opções e mochila e a margem leste da vila. Visitar clínica, museu e portas acessíveis. | Onde menu, foco e limitações de horário se distinguem. Separar prédio aberto e balcão ativo. | Quatro telas úteis, porta e condição registrada. |
| 4 | Comparar mata e margem em ida/volta, falar com um morador em rota e checar ramais da estrada e da fazenda. | Uso do chão, copas, caminhos alternativos e conversas dependentes do lugar. | Mesma bifurcação nos dois sentidos, fala e cada acesso tentado. |
| 5 | Se a mina estiver liberada, chegar da montanha, obter a espada pelo fluxo do jogo, quebrar minério e retornar. Colher se o ciclo amadurecer. | Pistas da entrada, gesto sem alvo, contato, confirmação de saída e condição de colheita. | Porta, piso inicial, quebra/saque, saída e janela da colheita. |
| 6 | Descer com alimento e testar lodo frente/lateral em piso que permita. Buscar checkpoint inicial. | Preparação inimiga, mudança de alcance após recuo e diferença entre encostar na parede ou golpear através dela. | Vídeo/recibos de golpe no vazio, acerto, recuo e acessos alcançados. |
| 7 | Visitar a carroça ou outro comerciante temporário indicado pelo jogo e contrastar com o rancho. Reencontrar morador fora do balcão. | Pistas de presença, requisito de compra, custo e silêncio da loja fechada. | Locais em dois horários e preço/requisito exibidos. |
| 8 | Tentar geodo, ferreiro e museu conforme itens disponíveis, ou testar o acesso e registrar o bloqueio. | Continuidade entre serviços, saldo após pagar, recompensa e retomar o próximo compromisso. | Saldo, animação/ação, item antes/depois e Diário. |
| 9 | Cortar árvore, recolher e tentar coleta com espaço reduzido. Acompanhar o Centro Comunitário conforme a história. | Fase de enfraquecimento, queda, toco, pilhas no chão e origem do próximo objetivo. | Vídeo da queda e recibos de inventário. |
| 10 | Fechar o primeiro bloco, conferir elevador/checkpoint da mina e retomar um ponto gravado. | Quais dados de rota, mochila, objetivo e profundidade existem após recarga. | Save nativo, capturas de antes e depois e status após recarregar. |
| 11 | Explorar caverna e estufa da fazenda, túnel e trilha superior da montanha. Testar retorno alternativo. | Distinguir porta, passagem, falta de progresso e limite físico. | Status e capturas em cada tentativa com motivo observado. |
| 12 | Visitar carpintaria, residência pública ou torre quando acessíveis. Conversar com o mesmo morador de antes em outro turno. | Distribuição do interior, proporção da porta, função do ambiente, rotina e requisito do próximo passo. | Travessia de soleira, interior comum e diálogos pareados. |
| 13 | Consultar calendário e correspondência. Se houver festival, jogar o trajeto, conversar e participar. Em alternativa, visitar o Centro. | Mudança de layout e rotina, como o jogo marca início, término e recompensa de evento. | Origem do evento, praça ou destino durante e depois, resultado. |
| 14 | Usar outra área de pesca. Comparar acerto, desistência e estoque/repasse de peixe no balcão. | Se o ponto de pesca continua legível, como a prática muda o retorno e como se vende o item. | Dois arremessos, um resultado e variação de saldo/itens. |
| 15 | Buscar mina em piso diferente pelo elevador se disponível. Repetir o combate contra uma parede e observar inimigo adicional, se aparecer. | Geometria, tempo de recuperação, contagem de golpes, aparecimento de saque e diferença entre espécies. | Gravação com cenário fixo, capturas de abate/coleta e recibo de passagem. |
| 16 | Tentar melhoria de ferramenta ou construção pela regra do balcão. Comparar estoque, requisitos e ação disponível. | Prazo, ausência temporária de ferramenta e mensagens para recurso ou moeda insuficientes. | Custo, confirmação ou motivo do bloqueio e calendário relacionado. |
| 17 | Retomar praia leste/poças, torre, pedreira ou ramal pendente. Conferir requisitos em vez de inferir a causa. | Como o cenário comunica obstáculos e se dá a volta quando o acesso é negado. | Nome do acesso, coordenada, passo tentado e resultado visível. |
| 18 | Repetir um caminho da primeira semana ao fim da tarde ou com precipitação. Observar fauna, copa, sombra e soleiras. | Material e luz como orientação; ocorrência animal em uma condição concreta. | Mesma câmera de ida/volta, estado do clima e amostra da interação. |
| 19 | Alternar corrida econômica entre cultivo, pesca, mina ou coleta. Voltar ao mesmo comércio depois de vender um item. | Caminho escolhido, fricção de menus, aquisição e retorno ao balcão. | Saldos intermediários, mudança de slot e interação com atendente. |
| 20 | Repetir um caso contrastável de cultivo, combate ou orientação. Percorrer a volta para casa e gravar. | Distinguir mudança de condição do que é característica estável da referência. | Pares de evidência para Lunavale, status final e save que encerra o dia 20. |

## Registro de um caso

| Campo | Registro |
| --- | --- |
| Identificação | Use `Dnn-local-caso`, revisão, temporada, ano e horário observado. |
| Ação | Diga onde o personagem estava, qual item usou, caminho percorrido e comando aplicado. |
| Observação | Registre a pista anterior, o gesto, a resposta visual, o resultado e o próximo passo. |
| Estado | Registre transição, vida, energia, itens, dinheiro ou flags pertinentes, conforme visíveis no jogo ou no save. |
| Evidência | Identifique a captura anterior, recibo e captura ou gravação posterior. Diferencie leitura de fonte, tentativa em jogo e resultado. |
| Comparação | Aponte o percurso equivalente em Lunavale. Proponha evolução própria com critério de aceite. |

O recorte cobre o início da primavera e os acessos que a partida realmente alcança. Portas ou pisos ainda fechados entram com a condição que apareceu. Preserve o histórico de sessões e acompanhe o tempo passado dentro da simulação, o resultado e as limitações.
