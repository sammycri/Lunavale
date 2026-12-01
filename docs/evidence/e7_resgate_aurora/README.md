# Resgate na Mina da Aurora

O ramo começa pela opção **Continuar**, com uma cópia da manhã 06 de [partida-inicial.zip](../e7_comparativo_20_dias/lunavale/partida-inicial.zip). A cena de distribuição conserva os 104 pontos de vida, 326 ouros e o trecho de história arquivados. O condutor lê a geometria para escolher um caminho e envia eventos de jogo. O percurso atravessa Fazenda, Lunavale e Pedra Clara a pé, entra pelos trilhos e deixa um lodo do piso 1 atacar. O roteiro registra os valores em cada etapa.

| Dia 6 | Local | Vida | Ouros |
| --- | --- | ---: | ---: |
| 07:37 | Entrada da Aurora, piso 1 | 104 | 326 |
| 07:46 | Primeiro dano registrado | 96 | 326 |
| 08:19 | Resgate na fazenda, ao ar livre (800, 700) | 67,6 | 294 |
| 08:55 | Retorno à Aurora pelos trilhos, piso 1 | 83,38 | 294 |

Treze golpes naturais de oito pontos zeraram a vida. Rony é identificado no aviso de resgate. O jogo devolveu 65% da vida máxima e restaurou a energia. Inventário, ordem dos atalhos, capítulo e recibos de missão foram preservados. Depois de escolher **Respirar e continuar**, o jogador retornou à mina pelo mesmo caminho, com o capítulo 5 em andamento.

Na rodada comparativa, o D15 de Stardew mostrou o desmaio na mina, a chegada no saguão e um painel que identificou a perda de uma unidade de carvão avaliada em 15 ouros. O valor em tela é o do item perdido nessa cena. O caso de Lunavale propõe a mesma clareza sobre a consequência efetiva com a própria regra de resgate por Rony. [Diário do D15](../e7_comparativo_20_dias/stardew/diario.md) · [Painel do item perdido](../e7_comparativo_20_dias/stardew/capturas/D15-socorro-fim.png)

Antes da correção, o painel dizia que “uma pequena parte dos ouros” pagou os cuidados. O jogador precisava inferir o custo comparando o saldo. O título “Você voltou para casa” deixava vaga a localização, que é a fazenda ao ar livre. A [correção integrada](recibo.patch) nomeia a fazenda e informa a cobrança na mesma tela. O custo continua sendo 10% do saldo, arredondado para baixo, limitado a 50 ouros. Quando o custo calculado é zero, os cuidados são descritos como gratuitos.

Versão anterior · [Primeiro contato](atual/03-dano.png) · [Texto do resgate](atual/04-resgate.png) · [Quintal após dispensar o aviso](atual/05-fazenda.png) · [Volta à Aurora](atual/06-retorno-sem-repetir-historia.png) · [Registro do percurso](atual/rodada.json)

Texto integrado · [Captura validada antes da integração](candidata/04-resgate.png) · [Registro do jogo integrado](rodada-integrada.json)

Saldo zero · A sessão gráfica confirmou o texto de resgate gratuito, saldo zero, saída do painel com Esc e retorno à Aurora às 08h55. Mochila e capítulo permaneceram iguais. [Captura](sem-ouro/04-resgate.png) · [Registro](sem-ouro/rodada.json)

Na pasta do projeto, o [condutor](rodada.gd) pode ser executado no WSL. Ambos os comandos exercitam o jogo da pasta atual. O segundo parte da mesma manhã e fixa zero ouro apenas na cópia privada para isolar o caso de resgate gratuito, fecha o painel com Esc e percorre a volta pelos trilhos. A pasta descartável indicada no terminal recebe o relatório e as capturas de 640 × 360. Use `--headless` como primeiro argumento para repetir sem capturas.

```sh
sh docs/evidence/e7_resgate_aurora/sessao.sh
sh docs/evidence/e7_resgate_aurora/sessao.sh --grafico --sem-ouro
```

## Fechar o jogo no resgate e escolher Continuar

O primeiro processo sofreu os treze golpes e terminou com a personagem resgatada. O segundo abriu a tela de título, conferiu o SHA-256 do arquivo deixado pelo primeiro e escolheu **Continuar**. A personagem reapareceu no quintal da fazenda, em (800, 700), no dia 6 e no capítulo 5. Voltou a pé ao piso 1 da Aurora. O trajeto levou 1.578 quadros de simulação. Os recibos de história, o conteúdo da mochila e a ordem dos atalhos acompanharam o retorno nos dois perfis.

| Saldo antes da queda | No quintal | Ao reabrir | Evidência dos dois processos |
| ---: | ---: | ---: | --- |
| 326 | 294 | 294 | [Queda](retomada/pago-resgate.json) · [Continuar e voltar à Aurora](retomada/pago-continuar.json) |
| 0 | 0 | 0 | [Queda](retomada/gratis-resgate.json) · [Continuar e voltar à Aurora](retomada/gratis-continuar.json) |

Os comandos acima exercitam as duas fases em sequência. A variante sem ouro altera o saldo inicial somente no perfil de teste.
