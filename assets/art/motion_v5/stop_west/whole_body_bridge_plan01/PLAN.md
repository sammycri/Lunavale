# Uma ponte corporal W0 — plano, sem pintura

21/10/2026. Coordenação adotou **A: girar o corpo até o idle O atual**. O terminal W0→cabeça-revisada→idle continua **retido** pelo corte de ombro/braço/pelve/apoio. Idle e dash O não serão reabertos. Este plano cobre uma única fonte intermediária própria W0; **não define duração**, W4, entradas0/4/5 ou candidato run_stop.

**Base proposta:** W0 literal,64×64, pivô(32,60), registro(0,1), escala-base56. A cabeça-revisada retida serve só como referência de giro/identidade; não será colada sobre um core parado. Idle literal é o destino angular, sem copiá-lo inteiro ou transferir registro.

## Atuação necessária

- Rosto/franja/orelha conservam coroa e tufos reconhecíveis, girando com pescoço/gola. Não ampliar cabeça para fingir orientação.
- Abertura moderada de ombros/peito e alça acompanha esse giro. Redesenhar a inserção da manga e o plano do tórax; não apenas recolorir o mesmo perfil.
- Braço próximo inteiro, cuff e palma acompanham ombro/torso. O distante pode continuar oculto se a profundidade justificar; um cluster claro frontal não vira mão presumida. Relação ombro–cotovelo–punho é **inferida e precisa de julgamento visual**, não sockets medidos.
- Pelve, joelhos e botas acompanham a rotação sem novo impulso ou agachamento que mude a estatura. Não congelar pernas/cuffs como no piloto anterior. A nova pose deve mediar a direção do corpo, não chegar ao idle pelo resto da cabeça.

## Máscara e chão

`proposal.json` contém os scanlines inclusivos exatos: união das558 anteriores com envelope corporal por região, menos os5 pixels reais de sola(27..31,58), mantidos RGBA literais. Agora ficam livres os trechos antes protegidos de manga baixa/cuffs/mãos, pelve/coxa/joelhos e quase toda a bota. O complemento inteiro continua literal, inclusive transparência; o envelope não é uma silhueta a preencher.

A linha59..63 continua sem nova opacidade. Os5 pixels de sola têm posição nativa conhecida; com registro W0, a linha58 mapeia ao mesmo nível de imagem y59 do idle de registro0. **Isso é um pin de desenho para não deslizar, não medição de carga/contato3D.** O outro pé e a orientação das botas são leituras anatômicas da fonte, não juntas certificadas. Permitir girar seus contornos não autoriza transladar o ator ou compensar por offset. Se a anatomia exigir liberar o pin/chão/envelope, parar e relatar antes de ampliar.

## Critérios do futuro piloto

1. Mesmos canvas/pivô/registro/densidade; delta só nos scanlines aprovados;5 pixels de sola e complemento RGBA exatos; zero alpha abaixo y58. Nenhuma transformação de bitmap, espelho ou escala.
2. Comparação W0→ponte→idle1×/3× eCPU47: rosto **e** ombro/peito/braço/cuff/pelve mostram orientação intermediária. Não aceitar só pela contagem de pixels.
3. Palmas/cuffs/mangas e pescoço permanecem ligados, proporções e identidade coerentes; pele não invade cabelo para simular anatomia. A bota não desliza nem cria outra impulsão aparente.
4. Uma estática pode liberar apenas seu gate estático. Timing/continuidade exigem decisão posterior; nenhuma duração ou pose adicional fica implícita.

Somente proposta e diagrama diagnóstico. Zero serviços/custo, Workbench, pixels novos de jogo, motor/import/GPU ou mudanças normais. Fontes e pacotes fechados preservados.
