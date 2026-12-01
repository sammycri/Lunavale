# NE2/NE6 — parecer independente favorável no controlador focal

23/10/2026. Aceitas as entradas NE2 e NE6 para a sessão de revisão, cada qual em seu escopo próprio. Li seis sequências finitas ampliadas e as duas pranchas com todos os543 quadros nativos capturados. As auditorias independentes passaram620 e790 verificações, sem falhas, incluindo33 fontes atuais/before/after/headless por candidata, cópiasJSON byte idênticas,30 emendas ocupadas sem diferença, clocks/fases, posição mundial, foco, pausa e interrupções. Não executei engine ou alterei PNG/runtime.

NE2 mantém R2 real antes de recolher emR3, pousa emW0 e estende ao idle. O joelho muda de silhueta rapidamente, mas a sequência lê recolha da perna livre e apoio, sem telescopagem dominante ou novo impulso. NE6 conserva a passada R6, recolhe emR7 e fecha emW4 antes do idle. Não vi tesoura, arrasto de botas ou troca brusca de roupa/identidade que imponha retenção neste piloto. A elevação final da cabeça continua perceptível, como extensão da compressão, não como novo passo. Este julgamento inclui os prefixos novos2/6; não foi herdado deNE3/7.

Quatro poses aparecem no filme30fps em cada taxa30/60/144 atualizações. NE2 conserva35/40/65/75ms, total215ms; NE6,35/45/65/75ms, total220ms. Entrada/outgoing mantêm fonte/registro/posição mundial e15 pares ocupados por candidata têm0 diferenças. A câmera pode continuar suavizando; recortes usam apenas a transformação registrada, sem alinhar por silhueta ou corrigir pixels. Pausa congela estado/fase/posição e movimento/dash interrompem imediatamente; transferênciaAPI de mapa limpa a transição, sem alegar navegação.

Resultados do root: NE2,335 verificações headless e564GPU/229 PNG; NE6,339headless e653GPU/314 PNG. Todas sem falhas. Foco permaneceu válido em todos os quadros. O teste usa save temporário isolado e não acessou o progresso pessoal conforme o contrato registrado.

**Limites:** este harness limpa obstáculos e não executa colisão física contra um obstáculo. Portanto não aprova esse requisito da revisão consolidada. O relatório não grava hash de pixels pré-encoder; minha auditoria calcula hashes dos PNGs atuais e compara emendas efetivamente capturadas, sem inventar readback anterior. Não houve playback humano pelo QA nem revisão do usuário. Não libera outras entradas/vistas, NPCs, família, publicação ou E1.

As duas entradas podem acrescentar2/64 à cobertura da sessão após aceite da coordenação (base26/64, proposta28/64). A revisão consolidada de colisões e do conjunto permanece aberta. Nenhuma parada parcial foi publicada.
