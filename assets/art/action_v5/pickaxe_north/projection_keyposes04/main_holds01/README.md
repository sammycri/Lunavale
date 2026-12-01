# Holds N A/B/C — aceitos no escopo estático

O Main real compôs as três fontes finais em47 px, com ferramentas literais separadas e ordem de mundo nativa. A coordenação aceitou este gate em `coordination_review.md`. **Não é aceite do gesto ou ciclo.** C ainda pode parecer ferramenta no ombro; a ponte média→curta permanece sem demonstração.

![Holds N no Main, pixels nativos](evidence/gpu01/ABC_clean_Main47_1x.png)

[Clean4×](evidence/gpu01/ABC_clean_Main47_4x.png), [três contextos1×](evidence/gpu01/ABC_Main_1x.png), [contextos4×](evidence/gpu01/ABC_Main_4x.png), [filme de holds](evidence/gpu01/review.mp4) e [auditoria](evidence/gpu01/audit.json).

## Prova e protocolo

- Headless:1.500 verificações,345 fontes estáveis, zero falhas/avisos.
- GPU:2.116 verificações,135 quadros960×540,345 fontes/snapshots exatos, zero falhas/avisos.
- Nove holds de15 quadros: A/B/C em vazio, minério à frente e minério atrás. Cada repetição de um mesmo hold é pixel-idêntica.
- Filme30 fps,4,5 s; SHA256 `fbe23b21285666b67d93a8244029057b442d46b448c66e7239631c55d725b382`.
- Erro estático de grip do Renderer: primária A1,110/B0,784/C0,465worldpx; secundária B1,125/C0,493, dentro da tolerância existente de 2. A esquerda é livre e não foi certificada como grip.

`probe_main.gd` herda `_draw` e a fila completos do Main. Só `motion_snapshot` fornece seletores estáticos declarados0/⅓/⅔; eles **não são um cronograma ou fases físicas novas**. `fixture.json` existe apenas na memória do processo e é restaurada ao encerrar. O dataset tem `rigid_trajectory=""`, sem bind de MiningPose ou stroke.

Os braços completos ficam atrás do core como nas fontes; a ferramenta inteira fica atrás deles, sem partição forçada para aparecer sobre torso/cabelo. Os três contextos usam o minério nativo carregado pelo catálogo normal. A declaração sintética de contexto só exercita a fila existente; não houve hit, ação pendente, gasto de energia, recompensa, dano ou movimento. Todos os comandos N ficaram no plano do ator, sem promoção artificial de partes acima do minério.

As12 fontes candidatas carregaram como Texture2D por importação nativa, sem cache PNG injetado. Os imports já estavam disponíveis após a frente C2; **não foi necessário editor/import**. O registro (0,2) foi aplicado uma vez pelo Renderer, com pivô32,60 e canvas64×64. Os callbacks herdados registraram136 chamadas de desenho sem fallback e145 passagens pelo ordenamento.

Main iniciou por `new_game()` em slot temporário isolado e uma posição de calibração fracionária explícita. O mapa foi esvaziado para a bancada; o chão quadriculado atual é contexto de inspeção, não cenário aprovado ou prova de exploração/dungeon/título. Não houve input real, abordagem natural, mudança de mapa ou teste de descoberta nesta prova.

## Fontes e limites

O dataset usa somente as três poses finais `../layered_keyposes01/*/revision01`. A carga usa longa, B usa média como estudo inerte e C usa curta literal. `prepare_fixture.py` não autoriza intercâmbio dessas geometrias numa janela física. `contact_native` é referência obrigatória canônica da API; a aresta visual de cada hold não é apresentada como acerto ou alcance ativo.

`result.json` preserva hashes antes/depois; `source_snapshot/` contém os345 arquivos observados, incluindo fonte/metadata de importação das candidatas. `audit.json` compara os snapshots e os bytes atuais. Captura e metadados observados estão congelados; a decisão de coordenação foi acrescentada separadamente.

Sem nova arte, geração incluída/paga, perfil físico, API, curva, ciclo ou manifest normal. Custo desta etapa:0incluídas/US$0. Projeto do usuário preservado SHA256 `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`. Nenhuma exportação foi feita.
