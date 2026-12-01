# Revisão 0.3 — movimento, equipamento e composição

O defeito anterior era visível no jogo: repouso congelado em uma passada, pouca alternância das pernas, apenas quatro orientações e dash sem animação própria. A revisão substitui a locomoção do protagonista, de Rony e de Clóvis por poses nativas em oito direções. O restante do elenco mantém identidade própria; sua cobertura e limitações estão na auditoria dos moradores.

## Movimento

- Repouso tem poses separadas da caminhada. Soltar o direcional ou encostar numa parede retorna ao repouso sem deixar uma passada congelada.
- Oito direções visuais acompanham o vetor real. A diagonal mantém a velocidade da cardinal.
- Caminhada avança por distância efetivamente percorrida, inclusive ao deslizar por obstáculos. Velocidade atual: 112 px/s; ciclo: 48 px. A configuração anterior de 157 px/s e 96 px por ciclo foi rejeitada após filmagem por patinagem excessiva. O ajuste reduz o deslizamento; não constitui um sistema de plantio procedural dos pés.
- Dash tem oito ciclos próprios, impulso comprometido, rastro curto, recuperação e recarga. Parte do repouso na direção lembrada; soltar o botão não encerra o impulso e mudar a direção não curva a trajetória.
- Deslocamento de 100,8 px em espaço livre, duração de 0,24 s e recarga de 0,65 s. Paredes e margens continuam sólidas. Pausa congela animações e simulação; transições cancelam os estados do mapa anterior.

## Equipamento separado

O corpo desarmado vive no catálogo de ações. Espada, enxada, picareta e regador são camadas independentes, com dezesseis definições (quatro famílias × quatro materiais). Adicionar uma aparência requer definir a região do item, a empunhadura e seu tamanho em `equipment_v3/equipment.json`; não exige redesenhar o personagem.

Cada quadro do corpo informa o encaixe da mão, a rotação e se o equipamento passa atrás do corpo. As coordenadas são medidas no canvas nativo de cada direção, sem esticar a imagem para uma grade presumida. O marco de contato é explícito por clipe: preparação, impacto e recuperação ficam ligados à mesma ação de gameplay. A enxada e a picareta orientam a cabeça para o solo; o regador usa poses de alcance baixo e inclinação de derramamento.

Material, dano e força são capturados no início da ação. Trocar equipamento durante um golpe não muda seu visual ou resultado. O corpo fica apoiado durante o golpe. A versão anterior com ferramentas pintadas nos sprites permanece como referência de produção e não é pré-carregada pelo jogo.

Vara e rede também acompanham os encaixes autorais: braço estendido durante a pesca e gesto curto durante a captura. As hastes respeitam a ordem da mão em relação ao corpo. A rede mantém captura direta, sem minigame, e segura o deslocamento durante seus 0,32 s de animação.

Uma tentativa de ação diagonal foi rejeitada por conter fragmentos cinza de arma, mesmo com o pedido de mãos vazias. A imagem rejeitada não deve ser tratada como arte modular aprovada. Os recibos de produção preservam a origem dos resultados e a seleção final.

## Exteriores

Os sete mapas usam layouts próprios. Caminhos ligam as saídas aos destinos, a vila tem uma praça e fachadas distintas, a fazenda tem áreas de cultivo e serviço, e os bosques têm clareiras. Lago e brejo usam margens poligonais compartilhadas entre desenho, colisão e lançamento da linha. Quadros, mesas e caixas são objetos com base de contato e profundidade, em vez de pinturas atravessáveis no chão.

## Revisão e limites

`tools/test.ps1` importa recursos e executa as suítes com salvamentos isolados. A revisão visual inclui filmagens do controlador real, matriz das oito direções e comparação das quatro famílias e quatro materiais. Contagens de testes não substituem análise de mãos, apoio dos pés, silhueta e transições.

As dez suítes passaram novamente com todos os recursos finais importados: estado/persistência, geração de masmorras, geometria, composição externa, pesca, arquivos visuais, repouso dos moradores, movimento, integração e campanha. A rodada final teve 722 verificações de movimento (281 comportamentais), 874 de geometria, 250 de layout e 399 de integração. O controlador de campanha concluiu 18/18 capítulos com 1.034 ações, em 20,5 minutos simulados, sem conceder recursos ou flags de progresso. Isso confirma uma rota funcional; não representa o tempo de uma pessoa jogando. O relatório integral está em `test-results/full-revision-03-final.log`.

`test-results/revisao_03.html` reúne os vídeos e os sete mapas renderizados. `motion_review.mp4` é a galeria temporal; `controller_motion.mp4` usa a cena real; `equipment_motion.mp4` compara os dezesseis equipamentos. `field_tools.mp4` mostra vara/rede e `clovis_motion.mp4` contém a seleção final corrigida do robô. Esses arquivos são evidências de revisão, não exportações do jogo.

O benchmark final mediu 120 quadros na vila, com sete NPCs e o herói andando, após aquecimento, em i5-13400F/RTX 3060 Ti e janela 1440×810. O p95 foi 0,162 ms para processamento principal, 0,423 ms para renderização na CPU e 0,205 ms na GPU. Após percorrer os sete mapas e voltar à fazenda, a memória de texturas reportada pelo motor retornou exatamente ao valor inicial de 179.370.357 bytes; o pico foi 238.090.585 na vila. É uma amostra desse dispositivo, sem captura de tela durante a medição; não é uma certificação de FPS em todas as plataformas. Detalhes em `assets/art/motion_v3/PERFORMANCE.md`.

Esta continua sendo uma campanha compacta em desenvolvimento. Os outros 22 NPCs não receberam ciclos em oito direções nesta revisão. Inês ainda usa a pose mais curta disponível, sem um repouso completamente neutro. O acervo de cenário conserva diferenças de densidade de pixel que precisam de uniformização artística. Os limites maiores de conteúdo e plataformas estão na matriz de implementação. Não foram feitas exportações do jogo.
