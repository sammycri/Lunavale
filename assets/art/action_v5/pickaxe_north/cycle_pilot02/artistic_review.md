# N03 completo por input — parecer artístico do autor

**RETIDO para gesto.** A sequência já é executada pelo jogo, mas ainda não comunica uma picaretada pesada de forma clara. Concordo com o [parecer da coordenação](coordination_review.md) e não proponho completar outros rumos a partir deste lote. Os checks técnicos não encerram esse defeito.

Inspecionei os PNGs consecutivos0..15 do primeiro golpe,32..47 do segundo e64..79 do vazio, em1× e recortes4× dos mesmos pixels do Main. Também conferi os quadros3 e7 ampliados individualmente. Os filmes foram codificados/verificados como96quadros30fps; não alego reprodução do MP4 como substituto desta inspeção. [Sequência natural contínua1×](evidence/input_gpu01/natural_consecutive00_15_1x.png), [segundo golpe](evidence/input_gpu01/second_consecutive32_47_1x.png), [vazio](evidence/input_gpu01/empty_consecutive64_79_1x.png).

## Esforço, braços e identidade

O maior movimento visível acontece na chegada: cabeça/ombros vão para a direita até a inclinação já existente. Na primeira amostra após o início, fase0,0794, o torso já está quase todo inclinado. Depois, entre a elevação0,1587 e o primeiro toque0,4323, o desenho de camisa/correia/quadril se mantém parecido. Os poucos pixels de nod da cabeça e do cabelo substituem a sensação de carregar e transferir peso. Falta oposição perceptível entre quadril, tronco e ombro, compressão e resposta ao golpe. Preservar literalmente toda a parte inferior nos estudos anteriores acabou restringindo a atuação; isso não é requisito do usuário nem deve continuar como premissa do próximo corpo.

A secundária sai para o lado direito e sobe nos primeiros quadros; esse alcance é percebido. Depois, ambos os braços passam para trás do corpo, e a primária quase não comunica um arco. Há mangas/punhos/palmas reais nas fontes e o encaixe é correto, mas a continuidade que o jogador vê é principalmente uma pequena ferramenta junto à cabeça/ombro. As camadas traseiras estão coerentes com a vistaN; tornar a pele ou toda a ferramenta frontal seria falsificar profundidade. O caminho dos braços precisa ser concebido com o corpo, antes de preencher intervalos.

A coroa e a mecha curva quebrada mantêm mais identidade que o cabelo redondo retido anteriormente. Não vejo a mesma troca dominante para o redemoinho antigo. Ainda há simplificação da nuca e uma mudança de massa/contorno entre o idle nativo e as formas inclinadas, perceptível4×. Na velocidade real, a cabeça deslizando/nodando chama mais atenção que o esforço do corpo. Na emenda de volta para idle há uma pequena mudança de roupa/massa; o segundo golpe repete a mesma fraqueza, não um problema isolado do primeiro acionamento. O cabelo melhorou como insumo, mas não aprovo sua continuidade final dentro de um gesto corporal que ainda será redesenhado.

## Metal e contato

O metal é reconhecível na preparação lateral, especialmente nos quadros2/3. Na descida ele reduz sua leitura para uma cunha estreita à direita do ombro. O diagnóstico de três cores exatas de aço encontra49/46pixels nos quadros2/3, mas somente7/8 nos quadros4/5; no primeiro toque,17pixels no quadro7. São dados de localização, não um critério de qualidade: esses17pixels ainda não mostram um cabeçote inteiro nem uma trajetória de força. O vazio mostra a mesma contração, mesmo sem o minério cobrindo nada; portanto o defeito não pode ser atribuído só ao recurso ou ao chão.

O chamadooverheadN03 tem ponta(9,−40,5) e o topo do herói47px fica aproximadamente nessa faixa. A distância projetada da pega inferior à aresta na ferramentaN é√122≈11,05native,9,27world; as mãos ficam abaixo da ponta. Essa construção limita uma preparação verdadeiramente acima da cabeça. A vistaE projeta cerca de25native: a mesma peça pode exigir outra vista autoral ao girar em3D; uma rotação2D da vistaN curta não recupera essa dimensão. O lote47 não resolve essa limitação.

O cobre foi alcançado por caminhadaN real: pés(800,705,0515), recurso(800,700). O contato ocorreu em0,181559886s, fase0,432285443, com ponta(800,681,2143) e impacto(798,3214;683,2143). A face e a batida ficam atrás da região de torso/cabeça do personagem nesta aproximação próxima. A câmera nativa não foi movida para revelar o ponto; a ordenação desenha corretamente o minério antes do ator. Isso é uma oclusão real da vista, não evidência de que o contato falhou.

Oclusão momentânea no impacto pode ser legítima se preparação, descida e reação deixarem o golpe inequívoco. Aqui ela ocupa justamente o trecho em que já há pouco braço/metal legível. O jogador vê otexto“tic” e a mudança de estado, mas não uma relação visual forte entre ferramenta e rocha. Não proponho autoafastamento do ator, deslocamento do alvo, área invisível ou metal por cima do cabelo para disfarçar esse fato.

## O que a captura certifica

Main._draw/draw_character herdados, Main.motion_snapshot.phase real, MiningPose somente noMain,95Texture2D importadas porResourceLoader/ArtLibrary normal,0cache dePNG injetado.60updates/s e96quadros de saída30fps.941checks sem falhas;272fontes antes/depois/snapshot/disco iguais,280checks de auditoria. Houve dois contatos4→3→2HP, custo4energia observado dentro de cada callback e vazio sem callback/custo, com retorno aidle. A regeneração normal explica o saldo de energia posterior; ela não foi escrita pelo harness.

Limites: dois spawns de calibração explícitos, um por caso, depois somente teclado4/Up/Space e caminhada; objetos isolados em terreno atual da fazenda, não uma mina completa. `new_game()` direto e slot temporário: sem prova de título, descoberta ou save pessoal. A pausa não foi testada. Os quadros de início/idle são padding de observação; a fase da ação e retirada continuam do relógio real, não do preview100ms do Workbench. Nenhuma publicação normal.

Próximo passo é decidir a propostaN04 de corpo/arco/projeção, com3–4keyposes de esforço e viabilidade antes de nova autoria. **Não autorizei a mim mesmo outra revisão do loteN03.**
