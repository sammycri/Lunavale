# Adendo — continuidade já demonstrada e matriz de apresentação

29/10/2026. Complementa o [protocolo01](protocol01.md), preservado com SHA256 `903176164c19315e75fdd5a86e5d310e9f36318bcd1e5ee62c1e4d2aaa6ba306`. Este adendo atualiza o recorte de execução; não reescreve o protocolo nem os gates históricos.

**A continuidade funcional já está demonstrada no Main02:**383 verificações nativas, quatro gestos em três cenas, sem falhas, e [revisão independente62/0](../runtime_QA01/main_functional_gate02.json). O gate tem SHA256 `f128a8878ee2e5027c9945c50bfd4889ded22d26e41d4b8b7ebeed8b198ad84b`; o relatório nativo tem SHA256 `a940c400839a717426a9acb5e692af80db0e59d3a043a271118d76200df6ced6`.

Essa prova usa o cobre2×2 realmente gerado no V2, PNG/variante exatos, cobre1×1 registrado e família normal ativa por gesto. Conserva HP2→1, save parcial, primeiro Continue, golpe em outra célula1→0, recompensa única, save de remoção, segundo Continue, quatro células liberadas e repetição vazia sem novo prêmio. Os saves parciais/removidos, estágios e ticks permanecem iguais à prova Main01 auditada. O corpus ativo do Main02 é N/starter e W/starter vazio, com475/140ms: não representa ainda todas as vistas nem a variante de contato190ms.

**A matriz nova mantém12 pares completos, starter60, com três gestos por par:**2→1,1→0 e vazio. Cada caso mantém seu slot/cena novo, acesso por caminhada e minério não alterado. A matriz não precisa repetir agora a interface de salvar e os dois Continue em seu caso0; a evidência Main02 cobre essa obrigação para os mesmos bytes de PNG/variante/família, enquanto a nova matriz amplia direções, células/perímetro e cronologia. Se esses bytes ou a semântica funcional mudarem, a ligação precisa ser reavaliada explicitamente.

Primeiro será executada somente a matriz **headless funcional**. O usuário informou que está usando a área de trabalho e avisará quando estiver livre: nenhuma capturaGUI será executada até esse aviso. Quando liberadas, as capturasGPU terão as guardas de foco, readback integral e metadados descritos no protocolo; servirão para julgar a apresentação real dos pares.

O sucesso funcional e a ligação de fontes não aprovam contato óptico, orientação da picareta, faísca, apoio, oclusão ou fluidez. Esses itens continuam pendentes de exame dos PNGsGPU reais em1×/nearest. Tampouco este adendo aprova outros tiers/taxas, família mineral completa, publicação normal ou encerramentoE1. Nenhum motor, janela, sprite, variante ou runtime foi alterado por este revisor nesta atualização.
