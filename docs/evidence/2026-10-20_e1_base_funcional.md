# E1 — base funcional e persistência

20/10/2026, fonte **0.7.0-e1-dev**. E0 já passou seu gate; este registro encerra a parcela funcional de E1, não a etapa artística inteira. O estado corrente continua no [backlog único](../21_backlog_producao.md).

## Mudanças integradas

- Sete famílias de ação têm duração, contato e cancelamento explícitos. Direção, ferramenta, alvo por ID e tier são congelados ao iniciar; o efeito é revalidado no contato. Rede captura em 0,16 s, sem minigame, com custo somente no sucesso.
- Recursos comprometem HP, remoção, custo, item, moeda e XP juntos. Mochila/saldo sem capacidade recusam a coleta inteira. Morte de guardião compromete remoção, XP, flag e recompensa uma vez; loot que não couber fica guardado. A mochila mostra os itens/moedas guardados e permite recolher depois, sem repetir XP ou progressão.
- Pesca conserva o gesto de soltar e pressionar novamente quando a boia afunda. Resultado e recibo são atômicos; peixes sem capacidade ficam guardados. Pré-checagem impede iniciar sem lugar para registrar o resultado. Capturas saturam os contadores históricos em 1.000.000.000; isso não elimina itens nem representa espaço consumível. A rede ainda exige capacidade real na mochila.
- Galinha, alimentação e circuito de Clóvis deixam de publicar um estado pela metade. O circuito ausente num save legado pode ser oferecido novamente antes do reparo; Clóvis já reparado não gera outra peça.
- Save **v4**, lendo v1/v2/v3/v4. Cada piso usa identidade de gerador, seed efetiva, dia, modo, andar e digest do layout. Dano parcial e remoções pertencem à instância. Mismatch preserva uma cópia verificada e retorna à entrada segura; não aplica ordinal antigo a um objeto diferente nem rerrola durante o carregamento. Save futuro desconhecido não sofre downgrade ou substituição silenciosa por backup antigo.
- Foco/suspensão soltam entradas, pausam e tentam checkpoint. Retomar mantém a pausa visível. Erro de escrita preserva o último arquivo válido; repetição da notificação não transforma falha em sucesso. É prova de notificações simuladas, não de um aparelho Android/iOS.
- Toque usa as mesmas InputActions: movimento, corrida segurada, esquiva, ferramenta, interação e menus. Opções oferece Automático/Sempre visíveis/Ocultos. Corrigidos pressão residual após abrir menu, callbacks reentrantes que deixavam painel órfão e deadzone aplicada duas vezes. Analógico 35%/40% agora move 5,804/7,512 px em 0,25 s, com velocidade máxima preservada. Ajustes de área segura continuam recebendo revisão de transform/letterbox antes do fechamento BL-013.01.

## Evidência e revisão

[32 suítes sem erros ou avisos, com 71 hashes de fonte](2026-10-20_e1_functional_regressions_r1.json). [Suplemento r2](2026-10-20_e1_functional_regressions_r2.json): recuperação de recibos máximos e geometria real da área segura receberam testes afetados adicionais, sem repetir suítes não alteradas. É um marco anterior à integração final de câmera/arte; mudanças posteriores repetem seus testes afetados.

| Prova | Resultado | Limite |
|---|---|---|
| [Recursos e transações](2026-10-20_e1_resources.json) | 252 verificações | Fixtures explícitas, inclusive limites artificiais |
| [Save e recuperação r2](2026-10-20_e1_save_v4_r2.json) | 164 verificações | Arquivos isolados; não certifica armazenamento de cada plataforma |
| Contato de rede | 792 verificações, 30/60/144 Hz | Entrada sintética; não aprova abertura visual da rede |
| [Toque integrado r2](2026-10-20_e1_touch_input_r2.json) | 72 verificações, 172 eventos, sem teclado | Sem hardware físico; inclui GUI nativa e sequência emulada explícita |
| Recompensa pelo fluxo de jogo | 22 verificações, 64 eventos | Guardião real do piso 4 com HP reduzido e mochila/saldo artificialmente saturados |
| Foco/retomada | 17 verificações | Notificações e obstrução de escrita simuladas |
| Acesso à dungeon | 34 verificações, 6.938 eventos | Bot conhece destino/geometria; não comprova descoberta humana |
| Campanha lógica | 18/18 marcos, 1.040 ações | Não mede tempo humano, narrativa encenada, arte ou diversão |

Revisão: QA implementou e testou a autoridade de estado; coordenação revisou identidade/migração, integrou main/world e os fluxos reais de UI. Animação verificou ações e toque independentemente, identificando os defeitos de GUI e analógico corrigidos. Cada falha inicial permanece nos logs locais; não foi contada como PASS. Fontes/testes e relatórios selecionados entram no Git local, sem publicação.

## Estado ainda aberto

Direção completa, câmera em movimento, kit PixelLab, gestos/sockets de ferramentas e handoff de produção seguem seus cartões BL-010/011/012/013/014. O cenário global conserva assets antigos e NPCs/diálogos ainda aguardam a fatia E2. E1 não está aprovada por estes testes. Sammy respondeu **“Ainda vou testar”** ao convite de descoberta; BL-009.03 continua pendente. Nenhum save pessoal foi usado e nenhuma exportação foi feita.
