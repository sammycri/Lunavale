# Parecer independente: leitor importado e regressões do dash

20/10/2026. **Nenhum bloqueador identificado nos trechos de código e evidências analisados.** Esta revisão não altera runtime ou testes e não executa uma suíte paralela à rodada de 43 suítes do coordenador.

## Leitor do catálogo

A seleção está dentro de `_mineral_image_result` e depende apenas de `OS.has_feature("template")`, sem argumento de modo ou override em produção. Antes da seleção, os dois caminhos exigem referência lógica PNG válida, SHA256 com formato válido e canvas numérico inteiro, positivo e finito.

No desenvolvimento, o PNG original precisa existir, seu SHA precisa coincidir e sua decodificação precisa ter o canvas declarado. Um import ou recurso já em cache não salva uma fonte ausente, corrompida ou de tamanho incorreto. No template, o helper usa o caminho lógico original com `ResourceLoader`; precisa encontrar `Texture2D` e tamanho idêntico. Não tenta carregar PNG bruto se esse recurso falhar e não calcula um suposto hash equivalente dos bytes CTEX ou da GPU. Nesse ramo o hash da fonte permanece proveniência, sem alegar uma verificação dos pixels do import.

As verificações de aprovação do catálogo/metadata e hash dos JSONs continuam anteriores à publicação do conjunto. Um material inválido faz o agregado devolver nenhuma definição; o leitor não instala perfis por conta própria.

`test_imported_texture_reader.gd` chama os helpers reais. Confere quatro PNGs/imports locais, recusas de hash/canvas/referência, recurso ausente, tipo incorreto, recurso de textura em cache sem fonte original e recusa do mesmo caminho no desenvolvimento. A falha inserida no cache de ferro testa atomicidade sem mutar disco; `reload()` limpa a alteração. A comparação por serialização evita atribuir falsamente mutação a um valor NaN, que continua sendo recusado. A tentativa anterior com comparação incorreta está identificada como falha de harness, não convertida em PASS.

Conferi o relatório final de 60 verificações, `template_feature=false`, hashes antes/depois idênticos e os hashes dos arquivos do índice de `assets/art/kit_v1/evidence/imported_texture_reader/`. A revisão confirmou que os snapshots de catálogo e harness correspondem aos arquivos correntes. Os resultados associados de startup 28 e materiais 814 são evidências do coordenador/arte, sem repetição nesta revisão.

**Não houve teste de executável template, PCK ou exportação.** Chamar o helper importado num editor e manter uma textura em cache exercita as APIs reais, mas não testa remapeamento de pacote, inclusão dos JSONs, pixels após compressão, desempenho ou plataformas finais. A documentação existente apresenta esse limite corretamente.

## Regressões de movimento

As duas novas rotinas de `tests/test_motion.gd` são adequadas ao problema corrigido. `_test_dash_damage_feedback` prova que o dash preserva a janela física de invulnerabilidade sem iniciar cor de dano, um golpe evitado não reduz vida nem cria feedback, um golpe real após a janela cria feedback, a pausa conserva o timer e o feedback expira. O teste restaura a vida após o caso. O menu agora usa a assinatura válida `ui.open("Test pause")`.

`_test_authored_dash_timing` cobre limites exatos e intervalos de antecipação/impulso/recuperação, recusa tabela vazia, tamanho incorreto, inícios duplicados, início diferente de zero, limite final 1 e NaN. Clipes sem tabela explícita preservam o contrato uniforme. A função `phase_index` valida toda a tabela antes de devolver a seleção, e `sample` recusa índice inválido. A captura gráfica do dash E já tem revisão temporal independente em `../e1_dash_review/retake02/`; os testes numéricos não aprovam arte de outras direções.

O console final registra **955 verificações sem falhas ou erros de script**. A primeira execução imprimiu 953 PASS, mas continha `SCRIPT ERROR` por chamada de menu com tipo de argumento incorreto; ela permanece **inválida**, sem aceite parcial ou substituição silenciosa. O runner também recusa esse padrão de erro independentemente do rodapé PASS. A cópia dessa tentativa neste dossiê está explicitamente nomeada `motion_attempt01_invalid.log`.

`index.json` preserva os hashes das fontes revisadas, snapshots, relatórios e consoles. Não foram modificados Main, SemanticRenderer, ProductionKitCatalog, ActorMotionCatalog ou os testes. Os logs locais precisam de inclusão forçada no Git por causa de `*.log` global. As pendências visuais de picareta S/N e de parada continuam separadas deste parecer.
