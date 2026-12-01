# Parecer independente — fonte do ciclo de mineração sudeste

**Favorável às cinco poses da fonte inicial, somente.** Liberado o piloto temporal isolado noMain, com seus próximos gates. As83verificações independentes e os testes nativos207/216passaram sem falhas. Isso não publica uma vista parcial nem aprova alcance, efeitos, outros materiais ou família completa.

Abri as cinco poses reais em47pixels, os recortes2×literais, corpo/mãos próprios e o atlas separado da picareta. K0tem duas mãos elevadas, cotovelos articulados e cintura coberta. K1leva os braços à frente com ombros e punhos conectados. K2mantém o contato aprovado, agora com recorte de metadados. K3ergue o tronco e recolhe os braços de forma legível. K4volta ao repouso próprio sem ferramenta. Não encontrei terceira mão, vão novo de pega, haste deformada, corte de ferramenta ou defeito concreto de anatomia que retenha a fonte.

A picareta permanece rígida, separada do corpo e com suas cinco projeções próprias. O recorteX8deK2não descarta pixels opacos: preserva933do corpo e42das mãos. Os vetores relativos de contato, duas mãos e origem da ferramenta são idênticos em binário32antes/depois. Essa prova preserva o rig; não significa igualdade automática do raster antigo de80pixels. O repouso conserva alfa e todos os pixels visíveis; as3026diferenças sãoRGBtotalmente transparente, sem mudança visual.

O sucessor02corrige apenas a representação das chaves no chamador. O decoder acrescenta `segments` comoStringName; o adaptador converte nomes paraStringsem descartar campos ou valores, recusando colisões. O helper estrito difere somente em comentário. Poses, PNGs, relógio, tolerâncias e rig permanecem literais. A primeira execução inválida continua preservada.

Há um detalhe não bloqueante de legenda:K0…K4ainda exibem caracteres corrompidos entre o índice e o tempo. O próximo harness pode usar a formaASCII `K%d - %dms`; não é necessário alterar ou refazer esta fonte congelada por isso.

A galeria estática e a amostragem de fase não demonstram fluidez temporal. O contrato do jogo é475ms/190ms; oGIFde480msarredonda apenas o repouso final. Entrada, golpe, recolhimento, retorno normal, alcance, contato no mundo e efeitos ainda exigem o pilotoMain. Nenhum engine, janela, Core, arte, fonte ou arquivo normal foi alterado pelo revisor. A E1 segue aberta.
