# Rig N proposto:18 pontos e cinco ações

**Somente dados de pose, sem submissão.** `request_proposed01.json` contém os campos do `animate_with_skeleton_v3`, a referência própria `assets/art/motion_v3/hero/idle/up.png`64×64 em dataURI e seus18 pontos de identidade, mais cinco conjuntos distintos de18 pontos para a ação. SHA do request: `124e82282fc03ab2fb70470678ea65ef89d2f1b00489d100e02d21636c305206`. Root deve revisar as amplitudes antes da única bateria futura de três gerações.

São os18 labels exatos usados pelo serviço: `NOSE`, `NECK`, `RIGHT SHOULDER`, `RIGHT ELBOW`, `RIGHT ARM`, `LEFT SHOULDER`, `LEFT ELBOW`, `LEFT ARM`, `RIGHT HIP`, `RIGHT KNEE`, `RIGHT LEG`, `LEFT HIP`, `LEFT KNEE`, `LEFT LEG`, `RIGHT EYE`, `LEFT EYE`, `RIGHT EAR`, `LEFT EAR`. **ARM é punho; LEG é tornozelo.** `NOSE/EYE` são guias faciais ocultas, com ordem baixa; não autorizam rosto ou olhos numa vista norte. A referência idle identifica o personagem e não é uma sexta pose, nem primeiro/último quadro da ação.

`pose_contract01.json` fornece coordenadas nativas, papel das mãos, intenção de oclusão e agenda100/40/40/220/75ms. Esses tempos pertencem à montagem futura do jogo; não se afirma que o preview gerado pelo serviço dure475ms. Canvas64², pivô(32,60), registro(0,0), escala56/47 preservados.

| Chave | Pescoço nativo | Centro da pelve | Joelhos L/R | Punhos L/P e R/S |
| --- | --- | --- | --- | --- |
| carga |31,26|31.5,45.5|25,51 /38,51|34,19 /37,13|
| avanço |32,24|32.5,45.5|25,51 /39,51|35,25 /38,19|
| impacto |33,24|32.5,46|25,51 /39,52|34,33 /36,27|
| assentamento |33,27|32.5,47.5|25,52 /39,52|34,35 /36,29|
| recuperação |32,26|31.5,45.5|26,50 /38,51|31,41 /34,35|

O pescoço/cabeça avançam e retornam; linha dos ombros gira/baixa, pelve recebe o peso e joelhos comprimem de fato. A projeção N causa encurtamento variável dos braços; as distâncias projetadas estão no validator para revisão, não como prova de anatomia. Dois tornozelos sustentam o chão; no assentamento o esquerdo descarrega1px, sem passo. Não se exige congelar todos os pixels de ambas as botas. K0 está carregado e K4 ainda recolhe, ambos distintos do idle.

Esquerda é sempre a mão da base/P; direita a superior/S. K0 pretende tornar as duas mãos elevadas legíveis, fisicamente acima da região de cabelo. K1–K4 conduzem os braços para o lado norte, à frente do personagem: a ordem proposta os deixa atrás de cabeça/tronco onde houver oclusão natural. A posição de cada mão é **intenção**, nunca palma já observada. A visibilidade esperada e as guias ocultas estão descritas por chave no contrato; nenhuma fonte gerada foi certificada. `z_index/depth` orientam a geração e não serão copiados como remendo de profundidade do runtime.

O prompt pede atuação corporal de mineração, com as duas mãos fechadas em um cabo imaginário; não pede um exercício genérico nem ferramenta fundida na PNG. Preserva cabelo, jaqueta teal, punhos claros, botas, uma alça e uma bolsa na lateral original. Pede nenhuma madeira/metal/prop no corpo. A projeção da ferramenta será própria e separada, concebida junto ao corpo: conforme a referência visual explícita do usuário, **ponta curva longa vai ao fundo/alto; soquete com topo da madeira ao centro; adze larga vem à câmera/baixo; cabo curto fica atrás/parcialmente oculto**. As imagens fornecidas foram somente observadas, sem cópia de pixels, inclusão no request ou envio à AI.

`tool_projection_family_map01.json` registra oito vistas×cinco chaves e quatro tiers como **slots de projeto**, não ordem de160 assets. K2/K3 compartilham um slot apenas provisoriamente, se o pitch/yaw real e planos do metal forem iguais. Outras reutilizações exigem volume e lateralidade compatíveis; não se espelha ferramenta assimétrica por conveniência. O mesmo P/S por projeção deve servir a starter/cobre/ferro/lunar com o corpo idêntico. Primeiro N starter, depois as demais projeções/tiers, preservando os outros sete corpos válidos.

Validação somente de dados: `validate_pose_inputs01.py` passou AST e917 verificações/0 em `validation02.json`, SHA `3f399b39b05017e0b50de86fc1ef128a2e49709a5407f33b96a9728eb4331b1e`. Confere18 labels únicos em seis conjuntos, frações n/64, referência literal própria, cinco poses distintas, ausência de idle na ação e variação efetiva de pescoço/pelve/joelhos. Não é aceite visual ou anatômico. Nenhum PixelLab, PNG novo ou motor executado.
