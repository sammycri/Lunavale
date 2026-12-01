# Ciclo próprio S da rede — plano de autoria, sem novas artes

Escopo: primeiro ciclo de fonte S/inicial; nenhum Main, volume de captura, família, tier ou publicação. Esta versão apenas planeja. A autoria aguarda a revisão Root das duas pranchas nativas S02.

Relógio fixo: movimento 320 ms, marco 160 ms, reuso 360 ms. O leitor usa segundos absolutos do gesto, sem módulo, sem retimar pelo inseto e sem usar o bloqueio de 360 ms como duração visual. Mesmo relógio do piloto E; atuação corporal e projeções S próprias.

| Chave | Início | Corpo e atuação | Equipamento separado |
|---|---:|---|---|
| K0 | 0 ms | Idle S original literal; cabeça/roupa/pés registrados no canvas64/P32,60/REG0 | Oculto, como idle atual |
| K1 | 16 ms | Ready próprio: ombro direito em tela esquerda inicia; cotovelo sai pouco da cintura, contrapeso esquerdo prepara sem segunda pega; quadril mantém os dois apoios | Projeção de bordo própria próxima à silhueta, sem cabo longo atrás da mão |
| K2 | 40 ms | **Preparo S02 literal**, seis camadas/pegas/registro preservados | **Vista net-s-load01 literal** e seus metadados |
| K3 | 80 ms | Extensão/arco próprio S: cotovelo dominante aproxima o plano frontal, antebraço conduz a boca de lado para a frente; pequena resposta de tórax/quadril, mão vazia contrabalança | Uma das vistas S rígidas, com registro pela palma; se a orientação intermediária não for coerente, desenhar projeção intermediária própria no mesmo pacote em vez de deformar o aro |
| K4 | 160 ms | **Contato S02 literal**, seis camadas/pegas/registro preservados; mão dominante28,43, contrapeso48,39 | **Vista net-s-sweep01 literal**; marco autoral34,85 atravessa um fio de malha, sem autoridade alfa ou volume de captura |
| K5 | 200 ms | Follow-through S: ombro absorve a varredura, cotovelo começa a dobrar; pesos/solas continuam legíveis; mão vazia relaxa | Vista de retorno própria, aro ainda inteiro e vazado, sem alongar/encolher cabo por quadro |
| K6 | 240 ms | Recolhimento próprio: antebraço volta à cintura direita, tórax/pelve voltam à roupa idle; não manter a rede parada até desaparecer | Mesma projeção de retorno rígida, originada na palma; oclusão natural pela roupa quando adequada |
| K7 | 280 ms | Near-idle próprio: ombro/bolsa/cotovelo quase no idle, contrapeso baixo; mão continua humana | Projeção estreita de bordo própria perto da silhueta; a vista muda pela perspectiva autorada, nunca por escala não uniforme |
| K8 | 310 ms | Idle S original literal, repetido também em qualquer tempo >=320 ms | Oculto; emenda280→310 precisa de leitura visual, não apenas igualdade do endpoint |

São cinco poses corporais novas (16/80/200/240/280), duas âncoras S02 literais e dois idles literais. Prever duas novas projeções de equipamento (retorno e bordo); preservar as duas vistas aceitas. O registro do corpo e a densidade56→47 permanecem fixos. A possibilidade técnica de uma projeção intermediária só será usada se a leitura da anatomia exigir, com evidência explícita; não transformar uma vista E para preencher a S.

A faixa superior da cabeça e os pés não mudam arbitrariamente. Roupa/alça/bolsa da identidade S devem acompanhar a torção do torso, mantendo contorno e volume; nenhum pixel isolado de punho antigo. As novas pegadas da mão direita seguem ombro→cotovelo→punho→palma; mão esquerda vazia não é socket secundário ativo. Canvas e pivô de cada camada ficam estáveis. Cada ferramenta é uma projeção rígida independente e usa origem na mão; cauda termina junto à pega. Aros e malha possuem vazios reais, mas esses vazios não autorizam uma captura.

Consumidores futuros: leitor puro semelhante a net_east_cycle_source02, compositor de fonte opt-in e galeria nativa S. Actions.definition('net') fornece somente o contrato temporal e o metadado de custo; nenhuma Game/Session/resolve_net_contact é chamada pela fonte. O futuro Main poderá amostrar o leitor pelo gesto nativo, mas só após o gate deste ciclo. O contrato lógico de boca S será uma etapa distinta e versionada, depois da anatomia; as coordenadas atuais não foram escolhidas para salvar o raio legado68/proximidade12.

Prova nova necessária: nove chaves × três origens fracionárias, erro primário<=2, contato/abertura apenas como registro visual<=0.708, original idle e âncoras comparados literalmente, cache forte finito. Amostrar relógio absoluto em30/60/144 e limites±1 microsegundo, sem chamar isso de fluidez Main ou FPS. A galeria produz todas as poses em47 px e crops nearest2×/4× dentro de páginas completas; leitura do arco40→80→160, absorção160→200 e retorno240→280→310 são os gates visuais. Não repetir a galeria antiga sem alteração: consumir o aceite S02 e acrescentar a evidência do ciclo.

Próximo trabalho executável após autorização: uma receita Workbench manual gratuita para as cinco poses próprias e uma para as projeções novas; baixar os bytes existentes, exportar camadas sem alterar RGBA, montar fixture de nove chaves com K2/K4 e idles literais, leitor e galeria opt-in. Revisão do corpo/aro antes de qualquer integração. Nenhuma arte intermediária foi criada nesta etapa de planejamento.
