# Cobre piloto01 — rejeitado na revisão de produto

21/10/2026. Uma tentativa Pixen, job `889a07b7-642b-4e66-8297-0a6b9872fd55`, asset `672e7ceb-2075-540c-9634-78ae8213ee7d`. Pedido, recibo e ID foram persistidos antes de aguardar. O serviço confirmou **1 geração incluída, US$0**; não houve compra, reenvio ou alteração de pixels. O kit passou de12 para13 consumidas, restando12 de25.

Fonte original40×40, SHA `6ce44353cf0a1f8119eaa2c5240ff5266b528303c5187fbf87e1fee2c43d08a9`, bbox alpha(6,4)–(33,36),664 pixels opacos e46 cores. Ocupa27×32 pixels nativos; não foi ampliada, deformada, remontada ou recortada para ocupar o espaço antigo. `evidence/source_inspection_8x.png` é somente zoom nearest de inspeção, nunca fonte do jogo.

![Atual e piloto, sem redimensionar capturas](evidence/comparison_1x.png)

**Rejeição confirmada em1×.** O cobre é mais evidente, mas contorna volumes sucessivos como aros. A silhueta alta/estreita e o afunilamento escuro inferior leem como pilha/totém de blocos, não um afloramento baixo de base larga. O plano superior útil é pequeno. Isso aparece no fundo neutro e no chão atual; uma boa recompilação geométrica não corrige a forma. A coordenação já havia identificado o mesmo risco ao ver a fonte. Não produzir variantes nem instalar esta tentativa.

A comparação usa `Main.draw_mineral`/`draw_character` reais, herói47 e perfis nativos de tamanho/pivô constantes. Cada pane480×540 foi renderizado separado; a prancha960×540 apenas concatena os dois PNGs em1×, sem escala ou tratamento. O chão reproduz amostragem/tint do piso1. É bancada estacionária explícita, sem World/input, não captura de distribuição ou contato físico. Os perfis candidatos existiram apenas na memória e foram restaurados após capturar; nenhum catálogo normal mudou.

`candidate_geometry.json` preserva uma proposta nova de pivô(20,33), base inferior e face superior a12 unidades; não usa os polígonos antigos. A auditoria pura passou3.533 verificações de fonte, opacidade e compilação/projeção. **Não é aceite físico ou artístico.** O topo pequeno e a interpretação de sombra/afunilamento precisam revisão; não se avançou para abordagens físicas após a rejeição.

A primeira abertura teve colisão de nome`overlay` com um membro herdado do Main. O processo foi interrompido, o log preservado em `evidence/attempt01_harness_name_collision.txt` e apenas a variável local do harness foi renomeada. A recaptura terminou sem erros/avisos e com fontes antes/depois iguais. A importação conservou o `project.godot` do usuário. Main/ResourceGeometry/ProductionKitCatalog/backlog/fontes anteriores não foram editados por esta frente.

A coordenação autorizou em seguida **uma nova tentativa independente de1 incluída/US$0**, baixa e larga, preservando esta rejeição. Essa decisão não autoriza variantes ou aprovação automática do próximo resultado.
