# W0 — piloto novo de interpolação AI entre bookends próprios

23/10/2026. **Proposta adequada como experimento limitado, sem aprovação de fonte ou integração.** A03, B02 e B03 continuam retidas; A04 conserva somente seu aceite estático. O limite de dois renders manuais B foi encerrado. Esta abordagem não acrescenta uma B manual: pede ao animador PixelLab uma atuação corporal conjunta entre as duas fontes originais, em um lote novo e separado. Nenhuma operação foi solicitada neste plano.

O diagnóstico de B03 é a emenda corporal, não uma prova de impossibilidade da máscara: manga/painel vertical e cuff largo chegam ao idle junto de outro volume de ombro/tórax. A interpolação precisa produzir a passagem anatômica inteira: ombro, peito, alça, pelve, cotovelo, antebraço, cuff e palma no mesmo gesto. Não deve simplesmente dissolver cores, engrossar uma faixa de braço ou deixar a rotação dominante para o último quadro.

## Entradas e contrato real da API

As únicas imagens condicionantes serão nossa W0 `walk/left/00.png`, SHA `eb110ff7…1bc76`, e nosso idle `idle/left/00.png`, SHA `9ee1831d…b1e`. Ambas64×64 transparentes. Não fornecer A03/B02/B03, referência externa ou arte Stardew. A root enviará data URLs dos bytes próprios sem imprimir base64; a capacidade `animate_image` não está exposta nesta sessão de agente.

O describe recebido da root aceita `action`, `first_frame_url` ou `first_frame_base64`, `last_frame_url` ou `last_frame_base64`, `frame_count` par, `no_background`, `seed`, e `project_id` opcional. Proposta: first/last data URLs, `frame_count:4`, `no_background:true`, seed fixada no pedido. O retorno por `get_image` contém5imagens: índice0 é a entrada, seguido de4gerados. O último gerado não tem promessa de igualdade literal ao idle. O lote64²×4 custa1geração, assíncrono30–180s conforme documentação recebida. A root deve registrar orçamento/consumo reais; este plano consumiu zero.

O endpoint de qualquer roteiro futuro será o **idle original literal**, mesmo que a AI faça um último quadro muito parecido. O índice0 retornado será comparado em bytes e RGBA à W0; RGBA divergente bloqueia a confiança na sequência. Recompressão PNG sem mudança RGBA deve ser registrada, sem substituir a referência original. Os quatro gerados serão avaliados em ordem, e também o salto do quarto gerado ao idle original. Não escolher dois quadros convenientes e ocultar os demais para chamar a operação de aprovada.

## Registro e chão definidos antes do serviço

W0 nativa tem sola emy58, x27–31, e registro(0,1). Idle tem sola emy59, x27–32, e registro(0,0). Ambos chegam ao mesmo chão registrado **y59**, com pivô32,60 e escala56. Essa diferença não deve virar translação escondida de PNG ou ajuste por bbox.

Contrato de inspeção predefinido: W0 literal recebe(0,1); os quatro gerados e o idle literal recebem(0,0). Espera-se que os gerados apoiem o pé emy59 no PNG nativo, com as linhas60–63 transparentes. O prompt explicita esse detalhe. Se a AI mover o apoio para58,60 ou fizer caminhar/deslizar, reter a fonte; não escolher novos offsets após ver o resultado. A posição horizontal do apoio e a articulação das botas serão observadas contra o intervalo comum27–31, sem inventar pixel de sola protegido na AI. Pequena deformação anatômica do sapato durante a parada é diferente de arrastar todo o personagem.

O topo registrado muda dey6 na W0 para4 no idle: a pose pode se aprumar, sem câmera, zoom ou fit. A área opaca também cresce672→898pixels porque as fontes mostram volumes/superfícies diferentes. Esses números são observações, não alvos para interpolação aritmética de bbox, área ou pixel. Preservar identidade/câmera/escala será julgamento visual nas poses e na sequência.

## Limites que mudam nesta abordagem

Não atribuir aos gerados a máscara manual1130/2966, cinco solas literais, camadas body_core/near_arm ou paleta subconjunto exata deW0. A APIAI não promete esses invariantes. Todos os pixels dos intermediários podem ser reautorizados artisticamente; os bookends originais e seus metadados permanecem literais. As fontes manuais retidas não serão retocadas.

As fontes W0/idle têm67/58cores opacas, união80 e45comuns. Solicitar as mesmas famílias de tecido/pele/couro e medir todos os RGBA gerados. Cor fora da união não recebe passe automático nem será quantizada/recolorida localmente; registrar onde surge e reter se indicar troca de tecido, perda de textura, borrão ou identidade. A presença de tons da união, por sua vez, não aprova anatomia. Exigir pixel art nítida, transparência correta, sem fundo, sem semitransparência de antialias e sem acessórios/arma novos.

## Uma operação, depois avaliação independente

1. Root pinna pedido/seed/custo previsto, verifica64×64 e hashes de ambas entradas, e executa exatamente uma operação nova. Sem repetir seed ou alterar pedido automaticamente.
2. Salvar os cinco arquivos originais e recibos/jobIDs; não pintar, recortar, espelhar, transladar ou reencodar os gerados. Extrair somente informações e pranchas analíticas com registro acima.
3. Conferir canvas/RGBA/alpha/borda/apoio/paletas, índice0 e os quatro gerados em1×/zoom/47px documental; montar W0→AI1→AI2→AI3→AI4→idle literal. Medir/mostrar a diferençaAI4→idle, sem confundir hash com fluidez.
4. Autor e QA independente julgam giro conjunto, ombro/cotovelo/antebraço/cuff, pelve/carga/apoio, identidade e continuidade de material. Se um gerado deforma membro, faz morph de jaqueta ou deixa giro dominante para o idle, manter o lote retido. Não fazer terceira B manual para remendar essa sequência.
5. Somente fontes aprovadas permitem propor uma candidata temporal nova, curta e separada, com teste30/60/144 e ciclo/Main coordenados pela root. Não alongar holds para esconder emenda. Este piloto não fixa duração de gameplay, não altera controlador, não aumenta cobertura30/64 e não publica nada.

A possibilidade de quatro quadros AI não garante solução, mas ataca precisamente o limite da autoria anterior: reconstruir a articulação/volume entre poses completas em vez de emendar uma faixa local. Se falhar, registrar os defeitos por quadro e devolver à coordenação antes de outra operação ou abordagem; não transformar o custo já gasto em motivo de aprovação.
