# Espada leste — plano executável do ciclo starter

Este incremento começa após o aceite independente das duas poses K1/K2 (`3ac715cd…`). Entrega inicialmente **um ciclo próprio leste/starter de nove chaves, com cinco poses novas**. Ainda não há arte nova, ciclo aprovado, integração, tiers ou publicação. O plano antigo de cinco marcos fica como histórico; este mapa o substitui somente para a autoria visual.

## Mapa a autorar agora

| Índice visual | Início | Fim | Pose/continuidade |
|---|---:|---:|---|
| 0 | 0 ms | 16 ms | Idle E atual, literal; cobra energia nativamente, sem longo hold inicial. |
| 1 | 16 ms | 40 ms | Nova antecipação: punho fecha junto à guarda, ombro carrega e joelhos cedem discretamente. |
| 2 | 40 ms | 80 ms | K1 aprovado literal: punho42,31, pega9,32, ponta22,5. |
| 3 | 80 ms | 120 ms | Novo impulso: torso/quadril ligeiramente recuados, ombro conduz e cotovelo abre rumo ao corte. |
| 4 | 120 ms | 160 ms | K2 aprovado literal: punho45,35, pega8,12, ponta34,30. Evento nativo único. |
| 5 | 160 ms | 215 ms | Novo acompanhamento: torso/quadril passam adiante, braço dissipa o peso, esquerda contrabalança. |
| 6 | 215 ms | 280 ms | Novo freio/recolhimento: cotovelo dobra, lâmina retorna por arco próprio, joelhos recuperam altura. |
| 7 | 280 ms | 330 ms | Nova recuperação próxima do idle: mão/arma junto à silhueta e retorno gradual da roupa/bolsa/apoio. |
| 8 | 330 ms | 340 ms | Idle E atual literal; somente10 ms antes da liberação nativa. |

`key_map01.json` contém fases por trechos e **as duas linhas originais completas**, incluindo layers, recortes, sockets e ferramenta. Os nomes/índices históricos K1/K2 não são renumerados: `visual_index` é um campo distinto. Não aplicar o `authoring_plan01` antigo, que ainda declarava a mão anterior de K1. As três camadas e as duas projeções aceitas permanecem imutáveis nesses anchors.

Criar atuação entre os anchors, sem girar/espelhar o corpo inteiro. O torso neutro dos anchors pode ser atravessado no corte: recua na pose80 e acompanha à frente em160. O braço esquerdo contrabalança, não vira segunda pega. O autor deve julgar a ligação280→330: a arma precisa recolher coerentemente junto à silhueta, sem sumiço instantâneo, fade, escala, lâmina cortada pelo canvas ou bainha inventada. Se faltarem intermediários, acrescentar uma pose original nessa ligação; nove chaves é o primeiro ciclo mínimo, não critério automático de fluidez.

Corpo canônico64×64/P32,60/REG0,0, densidade56 e apresentação47px, cabeça/roupa/bolsa/alça/pés com identidade atual. Preservar contorno e volume da bolsa, evitando bloco plano. Ferramenta rígida separada, cabo curto junto à mão direita e `secondary_active=false`. Reutilizar as duas projeções quando sua perspectiva realmente servir; autorar projeção própria adicional quando necessário. Não esticar/afinar metal, transformar ícone em arma mundial, derivar gestos de mineração ou girar indiscriminadamente as duas imagens para simular corpo. Arte por Workbench manual gratuito, sem jobs pagos; sem edição raster por Pillow.

## Consumidores e contrato preservado

O relógio é **340/120 ms**, bloqueio340 e custo **5 no início**, inclusive no vazio, fora de alcance ou com parede. Energia<5 rejeita; cancelamento não devolve energia. `attack()` captura direção, tier e dano. Não há WorkIntent, alvo ou posição congelados para espada. A fase vem de `ActionDefinitions.body_phase`:120ms→0,5, não120/340. A escolha da pose nunca executa dano.

`_process` consome `sword_pending` antes de resolver uma vez no primeiro tick que cruza120ms. `resolve_sword_hit` avalia os inimigos e a posição atual do herói nesse instante: distância<75, e distância<30 **ou** produto escalar da direção capturada>0,05, e linha de visão. A proximidade<30 também permite atingir atrás; não trocar por setor90° exato. A IA da mina continua movendo inimigos antes do contato. Recuo, dano, recompensas e recibos permanecem nativos. Não colocar alpha, ponta da lâmina, tile agrícola/Q25 ou alvo ajustado como autoridade do acerto.

`motion_snapshot` usa `sword_facing` e tier capturado mesmo se o slot/tier/facing atual mudarem. A troca afeta o gesto seguinte. Pausa congela, mapa/título/morte cancelam sem dano atrasado. O arco dourado atual em `_draw` fica intacto no primeiro piloto, presente no intervalo estrito110..260ms: não adicionar segundo rastro. Se sua sobreposição revelar defeito com o ciclo novo, registrar a evidência antes de propor um hook visual neutro ao Root. Não copiar `_draw` inteiro.

O inventário separado registra hashes/linhas dos consumidores nativos. O Main de origem desta leitura é03559686…, sem edição; futuras alterações legítimas do Root exigem rebase explícito do freeze do piloto. Os testes de contrato/fluxo/combate existentes são antecedentes, não novas provas de autoria. `motion_gallery.gd` injeta timers e não vale como teste de gameplay real.

## Próxima entrega e gates

1. **Autoria do ciclo, agora:** nova pasta `assets/art/action_v6/sword_east_cycle01/`, fixture em `rig_cycle01/fixture_pending01.json`, fontes/receitas próprias e referência aos anchors congelados. Novo leitor puro `scripts/review/sword_east_cycle_source01.gd`, derivado do leitor de stills aceito, e galeria `tests/review_sword_east_cycle01.gd`. Cache forte uma vez; equipamento real separado. Não usar o leitor de rega nem dummy gear de semear. O sampler usa tempo/fase nativos e mantém os bookends; falha explícita de fonte, sem fallback escondido.
2. **Root executa fonte:** sintaxe, headless e GPU da nova galeria. Provar nove poses em três origens fracionárias a47px, limites de cada chave±1µs,120ms/fase0,5, clamp final e sem loop. Abrir ciclo inteiro1× e ampliações literais2×/4×; julgar novas poses e emendas, palma/guarda/rigidez/corpo/bolsa/apoios. Consumir o gate04 para os dois anchors em vez de recapturá-los isoladamente. Aceite de atlas não certifica atuação temporal no Main.
3. **Só após fonte aceita, piloto Main E/starter opt-in:** subclass de apresentação com domínio restrito herói/right/sword/tier capturado0/47px. Fora desse domínio delega ao Main original. Desenha corpo+arma próprios uma vez e retorna para evitar arma legacy duplicada. Não sobrepor/reescrever `attack`, `resolve_sword_hit`, `_process`, Game, mapa, relógio, IA ou custos; nem injetar perfil normal. Fonte selecionada inválida resulta em erro diagnóstico, não retorno silencioso à arte antiga.
4. **Prova focada por input real:** tecla5 seleciona slot4 e entrada real de uso dispara o ataque. Save5 privado e teardown sem tocar save pessoal. Lógica30/60/144; seis contextos: frente24, frente60, atrás45, proximidade atrás24, fora80, frente24 bloqueada por LOS. Oráculo usa posições efetivas imediatamente antes do evento; declarar cenário controlado fora da mina se não houver IA, sem vender isso como combate real de dungeon. Um guarda em mina confirma observação de alvo móvel sem o reposicionar para caber na lâmina. Guarda de multi-inimigos preserva sweep e recompensa/recibo único ao matar; não multiplicar a matriz por todo material nesta etapa.
5. **Lifecycle incremental:** energia insuficiente; repetição durante lock; troca slot/tier e pointer/facing durante ataque; pausa antes/depois120; cancelamento mapa/título antes/depois; inexistência de dano tardio; liberação340 e próximo gesto/andar. Registrar energia no início/evento/final, dano capturado, HP e contagem do evento. Se morte fizer parte da fixture, usar caminho nativo. Não alterar flags diretamente para passar. Consumir testes antigos que não mudaram.
6. **Óptica Main:** readbacks contínuos reais a60Hz simulado do input até340+idle e retorno ao andar, com tick/elapsed/fase/chave nativa. Sem retiming, repetição de poses ou vídeo montado de stills. O primeiro tick de dano pode ser>120ms conforme rate; não falsificar amostra120. Avaliar antecipação já no primeiro passo, aceleração, peso, torso/quadril, rebote, recolhimento e arma única. Registrar separadamente eventuais vãos entre arte e alvo nativo distante, sem esticar a espada nem mudar o raio75 para maquiar.

Somente depois do aceite fonte+Main leste avançam materiais e outras sete vistas. Normal depende da família completa e gates posteriores; nenhum trecho deste plano fecha combate, BL-011 inteiro ou E1. Não há motivo concreto para nova inspeção Stardew nesta etapa: contrato local e anchors próprios aprovados respondem às decisões. Nenhuma arte ou código de referência foi copiado.
