# Parecer independente — correções da semeadura sul no Main04

**Favorável ao piloto limitado de sul.** Os dois defeitos retidos na03 estão resolvidos nesta versão. São109verificações independentes sem falhas. Isto não aprova as outras sete vistas, publicação parcial ou conclusão daE1.

Nas imagens reais do último grão, o contador muda de1para0 e a semente continua visível em voo. No gesto seguinte, já sem estoque, o corpo anima sem grão na mão ou no ar. A diferença de pixels confirma os reparos: a imagem com o último grão eHUD0 coincide com a de estoque disponível na região do voo; o gesto seguinte coincide com a versão sem grão. Não se tratou apenas de aprovar flags do relatório.

A muda nova permanece ausente até a chegada do grão, enquanto a planta vizinha anterior continua visível. O plantio e o custo nativos continuam em160ms. Na captura nominal de250ms, o predicado flutuante original ainda mostra o grão no ponto de aterrissagem; na próxima amostra,266,667ms, o grão termina e a muda aparece. O relógio não foi alterado para acomodar a apresentação.

Abri três pranchas com101PNGs distintos e nove viewports completos, incluindo oHUD0 e o menu de pausa. As duas espécies nos quatro contextos mantêm corpo, rosto, roupa e pés. O último quadro corporalK10 e o repouso comum têm zero diferenças no recorte fixo das oito capturas de matriz. A comparação deK0 com o fim contém uma acomodação global de um pixel da câmera: corpo e fundo acompanham exatamente o mesmo deslocamento. Essa diferença foi preservada e documentada, sem chamar o movimento global de emenda da animação. O menu de pausa cobre personagem e solo; não o usei como prova visual desses objetos ocultos.

Headless04 passou10.835verificações eGPU04passou11.266. Ambos executaram24casos, oito guardas e842linhas. A matriz lógica cobre duas espécies,30/60/144Hz e quatro contextos; oGPUcaptura oito casos a60Hz e a guarda do último grão, com215PNGs íntegros. O congelamento de71arquivos e as72entradas nativas permanecem estáveis, incluindo47fontes anteriores fora doMain. A mudança deMainC1para532está explícita e já foi revisada separadamente.

O apresentador captura disponibilidade antes do início nativo e somente aceita a sequência realmente iniciada. Não consome, reserva ou altera sementes. A espera da muda pertence apenas ao desenho da nova planta da célula e espécie capturadas enquanto o próprio grão está visível. Efeito, custo, save e colisões continuam no jogo nativo. Rejeição de início, estoque zero, pausa, troca de espécie/slot, cancelamentos e save privado passaram.

A coordenação pode avançar os pilotos próprios das próximas vistas, mantendo seus gates. Nenhum engine, janela, arte, Core, catálogo normal ou fonte foi alterado por este revisor. Os detalhes e limites estão em `review01.json`.
