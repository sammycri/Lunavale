# Camada privada da pose intermediária sul

A camada usa o mesmo corpo, as mesmas palmas e o mesmo preparo do controlador focal. Ela registra os dois PNGs verificados no cache da instância de s8_material_source recebida. A pose entra somente entre 164 e 190 ms e usa a textura do nível capturado no gesto. O controlador mantém seu fluxo de desenho e de ordenação existente, além das rotinas de mira, seleção e impacto.

Materialize a camada a partir da raiz original com prepare_combined_bridge01.py. Adicione o caminho da camada e os três arquivos de arte à matriz de assinaturas do controlador combinado. As dependências existentes são mining_s_cycle_source01.gd, authored_cycle_pose.gd e a instância já pronta de mining_s_materials_source01.gd. A camada não carrega a cena ou inicia uma ação.

No controlador combinado, inicialize a instância após super._ready(), quando s8_material_source estiver disponível. Confira ready ao habilitar o piloto.

~~~gdscript
const SouthBridgeLayer := preload("res://tests/mining_south_bridge_layer01.gd")
var south_bridge: RefCounted

# Adicionar ao _ready existente, depois da inicialização das fontes.
south_bridge = SouthBridgeLayer.new(s8_material_source)
~~~

Dentro do _s8_pose existente, depois da guarda _s8_active e antes da chamada que prepara a pose original, acrescente a consulta. O restante da função continua responsável pelas outras poses.

~~~gdscript
if south_bridge != null and south_bridge.ready:
	var candidate: Dictionary = south_bridge.pose_for_elapsed(at, tier, tool_timeline_elapsed())
	if not candidate.is_empty():
		return candidate
~~~

O ensaio sem janela verificou 319 condições. Em seis posições e quatro materiais, 120 poses retornaram os mesmos comandos e parâmetros do controlador focal. As outras 168 consultas, incluindo o instante exato de 190 ms, mantiveram o retorno vazio para o controlador desenhar sua pose existente. [Assinaturas](sources01.json) · [Equivalência nativa](native_equivalence01.json)
