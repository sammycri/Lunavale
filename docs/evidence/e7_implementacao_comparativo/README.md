# E7 · Implementação a partir do comparativo

A rodada de 26/11/2026 aplicou os casos reproduzidos no projeto-fonte da distribuição. Os comandos da E7 continuam abrindo a mesma campanha com progresso separado. [Guia de implementação](../e7_comparativo_stardew/guia-melhorias-lunavale.md) · [Backlog da E7](../../21_backlog_producao.md#e7-revisão-final-e-escopo-condicionado)

## BL-073 · Cultivo

- A dica do HUD e o contorno usam a mesma célula resolvida. Na reprodução com o ponteiro em `(13,16)`, a célula direcional `(13,19)` recebe o destaque e é a única alterada. A ação mantém a célula até o contato.
- Terra crua, protegida, arada, planta seca, terra já regada e colheita dão instruções adequadas ao estado. A recusa preserva energia e sementes. A pose da ferramenta continua disponível sem alvo válido.
- A cena de distribuição passou em 35 verificações, incluindo teclado remapeado, troca entre mouse, controle e toque, dia chuvoso, colheita e recarga. Hover secundário deixa de mover a prévia durante controle ou toque. Um clique físico reassume a mira do mouse. Também passaram 5.685 verificações das regras da ferramenta, 84 verificações de toque em 180 eventos, a matriz cardinal da expansão e o ciclo dos três nabos com recompensa única a Célia. [Teste focal](../../../tests/test_e7_farm_feedback.gd) · [Regras](../../../tests/test_tool_action_rules.gd) · [Toque](../../../tests/test_touch_input_flow.gd) · [Poses cardeais](../../../tests/test_e5_cardinal_actions.gd)

## BL-074 · Descida da Aurora

- A dica de proximidade consulta o mesmo portal e a mesma regra da planta e da travessia. Com o guardião no piso 4, o motivo aparece antes do contato. Após derrotá-lo, a descida se libera sem precisar de outro comando. A confirmação na escada norte oferece cancelar ou voltar a Pedra Clara.
- A cena de distribuição passou em 33 verificações, incluindo combate e recarga no piso 4, desbloqueio e travessia do piso 8, retorno pela escadaria norte e entrada no Abismo antes e depois do requisito. Passaram também as regressões de Save5, checkpoint de combate e espécies do Abismo. [Teste de rotas](../../../tests/test_e7_dungeon_navigation.gd) · [Save5](../../../tests/test_dungeon_save5_main_flow.gd) · [Checkpoint](../../../tests/test_e5_combat_checkpoint.gd) · [Espécies](../../../tests/test_e7_abyss_species.gd)

## BL-075 · Casa do Recomeço

- A pista do Diário reflete fazenda, interior e lembrança guardada. Longe da mesa, botão direito ou toque no computador explicam a aproximação. Perto, teclado, mouse e toque abrem o computador no fluxo de história já usado. O enquadramento deixa a mesa junto à lateral do tapete, com acesso visível. O som existente confirma a leitura.
- A cena de distribuição foi testada desde **Nova história** até ligar, cancelar e guardar a lembrança, com recarga pela tela de título e objetivo de encontrar Célia. O ensaio completo da E2 cobre a oferta voluntária, o kit de oito sementes e regador, a entrega da colheita, o prêmio único e a ida e volta à Aurora. [Teste da abertura](../../../tests/test_e2_opening_story.gd) · [Tentativa de longe](computador-aproximacao.png) · [Lembrança](computador-lembranca.png)

Os testes dirigidos usaram perfis descartáveis e entradas de Godot. As capturas foram feitas em Xvfb no WSL, fora da área de trabalho. A descoberta espontânea e o parecer artístico seguem na rodada de observação humana. [Plano da rodada final](../e7_rodada_final/README.md)

## Câmera com área segura compacta

Na distribuição em 640 × 360 com margens de 42/22/38/22 px, a área útil mede 560 × 316. A câmera antes mantinha a posição da fazenda ao entrar na casa, deixando o computador fora da tela. O enquadramento agora valida o corpo e o foco da pescaria dentro da área disponível. O teste de abertura confirma o alvo dentro da área segura antes do toque e guarda a lembrança. Passaram também 14.291 verificações da câmera, 32 travessias de borda, 32 verificações de cantos, 16 de interiores e minas e 309 de vegetação, clima e contexto narrativo. [Câmera](../../../tests/test_pixel_camera.gd) · [Bordas](../../../tests/test_e7_viewport_edges.gd) · [Abertura compacta](../../../tests/test_e2_opening_story.gd) · [Apresentação](../../../tests/test_e7_world_presentation.gd)

A captura gráfica em 640 × 360 registrou uma sobreposição entre os atalhos de toque e os painéis superiores. A dica perdia contraste ao cruzar o personagem. O BL-080 corrigiu os dois problemas e repetiu o percurso com as mesmas margens. O reteste com jogadores segue na revisão de acessibilidade. [Captura original](computador-touch-640.png) · [Depois da correção](../e7_hud_compacto/README.md)

## Outras entregas

| Cartão | Evidência |
| --- | --- |
| BL-076 | [Mapa do vale em janela compacta](../e7_bl076_vale_atlas/README.md) |
| BL-077 | [Margem e passarela do Remanso](../e7_bl077_remanso/README.md) |
| BL-078 | [Casa do Recomeço, caixa de vendas e terra livre](../e7_bl078_fazenda/README.md) |
| BL-079 | [Escadaria e primeira sala da Aurora](../e7_bl079_aurora01/README.md) |

## Regressão da campanha

A prévia da expansão, que compartilha os sistemas da campanha de distribuição, partiu de **Nova história**, concluiu os 18 capítulos e entrou no primeiro piso do Abismo. Foram 63.128 quadros simulados e 60.614 entradas, incluindo retorno à superfície, pescaria do Brejo, reparo de Clóvis e os três guardiões. A execução passou sem erros no log. Os ensaios específicos acima também cobriram a cena de distribuição. [Log completo](campanha.txt) · [Roteiro de campanha](../../../tests/test_e3_exteriors.gd)
