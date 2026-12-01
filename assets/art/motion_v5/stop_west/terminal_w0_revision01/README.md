# Terminal O de três chaves — RETIDO

21/10/2026. Piloto **somente CPU**, W0 literal→W0revision01→idle literal, tempos45/45/75ms, total165ms. Nenhuma chave, pose, registro, offset ou hold foi acrescentado. O [parecer do autor](AUTHOR_REVIEW.md) retém a transição para idle pelo salto de orientação/volume do conjunto.

| Taxa de amostra | Total | W0 / revisão / idle | Primeira revisão | Primeiro idle |
| --- | ---: | --- | ---: | ---: |
| 30Hz | 5 | 2 / 1 / 2 | 66,667ms | 100ms |
| 60Hz | 10 | 3 / 3 / 4 | 50ms | 100ms |
| 144Hz | 24 | 7 / 6 / 11 | 48,611ms | 90,278ms |

Os tempos das chaves continuam45/90ms. A tabela mostra quando a amostragem `t=n/Hz` as observa, usando comparação racional exata e somente t<165ms. Não há interpolação, repetição artificial, idle extra ou nova chave no fim.

- `keys_native_1x/3x.png`: três fontes alinhadas pelos próprios pivôs/registros, sem correção de bounding box.
- `timeline_30hz/60hz/144hz_native_1x/3x.png`: todas as amostras consecutivas, com instante e chave indicados fora do personagem.
- `keys_CPU47_1x/3x.png`: diagnóstico separado na densidade47/56. Não é Main/Godot nem prova de equivalência de raster.
- `terminal_exact165ms_CPU_1x/3x.apng`: três chaves, durações45/45/75ms e **uma passagem**, sem reinício idle→W0. As durações foram relidas do arquivo, não inferidas pela reprodução em algum visualizador.

`sources_and_metadata.json` guarda caminhos/hashes e números literais: canvas64×64, pivô(32,60), W0/revisão registro(0,1), idle(0,0), escala-base56. A revisão é a fonte original do Workbench5206fd13…; não foi redesenhada. `samples.json` guarda todos os instantes exatos e seleções. `integrity_observation.json` registra apenas fatos de fonte/amostragem, sem converter isso em aceite artístico.

Resultado: a revisão antecipa parte do rosto, mas a rotação mais forte de ombro/peito/braço/quadril/apoio continua concentrada no idle aos90ms. A lacuna não é corrigida aumentando o hold. **Não criar candidato run_stop nem vincular O3 neste pacote.** W4 e prefixos0/4/5 não foram usados. Próxima decisão pertence à coordenação; nenhuma quarta pose foi autorizada ou pintada.

Custo0, nenhuma chamada de serviço. Sem Godot/import/GPU/controlador/catálogo, mudança de idle normal, runtime ou project.godot. As quatro caudas e o plano S suspenso permanecem intactos. `preservation.json`/`index.json` fecham os bytes; revisões posteriores devem ficar em pasta irmã.
