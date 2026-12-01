# Cobre2×2 take02 — gate independente de integração

29/10/2026. Revisão na raiz original. **Pré-auditoria CPU favorável; aceite runtime e visual aguardam seus próprios registros.** Os36 testemunhos do `static_preflight01.json` conferem a fonte aceita e os contratos matemáticos, sem executar Godot nem modificar fonte/arte. Não alteram o parecer artístico histórico ou o gate normalSave5.

## Contratos que serão confrontados com execução

- A fonte exata é `23d03a8b…b93f`, PNG80×80; a variante pendente é `4f26ffd9…69c5`. O desenho compilado esperado é67×67, reserva lógica64×64, quatro células32×32. Canvas/desenho/reserva não são sinônimos.
- A reserva é centrada em `resource.pos`; o apoio nativo tem centroide40,45. O mesmo retângulo arredondado transforma alpha, suporte, face, sort e impacto. O deslocamento subpixel esperado é explicitamente conservado; não centralizar de novo só o desenho ou a face.
- O apoio não é o contorno de colisão atual: `World.walkable` bloqueia toda a reserva, considerando o corpo do ator. A face elevada10.8875 unidadesworld, o sort40,67 e o impacto40,32 são apresentação. A consulta de célula e o save pertencem à entidade e seu ordinal, não ao ponto de faísca.
- `Main.mining_preview` resolve a célula congelada; para2×2 o feedback projeta seu centro e limita à face. Os quatro pontos precisam permanecer distintos, finitos e sobre a face. Essa conta não prova que a cabeça da picareta os toca visualmente.

## Execução e evidência exigidas

1. Compilar o JSON e bytes reais pelo compilador atual, com console nativo limpo e SHA da fonte do teste, runtime, variante ePNG. Registrar o perfil real, resolução de coordenadas positivas/negativas, reserva/alpha/apoio/face/sort/impacto e estado `pending/nonfixture` preservado. Não mascarar falha com perfil alternativo ou callback sempretrue.
2. O pisoV2 isolado deve vir do gerador/Save5 com capacidade cobre1×1/2×2 e contexto externo completo. Testar a entidade2×2 já gerada; não inserir, mover ou substituir minério, ator ou trajetória para satisfazer contato. Registrar o ambiente isolado e impedir catálogo/geração normal de mudar.
3. No Main, usar entrada real e aproximação por caminho acessível para quatro células, oclusão/sort e gesto. Demonstrar a mesma entidade/ordinal com HP compartilhado, custo por golpe aceito e ausência de transação duplicada. Um bitmap do piso ou chamada direta ao preview não equivale a esse percurso.
4. SalvarHPparcial, reabrir através do fluxoContinue e verificar JSONreal; quebrar, salvar/reabrir e confirmar remoção nas quatro células, nav/liberação coerente e recompensa única. GuardarPNG/variante/pins intactos e restaurar overrides/fixtures globais. Dano forçado por API não prova contato de entrada do Main.
5. A prova visual precisa abrir capturas reais do Main nos instantes anteriores/contato/recolhimento e nas aproximações reivindicadas. Ler ferramenta, face, faísca, ator, apoio e oclusão. Somente um relatório numérico não aprova apresentação, animação ou mina.

## Situação conhecida

A importação nativa `test-results/e1_copper2x2_20261029/import01/record01.json` terminouexit0, sem mensagem de erro/aviso no console examinado. Pins antes/depois de Game/Main/World/project/miningpointer/PNG/variante conferem com a pré-auditoria. Isso prepara importação da textura e não executa os critérios acima.

Não há aprovação para publicação normal, distribuiçãoV2, materiais grandes ainda ausentes, família completa, novas artes de ferramenta ou conclusãoE1 neste documento. Nenhum teste foi adicionado ao inventário80; nenhum motor, serviço de arte, arquivo pessoal ou exportação foi executado pelo revisor.
