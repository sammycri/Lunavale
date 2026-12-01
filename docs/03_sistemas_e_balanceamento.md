# Lunavale — Sistemas e balanceamento

Documento de design, v1. O texto de história é a referência narrativa; os números abaixo são hipóteses iniciais para playtest, não promessas de conteúdo já implementado. A matriz de entrega em `04_arquitetura_e_producao.md` separa ambição e versão executável.

## Experiência central

Alternar cuidado e descoberta: preparar uma refeição com o que se cultivou, ajudar alguém na vila, sair para uma exploração com objetivo claro e voltar trazendo uma mudança concreta para a casa ou uma nova compreensão da região. A história progride por escolhas de cuidado, nunca por massacrar a Raiz-Mãe. Combate é em tempo real, legível, com recuperação generosa. A inspiração de Chrono Trigger é o grupo carismático, as revelações ambientais e os lugares memoráveis; não viagem no tempo obrigatória nem combate por turnos.

Uma sessão de 20–30 minutos comporta um ciclo fazenda → vínculo → exploração → retorno. O primeiro objetivo deve aparecer em 30 segundos; a primeira colheita, o primeiro peixe e o encontro com Rony devem ocorrer na primeira sessão. A campanha compacta visa uma jornada completa de algumas horas; a produção expandida visa 20–30 horas antes do pós-jogo. São metas a medir com jogadores.

## Relógio, energia, fome e recuperação

Dia expandido: 06h–24h em 16 minutos reais; pausar tempo em menus, diálogos e minigames solo. Relógio de simulação separado do FPS. Chuva irriga; não cancela acesso a conteúdo obrigatório. A versão compacta pode usar dias avançados ao dormir para acelerar verificações de ciclo.

Energia base 100; mineração custa 4, machado 3, enxada 2, ataque 3 e corrida sustentada 1/s. Regenera 6/s após 1,2 s sem ações custosas. Nunca exigir energia para caminhar, conversar, sair da mina, colher ou abrir inventário. Sem energia, ações custosas aguardam regeneração com feedback claro; não consomem recursos.

Saciedade 100, queda desejada de 4 por hora de jogo. Abaixo de 20: dano ×0,85 e regeneração ×0,6. Não há morte por fome, velocidade de deslocamento perdida ou destruição de plantas por abandono. Comida simples acessível por coleta. Desmaio retorna para casa com vida e energia restauradas; perda máxima proposta de 10% das moedas, limitada a 100, sem perda de itens de missão ou equipamento.

Modo acolhedor: dano recebido ×0,5, auxílio em pescaria, janelas de esquiva maiores. Normal é o padrão. Ajustável durante o jogo sem invalidar final ou conquistas de história. Pausa, remapeamento, volumes independentes e redução de flashes são requisitos da edição expandida.

## Fazendas e produção

Cada canteiro persiste posição, semente, idade, hidratação e estágio. Plantar consome exatamente uma semente após validar o destino. Água e crescimento são processados uma vez por virada de dia. Colheita concede produto antes de limpar o canteiro; inventário cheio envia para caixa de excedentes, não destrói a recompensa.

| Cultura | Semente | Venda base | Dias | Uso |
|---|---:|---:|---:|---|
| Nabo da serra | 8 | 18 | 2 | Tutorial, sopa, renda segura |
| Cenoura doce | 15 | 36 | 3 | Pet e ensopado |
| Milho dourado | 24 | 56 | 4 | Ração e farinha |
| Erva-lume | 30 | 65 | 4 | Tônico e fibra de Clóvis |
| Flor lunar | 50 | 112 | 6 | Presente e restauração de raízes |
| Abóbora azul | 75 | 175 | 7 | Festival e alimento de expedição |

Estações de 14 dias na produção expandida. Culturas de missão podem ser adquiridas em estufa comunitária após sua descoberta; estação nunca bloqueia campanha por dezenas de dias. Fertilizante básico custa composto e dá +10% de chance de colheita extra, sem multiplicação exponencial. Aspersores irrigam cruz de quatro células e depois quadrado de oito; árvores/frutas/animais não são necessários para o tutorial.

Galinhas produzem ovos a cada dia alimentado, cabras leite a cada dois; animal não morre nem desaparece se faltar comida. Afeto afeta qualidade, não existência do produto. Composteira, forno, moinho e bancada convertem excedentes; filas usam dias de jogo, não tempo real offline. Construções mostram custo, espaço ocupado e benefício antes de confirmar.

Casa inicial: cama, cozinha básica, baú e computador. Reforma I: cozinha de duas receitas e decoração restaurada. Reforma II: quarto de hóspedes e viveiro. Casa do Brejo: descanso, cozinha, armazenamento compartilhado e atalho local. Melhorar visualmente os lares registra a cura do protagonista.

## Habilidades

Cinco trilhas, níveis 0–10: cultivo, combate, mineração, pesca e naturalismo. XP total para alcançar nível `n`: `20*n*(n+1)`; nível 10 exige 2.200. Conceder XP pela atividade concluída, jamais por apertar botão, acertar cadáver ou carregar save. Sem multiplicador de XP por velocidade de máquina.

| Trilha | XP exemplo | Benefício por nível | Marco 5 / marco 10 |
|---|---|---|---|
| Cultivo | Colher 8, produzir 4 | +2% chance de produto extra | Aspersor / estufa |
| Combate | Criatura 10–25, chefe 80 | +3% dano | Esquiva melhor / contra-ataque |
| Mineração | Minério 5–12 | +2% eficiência | Veios visíveis / retorno de material |
| Pesca | Captura 12–30 | +2% janela útil | Isca especial / leitura do padrão |
| Naturalismo | Inseto 10–25, espécie nova 30 | +2% alcance de captura | Rede macia / rastros raros |

Chance de colheita extra = mínimo de 40% e bônus de habilidade + fertilizante + comida. Só pode conceder uma unidade adicional por colheita. Dano = dano da arma × (1 + 0,03 × nível de combate) × bônus de refeição, reduzido por defesa com mínimo de 1. São fórmulas propostas; evitar arredondamento repetido no meio do cálculo.

## Equipamentos, combate e monstros

Quatro patamares principais: herdado, cobre, ferro e aurora. Arma, picareta, machado e proteção evoluem separadamente; custos claros e upgrades instantâneos na versão compacta. Não retirar a única ferramenta durante o reparo.

| Patamar | Dano de arma | Poder de ferramenta | Defesa | Receita de referência |
|---|---:|---:|---:|---|
| Herdado | 12 | 1 | 0 | Inicial, reposição gratuita |
| Cobre | 18 | 2 | 3 | 8 cobre + 6 madeira + 80 moedas |
| Ferro | 27 | 3 | 6 | 10 ferro + 4 cobre + 200 moedas |
| Aurora | 40 | 4 | 10 | 12 cristal + 8 ferro + 400 moedas |

Ataque direcional em arco, wind-up de 0,08 s, ativo 0,12 s, recuperação 0,22 s. Cada inimigo recebe no máximo um dano por golpe. Esquiva de 0,18 s, recarga 0,8 s, invulnerabilidade curta; efeitos visuais não escondem telégrafo. Contato não causa dano a cada frame: janela de invulnerabilidade de 0,7 s. Encontro normal busca 2–5 golpes e grupo máximo de quatro ameaças ativas perto do jogador.

Slime: aproximação lenta, salto anunciado. Morcego: alterna aproximação e recuo, pouco HP. Máquina: tiro anunciado, vulnerável após disparo. Guardião: alterna perseguição, pulso de área marcado no chão e exaustão. Versão expandida acrescenta fungo, aranha, lama viva, armadura e memória cristalina com padrões próprios; trocar cor e HP não conta como inimigo novo.

Chefes dos pisos 4, 8 e 12 representam vigias desorientados. Derrotar significa desativar a corrupção, sem gore. Piso 4 ensina distância; piso 8 alterna área e abertura; piso 12 exige estabilizar vínculos narrativos após o confronto. Chefes não dependem de consumível finito ou item aleatório. Saída de emergência sempre disponível.

## Mina da Aurora e Abismo das Memórias

Campanha compacta com 12 andares em três faixas. Pisos 1–4 têm cobre, 5–8 têm ferro e cristais iniciais, 9–12 concentram cristal. O elevador registra os pisos 4, 8 e 12 assim que são alcançados. Os guardiões ainda bloqueiam a descida até serem vencidos. Arte progride de terra úmida e madeira para pedra ancestral, raízes e máquinas azuis. Piso 8 revela a câmara de Clóvis; piso 12 abriga o acesso ao Núcleo Azul.

O Abismo das Memórias é a expedição procedural recorrente que abre em Pedra Clara após o epílogo. A dificuldade tem limite e as recompensas crescem de forma moderada. A semente muda quando o jogador confirma uma nova expedição. Salvar, recarregar e dormir preservam os baús e o progresso da descida. Os pisos da campanha têm base determinística com encontros e arenas de história.

Contrato técnico: grid 40×26, `0=parede`, `1=piso`. Geração local com `RandomNumberGenerator`, sem alterar RNG global. Salas ligadas por corredores ortogonais largos; início e escada em células distintas; uma rota entre ambos reservada, livre de conteúdo sólido. Todos os pisos formam um único componente. Minérios, inimigos e baús têm posições exclusivas. Guardião nunca aparece na célula de entrada. IDs estáveis de andar e célula permitem persistir remoções.

Escada de chefe é fisicamente alcançável; a regra de progressão exige o guardião pacificado. Deve apresentar motivo, vida restante/objetivo e retorno seguro. O gerador retorna dados, nunca inicia combate nem altera missão. Minérios extras não substituem recompensas fixas necessárias à campanha. Cada patamar oferece recurso garantido para o próximo, com loja/reciclagem como recuperação adicional.

Na prévia E3, ardósia cobre os pisos 1–4, alvenaria ocupa 5–8 e rocha com raízes e conduítes cobre 9–12. As quedas de ardósia marcam um círculo e causam 7 de dano após 1,05 s. As descargas marcam uma faixa estreita e causam 10 após 0,90 s. Os pulsos desenham um losango crescente e drenam até 18 de energia após 1,25 s. Os valores de dano são anteriores à proteção de equipamento. O jogador pode sair da marca durante o aviso. Cada perigo exige sair da área e aguardar antes de disparar novamente. O local é determinado pela expedição, com um entorno de 3 × 3 células livre do elenco original, das escadas, das arenas e dos mecanismos de história.

Os veios 1×1 têm aparência própria na Aurora, sofrem desgaste visível e deixam o saque no chão. No piso 8 uma expedição com a picareta inicial fornece ferro para a engrenagem e o reparo de Clóvis. O percurso de prova recolhe sete ferros e seis cristais, usa os componentes na bancada e deixa dois cristais disponíveis para o santuário.

## Pesca

Pesca de boia no próprio mapa: lançar, observar uma a três beliscadas leves e pressionar novamente a ferramenta quando a boia afundar completamente. A janela de reação é de 0,8 a 1,4 segundo; habilidade aumenta a janela e raridade pode reduzi-la dentro desses limites. Beliscadas nunca escondem a boia. Segurar desde o arremesso não captura. Recolher cedo assusta o peixe; tarde deixa escapar; cancelar devolve controle. Cada arremesso chega a uma mordida em menos de dez segundos. Não há barra móvel nem perseguição de marcador.

Espécies têm horário, habitat e raridade. Os oito peixes atuais são filtrados por esses dados e registrados no caderno. Iscas, espécies de caverna e padrões comportamentais próprios continuam como expansão futura. Peixe genérico pode ser comprado, portanto nenhuma espécie rara ou minigame bloqueia a campanha.

Um modo auxílio futuro deve ampliar o tempo de reação da mordida sem alterar a regra visual. Texto e sinais visuais permitem entender o momento sem depender de áudio. Falha nunca perde vara nem item de história. A coleção preserva a primeira captura mesmo após vender ou consumir o recurso.

## Insetos e coleções

Rede usa um arco visível e captura diretamente por alcance e direção no mundo, sem minigame. Um golpe errado apenas termina a animação. Oito espécies usam habitat, horário e clima na disponibilidade. Alertas, fugas temporárias e comportamentos próprios por espécie continuam como expansão futura; nenhuma falha provoca extinção de uma espécie.

Álbum mostra silhueta, bioma, horário e dica, evitando listas opacas. Primeira captura concede registro permanente; repetições geram moeda, presente ou devolução simbólica à natureza. Doar desbloqueia decoração e informação de ecossistema, não bônus obrigatório de dano. Completar coleções é pós-jogo opcional; a campanha ensina pelo menos uma captura e uma pescaria.

## Economia, crafting e relações

Uma moeda, preços previsíveis e sem dívida. Sementes vendidas por preço inferior ao de compra. Crafting valida todos os ingredientes e capacidade do destino antes de descontar; uma transação concede o resultado ou não muda nada. Venda exige seleção clara e impede itens de missão, vara, rede e últimas ferramentas. Comprar em quantidade recalcula máximo a partir de saldo e estoque em uma única operação.

Receitas iniciais: sopa (2 nabo → 30 saciedade, cura 20), refeição de peixe (peixe + erva → 45 saciedade, +10% dano temporário), tônico (2 ervas → energia 50), barra de cobre (3 cobre → 1 barra), reparo de circuito (ferro + cristal + fibra). Receitas de história concedidas antes de pedir produção. Efeitos de comida substituem o anterior da mesma categoria; não acumulam infinitamente.

Relação de 0–100 por NPC, com conversas, tarefas e presentes. Conversa +2 uma vez por dia, tarefa +10, presente +3/6 conforme gosto. Queda de amizade desativada no núcleo. Diálogos escolhem prioridade história → evento → tarefa → rotina; nenhuma fala obrigatória se perde porque o jogador deu um presente. Romance só entre adultos disponíveis, opcional e com consentimento explícito do jogador; não integra requisito de final.

Rony oferece orientação e atalhos; Clóvis lê inscrições e transforma conhecimento em mecanismos úteis; pet aponta colecionáveis e conforta. Companheiros não devem bloquear corredor, consumir recursos obrigatórios ou roubar golpe final/XP. NPCs têm posições de encontro previsíveis; rotina não pode tornar um interlocutor obrigatório inacessível.

## Festivais, calendário e pós-jogo

Quatro festivais projetados: Feira do Retorno (colheitas), Noite das Luzes (pesca e memória), Vigília do Brejo (insetos e Rony), Celebração das Raízes (comunidade e Clóvis). Repetem a cada ano; perder um evento nunca impede a campanha. Competições pontuam execução e diversidade, não gasto obrigatório.

Após os créditos, o jogador recupera o controle na mesma fazenda, mantém os vínculos e as coleções e pode entrar no Abismo das Memórias. A estabilidade da Raiz-Mãe muda diálogos e céu. Os monstros remanescentes habitam zonas ainda em recuperação. O pós-jogo inclui coleção, receita aurora, reforma secundária, vínculos e expedição.

## Invariantes e critérios de diversão

Nenhuma missão principal depende de sorte, horário único, item vendável único, morte de NPC ou escolha irreversível não anunciada. Registro de objetivo descreve ação, região, progresso e próximo interlocutor. Retornar de dungeon sempre é possível. Cada novo sistema aparece primeiro isolado, depois em uma combinação e por fim como opção livre.

Playtests devem medir tempo até primeiro controle/colheita/Rony, intervalos sem objetivo compreensível, causas de derrota, fome percebida como preparo versus punição, uso de cada ferramenta, taxa de falha na pesca e abandono de diálogo. Ajustar números para reduzir esperas vazias e aumentar decisões interessantes; não reduzir tudo a mais HP, mais receitas e mais andares.
