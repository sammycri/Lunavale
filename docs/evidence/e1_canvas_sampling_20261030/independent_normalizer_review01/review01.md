# Revisão independente: canvas semântico64

**Favorável somente à compilação e aos pilotos de metadados**, utilitárioSHA548c8cdd…. A API atual é formalmente coerente para os cinco novos ângulos de enxada e a regaE examinados. Não libera arte, emendas visuais, perfil normal ou publicação sem novas provas GPU. [Execução independente](execution01.json), [auditor reproduzível](audit01.py), [fonte examinada](normalizer_reviewed_source01.py.txt), [recibos](receipts01.json).

O contrato correto é um único recorte fixoO=(8,0),64×64, ancorado na fonte idle: acrescentarO à origem de cada source rect e trocar seu tamanho; subtrairO de pivô, sockets, origem da ferramenta e contato nativo; **preservar registro**, todos os PNGs, campos de equipamento, ângulos, profundidade, frames e relógios. Não usar bbox, deslocamento por frame ou ajuste ao alvo. `contact_native` pode estar fora do canvas corporal: o renderer exige vetor finito e contato canônico, sem confiná-lo à imagem.

A implementação opera primeiro sobre os valoresF32 que Vector2 realmente decodifica e exige bits idênticos de cada vetor relativo ao pivô. Isso preserva o termo utilizado na origem mundial rígida da ferramenta e no contato; registro/fator/gear não mudam, portanto os mesmos operandos seguem para o renderer. Quatro casos reais perderiam essa propriedade com simples subtração dos decimaisJSON: contatoW, ferramentaK7NW, ferramentaK7SW e contato da rega. Todos foram preservados corretamente pelo utilitário.

Execução independente, sem engine:

- 67 frames e201layers de seis clips,18PNGs lidos: nenhum alpha não zero ficou fora do recorte e nenhum byte de PNG/input mudou.
-268comparações de origem mundial rígida e24de contato em modeloF32 foram bit a bit iguais; todos os campos fora da lista permitida permaneceram literais.
- 98 sockets de palmas ativas continuam sobre pixels opacos nas camadas de mãos. Sockets ficaram dentro de64; gear/âncoras próprias continuam separados. A medida de erro das pegas rasterizadas ainda precisa do renderer nativo.
- Os seis quadros finais recompostos são alpha/RGBA visível iguais ao idle próprio64. NE/NW/SE/SW/rega também começam em idle; **W começa intencionalmente em preparation04 com ferramenta visível**, conforme a fonte já aceita. Normalização não pode transformar essa pose em idle.
- Sete negativos recusados por `CanvasNormalizationError`: path não textual, crop negativo, crop excedendo canvas, pin inválido, mão fora do crop, alpha descartado e contato não finito. A validação de path antes do cache já existe na fonte final548c; o apontamento preliminar sobreTypeError não permanece aberto.

As diferenças de amostragem corporal são intencionais: width/height/pivô de64 passam a usar a mesma densidade do idle, enquanto o equipamento mantém sua transformação mundial. Isso **não significa que o corpo renderizado antigo de80/96deva permanecer pixel a pixel igual**, pois a distorção desse raster é o defeito corrigido. O utilitário não autentica sozinho a aprovação histórica quando recebe clip sem `source_hashes`: registra pins calculados e rechecados; a associação aos perfis aceitos pertence ao produtor/revisor do perfil completo.

## Norte continua uma prova separada

Não aplicar crop[0,−2] nem alterarN automaticamente. Seu canvas já é64. IdleN usa pivô(32,60)/registro(0,2), enquanto a enxadaN usa(32,58)/(0,0): âncora analítica equivalente, mas a ordemF32 de operações é diferente entre os leitores. [Modelo independente](north_F32_ordering_model01.json) prevê uma diferença de1px em feetY449.1785583496094: idle chega a400.499969→400 e enxada a400.5→401. Isso é um modelo, ainda sem confirmação GPU; a coordenação já atribuiu o probe nativo específico. Nenhuma alteração deN/Core foi feita pelo revisor.

Compilar e produzir pilotos opt-in com estes metadados está liberado. GPU ainda deve conferir quadros e laços no mesmo pé/câmera, pegas, fonte/atlas e retorno ao idle, incluindo o casoN. Os antigos288casos/32GPU são histórico do raster anterior e não aprovam essa nova representação. Publicação permanece retida até os gates da família completa.
