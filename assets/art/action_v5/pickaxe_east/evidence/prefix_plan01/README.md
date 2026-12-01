# E h3 — seis fases exatas, três desenhos novos

**Dossiê para revisão das poses/holds parciais; não é um prefixo contínuo aprovado.** Foram autoradas somente08/16/18 no Workbench gratuito. As fontes0,20rev03 e35 foram reutilizadas intactas como extremos. A trajetória h3 e o PNG rígido da ferramenta permanecem iguais.

Comece por `exact_phases_1x.png` e, se necessário, `exact_phases_4x.png`: são recortes literais do ator Main47px. As seis `phase_XXX_1x4x.png` mostram E11 original, corpo sem ferramenta, Main/binder e contexto mineral, com detalhe4×nearest do mesmo recorte. O mineral dessa bancada é contexto estático declarado, não teste de impacto/dano.

`partial_holds_30fps.mp4` contém165quadros,960×540,30fps/5,5s. Ordem:0→08→16→18→20→35→20→18→16→08→0, com15quadros de apresentação por fase exata. **Cada pose é segurada0,5s; não é o tempo de uma ação h3.** A fase e o tempo h3 correspondente aparecem no cabeçalho. Não houve renderização dos intervalos faltantes como se fossem corretos. `frame_index.json` mapeia cada quadro à fase segurada e ao seu hash.

Préflight e captura GPU passaram sem erro; zero perdas de foco.59fontes ficaram iguais antes/depois e foram congeladas byte a byte em `source_snapshot/`, conferidas em `snapshot_report.json`. `result.json` registra `Main.semantic_action_pose`/`MiningPose.bind`, sockets reais sem interpolação, métricas e lacunas. A secundária permanece livre abaixo de20 e só é validada como segunda pegada em20/35; um erro maior ao grip quando livre não é uma falha de alinhamento do braço desenhado.

Lacunas nominais de alinhamento ainda abertas: fases `.027–.0535`, `.1055–.1365`, `.2255–.3375`. Esses desenhos não cobrem o primeiro contato próximo≈.323, a abertura contínua20→35, o hold físico, a retirada, input ou dano/LOS. A banda de2px não foi relaxada. A família não foi publicada e nenhum tier/direção adicional foi produzido.

Receitas, anatomia e recibos estão em `pickaxe_east/prefix_plan01/`, com auditoria específica em cada subpasta `phase008/016/018`. Workbench0incluídas/US$0. Orçamento de jobs da picareta continua2/6consumidas,0reservas; a cobrança concorrente de paradaS pertence a outra frente.
