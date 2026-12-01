# Perfis norte e sul das ferramentas na fazenda

23/11/2026 · BL-021.01 em execução. Linha de base no Godot Compatibility, em janela Windows separada. Os recortes mantêm a escala 1× e o ponto de vista da prévia da E2.

- **36 ações com entrada real.** Enxada, sementes e regador iniciais nas seis vistas norte e sul, incluindo as diagonais. Cada gesto foi disparado com o botão esquerdo do mouse a partir de uma célula vizinha. Em solo cultivável, ocorreu o efeito correto. Em solo incompatível, a animação terminou em repouso sem alterar a célula. Os pés permaneceram estáveis. [Teste](../../../tests/test_e2_farm_tool_profiles.gd)
- **Projeções a revisar.** No norte, a face larga da lâmina fica visível à direita do corpo na passagem pelo contato. O tronco se inclina à esquerda, e o golpe parece lateral mesmo que a célula atingida seja a do norte. O preparo sul mostra uma projeção longa, com a lâmina acima da cabeça. Na rega norte, a água fica encoberta junto ao corpo. [Com alvo](01_com_alvo.png) · [Sem alvo](02_sem_alvo.png) · [Contato norte a 2×](07_contato_norte_2x.png)
- **Primeiro piloto.** Comparar uma projeção mais curta no preparo sul e uma silhueta que leia a passagem da lâmina do norte pelo terreno. Validar antecipação, duas pegadas, oclusão, contato e recolhimento. A arte fica separada do corpo e dos tiers. O contato da enxada ocorre aos 210 ms e a célula já selecionada continua responsável pelo efeito.

O registro visual contém quadros escolhidos de 12 clipes norte/sul capturados a cada dois passos de simulação a 60 Hz. As diagonais passaram pelo teste funcional. O reteste gráfico das diagonais, dos outros equipamentos e dos tiers faz parte da sequência do cartão. [Backlog](../../21_backlog_producao.md#bl-02101-corrigir-proporção-e-contato-das-ferramentas-norte-e-sul)

## Comparação no PixelLab

| Método | Resultado |
| --- | --- |
| Animate with Text v3 | Partiu do repouso norte do herói, com oito quadros solicitados, início e fim de referência iguais e uma geração consumida. Manteve costas e botas. Produziu um gesto curto de abrir os cotovelos, sem antecipação sobre o ombro nem ação de cavar identificável. [Quadros](03_pixellab_texto.png) · [Parâmetros](03_pixellab_texto.json) |
| Animate with Skeleton v3 | Adaptou o guia norte de Lunavale, com nove poses e três gerações consumidas. A preparação acompanhou o braço e as botas permaneceram apoiadas. Nos quadros de contato e recuperação o modelo virou a cabeça para a câmera e introduziu a ferramenta e terra na camada do corpo. [Quadros](04_pixellab_esqueleto.png) · [Esqueleto e parâmetros](04_pixellab_esqueleto.json) |

Os dois resultados ficam como referência. Para o piloto integrado, editar as poses críticas do corpo e as projeções da enxada em camadas independentes, usando os quadros de preparação como estudo. Conferir costas, pegadas, sola e ponto de contato antes de renderizar o ciclo no jogo. [Ferramentas de animação da API](https://api.pixellab.ai/v2/docs)

## Piloto de projeção sul

A bancada diminui a extensão aparente do cabo livre em até 16 pixels da arte durante o preparo e o recolhimento. As duas pegadas, a lâmina e as poses do corpo usam os mesmos pixels da família. No contato a projeção volta à extensão integral. A redução está nas fases em que a enxada se inclina em profundidade.

Com os tiers inicial, cobre, ferro e lunar, cada versão passou oito ações por clique, com alvo e no vazio. Os recortes de contato e repouso são idênticos pixel a pixel em todos os pares, e o preparo aparece mais curto a 1×. [Comparativo com alvo](05_enxada_sul_com_alvo.png) · [Comparativo no vazio](06_enxada_sul_sem_alvo.png) · [Verificação dos pares](05_enxada_sul_comparacao.json)

A bancada é reproduzida pelo teste com `--south-hoe-projection`. A variante `--south-hoe-reference` repete os mesmos casos com a projeção anterior. O teste pede um diretório temporário isolado para os dados do Godot. A etapa seguinte refez a pose norte e comparou a família completa antes de integrar as projeções cardinais na prévia. [Teste comparativo](../../../tests/test_e2_farm_tool_profiles.gd) · [Família integrada](../e2_bl02101_enxada01/README.md)
