# Sonorização de Lunavale

[Nova sonorização integrada, peças e provas](producao.md).

As cinco festas da E8 dão a referência para o restante da campanha. A música usa pequenas frases reconhecíveis, dinâmica suave e pausas que deixam os sons do lugar aparecerem. O gesto tem começo, contato e consequência. O material e a distância mudam o que se ouve. O [caderno das festas](../e8_festivais/som/estacoes.md) guarda as partituras, os créditos e as amostras CC0 usadas na produção. A E10 leva esses princípios à rotina, à exploração e à história do vale.

## O que está defasado

O levantamento percorreu a cadeia de som da [campanha normal](../../../scripts/release_campaign.gd) até os arquivos de áudio, verificou gatilhos e leu as trilhas selecionadas em perfis privados no Godot 4.7.2. As sondas executaram o jogo com áudio simulado. As durações e os níveis registrados descrevem o estado dos reprodutores, sem equivaler a uma audição em caixas ou fones. As classificações de repetição, silêncio e reaproveitamento apoiam-se em identificação dos arquivos e dos gatilhos. A avaliação de timbre e equilíbrio acontece nas próximas provas gravadas.

| Prioridade | Situação | O que existe hoje | O que produzir e validar |
| --- | --- | --- | --- |
| P0 | Voltar ao título, entrar e sair de casa, festa ou mina | O prólogo tem áudio próprio. O título recém-aberto fica em silêncio. Salvar e voltar ao título deixa tocando o tema da campanha. Na saída de festa, volta o tema comum. | Corrigir o ciclo de vida antes de acrescentar repertório. Cada modo assume seus sons e os libera na saída. Provar abertura fria, retorno ao título, retomada, perda de foco e troca rápida de área. |
| P0 | Primeira manhã, fazenda e praça | O mesmo loop pentatônico sintético, mono, de 16 s toca na casa, nas ruas e nas demais regiões. Hora e estação não mudam o arranjo. | Compor um tema de chegada para Casa do Recomeço e fazenda e outro para a praça. Usar a célula ré–lá–fá♯ como parentesco, variar o ritmo e deixar intervalos de escuta. Permitir que uma porta curta preserve a frase musical. |
| P0 | Passos, quintal e plantio | Quatro materiais de passo têm um timbre por contato. Todo interior, até santuários de pedra, soa como madeira. Enxada, semente e regador já têm gatilhos próprios, com efeitos sintéticos curtos. Fruta, adubo e outras ações recebem o som genérico. | Começar pela mudança entre terra, pedra, madeira e vegetação. Compor variações discretas e sincronizar sopro, contato e resultado da colheita. Manter os gatilhos corretos de machadada e queda, dando materiais distintos ao impacto, à copa e à madeira no chão. |
| P0 | Pedra, espada e inimigos | Na Aurora e no Abismo, o loop da vila fica a 82% da velocidade. Pancada e quebra de rocha compartilham timbres com ataques e armadilhas. A espada tem som genérico ao acertar. | Criar tema próprio para Aurora com espaço para os sinais de perigo. Separar pedra comum, veio metálico, rachadura, ruptura e saque. Dar timbres distintos ao aviso, à passagem da lâmina, ao contato, à esquiva e à queda dos inimigos. Conservar os sinais visuais e distinguir o aviso do impacto. |
| P0 | Pesca e rede | Lançamento, beliscão, mordida e captura têm sons. Recolher, escapar, cancelar e o contato da boia com a água carecem de sons próprios. Capturar inseto reaproveita a recompensa de peixe. | Preservar ordem e janela da fisgada. Separar linha, boia e peixe. A rede pede tecido em movimento e resposta de captura própria. Conferir o que se ouve ao lado da água e com música ligada. |
| P1 | Lago, bosque, Brejo Manso e Verdelume | Espaços claros usam a mesma música sem camas locais. Fauna, vegetação e margem do lago têm pouca presença sonora na exploração comum. | Som local de água, folhas e animais com intervalos, escala coerente e resposta ao comportamento. Tema de água para Lago/Brejo e outro para Bosque/Verdelume, com arranjos compartilhados onde fizer sentido. |
| P1 | Tempo e abrigo | Há três camas mono de 4 s, uma de chuva, uma de vento e uma de caverna. Só uma fica audível por vez. A neve não tem cama própria. Entrar em casa silencia a chuva em vez de mudar sua perspectiva. | Criar chuva em espaço aberto, goteira e chuva atrás da janela, vento entre copas e inverno esparso. Mesclar fontes conforme a posição, respeitar o silêncio da neve e permitir que uma atividade escutada de perto tenha prioridade. |
| P1 | Comércio, casa, cozinha e escrita | Moedas também sinalizam saque e várias confirmações. Abrir, fechar e mover itens nas novas páginas em geral não tem som. Já existem interações de papel, cerâmica e madeira feitas para as festas. | Usar sons em ações significativas, como fechar o fecho da mochila, assentar o item, virar uma folha, confirmar compra ou pegar a chave. Conferir cancelamento e evitar ruído a cada foco. Trabalhar o interior de Bento, Nilo, a cozinha e os santuários segundo o material, ofício e história. |
| P1 | Profundidade e progressão | Aurora e Abismo dividem a mesma ambiência de caverna. O Poço da Aurora herda a ambiência do piso. Santuários usam a regra geral de interiores. | Distinguir caverna seca, galerias úmidas, água localizada e reverberação de espaços de pedra. No Abismo, tensionar encontros sustentados e dar espaço à exploração. Ligar motivos narrativos ao momento em que o jogador conhece o fato. |

As cinco faixas da E8 variam de 56 a 74 segundos e os arquivos prontos medem de −24,84 a −24,76 LUFS integrados. Essa faixa é uma referência para preparar os novos arquivos. A gravação dentro da campanha é que permite conferir se um passo ou uma mordida continua audível com música e ambiente.

Na prova de concorrência, cinco pedidos no mesmo quadro ocuparam as quatro vozes de efeitos. A mordida inicial foi substituída pela moeda. Foi um ensaio de carga controlado, sem reproduzir essa sequência numa pescaria real. A prioridade recomendada é proteger pistas decisivas, limitar repetições e só ampliar a quantidade de vozes se a medição justificar. A bateria existente das festas passou nas 542 verificações com áudio simulado.

No ensaio de menus com uma chuva controlada, a pausa e o diário mantiveram os níveis do mundo. A conversa com Célia atenuou a música em 6,94 dB e a chuva em 4,44 dB. Depois de salvar e voltar ao título, a música da campanha e a chuva continuaram no patamar de exploração. A abertura a frio do mesmo executável estava silenciosa. O caminho de correção precisa abranger música e ambiente.

## Roteiro de produção

**Primeira manhã.** Sair da Casa do Recomeço, andar entre madeira, terra e pedra, plantar e regar, atravessar para a praça, abrir o diário e voltar pelo mesmo caminho. Fazer uma passagem em tempo limpo e outra com chuva. Esse piloto decide instrumentação, continuidade, intensidade do contato e espaço para a paisagem em silêncio.

**Aurora e pesca.** Chegar à entrada, descer, golpear e romper uma rocha, recolher o que caiu, ouvir e esquivar de um ataque, lutar e voltar à superfície. Depois lançar e recolher a linha com e sem captura no Lago Sereno. A comparação deve captar sequências completas, incluindo falhas e cancelamentos, com música e efeitos nos volumes padrão.

**Expansão.** Estender a linguagem aprovada a biomas, interior, história, noite, clima, comércio e vida selvagem. Preservar as partituras e o desenho material das festas. Usar os mesmos créditos e rastreabilidade para cada nova gravação, amostra ou peça. Escrever as faixas como música de jogo, com começo, frases de durações variadas, finais que retornam ao início com naturalidade e pausas em que o ambiente tem função. O conforto da rotina também vem de escolher quando a música reaparece.

## Como comparar e concluir um cartão

- Grave duas passagens equivalentes do jogo normal em perfis temporários. Use os mesmos volumes, tempo, lugar e ações. Faça audição em movimento e guarde trechos curtos anteriores e novos. Confira o retorno de cada loop e a ausência de clique ou salto no ponto de repetição. Meça pico e loudness para orientar a escuta. Julgue a relação entre camadas pelo que se consegue reconhecer no percurso.
- Prove os limites dos modos comuns, das festas e do prólogo. Atravesse uma porta e volte logo. Alterne manhã e noite, tempo limpo e chuva, diálogo e exploração. Confira entrada e saída de festival e de batalha. Ao reencontrar o mesmo lugar, a música não pode reapresentar a abertura a cada passo. Separe o que cabe à composição do que cabe à mudança de cena.
- Exercite sobreposição de passo, golpe, minério caindo e aviso inimigo. O sistema comum tem quatro reprodutores concorrentes com substituição simples. Reserve os avisos que informam decisões e limite a repetição de sons secundários. Teste os controles de volume separadamente, o mudo, a perda de foco, a suspensão, a retomada e a preservação das pistas visuais.
- Meça partida, primeira visita e dez travessias próximas. Registre arquivos residentes, memória e custo de decodificação. Reutilize notas e efeitos com parentesco material, carregue faixas comprimidas sob demanda e descarte as que deixaram de ser necessárias. Confirme os recursos nos pacotes, inclusive quando os caminhos são selecionados por dados.
- Faça a prova no Windows e em pelo menos uma execução empacotada no navegador ou celular emulado. Anote o dispositivo e a forma real de obter a gravação. Fones, alto-falantes e aparelho físico recebem resultados próprios quando disponíveis.

## Evidências para localizar o trabalho

- [Som comum, ambiente e passos](../../../scripts/vertical_slice_sound.gd), [banco de sons](../../../scripts/audio/prepared_vale.gd), [sintetizador e quatro vozes](../../../scripts/soundscape.gd) e [sincronização com a região e o personagem](../../../scripts/vertical_slice_main.gd).
- [Música e espaço das festas](../../../scripts/festivals/sound.gd), [tomadas materiais por gesto](../../../scripts/festivals/materials.gd) e [gatilhos do jogo comum](../../../scripts/main.gd).
- [Sonda de áudio](levantar.gd) e [registro da campanha normal](levantamento.json). A sonda identifica o arquivo ou a assinatura do PCM, as durações nominais, ganho, tom e camadas. O estudo complementar da equipe verificou 20 combinações no jogo normal e o estado da música depois de voltar ao título. As notas desse estudo foram incorporadas acima. As provas de percepção e mascaramento estão no escopo dos pilotos.
- [Backlog único](../../21_backlog_producao.md#e10--trilhas-e-sonorização-da-campanha).

Para repetir a sonda, use um PowerShell separado na raiz do jogo e defina `$godot` como o caminho do executável de console da Godot 4.7.2. A saída JSON começa com `AUDIO_AUDIT`.

```powershell
$perfilDeAudio = Join-Path ([IO.Path]::GetTempPath()) ("lunavale-audio-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $perfilDeAudio | Out-Null
$env:APPDATA = $perfilDeAudio
$env:LUNAVALE_E8_PROFILE = $perfilDeAudio
& $godot --headless --script 'res://docs/evidence/e10_sonorizacao/levantar.gd'
```
