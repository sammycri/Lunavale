# Expansão da rede — lote W/SE/SW de ciclos completos

Inventário das seis vistas restantes: só existem ciclos de rede próprios E e S. Os seis idles atuais e os seis body_base da semeadura publicada são originais da perspectiva correspondente. A extração literal do quadro1 NPZ foi comparada ao quadro1 do atlas publicado e é idêntica em RGBA, sem redesenho local. Esses corpos fornecem cabeça, roupa, bolsa, quadril e apoios; os gestos de semear e os grãos não serão reutilizados como rede.

Próximo conjunto: W, SE e SW completos, fechando cinco vistas da família com E/S. Depois virá o conjunto de costas N/NE/NW; N possui registro próprio(0,2), que será preservado, não normalizado por conveniência. Não serão feitos seis gates isolados de dois quadros.

Para cada vista deste lote, autorar sete poses de gesto em16/40/80/160/200/240/280ms e manter idles canônicos literais em0/310ms. Movimento320, contato160 e reuso360. A estrutura temporal e os cuidados já validados em E/S serão usados; nenhum outro ângulo será obtido por espelho ou giro de um ator/aro E.

W e SW: braço direito dominante no plano distante, palma cobrindo a pega mas ocultável pelo corpo; braço esquerdo próximo funciona como contrapeso. SE: braço direito dominante no plano próximo; contrapeso esquerdo distante. Cabeça/solas permanecem registradas. Corpo base mantém os pixels próprios daquela vista; apenas pequenas áreas de mangas antigas são recortadas no Workbench e superfícies de roupa antes ocultas recebem desenho próprio. Torso/bolsa acompanham uma pequena inclinação lateral autorada, sem deslocar a cabeça/pés. Não duplicar punhos nem deixar pixels de mão antiga.

Uma receita gratuita Workbench terá três vistas corporais e sete poses por vista. Outra terá as três ferramentas em quatro projeções próprias (preparo, varredura, retorno e bordo). Cada projeção permanece rígida; não há resampling/escala por quadro para fazê-la alcançar um inseto. Cabo termina junto à mão, boca é vazada com trama legível, luz/paleta correspondem ao equipamento Lunavale. O aro W lateral, SE diagonal próxima e SW diagonal distante possuem construções próprias e ordem de profundidade explícita.

Leitor e galeria serão de lote, com cache forte finito e tabelas por direção. Prever33PNG fortes:6atlases de camadas corporais por vista,4ferramentas por vista e3idles originais. Galeria prepara27poses em três origens fracionárias, relógio30/60/144/limites1us e mostra todos os quadros47px com ampliações nearest em páginas inteiras. A source viewport prevista160x152 usa pés(80,100), dando margem para a rede oeste; confirmar os limites reais antes de congelar.

Somente após o gate de fonte do lote serão derivados volumes lógicos próprios das bocas, sem alfa como autoridade; depois a integração de controlador. Fotos do controlador ainda decidirão fluência/contacto e usabilidade conjunta. Não há Main, nova recompensa, minigame, alcance inflado ou publicação nesta etapa.

Escopo de equipamento: ItemCatalog.EQUIPMENT_IDS contém hoe/watering/pickaxe/sword. Rede e vara não são upgradable, metadata.tier é0. Esta expansão cria oito vistas da mesma rede, sem quatro materiais artificiais. O campo global/capturado existente nos pilotos não autoriza novas artes de tier; a consolidação posterior deve respeitar o catálogo.

## Prova futura de nível global (sem novas artes)

A fonte/volume da rede existente continuam tier0 do catálogo; Main ainda captura o nível global Game.equipment em net_tier/action_equipment_tier. Ao integrar a família8, provar níveis globais0/1/2/3 usando exatamente as mesmas fontes e bocas, sem fallback legado depois de melhoria. Preservar o valor global capturado nos guardas/contexto, inclusive ao trocar o nível global durante uma ação; ele não seleciona outra paleta ou equipamento da rede. O leitor de fonte deste lote nem recebe nível global. Esta autoria não modifica Main nem a política dos pilotos anteriores. Os guardas antigos que saíam do escopo após nível global3 são históricos do piloto restrito, não o comportamento final desejado da família.
