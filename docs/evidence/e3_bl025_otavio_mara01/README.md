# BL-025 — Otávio e Mara

Otávio vira a página do livro da Aurora. A conversa mostra a planta do caminho e dá acesso ao livro. Consultá-lo antes de falar com Rony mantém a entrada fechada. O morador reconhece o pedido **Corrimão primeiro** antes e depois da entrega. Doze madeiras entregues no posto ou no pátio pagam 160 ouros e instalam o corrimão.

Mara gira um cristal e passa um pano sobre a faceta. O retrato mostra a fissura. A conversa dá acesso à loja, ao mostruário e ao pedido **Uma nota rachada**. Entregar os quatro cristais paga 240 ouros e atualiza a etiqueta. Os cinco botões cabem dentro do diálogo a 960 × 540. [Diálogo em jogo](mara_dialogo.png)

## Capturas da prévia E3

| Morador | Movimento | Trabalho | Conversa |
| --- | --- | --- | --- |
| Otávio | [Oito direções](otavio_oito_vistas.png) | [Livro da Aurora](otavio_livro.gif) | [Planta do caminho](otavio_conversa.gif) |
| Mara | [Oito direções](mara_oito_vistas.png) | [Faceta](mara_faceta.gif) | [Fissura](mara_conversa.gif) |

[Livro antes do encontro com Rony](otavio_03_livro_fechada.png) · [Corrimão instalado](otavio_05_corrimao_instalado.png) · [Entrega dos cristais](mara_04_entrega.png) · [Mostruário após recarregar](mara_05_etiqueta.png) · [Ateliê na chuva](mara_06_lapidacao_na_chuva.png)

As pranchas e os GIFs recortam as capturas do Godot Compatibility a 960 × 540 e usam ampliação por vizinho mais próximo. Os GIFs mantêm a cadência dos clipes. O retrato tem uma pausa no último quadro para leitura.

## Verificação

| Percurso | Resultado |
| --- | --- |
| [Posto dos Mineiros](posto_grafico.txt) | Livro e pista de Rony, coleta, entrega, passagem com corrimão e recarga |
| [Entrega no pátio](entrega_no_patio.txt) | Recompensa, corrimão e persistência quando a entrega é feita do lado de fora |
| [Ateliê](atelie_grafico.txt) | Gesto, botões dentro do diálogo, compra, entrega, recarga e retorno na chuva |
| [Quarto de Mara](quarto_mara.txt) | Repouso e recarga com o pedido aberto, entrega posterior e mostruário |
| [Pensão dos Trabalhadores](pensao.txt) | Reteste da travessia e do descanso de Otávio |

Os dois percursos gráficos passaram por 48 trechos retos e 42 curvas a 30, 60 e 144 Hz. A diferença no apoio mantido nas curvas chegou a 1,41 px. A auditoria registra quadros com sola encoberta nas diagonais de Mara. Nenhum quadro de marcha apresentou um grupo de mais de dois pixels separado da silhueta. [Auditoria dos recortes](recortes.txt)

Para testar, execute `./tools/play.ps1 -E3Preview`. Os ensaios de `tests/test_e3_exteriors.gd` usam `-- --e3-preview --otavio`, `--otavio --outdoor-handover`, `--mara`, `--mara-home` ou `--boarding` em progresso temporário.

[Fontes, prompts e hashes](../../../assets/art/e3_otavio_mara/provenance.json) · [Composição da marcha e do trabalho](../../../tools/compose_otavio_mara_preview.py) · [Composição dos retratos](../../../tools/compose_resident_dialogues.py)

