# Origem de FX: testemunho de pixels, quatro poses registradas

Diagnóstico CPU com confronto dos PNGs GPU originais; `is_gate:false`. Nenhuma fonte, posição, registro, rotação, face, regra de dano ou alcance foi alterada. A tabela usa sobreposição positiva no raster1×; tangência de canto fica registrada separadamente.

| Amostra | Pixel da pedra sob landmark / alpha | Cabeçote ∩ pedra / visíveis GPU | Candidato de FX em world | Resultado |
|---|---|---:|---|---|
| S03_border | [60, 18] / 0 | 0 / 0 | nenhum | sem pixel comum; witness falso |
| S03_near | [60, 24] / 255 | 8 / 8 | [977.5, 366.5] | witness verdadeiro nesta pose |
| east_bottom_center | [14, 51] / 255 | 35 / 35 | [938.5, 389.5] | witness verdadeiro nesta pose |
| east_bottom_first_collision | [18, 51] / 255 | 54 / 54 | [942.5, 389.5] | witness verdadeiro nesta pose |

**Borda S03:** o landmark cai no transparente, mas existe um contato apenas de canto: pixel metálico world[976,361], fonte[104,9], e pixel rochoso world[975,362], fonte[57,19], compartilham o vértice[976,362]. Ambos estão visíveis no PNG GPU. Distância entre centros√2; área de sobreposição zero. Isso explica a aparência de encostar e não autoriza promover a tangência a sobreposição. Não se afirma um vão amplo nem se dilata a máscara para passar.

**Próxima S03:** existe interseção real. O candidato[977.5,366.5] pertence ao metal e ao host no mesmo pixel world; a faísca atual[970.8923,365.2115] está a6.732px dele. E centro/próxima já têm candidatos a0.565px dos efeitos frontais testados. Portanto mover toda faísca para o landmark sem testemunho ainda produziria origem falsa na borda.

**Método mínimo:** crop fixo de cabeçote por vista, independente do alvo: S local[7,8,18,7], E[8,5,13,12], dentro da vista K2[80,0,40,56]; somente metal e seu contorno, sem cores de madeira/cabo. Inversa da afim do comando FGdepth10 nos centros world[x+.5,y+.5], mantendo o mesmo fator/rotação/origem/segmento. Pedra: PNG80×80 registrado em draw_rect[927,346,67,67], sem usar o polígono da face. Camadas de mãos posteriores não cobrem os pontos candidatos. O PNG da pedra não tem camada de sombra separada; sombras do mundo não entram na máscara. Oito/trinta e cinco/cinquenta e quatro pixels correspondem também ao metal visto nos PNGs, considerando o overlay normal da mina5% e quantização≤1/255 por canal, sem tolerância geométrica.

**Proposta isolada:** um `ContactFXWitness` pode receber as máscaras por vista e os comandos/registro já resolvidos, produzir somente `{witness,point,source_pixels}` e recusar o efeito se não houver interseção visível. Não recebe/retorna permissão de hit, HP, custo ou tier; `super.resolve_resource` e R8/tileID continuam sua autoridade. Sem snap, nearest-entidade, mudança de alcance ou fallback para polígono. O caso de canto é uma decisão visual separada ainda não aprovada. Este diagnóstico não cobre NPCs, oclusão arbitrária, outras vistas/tiers ou alcance contínuo.

**Arquivos:** `proof01.json` contém as origens, comandos, hashes completos, todos os pixels comuns e a tangência. `witness_masks_aux01.png` mostra recortes dos PNGs originais e máscaras CPU em nearest4×: pedra verde, metal azul, interseção amarela. Não é nova captura nem edição dos originais. `source_pixel_probe01.py` reproduz somente esta leitura CPU. As quatro imagens GPU originais e as três fontes foram abertas; todos os bytes originais foram reconferidos ao terminar.

| Amostra | PNG GPU original | SHA256 |
|---|---|---|
| S03_border | test-results/e1_s03_main_contact_20261030/gpu01/native/still_03.png | 21577e430c5f52fdc9f0def4f396aef1f170f412484942b0b237c486d50fb366 |
| S03_near | test-results/e1_s03_main_contact_20261030/gpu01/native/still_05.png | 49e3ad443a5213e23ebd5bf162f6dd3e36f85498344830d5ef804e6ffc0f30a2 |
| east_bottom_center | test-results/e1_copper2x2_20261029/front_feedback_gpu01/native/frame_00134_case04_cycle0_gesture_tick.png | 2f45d763adee43ff0a2d0fb152a537c156fbb5daf6de0bae3b5ee7c46b7c4865 |
| east_bottom_first_collision | test-results/e1_copper2x2_20261029/front_feedback_gpu01/native/frame_00165_case05_cycle0_gesture_tick.png | ba8c3095f2491e1885ba7bbf4fdb9a4ab06439eb817cbe34e5deed19398c6d2c |

Fontes: cobre `23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f`; ferramenta S `261027ed389cdc18ee4136b2569f2fe5e560d118b54d14c19aa5aaef54bef6eb`; ferramenta E `4cbf58068a49bf8e221dde9145617fea0565c4b2154199cf4398962193786313`. Caminhos completos e pins dos reports/camadas estão no JSON. Nenhum motor, janela, importação ou código runtime novo foi executado/escrito.
