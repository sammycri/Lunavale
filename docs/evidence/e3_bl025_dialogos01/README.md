# Gestos de conversa de Iara, Rony e Clóvis

Os gestos estão integrados à prévia aberta com `./tools/play.ps1 -E3Preview`. Cada retrato anima junto à fala, com texto e botões disponíveis desde a abertura. O gesto roda uma vez, mantém a última pose enquanto o jogador lê e termina ao trocar de tela. Os moradores se voltam para o jogador durante as falas cobertas. [Sequência das capturas](gestos.gif)

| Morador | Trecho em jogo | Gesto |
| --- | --- | --- |
| Iara | Primeira fala na banca ou no píer | Toca a aba do chapéu e abaixa a mão |
| Iara | Oferta da vara | Ergue a boia ao explicar o momento de recolher |
| Rony | Aviso no abrigo sobre a Aurora | Ergue a mão ao indicar os trilhos |
| Clóvis | Primeira conversa após o reparo | Leva a mão ao peito ao reconhecer o próprio pulso |

No píer, a conversa interrompe a pescaria de Iara. O teste cobriu o cumprimento, a instrução da boia, o empréstimo, a loja, a recarga e a volta da pescaria após o diálogo. O teste de Rony viu o aviso e seguiu para a entrega do pedido. O de Clóvis viu o gesto depois de recarregar e confirmou a fala habitual no reencontro. Os retestes também cobriram Célia e a atenuação do áudio da E2 durante as conversas. [Iara no píer](iara_no_pier.png) · [Oferta da vara](iara_emprestimo.png) · [Aviso no abrigo](rony_aviso.png) · [Despertar na oficina](clovis_despertar.png)

O ImageGen integrado gerou os retratos a partir das artes dos três moradores. Cada quadro usa uma célula de 84 × 92 px com a mesma base de registro. A auditoria conferiu que as poses mantêm a silhueta dentro da célula. [Fontes e prompts de Iara](../../../assets/art/e3_iara/provenance.json) · [Fontes e prompts de Rony e Clóvis](../../../assets/art/e3_resident_dialogue/provenance.json) · [Auditoria dos atlas](auditoria.txt)

[Teste de Iara](iara.txt) · [Teste de Rony](rony.txt) · [Teste de Clóvis](clovis.txt) · [Reteste de Célia](celia.txt) · [Reteste de áudio da E2](audio_e2.txt)
