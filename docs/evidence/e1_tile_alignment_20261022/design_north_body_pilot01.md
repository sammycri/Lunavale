# Piloto norte: corpo com atuação e figurino consistentes

Uma candidata de cinco poses originais, orçamento novo de **3 gerações incluídas / US$0**, sem retry ou fallback pago. O ledger anterior permanece fechado e intacto; seus 19 não usados são histórico, não reembolso. O saldo lido nesta preparação é 812 incluídas / US$0.

A entrada é somente nosso idle norte `assets/art/motion_v3/hero/idle/up/00.png`, SHA `20923741079e80e1d69a9d812a8f7d96dc2fbf1491d954b529bdb0646d9352a6`. A API redesenha cada pose a partir da referência e **não devolve o idle original como um dos cinco quadros**.

O problema corrigido é de atuação e profundidade: as cadeias antigas K2/K3 cruzavam a coluna e favoreciam braço/pele sobre o dorso. As novas cadeias ficam em seus lados; no impacto, os antebraços e punhos seguem para o norte, atrás do dorso na projeção da câmera. Não se trata de recolorir a faixa bege. A alça marrom continua diagonal do ombro direito à bolsa bege no quadril esquerdo; rosto invisível, mãos vazias.

| Chave | Cabeça / pescoço | Ombros D;E | Cotovelos D;E | Punhos D;E | Quadril D;E | Apoio |
|---|---|---|---|---|---|---|
|0, 100 ms|32,16 / 32,26|38,27; 27,26|44,20; 26,16|40,14; 34,8|36,45; 27,45|D38,55; E25,55|
|1, 40 ms|32,15 / 32,25|39,27; 25,27|44,24; 21,22|40,17; 34,11|36,44.5; 27,44.5|mesmo apoio|
|2, 40 ms|32,13.5 / 32,25|39,28; 25,28|44,31; 21,30|36,34; 31,29|36,44; 27,44|mesmo apoio|
|3, 220 ms|32,15 / 32,26|39,29; 25,29|43,33; 22,32|36,35; 31,30|36,46; 27,46|D38,55; E26.5,54, descarga curta|
|4, 75 ms|32,16 / 32,27|39,31; 24,31|42,37; 21,37|43,42; 20,43|36,45; 27,45|retorna ao apoio inicial|

As posições são projeções inferidas, não palmas ou sockets certificados. D/E são lados do personagem. Todas as 18 juntas nativas e normalizadas estão em `skeleton_native01.json` / `request01.json`; joelhos e quadril mudam o esforço com apoio estável e apenas descarga curta na K3. Cabeça/pescoço e ombros cedem na recuperação, que volta perto do idle sem congelar a última pose.

Depth do dorso é 128. Carga/avanço: cotovelo/punho D148/168 e E104/96; o punho esquerdo passa alto, atrás do cabelo. Impacto/assentamento: cotovelos D104/E100 e punhos D88/E84, z6/4, mais distantes que o dorso. Na recuperação retornam às laterais, D144/156 e E136/148. Juntas virtuais dos olhos/nariz não são evidência de rosto visível; o norte deve preservar nuca/cabelo. Não há cruzamento da coluna nas cadeias K2/K3.

A referência privada Stardew N36/37/38/63/62 informou ritmo/transferência corporal; nenhum pixel estrangeiro está no pedido ou nos assets. Preservam-se 100/40/40/220/75 ms, contato140 e total475 no contrato posterior, sem retiming, cabo longo ou ajuste por alvo. O pedido tem somente aparência no campo description; skeletons carregam a atuação.

Gate seguinte: inspecionar os cinco PNGs originais em 1× e ampliados, comparando identidade, ombros, cotovelos, mangas, alça/bolsa, quadril/joelhos, retorno e ausência de ferramenta pintada. Mão oculta será registrada honestamente; não transformar guias em sockets para forçar montagem. Sem partições ou rig antes de QA corporal independente.
