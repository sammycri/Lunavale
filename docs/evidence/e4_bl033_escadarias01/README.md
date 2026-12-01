# BL-033 — Escadarias de retorno da Aurora

A prévia E3 usa uma escada voltada para a parede norte nos doze pisos da Aurora. Ao chegar à soleira a pé, o jogador pode seguir na mina ou confirmar a subida para Pedra Clara. A confirmação começa com foco em **Continuar na mina**. A posição da escada é determinada pelo elenco original do piso. O Abismo das Memórias segue com o fluxo próprio de retorno.

[Confirmação no piso 4](30_confirmacao_piso_04.png) · [Confirmação no piso 8](30_confirmacao_piso_08.png) · [Confirmação no piso 12](30_confirmacao_piso_12.png)

| Ensaio | Cobertura |
| --- | --- |
| [Percurso gráfico](doze_pisos_grafico.txt) e [sem janela](doze_pisos_sem_janela.txt) | Entrada a pé no primeiro piso, chegada à soleira, cancelamento e retorno seguro em todos os pisos. O caminho ao fundo foi conferido com a célula do retorno temporariamente fechada. |
| Recarga | Os mesmos ensaios salvaram e recarregaram na soleira dos pisos 4, 8 e 12 e verificaram que o jogador ficou no mesmo piso e pôde reabrir a confirmação. |
| [Amostra de layouts V1](amostra_de_layouts.txt) | 512 sementes pelos 12 pisos. A busca de parede norte encontrou posição nos 6.144 layouts amostrados. |
| [Regressão da fatia E2](fatia_e2.txt) | Nova história até a saída da Aurora pelo segundo piso, com as ferramentas conquistadas e recompensa única. |

O percurso da E3 usa [test_e3_exteriors.gd](../../../tests/test_e3_exteriors.gd) com `--e3-preview --aurora-returns`. Ele prepara a permissão de Rony, instancia os pisos 2 a 12 pelo fluxo de configuração da cena e retira os inimigos do ensaio. A validação desta entrega cobre geometria, entrada e retorno. Descida progressiva, elevadores, arenas, arte por faixa e descobertas de Clóvis e do Núcleo continuam no BL-033.

A amostra de layouts usou sementes inteiras pela fórmula `amostra × 104729 − 15485863`, de 0 a 511, no [gerador V1](../../../scripts/generation/dungeon_generator_v1.gd), com todas as entidades originais reservadas na [busca de escada](../../../scripts/vertical_slice_mine_terrain.gd).
