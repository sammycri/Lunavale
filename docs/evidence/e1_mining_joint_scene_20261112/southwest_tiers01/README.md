# BL-011.05 — sudoeste com cobre, ferro e lunar

A adaptação usa a pose sudoeste do controlador conjunto e troca apenas o caminho do atlas no comando da ferramenta. Os quatro atlas têm alfa idêntica, geometria igual nas cinco projeções e máscaras independentes para os mesmos 50 pixels nativos de contato. As oito poses do ciclo usam seus recortes assinados. A máscara, o desenho e a marca consultam o material capturado por Espaço. [Auditoria da geometria](sw_tier_geometry01.json)

O primeiro piloto lunar a 60 Hz passou em seis gestos no cobre 1×1 e 2×2. Os quatro acertos usaram força 4, uma marca e 4 de energia, esgotaram o HP da pedra e concederam um cobre e oito XP. Os dois gestos livres foram gratuitos. As posições dos pés, as oito poses e a célula foram verificadas. [Recibo focal](native_sw_tier_focal01.json)

A matriz completa passou em 72 gestos e 9.740 verificações a 30, 60 e 144 Hz, com os quatro materiais e as duas reservas. Em comparação com a picareta inicial, os 48 acertos mantiveram a posição dos pés, a célula selecionada e o ponto da marca. Cobre, ferro e lunar usaram forças 2, 3 e 4 e fizeram 36 quebras com um cobre e oito XP cada. Os 24 gestos livres ficaram sem dano, marca ou energia gasta. O efeito foi chamado no primeiro passo de simulação após o limite de 190 ms em todas as taxas. O ZIP integral da matriz está em test-results/e1_sw_tiers_matrix01/native_sw_tiers01.zip. [Recibo da matriz](native_sw_tiers01.json)

## Encaixe no controlador combinado

Materialize os modelos com prepare_sw_tiers01.py. O exemplo completo está no controlador privado. A camada usa a instância já inicializada de sw_contact e a fonte das oito poses em sw5_source. Inicialize após super._ready() e mantenha a opção de fonte estendida do sudoeste. Confira valid e acrescente as assinaturas do manifesto do piloto à matriz do controlador.

~~~gdscript
const SWMaterials := preload("res://tests/mining_southwest_tier_layer01.gd")
var sw_materials: RefCounted

# Dentro do _ready existente, após inicializar as fontes.
sw_materials = SWMaterials.new(sw_contact, sw5_source, mining_family_production_snapshot().get("profile_sha256", ""))
~~~

As guardas do exemplo restringem a extensão ao herói, à picareta em sudoeste e aos tiers 1–3 capturados. Reaproveite _sw_tier_scope e _sw_captured_tier nos pontos de seleção e apresentação, preservando o fluxo de cada outra vista. Aplique rebind(pose,tier) às poses de _sw5_pose e _joint_sw_pose para usar o atlas assinado. Em K2, a testemunha lê head(tier) com os comandos dessa pose. A extensão da guarda _native_starter_hit_domain encaminha o efeito nativo no sudoeste. O relógio, a célula, o dano e a energia mantêm sua autoridade no controlador base. [Controlador de exemplo](review_main_mining_southwest_tiers01.gd.txt) · [Fontes](sources01.json)

## Reprodução

Use a pasta original e o executável de console em $godot.

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/southwest_tiers01'
python -B "$work/audit_sw_tiers01.py"
python -B "$work/run_sw_tiers01.py" --godot $godot --output test-results/e1_sw_tiers_replay01 --all-rates --jobs 4
python -B "$work/archive_sw_tiers01.py" test-results/e1_sw_tiers_replay01
~~~

A rodada é privada e executada sem janela. Nenhuma versão foi publicada.
