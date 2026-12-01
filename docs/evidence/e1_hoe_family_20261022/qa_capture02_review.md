# QA independente — enxada E/S/N, captura02

**Ciclo retido para correção do seletor.** A composição artística destas três vistas é favorável nas sequências examinadas, mas não aprova publicação nem as outras cinco direções.

O oráculo independente encontrou 80 seleções atrasadas: 72 na matriz e oito em guardas. Em `right_starter_60_valid`, quadro15/tick9 aos150ms mantém K4 onde deveria começar K5; quadro24/tick18 aos300ms mantém K9 onde deveria começar K10. Repete nas três vistas, quatro tiers e dois ciclos;30Hz também falha aos300ms. São fronteiras de pose, não falhas observadas no efeito210ms ou encerramento420ms. O ajuste deve remover ruído numérico sem antecipar checkpoints1µs anteriores, sem retimar os15quadros e sem mudar os contratos de contato/fim.

Li as12pranchas completas:380recortes únicos nativos, com mapeamento RGBA exato dos936PNGs originais das sequências60Hz. Estes originais incluem idle antes/entre/depois, endpoint_idle e ação. A carga, descida e recuperação permanecem legíveis em E/S/N e nos quatro metais; pegas não mostram soltura nova, cabeçotes ficam fora da face e a volta ao idle mantém o apoio. Em N, a ferramenta projetada e o corpo se sobrepõem parcialmente; não observo o gancho cinza removido do antigo quadro2. Não encontrei um novo bloqueador artístico adicional nestas imagens. A leitura de sequências com timestamps não é reprodução assistida em tempo real.

Conferi SHA dos936originais e12cards separados de endpoint,70fontes antes/depois/atuais,12arquivos de prancha,380células contra seus PNGs e400pares realmente adjacentes de mudança de chave/estado/ciclo/pending. O recorte é fixo por caso, conservador em torno dos pés e da célula inteira. Não alego limites de comandos do Renderer registrados, nem SHA de RGBA anterior ao encoder: este harness fornece somente SHA do PNG salvo. Os12cards phase1 foram lidos separadamente e não foram inseridos no ciclo; E14 começa em1.0, S/N14 em0.99.

O relatório GPU serializa39.487checks; o terminal inclui a confirmação de escrita posterior e mostra39.488. São36casos de solo válido nas três taxas, com imagens apenas dos12combos60Hz. A execução lógica108casos e demais condições é outra evidência. Não há aprovação visual30/144Hz, nem de W/NE/NW/SE/SW.

O primeiro auditor aplicou incorretamente ticks/rate ao guarda de deltas literais. Sua saída foi preservada em `qa_capture02`; o irmão `qa_capture02_oracle02` corrige apenas esse método usando os checkpoints explícitos0/209999/210000/419999/420000µs. Os80erros reais de seleção permanecem registrados. Nenhuma tolerância de chave foi relaxada.

Índice completo, hashes e exemplos estão em `qa_capture02_review.json`. Nenhum motor executado, nenhuma fonte/runtime alterados.
