# QA somente de leitura — captura neutra, pranchas e revisão interativa

21/10/2026. Li os consumidores congelados abaixo sem executar motor, launcher ou assembler e sem alterar código. Não encontrei outro bloqueador concreto para produzir e revisar a evidência final. Os resultados reais ainda precisam ser conferidos.

| Fonte | SHA256 |
| --- | --- |
| `tests/test_mining_family_flow.gd` | `8a29deed0afcbd9e5855f14623252092f53ae0bd8d5dbf90a4ccfaa1d2b3c22b` |
| `tests/playtest_mining_family.gd` | `cc324c177b7eac7a93d82904df11c5a4b6cc912d0d780103b786526be1879bb5` |
| `tools/review-mining-family.ps1` | `749e0b60f6fddd75bb5fdd9dac69e7093eb10516afc6053e644f6fb2f0622379` |
| `assemble_capture.py` neste dossiê | `1a97e38e5062c6b66cca1b787aaef855572b2563c1b4492e37b48c5b9281ab44` |

A arena do fluxo usa floresta para evitar a placa hardcoded de Pedra Clara. Mantém a célula, os offsets declarados antes da aproximação, InputEvents e primeiro bloqueio físico; após soltar movimento avança 0,6 s de ticks normais. Não escreve a posição do ator ou da câmera para encaixar a captura. A alteração melhora a leitura; não representa teste do cenário artístico da mina.

O assembler exige captura real com fontes estáveis, índices consecutivos e espaçamento de simulação uniforme. Resultado falho só entra com opção diagnóstica explícita. Cada caso usa uma única janela, derivada dos pés iniciais e ampliada uma vez pela união dos bounds de todos os quadros; não segue o corpo quadro a quadro. Verifica que a janela cabe no viewport original. Os PNGs de origem não são editados.

A deduplicação é por SHA de RGBA e comparação dos próprios bytes em caso de repetição. Cada original conserva índice, tempo, estágio/ciclo/chave, hash do PNG e vínculo à célula única da prancha. A colagem da célula é verificada por hash de seus pixels. Portanto uma prancha de únicos não é apresentada como filme contínuo: é necessário usar o mapa completo e os pares adjacentes em cada fronteira para avaliar emendas. Esses pares incluem mudanças reais de chave/estágio/ciclo/token/visibilidade/partição e as fronteiras nominais por direção. Texto anotado fica fora do recorte.

O vídeo opcional usa PNGs inteiros com a taxa original e número exato de quadros, e é identificado como conveniência com perda. Esse caminho não substitui hashes/PNG, nem autoriza alguém a afirmar que assistiu ao vídeo só porque ele foi codificado. Não executei essa opção.

O interativo usa o mesmo perfil real e arena por aproximação; depois entrega o movimento ao Main normal e às entradas humanas. F1–F4 mudam apenas o equipamento isolado para o próximo gesto, enquanto a captura ativa conserva o material anterior. F5 recusa reposição durante um gesto ou com o ator sobre a célula; a reposição é explícita, HP20/energia100, sem teleporte. O slot é separado, o banner identifica revisão e o relatório registra gestos iniciados como observados, não como concluídos ou aprovados artisticamente. O fechamento faz teardown e restaura o override de save.

O launcher requer perfil explícito e mantém caminhos de evidência dentro do projeto, recusa pasta não vazia em captura/galeria e separa esses modos. A publicação normal continua fora desses consumidores. Esse parecer não substitui a revisão visual da matriz, o feedback humano em tempo real ou a certificação futura de pacotes/plataformas.
