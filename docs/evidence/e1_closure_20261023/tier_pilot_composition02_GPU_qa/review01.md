# QA independente — composição dos nove tiers, GPU02

**Captura diagnóstica válida; expansão de ferro/lunar e aprovação do rodapé retidas.** Cobre distingue-se no tamanho real nas faces expostas E/S/N. Ferro e lunar continuam próximos demais do starter em 1×, especialmente nas faces expostas de E/N K0/K1. Não são nove pilotos artisticamente aprovados nem uma família publicada.

## Evidência efetivamente lida

A auditoria reproduzível `audit01.py` passou **1.466 verificações, zero falhas de dados**: 73 PNGs nativos 960×800, bytes RGBA iguais ao readback anterior à codificação, 55 fontes estáveis antes/depois e atuais, 25 snapshots, 60 bindings e 45 upgrades. Clock e ledger preservam E/N 140ms, S 190ms e duração 475ms. São fatos de integridade, não um substituto para julgamento artístico.

Li os 37 estados nativos únicos (idle e primeiro ciclo), em 13 pranchas de recortes fixos com os personagens 1× e 2×; os outros 36 quadros têm os PNGs inteiros byteidênticos aos respectivos parceiros. Li também os originais completos 001/013/026 e o recorte do rodapé em nearest4×. Não houve fitting por pose, alteração de arte ou nova execução de motor por mim.

## Correções concretas

1. **Ferro:** nas amostras 001/006/007/008 o aço exposto E/N ainda parece o mesmo cabeçote prateado inicial em 1×. A pequena variação de valor/frieza aparece em 2×, mas não forma uma identidade confiável sem a legenda. S fornece mais superfície durante o gesto e não resolve a inconsistência entre vistas.
2. **Lunar:** os pequenos acentos frios/turquesa são visíveis em inspeção ampliada, mas continuam próximos demais de starter/ferro na composição real. A correção deve aparecer na construção exposta da peça, preservando o cabo curto, apoios, aresta/alcance e movimento. Não aumentar a ferramenta inteira nem criar aura ou sinal no corpo.
3. **Rodapé:** a segunda linha, baseline 798 no viewport de 800px, encosta e perde a parte inferior dos descendentes no limite. Há cinco pixels de texto na última linha; a leitura visual do `footer_left4x.png`, e não só essa contagem, sustenta a retenção. Uma correção candidata é mover as baselines para 780/794, mantendo atores/botões, seguida de captura nativa com margem real. Não encontrei recorte dos atores nos 12 painéis.

**N K2/K3/K4 não são o fundamento da retenção.** A ferramenta fica escondida pelo corpo; os recortes compostos são iguais entre materiais nesses instantes. Isso é oclusão legítima. Não exigir metal através do personagem, nem certificar mãos escondidas. O fundamento artístico está sobretudo em E/N K0/K1, onde o cabeçote está exposto.

Nos estados lidos não encontrei nova quebra de corpo, cabo curto ou recolhimento/idle causada pelas sobreposições de material. Cobre tem um sinal quente suficientemente estável nas superfícies expostas, mas esse parecer é focal: não libera as outras cinco vistas, contato em Main, tiers completos ou publicação.

## Proposta futura e limites

Li o plano `Tier_iron_lunar_revision_plan02/PLAN.md`, SHA 818565da17a7f69b4ac432e0f6de2b6b0411208fbffe36f5352824dc66c602ba. Reforço/colar do ferro e faceta/encaixe lunar são uma direção plausível para corrigir o problema observado. **São somente uma proposta, sem arte pronta aceita.** A antiga igualdade integral de alpha era uma restrição interna revisável; o usuário exige animação reutilizável e equipamento trocável, não cabeçotes de silhueta idêntica. Novos envelopes/pixels terão de preservar os contratos protegidos e passar novamente pela leitura com corpo em 1×.

GPU01 permanece retido por erro/zero quadros; GPU02 é uma coorte separada limpa. Não houve Main, contato com minério, progresso/save, teste humano em tempo real, validação de palmas escondidas ou cobertura de plataformas/PCK. O ramo de aborto de foco não foi executado. Não aprovamos expansão, material final, família 8×4, conclusão de E1 ou publicação normal.

O gate pinado e as observações por problema estão em `review01.json`; os hashes completos dos dados, fontes e recortes documentais estão nele e em `audit01.json`.
