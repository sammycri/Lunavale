# Interface e mapa da fatia vertical

23/11/2026 · Godot 4.7.2 Compatibility no Windows. As capturas usam a prévia E2 em progresso separado, em janela de 1100×720 e de 800×450 durante os testes por toque.

| Tela | O que foi verificado |
| --- | --- |
| [Título](01_titulo.png) | A Casa do Recomeço dá contexto à tela. As ações e o estado do progresso têm áreas próprias. |
| [Prólogo](02_prologo.png) | A história e os comandos ficam lado a lado antes de entrar na fazenda. Cada aba tem instruções para um dispositivo. |
| [Mapa por teclado](03_mapa.png) | M abre o mapa na localização atual. Da fazenda, selecione Lunavale para ler a estrada leste e as conexões da praça. Ao atravessar a fronteira a pé, o marcador passa para Lunavale. |
| [Diário](04_diario.png) | O objetivo ativo fica separado dos pedidos, do histórico de conclusão, dos moradores e do mapa. Esc volta ao diário quando o mapa veio dele. |
| [Mochila](05_mochila.png) | A moldura e as abas diferenciam a mochila dos demais menus. A grade, as categorias e as ações de item continuam acessíveis. |
| [Pausa](06_pausa.png) | A pausa lateral mantém a maior parte da cena visível. Start, direcional e A abrem o mapa. B volta à pausa e depois ao jogo. |
| [Controles em Opções](07_opcoes_controles.png) | A aba de toque abre por padrão quando o controle na tela está ativo. Tocar em Controle muda para os comandos do gamepad. |
| [Mapa por toque](08_mapa_toque.png) | O mapa continua dentro da área segura simulada com margens de 42, 22, 38 e 22 unidades. Pedra Clara mostra a conexão nordeste com a Aurora. |
| [Diálogo](09_dialogo.png) | Retrato, fala e respostas ocupam a faixa inferior. A praça e Célia ficam visíveis acima. |

O teste usa eventos de teclado, mouse, gamepad e toque. Verifica foco e limites de layout, posição atual, conexões, viagem entre lugares visitados e retorno à tela de origem. A viagem rápida aparece após a visita, na superfície. No segundo piso da Aurora, o mapa indica o piso, aponta a escadaria e permite voltar ao jogo dentro da mina. [Teste](../../../tests/test_e2_vale_interface.gd) · [Teste de janela e ponteiro](../../../tests/test_e2_display_layout.gd)

Para acessar a prévia, use `./tools/play.ps1 -E2ReviewPlaytest`. M abre o mapa. Por controle ou toque, escolha **Pausa → Mapa**. A ajuda fica no prólogo e em **Opções → Controles**.

O playtest e o parecer artístico da fatia estão em BL-022.03 e BL-022.04, na E7. Remapeamento e organização de atalhos por arraste estão no BL-050. [Backlog](../../21_backlog_producao.md#bl-02202-provar-menus-mapa-e-ajuda-de-controles-na-fatia)

As 84 suítes da bateria canônica passaram individualmente, incluindo a campanha de 18 capítulos. O relatório agregado ficou sem aceite de integridade porque quatro fontes de teste da E2 mudaram em paralelo durante a execução. As fontes de produção conservaram seus hashes. O teste separado de feedback de combate passou 59 verificações. [Registro e alterações de fonte](regressoes.json)
