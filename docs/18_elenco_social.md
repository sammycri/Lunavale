# Elenco social — revisão 0.7

O catálogo executável está em `scripts/social_catalog.gd`: 24 perfis, 96 reações a presentes, 48 conversas de amizade e 96 respostas de escolha. Esta entrega é conteúdo conversacional com escolhas; não representa 48 cenas com animação, deslocamento de atores ou cenários exclusivos. Elegibilidade, consumo de presentes, calendário, ganhos de amizade, persistência e interface pertencem à integração de Game/UI.

As referências narrativas são `luna_vale_historia.md`, `docs/01_biblia_do_mundo.md`, `docs/02_campanha_e_dialogos.md` e o elenco real de `scripts/content.gd`. A história principal permanece intacta. Os encontros desenvolvem interesses, pequenos constrangimentos, humor e confiança, sem transformar todos os moradores em investigadores das ruínas.

## Encontros na prévia E3

A agenda ativa seleciona as falas comuns em `scripts/e3_resident_dialogue.gd`. Trabalho, pausa e caminho têm, cada um, uma fala e um assunto que o jogador pode desenvolver. Os aniversários têm falas próprias. Encontros de história e atividades especiais podem mudar o assunto inicial. Pedidos ativos oferecem ações conforme o estado confirmado pelo jogo, e gostos e lembranças são consultáveis a partir da conversa. [Revisão do elenco, capturas e regressões](evidence/e3_bl027_elenco01/README.md)

## Regras de autoria e integração

- Cada morador tem duas conversas, na ordem de amizade **40 → 80**. Cada conversa contém três falas e duas escolhas, com encerramentos próprios. Nenhuma escolha oferece itens, descontos, pontos extras, romance ou bloqueios ocultos. Game exige a conclusão da primeira antes de disponibilizar a segunda.
- As escolhas expressam maneiras diferentes de acompanhar a pessoa: curiosidade, participação, silêncio, limite ou sugestão. Não há uma resposta moralmente correta que o jogador deva adivinhar para receber recompensa.
- Nenhuma conversa de amizade revela a Raiz-Mãe, a linhagem familiar ou o desfecho do Núcleo. Bento não depende de conhecer Clóvis; Ema não pressupõe que o jogador já adotou Lume. As duas conversas de Clóvis só podem ocorrer **depois do reparo**, bloqueio aplicado por Game.
- Téo permanece criança. Suas expedições são dentro da praça, com a mãe ou Lia; nenhuma conversa o envia a uma dungeon. Não há romance neste catálogo.
- Há seis aniversários por estação e nenhuma data compartilhada. Estações usam índices 0–3; dias usam 1–14. O aniversário de Clóvis, **14 de inverno**, é uma data escolhida por ele, não sua fabricação nem a data variável em que o jogador o reparou.
- Preferências usam apenas os itens reais disponíveis em Content. `pet_token` e `old_chip` nunca aparecem nas listas. Chá, mel, pão e outros itens ainda apenas propostos nos documentos anteriores não foram inventados como presentes funcionais.
- Gostos não se sobrepõem dentro de um perfil. Presentes que não constam nas listas são neutros. A classificação não autoriza oferecer um item: existência, quantidade, proteção e limite diário são decisões de Game.
- Reações negativas comunicam preferência com respeito. A pessoa não agride o jogador nem declara o item inútil para toda a vila. Os motivos variam: peso na viagem, ambiente de trabalho, cheiro, conservação ou preferência por observar no habitat.

## Elenco, voz e cenas

Os IDs são persistentes. Os títulos e falas podem receber revisão editorial sem renomear os IDs de eventos já salvos.

| Pessoa / aniversário | Voz e função social | Amizade 40 | Amizade 80 |
|---|---|---|---|
| **Célia — primavera 3** | Cuidadora da praça, afeto direto, dificuldade de parar de organizar. Conhece a infância do protagonista sem reduzir sua vida à fama. | `celia_banco` — **O lado vazio do banco**. A própria pausa vira lista de tarefas; o jogador oferece companhia ou ajuda a escolher o que pode esperar. | `celia_receber` — **Lugar de convidada**. Ensaia receber um convite sem levar trabalho. O jogador prepara uma recepção ou pede suas histórias. |
| **Bento — outono 2** | Ferreiro econômico nas palavras, orgulho no trabalho manual e receio de parecer vaidoso. | `bento_martelo` — **O cabo gasto**. Compara um martelo novo ao antigo. As escolhas reconhecem a familiaridade ou propõem uma experiência sem descartar o velho. | `bento_assinatura` — **Uma marca pequena**. Mostra a assinatura num reparo. O jogador reconhece a autoria ou compartilha vontade semelhante. |
| **Iara — verão 4** | Pescadora seca e bem-humorada, atenta ao lago também quando não trabalha. | `iara_vazia` — **A linha recolhida**. Está observando sem pescar. O jogador pergunta o que ela viu ou compartilha a quietude. | `iara_registro` — **Um bom dia sem recorde**. O caderno deixa de registrar só capturas. As respostas brincam com uma boa visita ou deixam Iara descrevê-la. |
| **Nilo — primavera 8** | Comerciante que organiza inseguranças em tabelas, sobrinho de Célia. | `nilo_coluna` — **A coluna sem preço**. Guarda uma variedade pouco vendida. O jogador propõe registrar seu valor afetivo ou pergunta do gosto pessoal. | `nilo_falha` — **O vendedor e o canteiro**. Confessa que esqueceu a própria rega. Pode dividir erros com o jogador ou incorporar a experiência ao conselho. |
| **Dora — outono 6** | Cozinheira calorosa, mãe de Téo, controladora da própria cozinha sem ser dona das receitas alheias. | `dora_medida` — **Uma pitada de quem?**. Tenta tornar reproduzível a receita da mãe. Pode comparar medidas ou preservar a história numa página ao lado. | `dora_convidada` — **A cozinheira à mesa**. Percebe que criticou antes de provar a comida de Joana. O jogador pergunta pelo sabor ou devolve o conselho que Dora oferece aos convidados. |
| **Amélia — inverno 5** | Arquivista precisa, aceita incerteza e pede licença antes de preservar lembranças pessoais. | `amelia_duas` — **Duas datas**. Dois relatos discordam sobre um banco. As opções preservam as versões ou propõem examinar o próprio objeto. | `amelia_licenca` — **Uma página com licença**. Pede uma memória de infância. Autorizar o relato do computador e preferir só conversar recebem acolhimento equivalente. |
| **Lia — primavera 5** | Naturalista observadora, prima de Caio e professora de Téo; aprende a ouvir antes de corrigir. | `lia_chapeu` — **O besouro de chapéu**. Um nome infantil revela observação legítima. O jogador preserva o apelido ou pede um novo desenho explicativo. | `lia_visita` — **Caderno de visitas**. Abre espaço para tentativas imperfeitas. A contribuição pode ser desenho ou descrição do movimento. |
| **Téo — verão 2** | Criança imaginativa, curiosidade segura, humor de relatórios e expedições pequenas. | `teo_rastro` — **Caso da pegada redonda**. Uma marca misteriosa era um balde; ele chamou Lia. O jogador valoriza a descoberta ou a escolha de buscar companhia. | `teo_chefe` — **Chefe da expedição curta**. Planeja uma caminhada com a mãe e teme não saber tudo. Aprende que pode perguntar e mudar o plano. |
| **Otávio — inverno 2** | Mineiro experiente, responsável pelo elevador, carrega lembranças de um acidente sem descrição gráfica. | `otavio_chamada` — **O nome de quem volta**. Sua segunda chamada serve para se acalmar. O jogador fica junto ou sugere dividir a conferência. | `otavio_mapa` — **A folha dobrada**. Mostra um registro difícil de um desabamento. Ler no seu ritmo ou fechar por hoje são respostas respeitadas. |
| **Mara — outono 9** | Lapidadora sensorial, curiosidade por luz e som, insegura ao exibir escolhas pessoais. | `mara_fissura` — **A nota fora do desenho**. Uma rachadura altera o som planejado. O jogador sugere ouvi-la em conjunto ou registrar antes de modificar. | `mara_mostra` — **A peça torta**. Quer expor uma peça que quase descartou. Pode explicar seu gosto ou deixar espaço à interpretação alheia. |
| **Rui — verão 9** | Transportador de humor concreto, amigo de Davi, encontra afeto na logística cotidiana. | `rui_roda` — **O ruído da roda**. Acostumou-se ao barulho e às visitas de reparo. Pode aceitar o silêncio ou admitir que visita o amigo por companhia. | `rui_carga` — **A carga que não pesa**. Entregar um banco devolveu a alguém uma tarde à sombra. O jogador identifica esse valor ou o convida a parar também. |
| **Nara — verão 6** | Barqueira prática, irmã de Iara, aluna de Gaspar; quer dividir o lago sem supervisionar tudo. | `nara_nos` — **O nó ensinado**. Suas mãos correm mais que a aula. O jogador pede etapas ou explicações do motivo de cada volta. | `nara_margem` — **Do lado da margem**. Iara conduz, mas Nara continua em alerta. Pode imaginar sua folga ou praticar confiança aos poucos. |
| **Gaspar — inverno 9** | Redeiro idoso, contador de histórias que reconhece os próprios exageros. | `gaspar_versoes` — **O peixe de três tamanhos**. Não lembra o tamanho exato de uma captura. Pode narrar o crescimento da história ou distinguir o que sabe com certeza. | `gaspar_remendo` — **Quatro fios diferentes**. Cada remendo guarda uma pessoa. O jogador aprecia as diferenças ou propõe continuar ensinando sem apagar as marcas. |
| **Sora — inverno 12** | Observadora das luzes, rigor e curiosidade sem uma solução definitiva para o mistério. | `sora_nuvem` — **A noite sem luzes**. Uma observação sem fenômeno parece vazia. O jogador reconhece o registro ou pergunta pelo cuidado com a observadora. | `sora_margem` — **Hipótese a lápis**. Admite que pode abandonar uma explicação. O jogador pode ouvir as evidências ou simplesmente olhar o lago com ela. |
| **Ema — primavera 11** | Cuidadora da casa do brejo, amiga de Joana; Lume recebe cuidados mesmo antes da adoção. | `ema_cauda` — **O cumprimento da cauda**. A visita ao pet também oferece companhia a Ema. As respostas notam isso ou perguntam pelo momento favorito. | `ema_sacola` — **Uma visita de mãos livres**. Sai sem ferramentas e tenta não transformar passeio em serviço. O jogador já veio vê-la ou admite que também está aprendendo. |
| **Davi — outono 4** | Carpinteiro atento a medidas e consequências, amigo de Rui, respeita as observações de Rony. | `davi_medida` — **A medida de um girino**. Revê a passagem da água sob uma ponte. O jogador pede a explicação ou ouve como Rony recebeu o novo desenho. | `davi_banco` — **O banco sem destino**. Planeja um recuo para parar sem bloquear o caminho. O jogador pensa na paisagem sonora ou na conversa a dois. |
| **Rony — primavera 14** | Guardião gentil, teatral e corajoso, cujo humor não elimina a vulnerabilidade. | `rony_capa` — **O inimigo da capa**. Um galho o prendeu e Davi ajudou. Pode reconhecer o valor dos reforços ou rever o tamanho da capa. | `rony_folga` — **Juramento de descanso**. Reduz um juramento a pedir ajuda. O jogador oferece apoio ou firma um acordo recíproco. |
| **Joana — outono 12** | Cuidadora comunitária pragmática, bem-humorada, aprende a receber sem refazer tudo. | `joana_xicara` — **A xícara esquecida**. Trabalhou durante a própria pausa. O jogador devolve seu conselho ou aceita fiscalizar o descanso junto dela. | `joana_turno` — **O turno de receber**. Quase desfaz a pilha de panos de Ema. Pode reconhecer o resultado ou falar do esforço de confiar. |
| **Flora — primavera 1** | Viveirista paciente, observação acima da planilha sem rejeitar técnicas ou registros. | `flora_bandeja` — **A bandeja atrasada**. O broto não obedeceu à etiqueta. Pode revisar a anotação ou explicar como esperar sem abandonar cuidado. | `flora_dividir` — **Sementes com endereço**. Quer distribuir saber além de sementes. As opções abrem espaço a notas de outros solos ou ensinam sinais, não apenas prazos. |
| **Caio — verão 12** | Apicultor tímido, primo de Lia; aprende a ensinar como conversa. | `caio_ensaio` — **Plateia de uma pessoa**. Ensina pela primeira vez fora do apiário. O jogador pode ouvir o ensaio ou sugerir que comece com uma pergunta. | `caio_pergunta` — **A pergunta que faltava**. Téo fez uma pergunta fora do roteiro. Caio pode preparar a próxima conversa ou aceitar companhia com mais confiança. |
| **Sol — outono 14** | Cartógrafa inquieta, habituada a viajar com Baltazar, aprende a registrar também paradas. | `sol_branco` — **Uma dobra em branco**. Resiste a completar uma área não observada. As escolhas tornam o limite explícito ou questionam sua obrigação de conhecer tudo. | `sol_parada` — **Um ponto sem seta**. Desenha lugares de permanência. O jogador pede seu ponto favorito ou sugere incluir uma conversa. |
| **Inês — inverno 7** | Coletora mais velha, poucas palavras concretas; não transforma saber em enigma. | `ines_cesta` — **O fundo da cesta**. Deixa espaço na cesta porque já colheu o necessário. O jogador pergunta pelo limite ou aprende a observar sem colher. | `ines_escuta` — **O que ficou em pé**. Tenta transmitir experiência por escrito. Pode contar um erro ou experimentar explicar antes de registrar. |
| **Clóvis — inverno 14** | Mediador gentil e literal; aprende preferências, consentimento e companhia sem utilidade obrigatória. | `clovis_data` — **Uma data escolhida**. Não conhece a data de fabricação e escolhe quando comemorar. O jogador valida a escolha ou pergunta pelo encontro desejado. | `clovis_pedido` — **Sem uma tarefa**. Descarta um registro pessoal feito sem permissão. Pede companhia e recebe afeto sem ganhar uma nova ordem. |
| **Baltazar — verão 14** | Carteiro itinerante, amigo de Gaspar e Sol; privacidade e pertencimento sem abandonar a estrada. | `baltazar_envelope` — **O envelope sem número**. Um endereço impreciso não autoriza abrir uma carta. As respostas procuram o remetente ou ajuda com a descrição externa. | `baltazar_volta` — **Endereço para responder**. Passa a escrever Lunavale como endereço de volta. O jogador fala de esperá-lo ou pede a história da viagem. |

## Preferências executáveis

Os termos abaixo correspondem aos IDs reais: “engrenagem” = `gear`, “cristal” = `crystal`, “relíquia” = `relic`, “ensopado” = `stew`, “sopa de cenoura” = `carrot_soup`, “peixe com milho” = `grilled_fish`. As sementes usam os IDs `seed` para nabo e `seed_<cultura>` para as demais.

| Pessoa | Ama | Gosta | Não gosta |
|---|---|---|---|
| Célia | Flor, abóbora | Nabo, sopa de cenoura, semente de nabo | Ferro, engrenagem |
| Bento | Ferro, sopa de cenoura | Cobre, engrenagem, omelete | Peixe, borboleta |
| Iara | Peixe com milho, erva | Peixe, fibra, baga lunar | Cobre, ferro |
| Nilo | Nabo, semente de baga lunar | Semente de cenoura, abóbora, milho | Peixe, pedra |
| Dora | Erva, peixe | Ovo, tomate, leite | Engrenagem, cobre |
| Amélia | Relíquia, erva | Flor, baga lunar, sopa de cenoura | Peixe, leite |
| Lia | Borboleta, flor | Vaga-lume, semente de tomate, erva | Peixe, engrenagem |
| Téo | Baga lunar, madeira | Borboleta, milho, omelete | Ferro, erva |
| Otávio | Ensopado, pedra | Madeira, ferro, peixe com milho | Flor, borboleta |
| Mara | Cristal, baga lunar | Pedra, relíquia, flor | Peixe, ferro |
| Rui | Madeira, peixe com milho | Fibra, milho, cenoura | Baga lunar, leite |
| Nara | Fibra, sopa de cenoura | Peixe com milho, erva, flor | Pedra, ferro |
| Gaspar | Fibra, erva | Peixe, sopa de cenoura, madeira | Engrenagem, ferro |
| Sora | Cristal, vaga-lume | Baga lunar, relíquia, omelete | Peixe, peixe com milho |
| Ema | Sopa de cenoura, fibra | Madeira, flor, abóbora | Cobre, ferro |
| Davi | Madeira, omelete | Fibra, cobre, cenoura | Flor, peixe |
| Rony | Ensopado, flor | Sopa de cenoura, fibra, abóbora | Engrenagem, cobre |
| Joana | Erva, sopa de cenoura | Ensopado, cenoura, flor | Engrenagem, relíquia |
| Flora | Semente de baga lunar, semente de abóbora | Semente de cenoura, flor, tomate | Engrenagem, ferro |
| Caio | Flor, baga lunar | Vaga-lume, milho, semente de tomate | Peixe, peixe com milho |
| Sol | Erva, baga lunar | Fibra, cenoura, omelete | Ferro, pedra |
| Inês | Erva, fibra | Semente de cenoura, cenoura, sopa de cenoura | Flor, cristal |
| Clóvis | Engrenagem, flor | Fibra, cristal, madeira | Peixe, leite |
| Baltazar | Omelete, cenoura | Fibra, baga lunar, semente de nabo | Pedra, ferro |

Preferências descrevem a pessoa, não só seu ofício: a lapidadora aprecia bagas pela cor, o ferreiro gosta de sopa, o carteiro fica contente quando é o destinatário, e o robô aprecia flores. Uma mesma flor pode agradar a Flora e desagradar a Inês, que prefere observá-la no habitat. Insetos são tratados como observação; as conversas não introduzem morte, soltura automática ou recompensas que o sistema não executa.

## API e limites de responsabilidade

| Método estático | Resultado |
|---|---|
| `ids() -> Array[String]` | Os 24 IDs de Content, em ordem estável. Array independente a cada chamada. |
| `profile(npc_id) -> Dictionary` | ID, estação/dia, três listas tipadas de itens e quatro reações. Cópia profunda; desconhecido retorna `{}`. |
| `gift_grade(npc_id, item_id) -> String` | `love`, `like`, `neutral` ou `dislike`; ID/item desconhecido retorna `neutral`. Não consome nem concede nada. |
| `events(npc_id) -> Array` | Duas cenas ordenadas por amizade 40/80, cada uma com ID, título, falas e escolhas. Cópia profunda; desconhecido retorna `[]`. |

Este módulo não referencia Game, não abre arquivos, não altera amizade e não salva. As cenas não possuem chaves de efeitos, recompensas ou condições adicionais. A interface pode decorar as cópias retornadas sem contaminar a classificação futura de presentes ou o texto persistente do catálogo.

## Validação

Executado em Godot 4.7.2 headless:

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/test_social_catalog.gd
```

**3.425 verificações, zero falhas.** O teste confronta o catálogo com Content, valida itens existentes/não protegidos, listas tipadas/disjuntas, calendário de 14 dias, distribuição de aniversários, ordem e IDs das cenas, escolhas sem efeitos ocultos, limites de comprimento dos textos, 96 reações e 96 encerramentos sem frases repetidas. Também verifica isolamento das cópias retornadas e resultados seguros para IDs desconhecidos. O autoload recebe caminho de save descartável, e o teste confirma que nenhuma gravação ocorreu.

O teste de dados não prova qualidade literária nem enquadramento de interface. A revisão editorial verificou as vozes, vínculos e limites narrativos acima. A integração de estado é validada separadamente por `tests/test_social_state.gd`; a revisão visual das caixas de escolha pertence à UI.
