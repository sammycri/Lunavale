# Regressões da retomada: conclusão das 43 suítes

20/10/2026. **A rodada completa terminou com as 43 suítes aprovadas.** O console consolidado contém 43 cabeçalhos de execução, os 42 rodapés `PASS:` e o resultado positivo específico de `test_tool_action_rules` (5.267 verificações). A linha final do runner está presente. O scanner não encontrou `SCRIPT ERROR:`, `ERROR:`, `FAIL:` ou `WARNING:` no consolidado nem nos 43 logs individuais preservados.

O runner confere o código de saída e as mensagens de erro/aviso de cada suíte antes de avançar. Sua mensagem final só é emitida após o laço completo. A importação inicial também precisa terminar sem erro para o runner seguir; este relatório não transforma a saída de importação que o runner não imprimiu em uma alegação de ausência de avisos nessa etapa.

`full_suite_43.log` e `source_snapshot/test_runner_43.ps1` preservam os bytes do console e do runner usados. Os logs individuais estão em `logs/`; o índice associa cada um ao teste correspondente. Não foi repetida a rodada completa para produzir esta consolidação. O console original mantém sua codificação de origem, sem transcodificação dos bytes. A mensagem final foi conferida também com a página de código compatível com seu texto em português.

## Cobertura e limites

A rodada inclui regras e persistência, agricultura, contratos de ferramentas e intenção, contato real, recursos e startup nativo, câmera e geometria, interiores e mapas, pesca, catálogos visuais, movimento, interface e toque, ciclo de aplicação, fluxos de recompensas/inventário/casa/social/NPCs, integração, campanha, ferramentas, rede e acesso à dungeon. A campanha alcançou 18/18 missões por jogador programado; integração exerceu 12 pisos e o acesso à dungeon passou 34 verificações com eventos reais de input sintético.

Esses resultados não certificam descoberta por uma pessoa sem orientação. O teste humano de reconhecimento da entrada continua pendente. Os contratos de catálogos visuais e clipes existentes tampouco aprovam a qualidade artística de todas as animações. A etapa E1 permanece aberta; os pilotos e as direções ainda não produzidos mantêm seus próprios gates de autoria e revisão. Não houve exportação ou certificação de dispositivo nesta rodada.

## Testes separados desta rodada

O snapshot executado contém exatamente 43 nomes. `test_imported_texture_reader` e `test_semantic_world_order` foram executados separadamente e **não** são contados entre essas 43 suítes. O runner corrente pode acrescentá-los para rodadas futuras; o índice distingue essa fonte da versão efetivamente executada.

- Leitor importado: 60 verificações, código real e feature de editor, sem alegação de template/PCK executado. Relatórios e hashes já congelados em `assets/art/kit_v1/evidence/imported_texture_reader/`, com parecer independente em `../e1_imported_reader_review/`.
- Ordenação semântica em Main: 16 verificações, log final e harness neste diretório. A primeira tentativa com tipo Array/Dictionary incorreto no harness permanece em `semantic_world_order_attempt01_invalid.log`, explicitamente inválida. Nenhum ajuste de runtime foi feito para obter PASS.
- Movimento: o resultado final de 955 verificações já faz parte das 43 suítes; seu parecer e a tentativa anterior inválida estão em `../e1_imported_reader_review/`. Não é um teste adicional contado em duplicidade.

## Parecer do harness de ordenação

`test_semantic_world_order.gd` usa Main e World destacados da árvore, uma intenção sintética e o sampler em memória. Os PNGs e metadados da enxada são emprestados somente para disponibilidade de textura e geometria da composição. O harness desloca matematicamente os sockets para construir sua bancada; isso não é um gesto de picareta, não representa input de jogador e não deve ser usado como candidato artístico.

As 16 verificações exercitam opt-in de preview, ausência de mutação do sampler, plano exato do minério, corpo/haste na ordem dos pés, mãos/parte útil no pacote frontal, texturas resolvidas, transformação rígida comum e recusas para alvo movido, removido ou ausente, nível sem arte, outra ferramenta, antecipação e cancelamento. Main destacado não passa pelo `_ready` nem comprova startup nativo, que tem sua suíte própria. O teste restaura `Game.removed` e o catálogo em memória e não salva progresso. A falha inicial foi a declaração de `removed` como Array apesar do estado real ser Dictionary; a declaração final corresponde ao tipo usado pelo jogo.

Nenhum bloqueador foi identificado no escopo do harness e dos guards. A revisão do código da divisão está em `../e1_dash_review/retake02/code_review.md`. A aprovação visual de picareta S/N e suas variantes segue pendente, com gesto real em Main e minério real.

## Hashes de conclusão

`conclusion_hashes.json` registra os arquivos de runtime, cenas, configuração, runner e testes no momento da consolidação, com escopo e lista explícitos. **É um índice de conclusão. Não foi coletado um baseline global antes das 43 suítes e não se afirma estabilidade global de fontes durante toda a rodada.** Dossiês específicos que possuem hashes antes/depois preservam apenas a validade de seus próprios escopos.

`index.json` congela os artefatos desta consolidação e as referências aos dossiês anteriores. Nenhum módulo de runtime, runner ou teste foi editado por esta frente. Os arquivos `.log` precisam de `git add -f`, conforme a regra global do projeto. A janela sem gravações para o checkpoint Git começa somente após a mensagem de conclusão desta consolidação.
