# Picareta E — vista original e contato estático

Gate de autoria BL-011.02, em 21/10/2026. Esta bancada valida somente uma vista original de ferramenta junto a um corpo de referência existente. A sonda de três poses e o ciclo completo aguardam revisão de coordenação. Não demonstra input, acerto, mineração, cadência, outras direções ou publicação em produção.

- `contact_clean_1x.png`: viewport lógico960×540, herói47px; à esquerda o corpo sem ferramenta, ao centro a composição, à direita a mesma composição com a pedra aprovada. O painel4× é uma cópia nearest do mesmo recorte lógico. `composition_crop_1x.png` e `stone_crop_1x.png` são recortes exatos de revisão.
- `contact_guided_1x.png`: mesma composição, com Q amarelo no chão a25px do ator e M azul12px acima. A linha é guia de autoria, não um ajuste do alcance.
- `result.json`: captura pelo Main real e SemanticRenderer, fixture instalada somente na memória. Todos os hashes coletados antes e depois coincidem; `snapshot_report.json` enumera as cópias byte a byte.
- Fontes e receitas ficam em `../../static_01/`: `tool_recipe.json`, recibo Workbench, PNG próprio, `fixture.json` e `geometry_audit.json`. Nenhum pixel do corpo/mãos foi alterado.

A vista40×56 foi desenhada originalmente no Workbench gratuito, ID `632adf5e-21a0-4d77-ae74-3adb7f8bdc27`. Grips próprios(14,40)/(14,28), ponta opaca real(24,9), rotação100°. Corpo de referência: pose11 E já autorada, atlas64×64/pivô(32,60), sem copiar seu ciclo de enxada para heavy_strike. Os novos sockets permanecem dentro dos punhos de pele existentes, aproximadamente0,471px nativos abaixo dos antigos; não houve tradução de pixels, esticamento de membros ou mão desenhada no socket matemático.

M canônico nativo=(61,787234;45,702128), equivalente a(25,-12) em47/56. A mesma transformação rígida vale para toda a ferramenta. Os recortes y0..40/frente10 e y41..55/cauda-10 cobrem a vista inteira e mantêm a cauda atrás do corpo; as mãos/antebraços existentes são camada20. A ponta e os grips são opacos na fonte. O pequeno polígono útil está dentro do pixel real da ponta, sem alcance transparente.

No arredondamento normal do renderer: erro primário0,728px, secundário0,727px e ponta→M0,474px. A pedra está deliberadamente em ator+(25,6), usando o perfil nativo aprovado; sua posição é uma fixture estática declarada e não prova o contrato de contato do jogo. A ordenação corpo/pedra/ferramenta usa `world_partition` real.

Orçamento separado:0/6 gerações incluídas consumidas ou reservadas, US$0. Nenhuma sonda/ciclo enviado. O catálogo normal de ações continua intacto; o overlay de dash e a modificação local de `project.godot` também foram preservados.

Para reproduzir: importar o PNG novo e executar Godot com `--path . --rendering-method gl_compatibility --script res://assets/art/action_v5/pickaxe_east/static_01/render_static.gd`. Não executar novamente sobre a evidência congelada sem antes preservá-la como tomada histórica.
