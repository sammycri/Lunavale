# L no Main — entrega estática encerrada

A coordenação aceitou os três holds reais após revisar pixels1×/4× e mãos8×. A mão livre(45,35) aparece abaixo e separada da haste; a primária(37,34) conduz a ferramenta E60°. `secondary_active=false` permanece literal. Não houve novo desenho, transformação por minério, fechamento, curva ou ciclo.

## Caminho e resultados

Main iniciou cada transação por `begin_free_tool_action(3)` e comprometeu um MiningVisual real com o profile E proposal02 inalterado. O seletor do probe mudou somente `motion.phase` para.30. O relógio real permaneceu em0, ações/atualizações físicas não avançaram e a fonte foi `authored_preparation`. C1 literal em.39/.40 serviu apenas à fronteira canônica do holder; não prova ligação temporal.

| Tentativa | Verificações | Quadros | Fontes | Resultado |
| --- | ---: | ---: | ---: | --- |
| headless01 | 854 | 0 | 377 | Sem falhas, antes/depois estáveis |
| gpu01 | 1747 | 45 | 377 | Sem falhas/avisos, antes/depois e snapshots exatos |

Foram capturados3 holds de15 frames a960×540. Dentro de cada hold, todos os frames do viewport são pixel a pixel idênticos. Main/compositor realizou30 chamadas de desenho semântico e49 consultas de ordenação; o contexto de minério à frente foi particionado pelo caminho de mundo, sem uma segunda rotina de desenho.

O erro primário observado foi0,72146 px. O erro da secundária geométrica seria5,02273 px, explicitamente **inativo**, não uma pega aprovada. A ponta autoral tem raio de chão27,7111 px, fora do25 ativo, por intenção de preparo. Esses dados não são teste de segurança do solver em toda atualização: o hold não avançou o relógio nem procurou causar dano.

O preview do próprio Main encontrou o cobre no contexto à frente e produziu partição nativa; limpo e minério atrás não dividiram a pose. Nenhum `active_mining_contact` foi injetado para fabricar esse resultado. Recursos são fixtures visuais de cobre de produção, em posições relativas fixas(20,+6)/(20,−8); não há alegação de exploração ou contato físico.

## Profundidade e preservação

Antes do primeiro Godot foi identificado e corrigido o depth +1 do braço próximo preparado, que o promoveria inteiro sobre o minério. O original de8 arquivos está preservado em `prepared_original01/`. Somente6 campos mudaram no fixture — núcleo/far/near em cada repetição L — para−3/−2/0. `primary_front` ficou20 e a ferramenta10/−10. Ordem interna, fontes RGBA, palmas, transforms, C1 e perfil ficaram exatos. O observador passou a recusar qualquer corpo positivo além do subconjunto próprio da palma/cuff primários.

Não houve importação, exportação ou edição de core, teste, catálogo, launcher, projeto ou PNG. Texturas resolveram pelo ResourceLoader/ArtLibrary nativos. O slot temporário foi limpo e o teardown liberou cena/áudio. O exame da arte continua44/45: o cuff diagonal recebeu julgamento favorável, sem alterar a medição4-adj.

## Evidências

- `evidence/gpu01/L_Main_contexts_1x.png` e `4x`: três contextos reais.
- `evidence/gpu01/L_clean_Main47_4x.png`: personagem limpo, raster real.
- `evidence/gpu01/L_hands_Main47_8x.png`: mão livre/cabo e cuff.
- `evidence/gpu01/frames/`:45 PNGs originais completos.
- `evidence/gpu01/review.mp4`:960×540,30fps,45 frames/1,5 s; SHA256 `7a3d7ad954d2bdf9264f00e1081614f3dc34e9fcf59ddb8cc922194cee82251f`.
- `result.json`, `media_audit.json`, `engine.log` e `command_result.json`: dados observados e execução.

As pranchas ampliam/cortam apenas PNGs capturados; nenhuma composição CPU substituiu o Main. Os377 snapshots são os bytes utilizados na captura. README/ledger foram atualizados depois para registrar a conclusão; a auditoria final lista essas duas diferenças documentais esperadas e confere os demais fontes atuais. O aceite é estático: não encerra B→L→C1, fechamento dos dedos, cadência, retirada ou gesto completo.
