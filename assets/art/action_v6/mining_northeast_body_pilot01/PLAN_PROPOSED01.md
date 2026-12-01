# Plano corporalNE — proposto, sem envio

Uma candidata própria de cinco poses,18juntas por pose e18medidas da referência. Budget **proposto**, ainda sem autorização de envio:3 incluídas/US$0,1chamada, semretry/fallbackpago. O cap N está fechado e não empresta créditos para esta frente. Ledger marca0 gastos/0 reservados/nenhumjob.

Fonte própria `assets/art/motion_v3/hero/idle/up_right/00.png`, SHA `506329335fc53c0d7464e34167c3c2d82c0ffdaaf55165a43392b1f87cf93240`, alpha `[18, 4, 46, 60]`. Conferi o PNG nativo e6×. A pele real do idle no ponto[43, 44] tem#fcad6dff; não é testemunha de futura palma gerada. O braço próximo é odireito, no flanco direito.

| Chave | Âncora virtual cabeça / pescoço | Ombro→cotovelo→punho próximo | Ombro→cotovelo→punho distante | QuadrilD;E | TornozeloD;E |
|---|---|---|---|---|---|
|0|39,18 / 33,26|38,27 → 45,24 → 46,17|26,25 → 29,17 → 40,12|35,46; 28,44|34,56; 27,52|
|1|40,17 / 34,25|39,27 → 46,27 → 47,20|27,25 → 31,20 → 41,15|35,45; 28,43.5|34,56; 27,52|
|2|41,17 / 34,25|40,30 → 46,35 → 45,29|29,27 → 37,24 → 48,23|36,44.5; 29,43.5|34,56; 27,52|
|3|42,18 / 35,26|40,31 → 46,36 → 46,30|30,28 → 38,25 → 49,24|36,46.5; 29,45|34,56; 28,51.5|
|4|40,20 / 32,27|37,31 → 40,37 → 43,44|23,29 → 21,33 → 22,38|34,46; 28,44|34,56; 27,52|

Detalhes de todas as juntas nativas e depth estão em `skeleton_native_proposed01.json`; o pedido `request_proposed01.json` contém os mesmos pontos normalizados por64 e somente nosso próprio PNG como referência. Nenhuma camada, bitmap, skeleton ou arte foi espelhada automaticamente do leste/norte. As duas fontes e suas posturas/apoios são próprias, com assimetrias preservadas.

Na K2/K3 o ombro próximo não dobra o punho sobre si: cotovelo e palma ficam no flanco externo, permitindo a cadeia anatômica aparecer. A cadeia distante cruza para o espaço adiante/norte em depth mais longe, sem prescrever pele sobre o dorso. Próximo: shoulder140/elbow144/wrist144, z16/18/20; distante:112/96/88, z10/6/4. Na carga a palma próxima fica164 e a distante96. São projeções de autoria, não sockets ou certificação anatômica.

A cabeça conserva a orientação três quartos. Nose/eyes do skeleton são âncoras virtuais/ocultas; não devem inventar rosto frontal sobre cabelo. O pescoço acompanha o avanço do torso; cintura/quadril e joelhos carregam o esforço. O tornozelo próximo permanece estável, o pé distante apenas descarrega brevemente naK3. K4 retorna à referência de postura sem congelar um golpe no endpoint.

A alça de couro marrom permanece diagonal do ombro direito à bolsa única no quadril esquerdo. Cuff creme e pele não substituem couro nem criam faixa nas costas. Bolsa, ombros, mangas, cotovelos e cintura deverão formar volumes conectados. No PNG novo só pele realmente visível vira testemunha de palma; oclusão será declarada, não usada como passe de qualidade.

A API redesenha a referência e devolve exatamente cinco novos quadros; não ecoa o idle. A entrada não contém pixels de Stardew ou de outra arte externa. NE/NW475ms/contact140 são adaptação autoral Lunavale, não medição de uma vista diagonal ausente da referência cardinal. As durações100/40/40/220/75 ficam intactas.

Primeiro N precisa de leitura temporal, depois preflight independente deste plano e autorização root. Só então pode haver chamada única e QA1×/6× das cinco fontes antes de atlas/rig. Projeção/pegas da ferramenta separada serão decididas a partir das palmas observadas, nunca puxando mãos por alvo.47/56, quatrotiers, contato e retorno real devem validar o resultado; não mover ator/pedra/cabo/tempo. Nenhumjob foi enviado.
