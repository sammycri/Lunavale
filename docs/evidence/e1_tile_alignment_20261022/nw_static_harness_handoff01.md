# NW — ensaio estático de contato, entrega 01

22/10/2026. **Fontes congeladas; não executadas pelo autor.** O coordenador executará o parser e o Godot GPU. Esta entrega não altera runtime, ativos, perfil, relógio, geração ou saves.

| Arquivo novo | SHA256 |
| --- | --- |
| `tests/render_nw_contact_preflight.gd` | `91a1e9aebaefb1a58bd1aa966834af4ba72b1e0646567094478f6d52481d9964` |
| `tests/fixtures/nw_contact_static_main.gd` | `c804d9b69e47fb90c1ab55bc0785ac739e91ee8adccc8dd512178c294bddc278` |

Comando, usando o executável gráfico do Godot sob controle do coordenador:

```text
--path . --script res://tests/render_nw_contact_preflight.gd -- --capture --evidence-root=res://test-results/nw_contact_static01
```

A pasta de saída deve ser nova. `--family-profile` opcional aceita exclusivamente `res://assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json`, SHA `ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867`. Não existe opção de tiers ou execução headless de captura.

O teste reutiliza Driver, aproximação por colisão, serialização e instantâneo de estado do ensaio EW congelado, sem chamar sua matriz, sua leitura de proposta ou sua lista de cinco minerais. Declara sete variantes registradas reais: quatro pequenas 1×1, stone2×2take02, stone2×1take01 e stone1×2take02. Outras quatro arenas usam o kit_v1 normal aprovado, com limpeza explícita da revisão e confirmação `tile_resource_pose.enabled=false`. Cada arena registrada instala somente a variante real de seu tamanho, com `fixture=false`, hash do JSON e PNG conferidos. Centro, reserva e seleção usam a dimensão de cada arena, sem substituir a âncora autorada da arte.

A arena inicial em forest é declarada antes da caminhada. O canto ocupado sudeste recebe o gesto NW após aproximação por InputEvents, offset inicial fracionário0,47 e assentamento normal da câmera. Não há escrita no ator, câmera ou alvo depois da aproximação. Um Space real e nove ticks de60Hz chegam ao instante bruto150ms, com evento140ms, duração475ms, HP20→19, custo4, starter e um marcador de contato. O Driver para nesse instante. A UI interrompe somente seu processador de toast por tempo real. Os dois controles são `current_k2` e `literal_old_k3`; a fixture consulta a pose visual com `super(...,0.6,...)` somente no segundo. O relógio lógico, captured clip, fases de início e cinco corpos distintos não são modificados.

Cada um dos22 quadros contém o viewport original960×540, formato real RGBA8(5), SHA do readback antes do encoder, SHA PNG e igualdade dos pixels após decodificar o PNG. O relatório separa `logical_key=2`, tempo/fase lógicos e `displayed_source_frame/phase`. Registra fontes/crops, rig literal, ferramenta starter, comandos e bounds finitos, pegas com tolerância2px somente quando visíveis/ativas, mineralpose, seleção/célula/intenção/marcador, transform da câmera, feet e ordenação observada. `frame.mineral_presentation.draw_rect/reservation_world` fornece a apresentação real em ambos os modos; no normal mantém a diferença explícita entre raster arredondado e geometria runtime. A secundária NW permanece inativa.

As fontes antes/depois incluem perfil e48PNGs, os sete perfis/fontes minerais, as quatro definições/fontes normais, proposta/rawK3, cadeia de scripts reutilizados, runtime, catálogos/pointer e projeto. O slot `user://nw_contact_static_<pid>_<usec>` é novo e separado; a remoção aceita somente os quatro nomes esperados e nunca usa exclusão recursiva. O save_override anterior é restaurado após teardown.

Leitura estática do autor confirmou todos os paths literais existentes e preservação byte-exata dos dois scripts EW históricos, Main909, Gamef3a, World793 e projeto5bb. Parser, bootstrap, aproximação física, formato GPU, foco e22 readbacks permanecem dependentes da execução nativa. A comparação estática não aprova ciclo, trajetória, novoK3, contato físico exato, arte final ou publicação; os limiares de distância entre metal e mineral serão analisados externamente nos pixels originais.
