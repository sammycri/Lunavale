# Revisão conjunta do controlador

A candidata importada passou **249 verificações em três sessões** a 30, 60 e
144 Hz, com 27.330 eventos de entrada. O percurso começou no título e usou
caminhada e corrida nas oito direções, dash e repouso. Os sete gestos foram
exercitados com trocas de slot, pausa, retomada e cancelamento da pesca. Após
o combate no Bosque, o roteiro caminhou até Rony, abriu a Mina da Aurora em
diálogo, entrou e saiu pelos gatilhos físicos e salvou na superfície. Cada
sessão encontrou cobre gerado, conservou a mira ao trocar para a espada e
descobrou a marca dentro da célula atingida. O percurso atravessou mapas
reais e usou três alvos declarados no trecho base; o cobre da mina foi
gerado pelo próprio jogo. [Recibo consolidado](receipt01.json) ·
[Relatórios dos três relógios](native_route_reports01.zip)

## Revisão de desenho e cobertura

O [vídeo contínuo a 1×](joint_continuous_1x.mp4) recompõe 7.746 passos do
controlador a 60 Hz, com escala, origem, recorte, giro e ordem de desenho dos
comandos registrados. O fundo quadriculado marca a escala de mundo e a
faixa superior indexa mapa, relógio, direção e gesto. Os recortes mostram
a enxada descendo, a mão de semeadura soltando o grão, o fluxo e a
picareta nas duas áreas, a boia submersa, a abertura da rede e o começo do
corte da espada. O round-trip de walk/run/dash usa as poses do catálogo
publicado. A ordem do minério segue sua âncora de chão. A [prancha de marcos](joint_contact_review_1x.png)
facilita o exame nas poses de contato. O mapa completo, barras, painéis e
gestos de toque são avaliados pelos ensaios nativos separados.

| Família | Direção na rota | Matriz que amplia a cobertura |
| --- | --- | --- |
| Enxada | Sul | Oito vistas × quatro materiais da [publicação](../../e1_hoe_publication_20261030/final_gate01.json) |
| Semeadura | Sul | Oito vistas, corpo e grão compartilhados no [gate](../../e1_seed_publication_20261030/final_gate01.json) |
| Rega | Sul | Oito vistas × quatro materiais no [gate](../../e1_watering_publication_20261030/final_gate01.json) e oito trocas de arte no [ensaio de metadados](../../e1_tool_metadata_variant_20261120/receipt01.json) |
| Picareta | Sul na fazenda, nordeste no depósito gerado | Oito vistas × quatro materiais na [compilação importada](../../e1_mining_release_verification_20261120/visual_matrix_receipt01.json), com [parecer de impacto](../../e1_mining_release_verification_20261120/independent_contact_review01.md) e [campanha](../../e1_mining_release_verification_20261120/full_campaign_receipt01.json) |
| Vara | Leste | Oito vistas de lançamento, espera e recolhimento nos [ensaios da vara](../../e1_rod_normal_support_20261111/README.md), com equipamento visual compartilhado |
| Rede | Sul | Oito vistas, captura válida e erro junto à abertura no [bosque da cena normal](../../e1_net_vertical_retake/normal_forest01/receipt01.json), com equipamento visual compartilhado |
| Espada | Sul | Oito vistas × quatro materiais na [publicação](../../e1_sword_full_gate/local_sword_release01.json) |
| Movimento | Oito vistas de walk/run, um dash e retorno a idle | [Locomoção publicada](../../e1_runstop64_20261030/independent_release80_QA01/review01.json) completa apoios, paradas e transições |

Os SHA-256 no recibo ligam a rota aos mesmos seletores publicados da enxada,
semeadura, rega, vara, rede e espada. A picareta usa o perfil V4 por
carregamento normal na candidata. A revisão inclui todas as poses executadas
nesta sessão, com cobertura adicional nas matrizes individuais.

## HUD, toque e interrupção

- O controlador V4 passou 59 controles no layout a 960×540 e 640×360. A barra
  oeste preservou a associação com o inimigo e seu corredor ficou livre de
  parede. Dano bruto de 8 e dano após defesa de 2 produziram as cifras
  correspondentes. Invulnerabilidade e bloqueio por parede passaram.
- O V4 também passou 40 controles de joystick, dois dedos, toque emulado,
  troca de slot, suspensão e Continuar. A regressão de toque anterior tem os
  três relógios e o mesmo adaptador. [Controle anterior](../../e1_joint_touch_route_20261112/README.md)
- A mira da rega sob o ator e sua limpeza no movimento já passaram no
  [ensaio de pixels](../../e1_joint_reticle_20261111/README.md). No percurso,
  a picareta respeitou a célula selecionada, o efeito expirou ou foi limpo pela
  mudança de região e a recompensa ficou no inventário.
- A auditoria das quebras encontrou cinco sobreposições do texto mineral.
  Após reaproveitar o módulo de avisos, 16/16 quebras colocaram exatamente
  um aviso fora da silhueta. A entrega focal inclui a prova antes/depois e o
  patch para a integração. [Avisos minerais](notice01/README.md)

## Reprodução

Materialize os scripts deste diretório em `tests/` de uma cópia privada do
[espelho importado](../../e1_mining_release_verification_20261120/README.md).
Execute `test_joint_full_candidate01.gd` pelas opções de evidência e de taxa
já usadas pela [bancada base](../README.md), com pasta inédita para cada taxa.
O [compositor](compose_joint_visual01.py) lê o arquivo `frames01.jsonl` gerado
pelo ensaio a 60 Hz ou o [registro compactado](commands_60hz01.jsonl.gz).

Os scripts e o vídeo desta rodada correspondem ao Main V4
`9f841364`. O patch do aviso é uma revisão focal posterior e o teste
integrado deve ser repetido sobre a composição final do Main após aplicá-lo.
