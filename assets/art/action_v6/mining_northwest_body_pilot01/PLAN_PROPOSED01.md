# Plano corporalNW — proposto, sem envio

Uma candidata própria de cinco poses,18juntas por pose e18medidas da referência. Budget **proposto**, ainda sem autorização de envio:3 incluídas/US$0,1chamada, semretry/fallbackpago. O cap N está fechado e não empresta créditos para esta frente. Ledger marca0 gastos/0 reservados/nenhumjob.

Fonte própria `assets/art/motion_v3/hero/idle/up_left/00.png`, SHA `70542a9ef8b0b7efecded80455e3c86a75b600ac67fd608451f84f13802f36a7`, alpha `[18, 5, 44, 60]`. Conferi o PNG nativo e6×. A pele real do idle no ponto[20, 45] tem#fdb77dff; não é testemunha de futura palma gerada. O braço próximo é oesquerdo, no flanco esquerdo.

| Chave | Âncora virtual cabeça / pescoço | Ombro→cotovelo→punho próximo | Ombro→cotovelo→punho distante | QuadrilD;E | TornozeloD;E |
|---|---|---|---|---|---|
|0|25,18 / 31,26|26,27 → 19,24 → 18,17|38,25 → 33,17 → 25,11|35,44; 28,46|35,53; 28,56|
|1|24,17 / 30,25|25,27 → 18,26 → 17,20|37,25 → 32,20 → 24,14|35,43.5; 28,45|35,53; 28,56|
|2|23,17 / 30,25|25,30 → 18,35 → 19,29|37,27 → 29,24 → 18,23|35,43.5; 28,44.5|35,53; 28,56|
|3|22,18 / 29,26|24,31 → 17,36 → 18,30|36,28 → 28,25 → 17,24|34,45; 27,46.5|34,52.5; 28,56|
|4|24,20 / 32,27|27,31 → 23,37 → 20,45|39,29 → 40,33 → 40,36|35,44; 28,46|35,53; 28,56|

Detalhes de todas as juntas nativas e depth estão em `skeleton_native_proposed01.json`; o pedido `request_proposed01.json` contém os mesmos pontos normalizados por64 e somente nosso próprio PNG como referência. Nenhuma camada, bitmap, skeleton ou arte foi espelhada automaticamente do leste/norte. As duas fontes e suas posturas/apoios são próprias, com assimetrias preservadas.

Na K2/K3 o ombro próximo não dobra o punho sobre si: cotovelo e palma ficam no flanco externo, permitindo a cadeia anatômica aparecer. A cadeia distante cruza para o espaço adiante/norte em depth mais longe, sem prescrever pele sobre o dorso. Próximo: shoulder140/elbow144/wrist144, z16/18/20; distante:112/96/88, z10/6/4. Na carga a palma próxima fica164 e a distante96. São projeções de autoria, não sockets ou certificação anatômica.

A cabeça conserva a orientação três quartos. Nose/eyes do skeleton são âncoras virtuais/ocultas; não devem inventar rosto frontal sobre cabelo. O pescoço acompanha o avanço do torso; cintura/quadril e joelhos carregam o esforço. O tornozelo próximo permanece estável, o pé distante apenas descarrega brevemente naK3. K4 retorna à referência de postura sem congelar um golpe no endpoint.

A alça de couro marrom permanece diagonal do ombro direito à bolsa única no quadril esquerdo. Cuff creme e pele não substituem couro nem criam faixa nas costas. Bolsa, ombros, mangas, cotovelos e cintura deverão formar volumes conectados. No PNG novo só pele realmente visível vira testemunha de palma; oclusão será declarada, não usada como passe de qualidade.

A API redesenha a referência e devolve exatamente cinco novos quadros; não ecoa o idle. A entrada não contém pixels de Stardew ou de outra arte externa. NE/NW475ms/contact140 são adaptação autoral Lunavale, não medição de uma vista diagonal ausente da referência cardinal. As durações100/40/40/220/75 ficam intactas.

Primeiro N precisa de leitura temporal, depois preflight independente deste plano e autorização root. Só então pode haver chamada única e QA1×/6× das cinco fontes antes de atlas/rig. Projeção/pegas da ferramenta separada serão decididas a partir das palmas observadas, nunca puxando mãos por alvo.47/56, quatrotiers, contato e retorno real devem validar o resultado; não mover ator/pedra/cabo/tempo. Nenhumjob foi enviado.
