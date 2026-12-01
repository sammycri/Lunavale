# Correção E/S após as capturas humanas localizadas

**Recomendo dois novos corpos-chave E (contato e assentamento) e cabeçotes próprios corrigidos E/S, começando pelo starter.** As capturas mostram o defeito na base compartilhada, inclusive no starter/cobre. Corrigir só o colar02 não o resolve. O diagnóstico01 anterior, feito sem direção indicada, fica como observação secundária dos colares; sua avaliação limitada da base foi superada pela evidência humana precisa e pelo gate artístico reaberto bef56d65… . Nenhum arquivo histórico foi alterado.

## Causa visível e física

E K2/K3 têm duas mãos horizontais, rotação90° e o mesmo cabeçote. P→bico(6,−26) vira(+26,+6) na tela: isso é **posição**, não orientação da ponta. A última aresta principal(18,8)→(20,6) vira(+2,+2),45° descendentes; o eixo principal sai do encaixe em diagonal rasa. A ponta aparece no pixel previsto, mas o conjunto lê lateral. Girar toda a ferramenta para baixo mantendo as mãos antigas soltaria S. K2 também reutiliza o antigo corpoK3; contato e assentamento diferem principalmente pela descida de2px, comprimindo a atuação do golpe.

S K0 mantém as duas mãos acima da cabeça, eixo do cabo≈75,96°. O bico principal entra no cabelo, enquanto a contraponta fica exposta: a silhueta vista parece só um gancho. É um problema conjunto de projeção concebida e oclusão legítima, não recorte perdido. Não subir a ferramenta inteira à frente do rosto e não mudar o tempo150ms para esconder a carga.

## E: nova atuação curta e uma peça rígida

Autorizar desenho de dois corpos próprios, sem ferramenta embutida. K2 deve mostrar a descida chegando ao minério, ombros/antebraços ainda conduzindo o peso; K3 deve mostrar assentamento posterior, cotovelos e ombros cedendo, pelve/joelhos sustentando a carga. Redesenhar ombro→cotovelo→punho→cuff/mãos juntos; não transladar só mãos ou corpo completo. A mesma animação corporal será usada em todos os tiers. Preservar câmera, identidade, roupa, canvas64²/pivô32,60/registro0,0 e apoio no chão; nenhuma obrigação de conservar um pixel de braço que impeça a anatomia.

Guias executáveis de composição, **não palmas observadas nem sockets aprovados**:

| Fase E | Guia P / S no corpo64² | Eixo aproximado resultante | Posição diagnóstica do bico antigo, antes de redesenhar |
|---|---|---|---|
| K2 contato | P(37,39), S(45,41) |104°|≈(60,77;51,13)|
| K3 assentamento | P(38,41), S(45,45) |120°|≈(57,64;59,11)|

Essas guias dão progressão descendente real e distinguem as fases. Os valores não serão colados como metadata: após os sprites, medir palmas reais e derivar o eixo de um cabo único, verificando ambas as mãos. Há diferença de até0,25px entre o espaçamento-guia e a dupla de anchors de8px antiga; não escalar o equipamento ou inventar tolerância para escondê-la. Os centros/metadados definitivos virão do desenho e da composição rasterizada.

Desenhar o cabeçote **em espaço de tela**, assentado no cabo, com soquete único, face próxima contínua, contraponta curta e bico de trabalho curvando nitidamente para baixo. O terminal deve ter trecho descendente reconhecível, não apenas uma diagonal de2px. A espessura e a curva precisam seguir o sólido, sem uma placa lateral dobrada artificialmente para salvar coordenadas. Em uma guia de K2, o encaixe fica perto de(53,43); o dorso pode passar por(55,39)→(59,40)→(61,44) e terminar perto de(61,51), em curva contínua. São controles de desenho, não polígono pronto nem hitbox. K3 continua esse mesmo sólido com o eixo corporal posterior. Repetir raster K2/K3 só é admissível se a projeção física realmente permanecer a mesma e o roll distinto vier da atuação; não impor cinco desenhos diferentes nem repetição por comodidade.

K0/K1 ficam como contexto inicial; K1→novoK2 precisa de leitura completa. E K4 precisa manter a identidade/curvatura na retirada e liberar a secundária naturalmente. Reautorizar seu cabeçote se a fonte antiga voltar ao perfil lateral raso; não encurtar o cabo para conectar ao idle. Se o corpoK4 não receber o novo assentamento com braço contínuo, parar e propor essa autoria adicional explicitamente.

## S: primeiro resolver a cabeça, preservando a carga corporal plausível

Manter inicialmente corpo/mãos S0 e seu cabo rígido, ordem−10 atrás do corpo e mãos20 na frente. Reprojetar yaw/pitch/face do cabeçote para que o bico principal fique fora da massa de cabelo na carga, sem deslocar o ator ou obrigar todas as partes a aparecerem. O soquete atual projeta aproximadamente(45,37;7,91). Uma guia plausível desloca a ponta principal para perto de(45,6;17,1), à direita do cabelo, com dorso curvo visível pelo lado externo; uma contraponta mais distante permanece acima, distinguindo as duas extremidades. Não espelhar o sprite nem dobrar o eixo da haste.

No rig atual, essa guia corresponde aproximadamente ao pixel local(23,13), em vez de(21,16). É **mudança proposta de aresta de carga**, não dado factual de raster; a distância projetada P→ponta passaria de17,46 para21,02px. Essa variação em carga é permitida apenas como projeção do mesmo sólido, sem alongar madeira nem alterar alcance de gameplay. S0/S1 não resolvem dano. A aresta real será medida após a arte, sem fitting a cabelo/minério. Revisar S1 junto: sua ponta antiga já projeta perto de(44,86;19,09), então deve receber o mesmo vocabulário de volume e uma passagem contínua da carga. S2/S3 e seu contato190ms ficam inicialmente literais, mas precisam de leitura de transição e identidade, não aceite herdado automático.

## Contratos e prova antes de derivar tiers

Primeiro produzir os dois corpos E e o cabeçote starter nas três fases críticas E2/E3/S0, sempre junto aos adjacentes E1/E4/S1. Não reutilizar o contrato de alpha exata ou envelopes de colar02 para impedir mudança necessária do cabeçote. Retângulos40×56 e cauda curta são metas viáveis, não licença para cortar uma ponta. Se forem insuficientes, declarar rect/segmentos novos antes da chamada. P/S/aresta e partições são versionados e derivados dos novos pixels; sem editar fixtures/gates antigos ou retocar metadata para fingir aprovação.

Contraprovas obrigatórias: fonte corporal64² sem ferramenta, mãos realmente desenhadas e partições complementares; cabo único entre as duas palmas, cauda terminando perto da primária, nenhum punho atravessado; silhouette/volume próprio em1×/47px sem legenda, e2× diagnóstico; K1→K2→K3→K4→idle sem inversão de peça, salto de eixo ou roupa; contato real com massa de minério no tile fixo e aproximação natural, vazio/minério e footprints1×1/2×1/1×2/2×2, sem mover ator/alvo para casar ponta; alcance lógico, relógio475ms e efeitos E140/S190 preservados, um efeito por golpe. A posição diagnóstica da tabela não prova que o novo bico já toca minério: isso será medido com raster e Main reais.

Só após os gates E/S focais novos, rever os oito starters juntos e derivar materiais sobre as projeções corrigidas. Os seis rasters02 e seus gates técnicos continuam evidência histórica, sem aprovação de identidade, composição, expansão ou publicação.

## Referência consultada

Reconsultei reference_motion.md (25a6c0a1…), a prancha privada de base/braços e o atlas privado de ferramentas da instalação autorizada. A referência distingue contato/pós-impacto e troca projeções verticais; E registra45°→105°, enquanto S usa recortes próprios. São fatos de análise estática, não sessão jogada. A aplicação própria é separar atuação e volume por fase; não copiar ângulos, imagens, pivôs ou pixels. Nenhuma fonte Stardew é entrada de produção.

Esta proposta não cria arte, serviço, nova candidata, tempo ou metadata runtime. A primeira decisão de produção é a autoria corporal E+projeção S, não outra rodada de materiais.
