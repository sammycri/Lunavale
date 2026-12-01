# MineraÃ§Ã£o SW â€” ciclo de fonte01

Lote privado de cinco poses. NÃ£o altera a versÃ£o normal, Main, World, R2, minÃ©rio, seed ou custos. Primeiro Ã© necessÃ¡rio o gate independente deste ciclo de fonte; somente depois virÃ£o os quatro materiais e a integraÃ§Ã£o do ciclo no Main.

O relÃ³gio proposto Ã©475ms, contato190ms e inÃ­cios0/150/190/230/400ms. K0 eK4 sÃ£o o PNG idleSW normal inteiro, diretamente referenciado em64Ã—64/P32,60/REG0,0, sem atlas ou padding. K1 Ã© antecipaÃ§Ã£o prÃ³pria eK3 Ã© rebote prÃ³prio, com pernas, botas e apoio completos; K2 reutiliza literalmente sample, equipamento, corpo e mÃ£os do contato03 aprovado. As trÃªs poses de aÃ§Ã£o sÃ£o64Ã—96, mesma densidade56â†’47, pivÃ´ e registro. O helper valida explicitamente esses domÃ­nios de canvas e proÃ­be ferramentas nos repousos ou aÃ§Ã£o com ferramenta oculta.

As duas novas poses foram desenhadas manualmente no Workbench gratuito, preservando a cabeÃ§a prÃ³pria SW e as cadeias inferiores do contato03. NÃ£o hÃ¡ espelhamentoSE, IA paga ou pintura raster local. As quatro novas imagens PNG sÃ£o codificaÃ§Ãµes literais das camadas NPZ exportadas pelo Workbench. As cinco projeÃ§Ãµes da picareta sÃ£o as publicadasSW, mantidas rÃ­gidas e separadas do corpo. O K2 continua com as mesmas pegas/Ã¢ngulo/contato.

A galeria privada mantÃ©m texturas fortes e valida o JSON completo antes de converter os campos numÃ©ricos. Compara K2 com o JSON03 e os repousos com a referÃªncia normal. CompÃµe15 poses (cinco Ã—trÃªs origens fracionÃ¡rias), amostra apenas o seletor a30/60/144 e verifica limites antes/no/depois por1Âµs. Essas amostras nÃ£o sÃ£o execuÃ§Ã£o temporal no Main e nÃ£o garantem FPS.

SÃ£o previstos quatro arquivos GPU: original com cinco poses47; outro viewport com crops2Ã— literais; prancha4Ã— derivada somente dos pixels do primeiro original (nÃ£o um novo render); e diagnÃ³stico separado sem o corpo, mostrando ferramenta e palmas. A checagem proposta exige igualdadeRGBA dos retÃ¢ngulos54Ã—54 dos repousos0/4 em posiÃ§Ãµes de galeria separadas por um deslocamento inteiro. O diagnÃ³stico sem oclusor nÃ£o prova anatomia/visibilidade da composiÃ§Ã£o final.

O GIF exportado pelo Workbench mostra apenas o corpo,480ms: o Ãºltimo75ms arredonda para80ms por restriÃ§Ã£o de10ms da ferramenta. O contrato do jogo permanece475/190. A primeira receita75ms foi recusada antes de renderizar; seu registro Ã© preservado. A galeria do Godot serÃ¡ a prova da composiÃ§Ã£o com a ferramenta.

Autor nÃ£o executou Godot. Syntax/import, headless, GPU e revisÃ£o artÃ­stica independente ainda estÃ£o pendentes. VerificaÃ§Ãµes de hash/rig nÃ£o aprovam anatomia, fluidez ou ciclo. Fonte pura nÃ£o depende de Main/Game/perfis normais; nÃ£o existe pinMain966 neste lote. Os dois.gd foram criados somente apÃ³s a liberaÃ§Ã£o explÃ­cita da regressÃ£o82.
