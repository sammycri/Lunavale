# Preparação nordeste da pedra 1×1

O controlador continua escolhendo a preparação antes de iniciar o relógio do golpe. O quarto hash autorizado pertence exclusivamente à pedra `stone_1x1_tile01`. A primeira repetição recuperou 36 dos 52 pré-toques com o atlas de cinco variantes. As quatro posturas restantes, todas na faixa +7 do Bosque, pediram três opções adicionais reservadas ao mesmo hash. O atlas conserva os doze recortes anteriores, na mesma ordem, e acrescenta seis recortes estáticos. As três opções novas não são consultadas em cobre, ferro ou cristal.

O ensaio de caminhada por teclado verificou 124 posições nordeste na pedra. As 52 preparações com sobreposição passaram sem pré-toque visível, sem deslocar a sola e com pelo menos três pixels de pele em cada pega no entorno medido. As outras 72 conservaram as poses da base. Os relatórios de cobre, ferro e cristal coincidem campo a campo com a [prova anterior](../wrist_integration02/README.md), incluindo as 104 preparações corrigidas. Os 384 corredores, 4.140 resultados K2 e 384 gestos livres coincidem exatamente com a referência após excluir o campo de preparação. A mira, a colisão, K2, a recuperação e os outros tamanhos não mudam.

O [patch privado](ne_windup_candidate03.patch) substitui a variante anterior e passa em `git apply --check`. Os arquivos de textura entram em `assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/` na cópia de integração. O atlas 512 × 192 foi importado e passou a validação de bytes e pixels. A prova desta extensão foi sem janela e sem publicação.

- [Atlas](windup_stone_corridors.png), [importação](windup_stone_corridors.png.import) e [pinos](atlas_receipt03.json)
- [Recibo por passo](receipt01.json) e [prova nativa](native01.zip), 348223 bytes, SHA-256 `c19a3e9d51edfaa68c4d7a1a2dd935ba7cb064b9eb290b3c9eccd590229f4625`

