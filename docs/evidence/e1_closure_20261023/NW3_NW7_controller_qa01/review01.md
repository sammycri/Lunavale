# NW3/NW7 — aceite independente focal do controlador

23/10/2026. Aceitas as duas entradas somente na sessão de revisão. Li as seis sequências finitas30/60/144 e duas pranchas contendo todos os574 quadros capturados. Auditoria própria1469 verificações/0falhas:33 fontes atuais/before/after/headless por candidata, metadados/clockNW,30 pares de emendas ocupadas sem diferença, foco, posição mundial, pausa e interrupções. Não executei engine nem alterei fontes ou PNGs do jogo.

**NW3:** R3 encerra a recolha, W0 recebe o apoio compacto e idle estende a compressão. Não identifiquei telescopagem dominante do joelho, troca brusca de perna ou novo impulso na sequência real. **NW7:** R7 conserva contrabraços e botas da soltura; W4 fecha a abertura e recebe a perna livre antes do idle. O fechamento é visível, sem ler como tesoura/arrasto ou membro desaparecendo neste piloto. Alça, bolsa, roupa e vistaNW mantêm identidade. Nenhum aceiteNE foi transferido.

Os registros próprios run(0,1),walk(0,2),idle(0,0) e clocks40/70/75ms(185ms),45/70/75ms(190ms) continuam literais. As três fontes aparecem nos filmes30fps de cada taxa de atualização. Outgoing/entry conservam fonte, registro e posição fracionária, com15 pares ocupados/0diferenças por candidata. Durante o assentamento, o mundo permanece imóvel; suavização da câmera fica separada. Pausa congela pose/fase/posição; movimento/dash cancelam imediatamente e a transferênciaAPI de mapa limpa o estado antigo, sem alegar navegação.

Root registrou NW3:323 verificações headless,571GPU/248 PNG; NW7:325headless,651GPU/326 PNG, todas sem falhas. Os hashes atuais e os relatórios dos dois modos coincidem. O uso de caminhos `dash/up_left` é a fonte de run resolvida, não transferência do aceite do dash.

Limites preservados: o harness limpa obstáculos e não executa colisão contra um obstáculo; esse requisito fica na revisão consolidada. Não existe hash pré-encoder nesse relatório; a auditoria calcula hashes dos PNGs atuais e compara emendas capturadas, sem inventar readback anterior. Não houve playback humano pelo QA ou revisão do usuário. Aceite não cobre as outras seis entradasNW, oeste, demais vistas/NPCs, família, publicação ouE1.

Estas duas entradas podem adicionar2/64 à cobertura depois do aceite da coordenação (base comunicada28/64, proposta30/64). Não publicar a família parcial.
