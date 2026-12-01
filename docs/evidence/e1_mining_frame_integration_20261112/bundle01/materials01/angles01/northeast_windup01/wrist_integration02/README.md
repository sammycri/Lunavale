# Integração candidata NE — preparação em corredores 1×1

O [primeiro patch](../wrist_integration01/README.md) foi retido após a caminhada revelar posturas que a ponte única não cobria. Esta versão prepara cinco sequências no carregamento do kit, usando doze quadros de um atlas 512 × 128. O atlas, os retângulos e as posições autorizadas das mãos são estáticos. Durante o golpe, Main chama somente o método de escolha da família. A família usa o observador existente, valida a pega pela posição relativa à origem do corpo e confere a transição da ponta até o impacto. Tudo é escolhido antes do relógio do golpe. A escolha altera a preparação de um alvo admitido e deixa a autoridade da célula com o seletor.

A busca offline encontrou soluções para as dezoito posturas distintas que falharam na caminhada anterior. O ensaio nativo verificou as variantes com os quatro níveis, após importar e validar o atlas. Os três hashes de cobre, ferro e cristal 1×1 continuam iguais aos do manifesto. A pedra está fora da autorização desta frente.

## Resultados

| Superfície | Posições NE na caminhada | Preparações corrigidas | Pré-toque retido ou desvio da ponte |
| --- | ---: | ---: | ---: |
| Cobre 1×1 | 124 | 32 | 0 |
| Ferro 1×1 | 124 | 36 | 0 |
| Cristal 1×1 | 120 | 36 | 0 |
| Pedra 1×1 | 124 | 0 | 52 pré-toques fora da autorização |

A comparação com os [corredores originais](../../corridors01/README.md) encontrou igualdade exata nas 384 caminhadas, 4.140 poses K2 e 384 gestos livres. O comparador removeu somente o campo novo de preparação. Os 412 vãos de K2 do ensaio de referência continuam registrados. O conjunto posterior de leste, sudoeste e visada está fora desta prova.

A regressão focal passou as 60 posições admitidas, com 28 correções e 32 controles, além de 56 gestos livres e quatro controles cobre 2×2. O gesto livre, K2, 2×2 e recuperação permaneceram idênticos. O ferro inicial efetivo no piso 5 marcou (492,5; 463,5), HP de 2 a 1, uma cobrança de 4 e um callback. O ensaio registrou os quadros da preparação nas amostras focais a 30, 60 e 144 Hz. As cinco sequências desta revisão foram verificadas sem janela. O único piloto com captura gráfica anterior foi o da [ponte focal](../wrist_bridge02/README.md).

## Arquivos para integração privada

O [patch](ne_windup_candidate02.patch) passa em `git apply --check` na revisão `8b02fcbf`. Instale `windup_corridors.png` e `windup_corridors.png.import` em `assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/` antes de importar o atlas no projeto privado. O gerador candidato recalcula os pinos de família, contato, receita e PNG. O SHA do Main normal, a política de publicação e os três hashes de minério ficam iguais. Esta versão ainda precisa da repetição no conjunto integrado e da revisão gráfica dos quadros alternativos antes de qualquer ativação normal.

- [Atlas estático](windup_corridors.png), [importação](windup_corridors.png.import) e [receita e pinos](atlas_receipt02.json)
- [Recibo por passo e posição](receipt01.json)
- [Relatórios nativos e fontes de reprodução](native01.zip), 543764 bytes, SHA-256 `8ca89057a00b6548d4c359bf41f12af1b2d7dea68b630d9b519a2c3f01d8aa09`

