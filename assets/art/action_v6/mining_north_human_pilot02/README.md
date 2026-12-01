# Piloto norte humano e projeções da picareta

Estado: **experimental, sem publicação**. As ferramentas `tool_volume*`, `tool_contact01` e `tool_pitches*` são estudos provisórios e não devem ser promovidas como arte final. A confirmação de Sammy em23/10 exige aparência própria de Lunavale nas picaretas inicial, cobre, ferro e lunar. Cartão único: [BL-011.05](../../../../docs/21_backlog_producao.md). A instrução do usuário exige sprites adequados a todos os ângulos; a referência local possui quatro direções, enquanto Lunavale conserva oito vistas próprias.

## Como experimentar a animação

Na pasta do projeto, execute no PowerShell:

```powershell
./tools/play.ps1 -MiningNorthReview
```

Abre uma revisão interativa com repetição automática, tamanho do jogo e ampliação4×. Espaço reinicia o golpe; P pausa/continua; setas esquerda/direita selecionam as cinco poses; R liga/desliga repetição; Esc fecha. Os botões também permitem velocidade1×/0,5×/0,25× e comparação do corpo com/sem ferramenta.

Esse modo carrega as fontes candidatas somente para revisão visual. Não carrega Main, não lê/grava o progresso e não troca os catálogos normais. Norte e picareta inicial apenas; recolhimento ainda provisório. Não é o teste de gameplay na mina. Pode ser experimentado antes de publicar a família inteira.

Corpo e ferramenta são fontes separadas. A troca de tier substituirá arte/metadados da ferramenta, preservando o movimento corporal e a geometria das pegas de cada projeção. Inclinação em profundidade requer projeção própria; girar um PNG lateral não a substitui. Compartilhar uma chave só é admissível quando a orientação física for a mesma. Não há obrigação artificial de gerar 160 imagens distintas.

| Vista | Fonte corporal | Ferramenta nova | Próxima dependência |
| --- | --- | --- | --- |
| N | Cinco poses em `body_generation01/raw01` | Estudos `tool_volume01/02`, `tool_contact01`, `tool_pitches01/02` | Fechar recolhimento, coerência da pega oculta e ciclo norte |
| NE | Preservada na família anterior | Planejada | Piloto N aceito |
| E | Piloto aprovado preservado | Rever quais projeções existentes continuam adequadas | Piloto N aceito e composição própria |
| SE | Preservada na família anterior | Planejada | Piloto N aceito |
| S | Preservada na família anterior | Planejada | Piloto N aceito |
| SW | Preservada na família anterior | Planejada | Piloto N aceito |
| W | Preservada na família anterior | Rever projeções existentes e assimetria | Piloto N aceito e composição própria |
| NW | Preservada na família anterior | Planejada | Piloto N aceito |

Depois do piloto N/starter: completar as outras sete composições em lotes pequenos; derivar/revisar starter, cobre, ferro e lunar com registro compatível; validar a família inteira antes de publicar. Preservar corpos não transfere automaticamente o aceite às novas composições. O mapa detalhado vista/chave está no [contrato de projeções](../../../../docs/evidence/e1_tile_alignment_20261022/north_body_rig02_plan01/tool_projection_family_map01.json); ele é planejamento, não inventário de sprites prontos.

## Candidata própria atual

`tool_lunavale01` recupera as duas pontas curvas estreitas e as sete cores da picareta inicial própria do jogo. Remove a face larga parecida com o exemplo do usuário e fornece uma retirada K4 própria. A referência de identidade foi somente `action_v5/equipment/pickaxe_short_tail01/east.png`; nenhuma imagem enviada pelo usuário ou sprite extraído foi entrada do serviço. O Workbench nativo produziu a candidata com zero gerações incluídas e US$0. A aparência ainda é candidata, não master final de todos os tiers.

A bancada agora carrega `fixture_pending01.json`, sete PNGs com hashes conferidos, cinco poses e cinco descritores apenas starter. K2/K3 compartilham o mesmo pitch; K4 é distinto da descida. O [parecer de fonte](../../../../docs/evidence/e1_tile_alignment_20261022/qa_N_Lunavale_tool_source01_review.md) e a [revisão de dois ciclos](../../../../docs/evidence/e1_tile_alignment_20261022/qa_N_Lunavale_cycle01_review.md) liberam **somente o Main isolado N/starter**. Mãos/impacto ocultos continuam inferidos; rig, família, demais vistas/tiers e publicação seguem pendentes.

## Fontes e limites observados

- `body_generation01`: cinco PNGs originais de uma única geração PixelLab, custo confirmado de três incluídas e US$0. Referência visual enviada: apenas o idle próprio. Não foram enviados sprites extraídos ou imagens do usuário para geração.
- `tool_volume02`: a adze próxima agora tem terminal achatado, mantendo ponta distante, soquete e paleta. Aceite restrito a estudo de pré-composição.
- `tool_contact01`: hipótese de forte encurtamento em profundidade. A distância geométrica de0,4184px ao ponto previsto não prova contato óptico: o corpo encobre essa fonte na estática K2.
- `tool_pitches01`: retido. Na composição, K0 parecia uma ponta sobre o cabelo e K1 perdia a leitura da ferramenta.
- `tool_pitches02`: cabeçote e haste útil redesenhados para a preparação. O cabo termina dois pixels depois da pega inferior; a extensão fica entre pega e cabeça. K2/K3 preservam o contactstudy RGBA, com deslocamento de origem dentro do atlas maior; K4 reutiliza provisoriamente o avanço e continua pendente. São três desenhos distintos em cinco slots, sem afirmar arco físico completo.

As dez coordenadas corporais P/S pretendidas são guias ocultas, **não palmas observadas**. Os ensaios ópticos deixam a secundária inativa para inspecionar perspectiva; isso não certifica pega de duas mãos nem autoriza esse contrato em produção. Não trocar a visibilidade/profundidade para esconder defeitos.

As pranchas Godot usam o `SemanticRenderer` real, escala comum47/56, sem deslocar ator/alvo ou escalar a ferramenta por chave. São inspeções estáticas fora do Main e não comprovam gameplay, fluidez, ciclo contínuo ou suporte a tiers. O GIF nativo usa480ms por granularidade10ms do serviço; o plano temporal do jogo permanece475ms,100/40/40/220/75.

Receitas, recibos, custos e hashes acompanham cada fonte. Os estudos nativos de ferramenta custaram zero gerações incluídas e US$0. O ponteiro normal da mineração não foi alterado.


## Piloto no jogo com progresso separado — 23/10

`./tools/play.ps1 -MiningNorthPlaytest` abre Main com título, nova história e controles normais. Somente a apresentação N/starter usa esta candidata. O launcher exige fixture8cd009 e gate independente, verifica hashes antes de abrir e cria slot exclusivo em `user://playtests/north_human_*`; o progresso da campanha normal não é carregado nem substituído. A bancada `-MiningNorthReview` continua disponível.

O [parecer focal Main](../../../../docs/evidence/e1_tile_alignment_20261022/qa_N_Lunavale_Main01_review_readable.md) leu352PNG e dois ciclos em quatro casos declarados: vazio/pedra, catálogo normal/piloto registrado. Verificações3374/0, um evento de efeito por golpe, energia/HP corretos e retorno ao repouso. Isso autoriza autoria das demais projeções, com novo gate para cada composição. Rig inferido, master definitivo, contato oculto, outras vistas/tiers e família continuam sem aceite. O ensaio automatizado usou arena/spawn declarados; não foi teste humano de descoberta.
