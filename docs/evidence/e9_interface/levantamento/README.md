# Onde começa a E9

[Mapa de chamadas](chamadas.json) · [Capturas a 960 × 540](antes/960x540/) · [Capturas a 640 × 360](antes/640x360/) · [Leitura ampliada a 640 × 360](antes/leitura/640x360/) · [Direção permanente](../../../27_direcao_permanente.md)

O levantamento estático encontra 146 pontos de abertura de interfaces, incluindo chamadas de versões históricas. As capturas correspondem a 31 estados selecionados da cena da campanha antes das mudanças de apresentação. Guardamos as medidas de controles, linhas, foco e texto em cada pasta. As imagens estão na dimensão original. A compressão WebP é para consulta visual. A conferência pixel a pixel exige as imagens PNG originais ou uma nova execução.

| Durante a partida | Entrada e retorno | Problema observado | Tratamento |
| --- | --- | --- | --- |
| Mundo, objetivo e atalhos | Caminhar, usar o atalho ou pausar | A moldura do lugar e o lembrete competem com o desenho. Os comandos de toque tomam o centro. | Instrumentos localizados e lembrete com prioridade para a ação. BL-117. |
| Pausa, opções, acessibilidade, comandos e abertura | Esc, dispositivo ou título. Voltar deve respeitar a origem. | Os botões recebem pesos parecidos. Falta referência ao lugar. Opções dependem de largura fixa. | Vistas da região, instrumentos de som e exibição, remapeamento preservado. BL-119. |
| Mochila, coleção, venda, reserva, baú e cozinha | Atalho, pausa, estação ou pessoa. Retomar a seção de origem. | Pouca separação entre quantidade, item e ação. Cozinha excede a janela estreita. | Equipamento, utensílios e coleção com ícones e agrupamento por uso. BL-118. |
| Diário, pedidos, histórico, vizinhos, agenda, conversa e cartas | Interação, diário ou pausa. Voltar pela página que levou à leitura. | Os textos dividem a mesma superfície em muitas funções. Objetivo, voz e consequência pedem ritmos próprios. | Hierarquia de leitura e resposta, marca da pessoa e do capítulo. BL-120. |
| Mapa, planta e escada | Atalho, pausa ou escada. Confirmar antes de subir. | Lugar e legenda têm pouco vínculo visual com a paisagem. | Cartografia do vale, escala e legenda do piso. BL-121. |
| Loja, balcão, recibo, casa, móveis, cama, sementes, computador, bancada e galinheiro | Interagir com pessoa ou objeto. Cancelar sem transacionar. | Mesmo painel grande em decisões curtas. Ofertas e receitas difíceis de comparar. | Página com material e ilustração do ofício, custo e disponibilidade, confirmação reversível. BL-122. |

O roteiro [telas.gd](telas.gd) chama os construtores reais com uma partida descartável, na praça. Essa posição fixa permite comparar transparência, relevo, margens e texto com a mesma paisagem atrás. Uma oficina fotografada nessa posição serve para avaliar a leitura. As provas de percurso conferem a interação dentro do lugar correto. Para repetir, use o lançador privado da E8 com esse roteiro, pasta de saída inédita e as opções `--size=640x360`, `--large` ou `--pages=pausa,opcoes`. A seleção completa pode crescer durante a etapa. A [candidata](candidata.gd) é consultada com `--study`. Sem essa opção o roteiro abre a cena normal. [arquivar.py](arquivar.py) comprime a seleção e mantém as medidas.

## Ver a mudança

Abra a [galeria comparativa](galeria.html) no navegador a partir desta pasta. A escolha da situação e do tamanho se mantém ao alternar entre Antes e Agora. A galeria funciona sem conexão. O [verificador](conferir_galeria.py) percorreu as 186 combinações no Chrome e decodificou as 186 imagens na dimensão esperada. Nos 90 estados de menu atuais verificou que o foco inicial permanece dentro da janela. As três capturas restantes são do mundo aberto. [Resultado](galeria.json) · [Imagens do jogo normal](depois/960x540/) · [Observar as ações em movimento](../filme/)

A distinção entre uma cena montada para capturar um estado e uma cena alcançada jogando é importante. As capturas deste diretório usam posições e condições preparadas para repetir a mesma situação nas duas versões. Os [percursos prolongados](../longevidade/README.md) e os testes das páginas exercitam a navegação e suas consequências.
