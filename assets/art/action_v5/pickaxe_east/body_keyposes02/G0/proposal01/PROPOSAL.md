# G0 — proposta de uma ponte, ainda sem desenho

Proponho uma única nova pose G0 entre C1 e G1: **core C1 literal, braço distante G1 literal e braço próximo próprio até a palma planejada P(29,39)**. A secundária permanece no pixel real S(36,37) do braço distante aceito. Não mudar socket ou PNG de C1/G1 para fazê-los representar essa nova pose.

## Motivo e limite geométrico

O observador nativo C1/G1/C2 reteve a cadeia: nas amostras.432/.433/.434, nenhuma pose única passa em todos os56 contextos. Na hipótese separada de QA, sockets virtuais P29,39/S36,37 passam globalmente nas amostras.420...471, por.001; há sobreposição com C1 em.420...431 e G1 em.435...471. Isso justifica estudar G0, mas a textura C1 usada para bounds não desenha suas mãos e não autoriza um intervalo.

Uma referência geométrica possível é.433, com origem nativa nominal medida por QA(28.7655830383301;38.6485824584961),75°. É posição rígida da ferramenta, **não palma pintada**. Se a pose for autorizada, sua metadata será obtida uma vez pelo bindZERO real e preservada; os sockets serão pixels opacos de palmas completas medidos no desenho. Nenhuma posição dependerá de feet, alvo, lane ou material. Não escolherei uma pose diferente para cada origem.

## Fonte e máscara de autoria

- Core/cabeça/roupa/coluna/pernas/solas: `C1/body_base.png`, literal, SHAec3def4dc014795c59225772c013a1432dee60fea9a283f741a021b73633de2a. Canvas64, pivô32,60, registro0,0 e densidade47/56.
- Braço distante: todos os58 pixels do componente G1 que contém S36,37, incluindo52 de braço e6 de restauração local de tecido, mantidos nas coordenadas e RGBA originais. O subconjunto frontal correspondente também será literal. `source_observation.json` registra cada pixel, fonte e hash. Isso preserva manga/cotovelo/antebraço/cuff/palma inteiros, não somente a cor em S.
- Braço próximo: nova cadeia desde a manga próxima de(29,33), cotovelo nominal em torno de(26,37..38), antebraço e cuff até uma palma completa ao redor de(29,39). Esse fechamento é intermediário entre o braço mais alto de C1 e o cotovelo mais aberto de G1. Os centros são guias de volume, não comprimentos ósseos certificados. Não traduzir o bloco da mão de G1 nem pintar apenas o pixel29,39.
- Limite máximo já aprovado: próximo x22..33/y30..45. Proponho edição somente x22..33/y31..44, preservando cabeça/mandíbula y0..30 e corpo inferior y45..63. Máscara explícita refinada antes do pedido; nenhum pixel novo fora dela. O braço distante começa emx34 e não recebe edição. Se a conexão exigir ampliar, reter e demonstrar a necessidade antes.

`near_mask.json` refina essa permissão em13 fileiras inclusivas, y31..43, dentro da caixa aprovada. A região planejada da palma é x27..32/y37..41; o cuff chega por trás/lado da mão. A máscara não é uma silhueta pronta nem uma ordem para preencher todos os pontos. Os58 pontos distantes ficam fora dela e têm RGBA/fonte registrados separadamente; serão copiados literalmente, não redesenhados.

Os dois braços se recompõem sobre o core literal; somente um subconjunto real dos punhos/cuffs pode passar sobre a madeira. Ferramenta E40×56 literal, P14,32/S14,24/aresta24,9, mesma vista75° e partição y0..32 à frente/y33..55 atrás. Hierarquia core−1/braços0/ferramenta10/cauda−10/punhos20. Nenhuma ferramenta embutida no corpo, terceira mão, mudança de alcance, perfil, curva ou relógio.

## Contagem e próximo gate

O plano antigo tem teto de estudo14, não autorização em massa. Manter todas as propostas anteriores e acrescentar G0 projetaria15; isso **não está aprovado**. Proponho reservar G0 e G1 em duas das quatro vagas de pontes ativas, deixando duas para a extensão C2→D2. A cobertura dessa extensão com duas fontes não foi demonstrada. Se precisar de três, o plano14 fica retido até decisão explícita; não haverá fonte15 silenciosa. Hoje há7 keys reais; uma futura G0 seria a oitava.

Após revisão e autorização, entregar somente uma candidata estática em pasta irmã nova: core/far literal, braço próximo completo, composto e subconjunto frontal; receita/máscara/delta/recibos; P medida em pele real e S literal; comparação C1/G0/G1 em1×/4× e CPU47 rotulada. Primeiro anatomia e identidade, depois eventual Main/intervalo em gates separados. A força temporal, a quina até D2 e a retirada126ms continuam abertas.

Este pacote não executa pintura, Workbench, geração, Godot, import ou GPU. Custo executado e proposto nesta etapa documental:0 incluídas/US$0. Aguarda decisão da coordenação; a elegibilidade geométrica não é autorização para criar a pose.
