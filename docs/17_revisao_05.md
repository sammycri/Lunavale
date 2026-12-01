# Revisão 0.5 — cultivar e habitar Lunavale

27/09/2026. Projeto Godot em desenvolvimento; nenhuma exportação criada.

## As casas fazem parte do mundo

A casa principal e a Casa das Marés agora são interiores caminháveis. Basta alcançar a porta para entrar ou sair. Cama, cozinha e baú têm funções próprias. O computador da infância saiu do quintal e está dentro da casa, mantendo sua função na campanha.

As duas reformas abrem uma ala leste e um escritório ao norte, sem deslocar os serviços existentes nem a saída. Móveis colidem em suas bases e participam da ordenação por profundidade. Objetos altos ficam parcialmente transparentes quando encobrem o jogador. Lume permanece sobre piso válido dentro das casas. A [planta e os contatos físicos](16_interiores.md) estão documentados separadamente.

Cada casa tem armazenamento próprio, salvo com o progresso. A interface permite guardar e retirar quantidades; itens necessários à história ficam na mochila para evitar perdê-los de vista durante as missões. Os baús não compartilham conteúdo e não têm limite artificial de slots.

## Seis cultivos

| Cultivo | Estação | Dias regados até a primeira colheita | Rebrote |
|---|---|---:|---:|
| Nabo | Todas | 2 | Não |
| Cenoura | Primavera e outono | 3 | Não |
| Tomate | Verão | 4 | 2 dias |
| Milho | Verão e outono | 5 | 3 dias |
| Abóbora | Outono | 5 | Não |
| Baga lunar | Inverno | 4 | 3 dias |

Nilo e Flora vendem as novas sementes. **C** abre seleção e calendário; a mochila também oferece **Selecionar para plantar**. A barra mostra a espécie escolhida e a quantidade disponível. O herói usa a animação existente de enxada e regador para cuidar de qualquer cultura.

Somente noites regadas, por ação do jogador ou chuva, avançam o crescimento dentro da estação apropriada. Fora dela, a planta aguarda em dormência. A colheita já madura continua disponível. Tomate, milho e baga lunar permanecem plantados para produzir novamente; colher não cobra outra semente. A habilidade de cultivo mantém o bônus de rendimento.

Nabos seguem disponíveis em todas as estações. Apenas colher nabos aumenta o contador da missão dos três nabos; as novas culturas não cumprem esse objetivo por engano. As 21 artes de crescimento são sprites próprios, ordenados por altura dos pés para permitir passar à frente ou atrás das folhas.

## Cozinha e inventário

A cozinha oferece quatro pratos, com ingredientes, quantidade disponível, porções e efeitos exibidos antes de preparar:

| Refeição | Ingredientes por porção | Recuperação de vida, energia e saciedade |
|---|---|---:|
| Ensopado do vale | Nabo + erva | 50; vigor por 180 segundos |
| Sopa de cenoura | Cenoura + erva | 35 |
| Peixe com milho | Peixe + milho | 60 |
| Omelete de ervas | Ovo + leite + erva | 45 |

O preparo em lote valida ingredientes e espaço da pilha antes de alterar qualquer quantidade. Cada ingrediente é descontado uma vez pelo total solicitado. As receitas de engrenagem e sementes continuam disponíveis nos seus serviços, totalizando seis receitas. Há 14 alimentos consumíveis.

O inventário passou de 20 para 33 tipos de item com artes. Os 13 novos ícones, 21 fases de plantas e oito móveis têm fonte original, transparência, recortes, prompt e hashes em [farm_v5](../assets/art/farm_v5/README.md). A camada visual consulta os catálogos reais de cultivo e alimentação, sem repetir regras independentes na interface.

## Persistência e compatibilidade

O formato de save passa a v2, preservando o arquivo `user://lunavale_v1.json` e sua cópia de segurança. Saves v1 carregam seus canteiros como nabos, recebem seleção inicial de sementes e dois baús vazios. Itens, dinheiro, relações, missões e posição são preservados. Canteiros antigos maduros continuam colhíveis.

O carregamento valida o arquivo inteiro antes de aplicar campos. Sementes desconhecidas, estados impossíveis de cultivo e conteúdos inválidos de baú são recusados sem alteração parcial. A Casa das Marés exige Lume adotado; um save sem essa condição usa um retorno seguro à fazenda.

Mensagens de falha ao salvar não são substituídas por confirmação de venda ou aviso de falta de materiais. O salvamento manual realiza uma gravação, em vez de gravar novamente ao mostrar a confirmação.

## Verificação da revisão

As 16 suítes de `tools/test.ps1` passaram. Além das regressões de combate, pesca, movimento, mundo e campanha:

- 729 verificações de agricultura, estações, dormência, rebrote, comida, receitas, baús e migração v1→v2.
- 532 verificações dos quatro interiores/planta, pisos conectados, serviços, portas e bases dos móveis.
- 627 verificações do catálogo de itens e ações reais de consumo/venda.
- 126 verificações da interface, agora com os 33 itens e seis alimentos na categoria de comidas preparadas/ingredientes.
- 42 verificações do controlador e menus domésticos: portas por movimento, baú, cozinha, cama, sementes, plantio e recarregamento dentro da casa.
- 31 verificações de inventário/opções, incluindo preservação da mensagem de falha de salvamento.
- Campanha automática: 18/18 capítulos, 1.042 ações, cerca de 20,7 minutos simulados, incluindo visitas reais ao interior. Sem concessão artificial de recursos ou flags para avançar.

Foram revistas 11 capturas da cena principal em GPU e oito pranchas de planta/contato. Um filme de 314 quadros, 30 fps, mostra entrada automática, baú, cozinha e saída automática com colisões e comandos reais. Cada teste usa saves isolados; o progresso do jogador não foi carregado nem sobrescrito.

As evidências locais ficam em `test-results/revisao_05.html`. Testes automatizados comprovam fluxos específicos; não equivalem à certificação visual de todas as plataformas ou a uma avaliação humana de diversão.

## O que ainda falta na produção maior

Os outros edifícios continuam com serviços por painel. Há móveis fixos, sem decoração livre; rotinas dos moradores continuam locais, e outros 22 NPCs ainda usam quatro direções. Eventos sociais, festivais jogáveis, santuários como dungeons espaciais, profundidade maior de equipamentos e validação em dispositivos permanecem pendentes. A matriz de [conteúdo implementado](07_conteudo_implementado.md) continua separando essas lacunas dos sistemas já jogáveis.
