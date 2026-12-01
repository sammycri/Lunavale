# Plano futuro de promoção da família 59858

22/10/2026. Plano analítico: nenhum sibling aprovado, pointer ou harness foi criado ou alterado nesta nota. O root prepara os produtores novos e só os executa após validar a família completa. Os scripts antigos `build_ew_publication01.py` e `publication_equivalence01.gd` permanecem históricos: seus hardcodes 7eec/ee1f, 48 fontes e 64 equipamentos não correspondem à família atual.

A base imutável é `mining_northeast_lowered_pilot01/integration03/profile_pending01.json`, SHA `59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec`. O futuro sibling deve manter exatamente as 45 fontes, os 45 índices de pixels, as 68 definições, datasets, cronograma, rigs, geometria e proveniência restante. O futuro builder deverá exigir os pareceres finais reais do perfil, seus hashes e referências; um resultado focal ou a identidade de dados da ponte não satisfaz essa condição.

Os dez caminhos exatos de mudança permitida são:

| Caminho JSON | Transformação futura |
| --- | --- |
| `/family_id` | `BL01105_mining_northeast_recovery_cleanup01` → `BL01105_mining_family01` |
| `/review_status` | `pending` → `approved` |
| `/directions/up/clip/review_status` | `pending` → `approved` |
| `/directions/up_left/clip/review_status` | `pending` → `approved` |
| `/directions/up_right/clip/review_status` | `pending` → `approved` |
| `/equipment/starter/up_right_north_middle/review_status` | `pending` → `approved` |
| `/equipment/copper/up_right_north_middle/review_status` | `pending` → `approved` |
| `/equipment/iron/up_right_north_middle/review_status` | `pending` → `approved` |
| `/equipment/lunar/up_right_north_middle/review_status` | `pending` → `approved` |
| `/provenance/publication_metadata01` | Substituir somente este bloco de promoção herdado por linhagem explícita da base59858 e pareceres finais reais. |

`publication_metadata01` **já existe** na base. O diff deve tratar somente esse caminho como bloco atômico; os outros nove são escalares. A normalização precisa restaurar os dez caminhos aos valores exatos da base, incluindo o bloco antigo inteiro. Apagar o bloco, remover recursivamente a proveniência ou ignorar qualquer chave chamada `review_status` não comprova a equivalência exigida. As cinco outras vistas e as 64 outras definições de equipamento já estão aprovadas e devem continuar literais.

O builder antigo muda genericamente todos os status e espera igualdade de todo o equipamento bruto; essa igualdade falhará legitimamente nas quatro declarações NE. O novo builder deve comparar o equipamento bruto restaurando **somente** os quatro status listados; qualquer outro delta é erro. Já `Semantic.decode_equipment` omite `review_status`: equipamento decodificado, `snapshot.views`, geometria, comandos, grips e `Renderer.prepared` devem continuar absolutamente iguais, sem normalização adicional.

O novo sibling de equivalência deve fixar explicitamente os paths e SHAs reais pending/aprovado, ID experimental e ID canônico, a whitelist de dez caminhos, fontes45/definições68 e o próprio script. A comparação nativa pode conservar o plano finito histórico: oito vistas × quatro tiers × três origens fracionárias × quinze amostras de limites, preparando a 47/56. O contrato de `Family.resolve` continua restrito a 47; a preparação56 é referência do renderer. Para a saída resolvida, normalizar apenas `/family_id` e `/sample/review_status`; para a captura, apenas `/family_id` e `/clip/review_status`. Preservar comparação literal de todos os outros campos, inclusive equipamento e fontes. Se algum status já aprovado é igual nos dois lados, deve permanecer igual e ser assertado.

O preflight canônico `tests/test_mining_family_publication.gd --candidate-profile=res://.../<sibling_aprovado>.json` permanece intacto: valida o candidato em memória com identidade `BL01105_mining_family01`, sem alterar o pointer real. Os preflights visuais dependentes dos profiles antigos precisam de novos siblings explícitos com seus paths/SHAs corretos, mantendo o teste canônico e os históricos. Nenhum resultado desses comandos por si só publica a família.

Sequência após os gates completos: montar sibling novo sem tocar o pointer; verificar diff exato e fontes; obter equivalência nativa e preflight canônico/capturas explicitamente vinculados ao sibling; revisão independente; trocar o pointer atomicamente; iniciar nova instância normal e executar a regressão completa com novo freeze. Guardar os bytes do pointer anterior para recuperação. Durante a regressão congelada, não criar ou alterar perfis/assets. Falha conserva o relatório e recebe destino novo; não afrouxar assertions, foco, alvo, câmera ou tempo. O plano não aprova arte mineral, gerador, equipamentos de outras ferramentas, desempenho, plataformas ou encerramento de E1.
