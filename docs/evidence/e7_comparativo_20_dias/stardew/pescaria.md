# Pescaria na rodada privada de Stardew Valley

No dia 2, a personagem lançou a vara de Willy no cais. O observador comparou pixels amarelos acima da personagem com o quadro anterior ao lançamento. Ao aparecer o ponto de exclamação, pressionou e soltou o comando normal da vara. O quadro de BobberBar mostra o painel do tutorial durante a abertura. O primeiro peixe foi um Sunfish de 7 polegadas, confirmado na mochila. A segunda mordida produziu Sea Jelly direto no cartão.

Depois da fisgada, registre se saiu a barra, um cartão direto de item ou uma perda. O cartão demonstra recolhimento mesmo quando a barra não aparece. A sessão de lago no dia 14 repetiu o ensaio fora do tutorial. [Diário da rodada](diario.md)

No segundo lançamento do cais, Sea Jelly foi a própria captura. No dia 15, Lina usou o item para recuperar vida e energia na mina. A rodada deixou em aberto uma dinâmica diferente, a de recolher um baú de tesouro e obter itens adicionais na mesma pescaria que o peixe. [Item na fisgada](capturas/D02-segunda-fisgada-resultado.png) · [Uso na mina](capturas/D15-lodo-recuo-estado.png)

## Calibração por imagem

1. Na sessão privada já em execução, registre região, vara e posição de lançamento. Preserve um quadro sem sinal e um com o ponto de exclamação acima da personagem. Pressione e solte **C**, o comando normal da vara na configuração observada.
2. Ao abrir a barra, capture a transição a 12 FPS. Selecione dois ou mais quadros depois que o painel terminar de aumentar. Inclua o peixe em alturas diferentes, de preferência dentro e fora da barra verde.
3. Delimite a coluna jogável. Selecione duas ou mais colunas relativas ao recorte na parte maciça da barra verde e outra faixa onde passa a silhueta do peixe. Descarte a moldura de madeira e o medidor de progresso. Rode `python3 controle-pesca.py --inspect arquivo.png --crop X Y LARGURA ALTURA --bar COLUNAS --fish COLUNAS` com Pillow. As colunas aceitam `5-9,32-35`. Confira as alturas devolvidas. Se necessário, repita `--bar-color` e `--fish-color` com os tons RGB hexadecimais que permanecem nos quadros.
4. No mesmo ponto, depois de soltar a tecla da fisgada, rode `sh "$sessao" rodada entrar python3 "$pasta/controle-pesca.py" --crop X Y LARGURA ALTURA --bar COLUNAS --fish COLUNAS --report "$alias_privado/evidencia/D14-barra.csv"`. Use nome novo e a calibração anterior. O leitor espera posições estáveis e alterna manter e soltar a tecla a partir do deslocamento observado.
5. Na saída do painel ou perda prolongada da leitura, o leitor libera a tecla. O CSV guarda horário relativo, posições, estado do comando e tempo de captura. Preserve o cartão final e confira o item na mochila.

O controle lê os pixels da faixa no Xvfb verificado, com alvo de 60 amostras por segundo. Ele estima velocidade e antecipa a frenagem. Ensaios sintéticos conferiram a leitura, a ausência do painel e quatro acelerações com duração de quadro variável. [Lançador privado](sessao-privada.sh) · [Leitor e controlador](controle-pesca.py)

No lançamento de referência da montanha, à direita da personagem em 1280 × 720, estes parâmetros identificaram os 19 quadros estáveis e ignoraram os cinco de abertura.

```sh
--crop 476 24 39 568 --bar 2-3,30-31 --fish 4-33 --min-bar 70 \
--bar-color 82e500 --bar-color baff59 --bar-color 49c100 --bar-color 216501 \
--fish-color 000240 --fish-color 026097 --fish-color 088caf --fish-color 4fc6e4
```

Na tentativa em jogo, o CSV guarda 443 leituras até 7,53 s, 20 mudanças de comando e 9,32 ms de mediana por captura. A altura do peixe passou de 531,58 a 472,27 px no recorte. O jogo recolheu uma carpa de 19 polegadas, conferida no cartão e na mochila. O recorte depende da posição da interface. [CSV da tentativa](capturas/D14-lago-controle-b-controle.csv) · [Cartão da carpa](capturas/D14-lago-controle-b-cartao.png) · [Mochila](capturas/D14-lago-controle-b-inventario.png)

## Índice dos recibos

```sh
pasta="$repo/docs/evidence/e7_comparativo_20_dias/stardew"
python3 "$pasta/indexar-recibos.py" /var/tmp/lunavale-stardew-20-rodada/evidencia \
    > indice-recibos.csv 2> resumo-recibos.json
```

Inclua `--estrito` na conferência depois de terminar a gravação. O índice guarda três estados, no início, na última atualização da sequência e na leitura posterior. Compare essas colunas para localizar transições assíncronas. O resumo registra pedidos recusados pelo adaptador e recibos de gravação incompleta. A quantidade de atualizações descreve a execução do adaptador. Use o diário e as imagens para associar cada recibo ao que ocorreu no jogo. [Indexador passivo](indexar-recibos.py)
