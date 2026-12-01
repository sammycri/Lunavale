# Perfil NE K4 e headless focal

A saída 5102b5ee…2674c1 confere com o patch e o gate aprovados. Sete direções e 68 definições permanecem literais; NE K0–3 só mudam o caminho do atlas. K4 usa a fonte04 e duas mãos reais. Autoria, início em 400 ms, duração de 75 ms e relógio 475/140 foram preservados. São 45 fontes, com 44 retidas e atlas02 novo. Os 83 pins do audit e o pointer normal EE1 permanecem intactos.

Conferi os recibos fechados do root: import limpo; precisão de 257.162 checks, 257.160 preparações e 160 grupos, sem falhas. A lógica tem 48 casos, 20.135 checks e 5.664 amostras, sem falhas. São 5.504 amostras da matriz e 160 fronteiras separadas. Conferi seleção NE, quatro tiers, stone/vazio, dois catálogos e taxas 30/60/144; um efeito por ciclo, força/custo, cinco keys e retorno ao idle com pending limpo. Todos os mapas de fontes também conferem com os arquivos atuais. Não executei motor nem repliquei todos os asserts.

**Não há PNG/GPU ou aceite visual deste perfil.** K4 ainda exige ferramenta renderizada, leitura em 47/56, oclusão, força e transição até idle. Demais materiais, grandes, família e publicação seguem pendentes. Os 100 ms são apenas prévia nativa; K4 continua com 75 ms no runtime.

JSON: `qa_NE_recovery_profile02_headless_review.json`, SHA256 **62956bddf5ebb08455b8ab095d42b5dfec90307fa9dcf329f1d8a57e59447c28**.
