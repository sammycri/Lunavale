# Main rega03 — canvas canônico64, sem editar a arte

O gate Main02 reteve a emenda `WATER-E-MAIN02-RASTER-SEAM01`:436pixels de diferença no corpo ao alternar idle normal e K0/K11, com pés/câmera fixos. A identidade e a mecânica tinham passado. O idle normal desenha64→54×54/pivot32,60, enquanto a margem transparente da ação96×84 levava a81×71/pivot40,60. A análise somente de leitura da coordenação confirmou que todas as36camadas corporais cabem inteiras no mesmo retângulo fixo `[8,0,64,64]` de cada frame.

## Normalizador compartilhado

`tools/normalize_semantic_canvas.py` expõe `normalize_clip(clip, root, offset=(8,0), size=(64,64))` e retorna `(new_clip, receipt)`. Não escreve arquivos, pinta ou reamostra PNGs. Usa a mesma janela para **todas** as camadas/poses, sem bbox, escolha por fase, câmera ou alvo. Qualquer alpha não zero fora do retângulo é uma recusa com frame/camada/contagem/primeiro pixel; não há ajuste automático para fazer a arte caber.

Cada PNG deve ser RGBA8, retângulos devem caber na fonte e coincidir com o canvas original, sockets devem caber no novo canvas. Fontes são fixadas por SHA e relidas ao final; pins embutidos opcionais são conferidos quando fornecidos. Sem esses pins, o recibo declara que são hashes apurados da leitura, e cabe ao chamador conferir a proveniência externa. Aqui `apply_normalization03.py` comparou todos os pins corporais contra o freeze02 aceito. Nenhuma imagem mudou.

Mudanças permitidas: canvas64×64; pivot32/60; cada layer.rect.position soma8/0 e sua size vira64/64; sockets, tool.origin e contact_native subtraem8/0 de forma coerente. Registro, ordem/tempos/chaves, gear, sua geometria, dataset e restante dos metadados são literais. O contato/ferramenta podem ficar fora do canvas corporal; a ferramenta separada não precisa caber nessa margem. ESN já64 e norte com seu registro intencional não são normalizados por esta entrega.

As translações partem dos valores **binary32 que Vector2 decodifica**, não dos decimais Python anteriores. O utilitário exige que cada origin/contact/socket menos pivot tenha os mesmos bits F32 antes/depois. O caso E contact70 aproximado passa a61.7872314453125, preservando o relativo29.7872314453125; não arredonda novamente a fórmula ideal. O recibo guarda37provas vetoriais/74eixos com os bits e os métodos, mais36provas de alpha e os3pins PNGs. A posição física do bico/ferramenta/aterrissagem é preservada; a amostragem do corpo passa à grade normal64. Não há offset específico por quadro.

Oito testes Python passaram: retenção alpha de36camadas, só campos permitidos, imutabilidade das entradas e do recibo, relativos F32 e transformações numéricas sobre origens/frações densas, pins corretos/incorretos, contato fora do corpo, recusa de alpha fora do crop, formas/números/paths inválidos (incluindo layer.path=[]). É prova do contrato de metadata, não motor nem aceite artístico. Log/record `python_contract_tests01` preservados. Nenhum PNG foi produzido por esses testes.

## Fixture e Main03

`rig_cycle03/fixture.json` é a cópia de02 com apenas esses campos geométricos normalizados. A lata02, os PNGs corporais, os12frames, dataset, pegas relativas, relógio420/210ms e fluxo210–290ms estão intactos. A subclasse Main de apresentação01 também é a mesma: corpo pelo renderer normal, depois água do bico elevado ao Q25, sem autoridade de efeito/custo.

`test_watering_east_current03.gd` preserva o conserto de lazy reload, os nove casos/taxas, dois usos, cultivo por input real e oito guardas anteriores. Acrescenta um guarda com **seis origens iniciais declaradas**: frações0/0,.125/.25,.375/.4375,.5/.5,.875/.75 e−.125/−.25. Cada uma recomeça a arena, caminha por input60Hz, ara e planta de verdade e só então executa a rega. Não muda pés/offset depois de capturar a ação.

Nos bookends o harness compara as saídas efetivas `SemanticRenderer.prepare.commands` com a receita somente de leitura do idle normal: canvas/pivot/registro, body_origin e body_size devem coincidir na origem observada. As imagens continuam sendo a autoridade óptica. Os três casos válidos de GPU mantêm captura de cada atualização selecionada; nos seis guardas fracionários a captura é **esparsa e declarada**, somente idle anterior, K0/K11, endpoint e idle posterior. Todas são viewports originais; nenhuma é recorte reamostrado ou acompanhando o ator. Metadados guardam os pés e a transformação da câmera para separar cenário, deslocamento e mudança do raster.

Freeze03 preserva todos os1101pins anteriores e acrescenta seis fontes de pipeline/piloto:1107pins. H02, QA reprovado, consoles/capturas e fontes antigas permanecem históricos intactos. O autor não executou Godot. Próximo gate: novo headless03, GPU03 restrito e revisão independente de emendas em todas as frações/retorno, mãos/água e resultado funcional. Só então cabe continuar o piloto. Sem alteração do RendererCore, Main normal, Game, arte antiga, outras vistas, tiers ou publicação.
