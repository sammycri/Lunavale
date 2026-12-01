# Cobre 03b — piloto físico restrito de 21/10/2026

**Parecer favorável à viabilidade física do perfil candidato 03b neste cenário.** World bloqueia a base inferior, permite circular atrás da silhueta superior, respeita LOS, resolve três aproximações reais e libera a passagem ao esgotar o minério. A ordenação visual atrás/à frente é observável. Não há publicação do perfil, aprovação da picareta legada ou conclusão do kit.

Fonte: `assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png`, SHA `5bda28939ac24df4e23cefab0d03e39a2527521a5c18211a7de4f4f1ce74505c`. Geometria: `candidate_geometry.json`, revisão `copper_product_autoral_03b_20261021`, pivô `(20,33)`, densidade 47/56 e plano de trabalho de 12 pixels. Alpha valida ocupação; altura continua sendo uma decisão de autoria explícita.

## Execução e resultado

`contact.gd` instala uma cópia completa dos quatro perfis em memória antes de criar Main/World, substituindo somente copper pela candidata. Stone/iron/crystal conservam os arquivos e revisões normais aprovados; não há clones nem fallback legado. `main.mineral_profile_fixture=true` declara a instalação e não é confundido com uma inicialização normal sem injeção. A candidata continua com `review_status=candidate` e `art_approved=false`.

- Headless final: **1.373 verificações**, zero falhas — `headless_attempt03.log` e `headless_result.json`.
- Gráfico: **1.647 verificações**, zero falhas, 814 eventos de input, 1.317 atualizações — `capture_attempt01.log` e `result.json`.
- Um cenário a **144 Hz simulados**, amostrado em 274 quadros/30 fps e 11 stills. Não é uma medição de performance a 144 fps. Os números de verificações incluem checagens de ocupação após cada update, não milhares de cenários diferentes.

[Filme](review.mp4), 960×540. [Percurso físico em tamanho nativo](physical_route_1x.png). Os stills completos estão em `stills/`; os PNGs temporais brutos permanecem localmente em `frames/`, ignorados pelo Git. Todos os 274 quadros registraram foco ativo. Cadência observada: quatro ou cinco updates de 144 Hz por amostra, sem quadros pontuais inseridos no filme.

O cenário usa o World de farm com uma arena limpa explicitamente configurada e textura/tint atuais do chão da mina 1. A interface ainda identifica a Fazenda; não se afirma estar num piso gerado nem numa campanha. Recurso único declarado: ID `qa03b:single_copper`, posição `(800,700)`, HP inicial 3. O único spawn de calibração é `(720,25;720,25)`, após título/prólogo por teclado. Daí até o fim, o ator chega a cada ponto por input e colisão: não há atribuição de posição ou facing para encaixar contato.

## Base, passagem e contato

O input mantido contra a base parou em `(780,8489;696,3727)` e não cruzou o sólido. A passagem atrás, derivada da borda da base e da metade inferior do corpo `(9,5)`, chegou legalmente a `(800,2319;686,434)`. A frente chegou a `(800,3098;713,9334)`. A silhueta inteira não virou collider.

Três aproximações de contato foram planejadas a partir da face, percorridas e revalidadas na origem real antes de usar Espaço:

| Lado do ator / direção real | Origem alcançada | Resultado |
| --- | --- | --- |
| Norte / baixo | `(799,3597;672,3621)` | HP 3→2, sem loot antecipado |
| Oeste / direita, com obstáculo | `(774,4545;697,2673)` | HP 2→2, sem cobrança, loot ou XP |
| Mesmo oeste, obstáculo retirado | mesma origem real | HP 2→1, um contato |
| Sul / cima | `(799,7539;722,1891)` | HP 1→0, um cobre e 8 XP |

O obstáculo fino é um adversário explícito inserido entre ator e face, sem sobrepor o corpo. A geometria de contato continua válida; World recusa a LOS. O gesto livre ainda começa e termina normalmente. Após retirar a obstrução, o mesmo ponto físico volta a ser válido. Não se move o ator para contornar a recusa.

Nenhum HP ou item muda antes do contato. Cada contato válido cobra 4 de energia uma única vez, e o marcador lógico fica dentro da face de trabalho. Recuperação não duplica dano, custo ou recompensa. A depleção incrementa a revisão de navegação, torna a base caminhável e permite atravessá-la por input até `(799,5261;696,3397)`.

A energia não é reposta nem tem `action_rest` alterado durante o percurso final. Antes de comparar cada cobrança, o teste aguarda updates reais até a regeneração normal atingir `max_energy`. As duas esperas necessárias foram aproximadamente **0,667 s** e **0,660 s**, registradas em `natural_energy_wait`. Os quatro contatos observados foram 100→96, 100→100 bloqueado, 100→96 e 100→96. Isso isola a leitura da cobrança pelo teto natural, preservando a regra do jogo.

O item/XP são a **transação imediata legada no inventário**, não drops no chão da E2. Não foram executados os 12 pisos, a matriz integrada de oito direções, sobrevivência ou outras variantes de minério.

## Oclusão e limite da arte

Os screenshots efetivamente renderizados mostram oclusão com sobreposição real:

- Atrás: os **47 pixels opacos** em que corpo e minério se sobrepõem mostram as cores do minério; zero mostram a camada do corpo ou outra cor.
- À frente: os **358 pixels opacos** correspondentes mostram as cores do herói; zero mostram o minério ou outra cor.

São comparações de cores diferentes entre as duas camadas opacas, usando a escala e os retângulos registrados no Main, nearest e os screenshots sem alterações. Os arquivos originais permanecem intactos. A referência do corpo usada nessa comparação foi lida **depois da captura** e está separada em `review_reference_pngs/`; não se afirma que esses dois PNGs fizeram parte dos 31 hashes iniciais. Catálogos e transformações constam do conjunto acompanhado, e os pixels efetivamente observados coincidem integralmente nesses cruzamentos.

Isso confirma a ordenação deste cenário e a separação entre base física e parte visível. A picareta mostrada é a animação legada: o teste comprova o contato lógico, não a distância da sua ponta desenhada ao Q, mãos, rigidez ou oclusão de uma futura animação autoral. O encaixe visual da ferramenta tem gate próprio. Outros materiais conservaram seus perfis normais, mas não foram renderizados/testados como variantes neste cenário.

## Fontes, auditoria e tentativas

Os **31 arquivos acompanhados** têm hashes iguais antes/depois nas duas rodadas finais e foram copiados byte a byte para `source_snapshot/`. Incluem fonte/metadata candidatas, quatro fontes/metadata normais, Main, World, ResourceGeometry, WorkIntent, Game, câmera, catálogos, helper de abordagem, driver, encerramento e harness. Main permanece `6044c3ee295e119725aa5fa4876489f2edf8a974765e27a83da21f8f19149def`; `project.godot` do usuário permanece `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. Nenhum teste normal ou runner foi alterado. Não se declara estabilidade da árvore inteira durante os trabalhos paralelos.

Headless e GPU têm os mesmos estados físicos, posições, HP, energia, inventário e XP nos 11 stills/observações correspondentes. Cena/áudio liberados; save isolado removido sem acessar o progresso pessoal. O conjunto normal é restaurado apenas dentro do processo de teste antes de ele encerrar.

`audit_evidence.py` confere snapshots, observações, PNGs, cadência, foco, filme e cores de oclusão. `audit.json` contém as medidas e o SHA do filme. `index.json` é o índice da conclusão, incluindo os PNGs brutos retidos localmente; não é um baseline global inventado.

Tentativas preservadas:

1. `headless_attempt01.log`, `attempt01_contact.gd`, `attempt01_headless_result.json`: três expectativas de energia falharam porque a regeneração passiva ocorreu durante os gestos posteriores. HP, LOS e recompensa passaram. Foi um diagnóstico da referência de custo, não uma falha demonstrada de cobrança.
2. `headless_attempt02.log`, `attempt02_contact.gd`, `attempt02_headless_result.json`: 1.178 verificações com regeneração pausada por fixture transacional. Passou nesse escopo intermediário; ficou fora do aceite final de input normal. A coordenação pediu a espera natural, implementada na rodada 03.
3. `audit_attempt01_invalid.json`: um verificador auxiliar por substring confundiu `main.hero==origin` com atribuição. Corrigido para excluir igualdade; não houve alteração da captura ou do jogo.

Não houve geração de arte, gasto, exportação, modificação de catálogo normal ou publicação da candidata por esta frente. O aceite físico é restrito à cobertura descrita; acabamento artístico do kit, ferramentas, desgaste/quebra e drops continuam próprios.
