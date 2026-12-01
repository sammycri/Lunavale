# Lunavale — Bíblia de mundo e elenco

**Estado:** projeto narrativo, não inventário de funcionalidades implementadas. A referência é `luna_vale_historia.md`, preservada sem alterações. Nomes novos, rotinas, missões, festivais e locais menores abaixo são propostas de expansão dessa história. Os critérios de entrega do jogo prevalecem sobre este documento de design.

## Identidade e compromissos

Lunavale acompanha um programador que retorna à casa da infância depois de ser substituído pela IA que criou. Reconstruir o lar e conhecer os vizinhos prepara o jogador para cuidar da Raiz-Mãe, uma rede viva ancestral ferida pela tentativa de transformar equilíbrio em controle. A herança familiar oferece responsabilidade, nunca superioridade ou uma profecia de vitória.

O computador antigo é uma lembrança e depois uma fonte de uma peça física para Clóvis. Não vira terminal onisciente, chave sobrenatural nem explicação universal. Rony abre a passagem entre folclore e realidade; Clóvis permite reconciliar criação tecnológica e cuidado. A Raiz-Mãe é restaurada, não exterminada. A IA moderna permanece como causa da queda e espelho temático; não aparece secretamente controlando as ruínas.

O tom combina acolhimento, humor discreto, aventura e melancolia com esperança. A inspiração em RPGs clássicos está nas cenas em grupo, locais memoráveis e mistérios que atravessam gerações. Combate sempre em tempo real. Nenhum personagem, composição musical, mapa ou fala de outro jogo deve ser reproduzido.

## Escopo e promessa verificável

| Camada | Conteúdo projetado | Como interpretar |
|---|---|---|
| Primeira campanha compacta | Prólogo até epílogo; 18 marcos; cinco vilas representadas; Mina da Aurora com 12 pisos; três santuários; Abismo procedural; fazenda, coleta, equipamentos, pesca, insetos, pet e Clóvis | Alvo executável de integração. Só marcar entregue após teste real de cada sistema e da campanha completa |
| Mundo completo | 24 moradores com rotina e arcos; interiores; calendário sazonal; criação de animais; decoração; romance opcional; festivais; variações de diálogo; viagens e restaurações | Especificação de produção. Documentar não equivale a implementar |
| Expansões condicionais | Cooperativo até quatro pessoas, conteúdos adicionais e exportações de console | Possibilidades da história original. Precisam de implementação, testes e requisitos específicos; não presumir suporte |

Na campanha compacta a vila pode usar pontos de atendimento fixos. Isso é uma representação temporária; não chamar NPC imóvel de rotina social implementada. Qualquer simplificação deve aparecer no relatório de entrega. O roteiro não exige esperar uma estação, vencer competição, acertar minigame difícil, atingir romance ou obter um drop raro.

## Mundo conectado

```text
                         Pedra Clara — Mina da Aurora (1–12)
                        /                       └ Núcleo Azul
Fazenda — Lunavale — Bosque dos Sussurros — Verdelume
              \             \                   └ Santuário das Folhas
           Lago Sereno — Brejo Manso
           └ Águas       └ Casa secundária / território de Rony
Pedra Clara └ Santuário dos Ecos
Após o epílogo: entrada própria em Pedra Clara → Abismo das Memórias
```

Cada ligação tem uma volta visível. O avanço narrativo abre atalhos e perigos opcionais; não fecha permanentemente acessos antigos. O jogador consegue regressar à fazenda sem consumível. Falha numa expedição não destrói itens narrativos nem cancela encontros.

| Região | Identidade e atividade | Mistério | Mudança depois da restauração |
|---|---|---|---|
| Lunavale | Pedra quente, telhados azulados, quintais, praça, feira, oficina, cozinha e arquivo | Marcas de zeladores em objetos comuns | Mutirão cuida de um pequeno jardim de cristais |
| Fazenda | Terreno simples, casa antiga, poço, horta, pomar e oficina | Símbolo num batente gasto | A casa vira lugar de encontro; tecnologia irrigadora respeita o curso d'água |
| Bosque dos Sussurros | Troncos escuros, folhas translúcidas, coleta e insetos | Vozes que podem ser vento ou memória | Criaturas deixam de fugir; trilhas permanecem secretas |
| Pedra Clara | Pedra calcária, ferraria, guinchos, lapidação e mineração | Portas que respondem à ressonância dos cristais | Mina ganha sinalização e zonas seguras |
| Lago Sereno / Lago das Luzes | Vila é Lago Sereno; lago local é Lago das Luzes. Píeres, barcos, pesca e observação | Luzes seguem ritmos anteriores à vila | Pesqueiros voltam; luzes continuam sem explicação completa |
| Brejo Manso | Passarelas, juncos, telhados baixos, ervas, anfíbios e rede de insetos | Caminhos movem-se na névoa | Fauna retorna e moradores mantêm corredores ecológicos |
| Verdelume | Viveiros, pontes de raiz, fibras, mel, tinturas e sementes | Árvores compartilham sinais | Viveiro distribui mudas às outras vilas |
| Aurora 1–4 | Mina comum; cobre e ferro; slimes e morcegos | Primeiras raízes azuis | Elevador seguro no piso 4 |
| Aurora 5–8 | Ruína; cristais claros; guardas de pedra | Câmara de Clóvis no piso 8 | Oficina de mediação e elevador no piso 8 |
| Aurora 9–12 | Órgãos mecânicos, água luminosa, máquinas corrompidas | História do colapso; Núcleo no piso 12 | Entrada do Núcleo vira observatório, sem eliminar desafios opcionais |
| Abismo das Memórias | Sequências procedurais de salas, inimigos, minerais e saídas garantidas | Ecos que a Raiz-Mãe ainda está assimilando | As expedições recorrentes prolongam o trabalho de cuidado e pesquisa |

## Elenco de 24 moradores

As rotinas abaixo são o alvo completo. Blocos: manhã 06–11, tarde 11–17, noite 17–22. Em chuva, moradores evitam margens perigosas e se reúnem nos locais cobertos indicados. Diálogo de missão tem prioridade e seu ponto de encontro fica marcado; o jogador não deve procurar por horas alguém necessário. Todos os romances, se produzidos, são entre adultos e independem da campanha.

| ID / pessoa | Papel, personalidade e arco | Rotina / chuva | Gosta / não gosta | Vínculos |
|---|---|---|---|---|
| celia / Célia | Aposentada que organiza a praça. Conheceu o protagonista criança; aprende a pedir ajuda em vez de carregar a vila sozinha. Porta de entrada da campanha | Praça → horta comunitária → cozinha / cozinha | Pão de abóbora, flores simples / sucata cortante | Amiga de Amélia; tia de Nilo |
| bento / Bento | Ferreiro de Lunavale. Orgulhoso de reparar; teme perder relevância. Com Clóvis aprende ferramentas que preservam autoria humana | Oficina → oficina → praça / oficina | Sopa de raízes, ferro limpo / peixe cru | Aprendiz de Otávio; troca projetos com Mara |
| iara / Iara | Pescadora adulta, direta e curiosa. Relata as luzes e ensina pesca; escolhe registrar mudanças no lago em vez de perseguir uma captura lendária | Rio → banca → píer / armazém | Peixe grelhado, chá / minérios sujos | Irmã de Nara; amiga de Sora |
| nilo / Nilo | Dono adulto da loja de sementes. Usa planilhas para não admitir insegurança. Aprende a guardar variedades pouco lucrativas | Loja → horta → cozinha / loja | Mel, nabo perfeito / cogumelo amargo | Sobrinho de Célia; fornecedor de Flora |
| dora / Dora | Cozinheira, centro das notícias. Quer abrir espaço para receitas de outras famílias sem perder as suas | Cozinha → salão → cozinha / salão | Ervas, peixe fresco / peças mecânicas | Acolhe Baltazar; amiga de Joana |
| amelia / Amélia | Arquivista aposentada. Relaciona registros dos zeladores, mas recusa tratar tradição como certeza absoluta | Arquivo → praça → casa / arquivo | Relíquias catalogadas, chá / lixo | Confidente de Célia; orienta Sora |
| lia / Lia | Entomóloga adulta que mantém coleção observacional. Aprende a divulgar ciência com histórias locais | Bosque → estufa → arquivo / estufa | Flores, desenhos de insetos / insetos esmagados | Prima de Caio; ensina Téo |
| teo / Téo | Criança que viu rastros. Participação cotidiana, nunca exposto a combate obrigatório. Aprende a pedir companhia ao explorar | Escola comunitária → praça → casa / arquivo | Fruta, brinquedo de madeira / café | Filho de Dora; admira Rony |
| otavio / Otávio | Mineiro experiente, administra o elevador. Culpa-se por um desabamento passado e aceita ajuda para sinalizar zonas de risco | Entrada da mina → guincho → pensão / guincho | Ensopado, pedra polida / flores frágeis | Mentor de Bento; colega de Rui |
| mara / Mara | Lapidadora adulta. Escuta diferenças na ressonância das pedras. Sua exposição passa a mostrar rachaduras preservadas | Atelier → mina exterior → mirante / atelier | Cristal claro, pigmentos / minério quebrado sem cuidado | Amiga de Bento; trabalha com Sora |
| rui / Rui | Transportador, humor tranquilo. Quer um caminho seguro entre vilas, não fama. Arco cotidiano de logística comunitária | Pátio → estrada → pensão / pátio | Café, madeira tratada / geleia muito doce | Entrega para Nilo; amigo de Davi |
| nara / Nara | Barqueira adulta. Conhece rotas e resgata visitantes. Aprende a compartilhar a responsabilidade do lago | Cais → travessia → oficina de barcos / oficina | Mel, sopa de peixe / pedra pesada | Irmã de Iara; aprendiz de Gaspar |
| gaspar / Gaspar | Fazedor de redes idoso. Guarda histórias contraditórias; seu arco é registrar versões sem inventar uma verdade definitiva | Redeiro → cais → taverna / redeiro | Fibras, chá / sucata | Mentor de Nara; companheiro de Baltazar |
| sora / Sora | Observadora adulta das luzes. Não descobre a explicação total; aprende que conhecimento pode continuar incompleto | Observatório → arquivo local → margem / observatório | Vidro lapidado, café / peixe salgado | Amiga de Iara; pupila de Amélia |
| ema / Ema | Cuidadora da casa secundária. Pediu ajuda para o pet depois que a antiga moradora mudou-se. A casa foi abandonada, não o animal sem assistência | Casa do pet → ervas → varanda / varanda | Caldo, tecido / minério | Amiga de Joana; reconhece símbolos da casa |
| davi / Davi | Carpinteiro adulto de passarelas. Aprende que a água precisa passar por baixo dos seus projetos | Oficina → passarelas → casa / oficina | Madeira, pão / flores aquáticas arrancadas | Amigo de Rui; consulta Rony |
| rony / Rony | Sapo humanoide, corajoso, gentil e teatral. Guardião dos caminhos; aprende que aceitar parceiros honra seu dever | Marco do brejo → patrulha → acampamento / abrigo de folhas | Caldo morno, broche artesanal / pernas de rã, lixo | Aliado de Clóvis; herói de Téo |
| joana / Joana | Cuidadora comunitária; pragmática e bem-humorada. Precisa aprender a descansar, arco independente do mistério | Posto → visitas → cozinha local / posto | Ervas, sopa / comida estragada | Amiga de Ema e Dora |
| flora / Flora | Viveirista adulta. Preserva sementes e oferece material do santuário; aceita técnicas úteis sem abandonar observação | Viveiro → bosque → estufa / estufa | Sementes raras, mel / cinzas contaminadas | Fornecedora de Nilo; amiga de Inês |
| caio / Caio | Apicultor adulto, tímido. Propõe uma festa de polinizadores e descobre gosto por ensinar | Apiário → campo florido → casa / galpão | Flores, fruta / peixe defumado | Primo de Lia; amigo de Téo |
| sol / Sol | Cartógrafa adulta, inquieta. Deixa espaços em branco no mapa para reconhecer limites | Trilhas → mirante → pousada / pousada | Papel, chá / minério bruto | Viaja com Baltazar; consulta Rony |
| ines / Inês | Coletora mais velha; fala pouco e observa muito. Ensina colheita seletiva, arco de transmitir experiência | Bosque → feira → varanda / varanda | Cogumelos, tecido / flores raras arrancadas | Vizinha de Flora; amiga de Amélia |
| clovis / Clóvis | Mediador ancestral gentil, literal e curioso. Memória fragmentada; aprende que pode escolher seu propósito e pedir consentimento | Antes do reparo Câmara Azul; depois praça → ruínas → oficina / oficina | Registros, peça reparada / peça ainda em uso retirada de outro objeto | Parceiro de Rony; aprende com Bento e protagonista |
| baltazar / Baltazar | Carteiro e narrador informal. Morador comum itinerante; encontra pertencimento sem deixar de viajar | Seg Lunavale, Ter Pedra, Qua Lago, Qui Brejo, Sex Verde, fim de semana praça / agência da região | Pão, mapa anotado / pedras pesadas | Amigo de Gaspar; viaja com Sol |

Lume é o pet da casa secundária: pequeno felino de pelo acinzentado com reflexo azul sob a lua. Nome pode ser alterado. Não fala, não confirma ser uma criatura mágica. Indica tesouros por animação e dá companhia; não é ferramenta obrigatória de rastreamento. Pode ficar em casa. Desligar seu acompanhamento nunca bloqueia história.

## Diálogos cotidianos de referência

Cada conjunto tem três estados: chegada, vínculo e pós-restauração. A implementação completa acrescenta clima, festivais, eventos e variação para evitar repetição. Falas não devem exigir presente para revelar pistas essenciais.

| Pessoa | Chegada | Vínculo | Após o final |
|---|---|---|---|
| Célia | “Você cresceu. A porta continua emperrando no mesmo lugar.” | “Trouxe pão. E uma tarefa pequena, antes que você desconfie.” | “Hoje não vou organizar nada. Prometi deixar vocês cuidarem de mim.” |
| Bento | “Essa ferramenta tem conserto. Quase tudo tem.” | “Seu robô perguntou se o martelo estava cansado. Agora olho diferente para ele.” | “Fiz uma bancada para duas alturas. A outra é para o Clóvis.” |
| Iara | “Peixe não lê currículo. Precisa esperar.” | “As luzes se afastam quando o motor liga. Anotei para você.” | “O lago parece mais calmo. Eu também, mas não espalha.” |
| Nilo | “Semente, corda ou conversa? Só cobro pelas duas primeiras.” | “Guardei esta variedade. Vende pouco, mas sua família gostava.” | “A planilha ganhou uma coluna: faz falta para alguém?” |
| Dora | “Senta primeiro. Depois você inventa que não está com fome.” | “Cada vila tempera esta sopa diferente. Vamos provar todas?” | “Hoje a receita é de todo mundo. Isso dificulta bastante escrever o livro.” |
| Amélia | “Registro é o que alguém conseguiu guardar. Não é tudo que aconteceu.” | “Essa marca da sua casa aparece num acordo, não num brasão.” | “Deixei páginas vazias. A vila ainda está escrevendo.” |
| Lia | “Rede leve. A descoberta vale mais que a pressa.” | “O Téo chamou esta espécie de besouro de chapéu. É um ótimo nome provisório.” | “Há mais visitantes na estufa. Estou falando dos insetos.” |
| Téo | “Você também viu a pegada? Eu disse que não era um pato!” | “Rony pediu para eu patrulhar a praça. Com a minha mãe olhando.” | “Meu relatório diz: hoje ninguém precisou ser salvo. Excelente dia.” |
| Otávio | “Marque a saída antes de procurar a riqueza.” | “Eu escondia o mapa daquele desabamento. Agora ele pode evitar outro.” | “A primeira coisa que fizemos lá embaixo foi colocar um corrimão.” |
| Mara | “Pedra rachada ainda pode cantar.” | “Essa fissura muda a nota. Não vou polir até desaparecer.” | “A peça ficou torta. Ficou nossa.” |
| Rui | “Se cabe na carroça, cabe na conversa.” | “Fiz uma rota curta. Economiza tempo de quem precisa voltar para casa.” | “Hoje transportei bancos para a praça. Carga importante.” |
| Nara | “Colete preso, pé firme. O lago recebe visitas, não apostas.” | “Ensinei a rota para mais duas pessoas. Dormi melhor.” | “A travessia está tranquila. Podemos ir devagar.” |
| Gaspar | “Já contei essa história? Ótimo. Assim você confere se mudei o fim.” | “Não lembro qual versão é verdadeira. Lembro quem me contou.” | “A rede tem remendo de quatro gerações. Funciona melhor em comunidade.” |
| Sora | “As luzes não seguem as estrelas. Conferi três vezes.” | “Quero entender. Não preciso fingir que já entendi.” | “Uma luz voltou ontem. Fiquei feliz por ainda haver perguntas.” |
| Ema | “Ele finge que não esperava ninguém. Olha a cauda.” | “Reformar uma casa também é deixar alguém fazer parte dela.” | “Lume tem duas casas. E se comporta como dono das duas.” |
| Davi | “Passarela boa deixa o brejo respirar.” | “Rony achou uma passagem debaixo da minha ponte. Para os girinos.” | “Acrescentei um banco. Nem todo caminho precisa ser atravessado depressa.” |
| Rony | “Em nome dos caminhos antigos, peço que limpe as botas.” | “Coragem é continuar com medo. Preferencialmente acompanhado.” | “Declaro esta tarde oficialmente livre de heroísmo. Aceito caldo.” |
| Joana | “Sente aqui. Cuidar não começa pela pressa.” | “Dora me mandou descansar. Trouxe uma sopa para fiscalizar.” | “Hoje a vila me ajudou. Ainda estou aprendendo a agradecer.” |
| Flora | “Uma planta lenta não está atrasada.” | “Sua irrigação funciona. Agora vamos ver se funciona para o riacho também.” | “Mandamos mudas para todas as vilas. Cada uma vai crescer diferente.” |
| Caio | “Se ficar parado, talvez uma borboleta escolha seu chapéu.” | “Preparei uma aula. Você pode ser meu público de uma pessoa?” | “Vieram vinte pessoas. Esqueci metade da fala e ninguém se importou.” |
| Sol | “Aqui o mapa diz trilha. A trilha discorda.” | “Deixei um espaço em branco. É mais honesto assim.” | “Você quer ir aonde? Podemos descobrir devagar.” |
| Inês | “Deixe a raiz. Ela também tem planos.” | “Hoje você viu a muda antes de pisar. Está aprendendo.” | “A floresta não agradece em palavras. Repare na sombra.” |
| Clóvis | “Olá. Meu protocolo de apresentação está incompleto. Meu interesse, não.” | “Disseram que você está criando raízes. Devo retirar o piso?” | “Não recebi uma ordem para ficar. Escolhi.” |
| Baltazar | “Trouxe cartas, sementes e uma notícia que precisa de confirmação.” | “Gosto da estrada. Gosto de saber quem me espera no fim dela.” | “Tem uma carta para você. Da vila. Eu poderia entregar a pé, mas fiz cerimônia.” |

## Economia social e atividades

Lunavale produz comida e ferramentas básicas; Pedra Clara transforma minério; Lago Sereno fornece pesca e transporte; Brejo Manso oferece fibras e ervas; Verdelume preserva sementes, tinturas e mel. As vilas trocam recursos, mas nenhuma fornece um insumo narrativo de origem única sem reposição. Comerciantes vendem opções básicas de recuperação, com tarefa gratuita ou doação comunitária caso o jogador fique sem dinheiro.

Presentes criam afinidade limitada por dia, conversa dá uma progressão pequena e consistente, missões pessoais concedem marcos. Recusar romance não fecha amizade nem recompensas funcionais. Na versão completa, possíveis romances adultos: Iara, Bento, Mara, Nara, Flora, Caio e Sol, sem fixar orientação do protagonista. Célia, Téo, Rony e Clóvis têm laços de amizade, não romance. Nenhum romance é necessário para o Núcleo.

Pesca usa observação da boia no próprio mapa: beliscadas leves precedem o afundamento, e uma nova pressão da ferramenta fisga o peixe nesse momento. Captura de insetos usa aproximação e um arco de alcance à frente da rede, sem minigame. O registro ocorre ao identificar/capturar; a possibilidade de soltar o animal mantendo a coleção é um alvo de produção. Missões principais aceitam peixe comprado ou material alternativo; dominar a pescaria oferece recompensa adicional, não acesso exclusivo ao final. O contrato atualizado está em `09_pesca_captura.md`.

## Calendário e festivais — alvo completo

Quatro estações de 28 dias, cada uma com dois eventos; dias podem ser ajustados após testes de economia. Eventos repetem anualmente, convite fica no diário, perder uma data nunca cancela a campanha. O relógio pausa nos diálogos e nas telas de festival.

| Estação / dia | Evento / vila | Minigame e recompensa | Cena comunitária |
|---|---|---|---|
| Primavera 7 | Feira da Semente / Lunavale | Troca de sementes e arranjo de canteiro; sementes cosméticas | Célia conta por que cada família plantava algo diferente |
| Primavera 21 | Procissão das Asas / Verdelume | Fotografar ou observar insetos por silhueta; vitrine | Caio apresenta Lia e Téo como assistentes |
| Verão 9 | Regata das Lanternas / Lago | Remar entre boias sem tocar ninhos; remos decorativos | Iara e Nara lembram viagens de infância |
| Verão 23 | Noite dos Caldos / Brejo | Culinária cooperativa com sequência curta; receita não exclusiva | Rony julga textura com solenidade exagerada |
| Outono 8 | Mostra da Pedra Viva / Pedra | Lapidar seguindo ressonância; pedestal | Mara expõe uma peça rachada |
| Outono 22 | Mesa das Cinco Vilas / Lunavale | Levar qualquer comida, trocas e dança opcional; decoração | Cada vila traz uma versão do mesmo prato |
| Inverno 10 | Cartas ao Caminho / itinerante | Orientação por mapas, sem tempo obrigatório; caixa de correio | Baltazar recebe sua primeira carta endereçada à praça |
| Inverno 26 | Vigília Azul / Lago | Constelações sobre água, contemplação; luminária | Após o final Clóvis descreve saudade sem consultar registros |

## Pós-jogo e mistérios abertos

O Abismo oferece salas geradas a cada expedição, inimigos e depósitos coerentes com profundidade, descanso periódico e retirada segura. Seu progresso de recorde não substitui a Mina narrativa. Relíquias financiam restauração comunitária e equipamentos laterais com escolhas, evitando multiplicadores infinitos que apaguem todo desafio.

Linhas adicionais: Rony forma novos guardiões sem transformar crianças em combatentes; Clóvis restaura memórias apenas com consentimento das comunidades; Lume encontra pequenos objetos, nunca uma chave insubstituível; cinco projetos comunitários alteram espaços públicos. Coleções cobrem peixes, insetos, plantas, receitas e relíquias. Chefes opcionais são reverberações isoladas; não desfazem o final nem tornam a restauração inútil.

Mistérios mantidos: quem acende uma única luz no lago em noites sem lua; por que uma árvore responde a nomes esquecidos; de quem é a sombra além da última sala do Abismo. Ganham pistas e cenas, não uma revelação que contradiga a história base.

## Direção visual e sonora

Pixel art com leitura clara: silhuetas fortes, paletas regionais, sombras simples, animações expressivas, UI de alta legibilidade e efeitos que não escondam telegráficos de combate. Cristal central azul muito claro; não substituir por cyberpunk neon genérico. A referência visual específica de Miaupocalipse precisa ser vista para reprodução de linguagem; este documento não presume que foi examinada.

Som: temas por vila com instrumentos compartilhados e pequenas variações; ritmo orgânico na fazenda, pulsações suaves nas ruínas. Clóvis não recebe ruído ameaçador por ser máquina. Alertas possuem equivalentes visuais; o mistério do lago não depende de ouvir uma frequência específica.

## Aceitação narrativa

- O protagonista termina por escolha própria em Lunavale; nenhuma fala apresenta sua origem como condenação.
- Computador, casa secundária, pet, Rony e Clóvis têm função emocional e causal reconhecível.
- Todo objetivo principal informa destino, ação e progresso; itens-chave não podem ser vendidos, descartados ou consumidos em receita comum.
- Nenhuma campanha depende de estação, presente amado, encontro aleatório, sexo, romance ou minigame de precisão.
- Os moradores comentam a restauração e a vida continua após os créditos.
- Recursos e cenas planejados só passam ao estado implementado após inspeção e teste; esta bíblia não certifica execução.
