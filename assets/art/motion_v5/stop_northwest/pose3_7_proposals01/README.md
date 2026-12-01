# Parada noroeste — propostas próprias NW3/NW7

23/10/2026. Duas hipóteses de seleção de fontes para BL-011.03, preparadas a partir das poses e vizinhos **NW**, sem aceites herdados deNE, novos sprites ou motor. Metadados respeitam o formato consumido por`tests/review_run_stop.gd`; esse harness não foi executado nesta autoria.

| Entrada | Rota | Holds autorais | Total |
|---|---|---|---|
| NW3 | R3→W0→idle | 40/70/75ms |185ms |
| NW7 | R7→W4→idle | 45/70/75ms |190ms |

**NW3.** R3 já recolhe a extensão inicial e baixa o braço próximo. W0 oferece uma plantada com as mãos junto ao corpo e pelve/roupa da vistaNW. Idle estende essa compressão sem o giro dominante de perfil que reteve a parada oeste. R2 conserva a passada mais aberta eR4 reabre o braço/apoio oposto; não foram incluídas apenas por serem vizinhas. O risco principal éR3→W0 telescopar a dobra do joelho ou trocar a perna em vez de recebê-la. A emendaW0→idle precisa continuar lendo como extensão/assentamento.

**NW7.** R7 recolhe a outra metade enquanto os contrabraços ainda estão abertos. W4 baixa o braço próximo e recebe a perna livre; o idle termina o fechamento. R6 conserva extensão eR0 arma a metade seguinte, portanto não foram usados para reintroduzir uma passada. O risco próprio é o fechamento conjunto dos braços e botas virar redução brusca de membro, troca do apoio ou arrasto. Nesse caso a proposta deve ser retida para ponte própria; não corrigir por offset, duração mais longa ou empréstimo deNE.

Os70ms do intermediário são uma hipótese autoral inicial para tornar a plantada visível antes do repouso; não são medição de referência nem mecanismo para esconder corte. Os clips têm identidadeNW e roupas próprias: nenhuma imagem foi espelhada ou transplantada deNE. A existência de rotas de mesma ordem em outra vista não aprova estes apoios.

Foram examinados o [inventárioNW literal](../../stop_diagonals/source_inventory01/up_left_native_3x.png), chaves e vizinhos em1×/3×, e as cronologiasCPU30Hz. A leitura de autoria não encontrou um salto dominante de orientação/roupa que impeça a próxima revisão independente. As duas rotas permanecem **propostas**, sem aprovação artística, controlador, publicação ou cobertura adicional.

Cada quadro conserva canvas64², pivô32,60 e registro real: runNW(0,1), walkNW0/4(0,2), idleNW(0,0). A composição documental usa um pé de referência fixo e aplica esse registro literalmente; não alinha silhuetas porbbox. Os bboxes registrados indicam run3 com limite inferior−2px, run7−4px, intermediários/idle0px; o topo passa−55→−54→−55px nas duas rotas. Esses limites dealpha são diagnóstico2D, **não prova de chão, carga ou anatomia3D**.

[source3/candidate.json](source3/candidate.json) e [source7/candidate.json](source7/candidate.json) restringem`transition_from` à própria entrada. Os respectivos`provenance.json` registram quadro literal eSHA;`timeline.json` usa frações racionais para selecionar fontes a30/60/144Hz. As três fontes aparecem antes do fim em todas essas cronologias; as duas amostras posteriores são somente hold diagnóstico. As pranchas`CPU_*` reproduzem essa seleção sobre fontes nativas, sem rasterGodot, percurso ou filme de atuação.

[readback01.json](readback01.json) confirma22 inputs estáveis, resolução de catálogoNW idêntica ao inventário e26 saídas de diagnóstico. [prepare01.py](prepare01.py) recusa sobrescrever um recibo anterior. Zero gerações/custo, edição dePNG de jogo, importação, catálogo, persistência, pivô, registro ou engine. As montagens são evidência analítica a partir dos pixels existentes; não são novos assets de produção.

Próximo gate: QA e coordenação revisam independentemente cada rota e risco. Se favorável, root pode executar o controlador com posição mundial imóvel, emendas de entrada literal, pausa/interrupções/colisão e30/60/144. Nenhuma fase, taxa ou rumo recebe aceite antes disso. Paradas já aprovadas e propostas retidas continuam preservadas; nenhuma família parcial é publicada.
