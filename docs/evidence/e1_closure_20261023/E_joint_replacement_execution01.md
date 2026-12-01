# Troca limitada E executada — coleção starter ainda pendente de master

23/10/2026. Esta atualização de dados sucede o handoff01 sem alterar seu corte histórico. O parecer independente `qa_E_Main02_review.json`, SHA `fa4c8d5812d670a5caa86d1de315b858c57a175c252f7f5c94d4bd16e9ac5218`, aprovou somente Main E02/starter/60Hz para fixture `21dd2049…c5cfd` e PNG `2747b36c…25820`, com 3.570 verificações e zero falhas. Não aprova master, família completa, contato oculto, matriz ou publicação.

Foram criados em caminhos novos:

- `starter_family_review01/manifest_ready03.json` — SHA `4805e80d41befdcc82531623e14bce0d118dee4df3e34022755f736d3c89478a`.
- `Starter_family_tiers_inventory02.json` — SHA `220d0fc1089f61acce51647fb6194f382044ebcb70dc61d2605cecbbfb353649`.
- `E_joint_replacement_execution01.json` — SHA `7427727ba5b46ec0bb887ed89a2d744bc2e3118a94b276d9ff1a49b3633848fb`, recibo detalhado e prova de preservação.

Somente o objeto E/right mudou em cada coleção. No manifesto03 ele vincula o fixture novo e o gate Main E02 exato. No inventário02 registra o dataset `BL01105_E_Lunavale_starter01`, atlas próprio 200×56, cinco crops 40×56, quatro desenhos, IDs novos do equipamento, arestas factuais e cauda com duas linhas após a pega. Os demais sete objetos do manifesto e sete registros do inventário são estruturalmente idênticos aos anteriores, na mesma ordem. Seus hashes canônicos individuais, pins dos fixtures/gates e PNGs constam do recibo. Os metadados externos às listas também permaneceram iguais; o estado continua `all_eight_focal_Main_gates_present_family_review_pending`.

O script de autoria de dados `E_joint_replacement_execution01.py` executou asserções antes de escrever os três JSON novos, recusando sobrescrita. Releu 37 arquivos de entrada antes/depois, incluindo as coleções antigas, os oito fixtures/gates antigos, fontes de ferramenta, a E nova e suas fontes corporais. Todos permaneceram estáveis. O código da bancada `tests/playtest_starter_mining_family.gd` continua SHA `21c50040a4c57b6c765283a6bca356bd7f780b2a52572077ddf5c2d147ff0f4f`; o parecer histórico source03 também permaneceu intacto. Ele não é um novo aceite dos dados03.

Próxima dependência: QA independente de dados e recusas, depois nova captura conjunta dos oito starters e seu parecer artístico. O master anterior permanece retido por `STARTER-VOLUME-001` até essa leitura nova. `ready03` indica coleção pronta para a bancada, sem promover flags dos fixtures congelados. Tiers, reader familiar, controlador e publicação não foram implementados. Esta tarefa não executou motor, serviço, geração de arte ou testes negativos; esses testes pertencem ao QA independente coordenado pela root.
