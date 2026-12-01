# Piloto privado do impacto e recolhimento nordeste 1×1

A sequência modifica somente o impacto admitido em uma superfície 1×1 assinada que ainda tem vão. A escolha é feita depois da preparação e antes de começar o relógio, com a célula já congelada. K2 entra aos 140 ms. A ferramenta permanece rígida e usa as mesmas vistas e materiais. O atlas contém 25 recortes estáticos de tronco, mãos e braços, com a sola registrada em sua posição de origem.

K3 leva o mesmo deslocamento de K2 aos 180 ms. Aos 213 e 246 ms, os recortes reduzem o deslocamento com as pegas registradas. Aos 279 ms, a animação retorna ao K3 original e o repouso chega aos 475 ms. A primeira montagem retida fechou 20 dos 28 vãos no ferro. O recorte K3 começou a transição de volta cedo demais para a mão baixa. A versão arquivada estende o tronco em K3 até essa mão e preserva os pixels da parte de baixo do sprite.

## Verificação no Godot

| Material 1×1 | Vãos K2 corrigidos | Maior passo da ponta no recolhimento |
| --- | ---: | ---: |
| Pedra | 16 | 2,24 px |
| Cobre | 16 | 2,83 px |
| Ferro | 28 | 2,83 px |
| Cristal | 12 | 2,83 px |

As 18 posturas em quatro níveis geraram borda ou sobreposição dentro da célula original, com pelo menos três pixels de pele por pega nas chaves novas. Em todas as posições em comum com o ensaio de preparação anterior, os quadros e as métricas de preparação são idênticos. As 384 rotas, 384 gestos livres e 4.132 posições de mineração foram comparadas à [candidata conjunta](../../combined01/README.md). Só os 72 resultados K2 esperados mudaram. Os quatro controles nordeste de cobre 2×2 mantêm contato, preparação e recuperação originais.

No pior ferro do piso 5, pés (457,70984; 492,54016), o deslocamento (+5,−6) fecha o vão de 7,07 px com marca (485; 464,5), na célula (15,14). O teclado reproduziu a caminhada e a batida nas quatro picaretas, amostrando a 30, 60 e 144 Hz. Cada execução observou um callback, débito de 4 e nenhum efeito antes de K2. A marca apareceu no passo de entrada imediatamente após 140 ms. As duas picaretas que esgotam o veio concederam uma unidade e 8 XP uma única vez. Os quadros 180, 213, 246, 279 e 400 foram observados antes do retorno ao repouso.

## Handoff privado

O [patch incremental](ne_k2_recovery_increment01.patch) aplica após `ne_windup_candidate03.patch` da [preparação](../wrist_integration03/README.md), em cópia separada. Instale `impact_recovery.png` e `impact_recovery.png.import` em `assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/`. O gerador recompõe os pinos da família, do novo helper e do atlas. O ZIP inclui a adaptação privada do runner conjunto para conservar `up_right` 1×1 no teste de alcance e os logs da primeira tentativa retida.

O resultado se refere à base privada de leste, sudoeste e visada. As poses novas foram verificadas sem janela. O controlador normal, a mira e os outros tamanhos permanecem sem alteração.

- [Atlas estático](impact_recovery.png), [importação](impact_recovery.png.import) e [registro de pegas e pinos](atlas_receipt01.json)
- [Recibo de transações e sequência](receipt01.json)
- [Prova nativa](native01.zip), 421603 bytes, SHA-256 `fdbfcb7a564f73e1bacbe1ff73a8195f08784b691742d1b2e536eef1e8cd696b`

