# S5: quatro materiais em Main opt-in

Fonte candidata, sem publicação e sem execução de Godot por este agente. A aceitação anterior do conjunto starter S5+FX é restrita; os três novos materiais exigem execução e revisão próprias.

## Fontes e desenho

Reutilizam-se literalmente os PNGs starter/copper/iron/lunar `south_*` do profile publicado fca2. Nenhuma arte corporal nova, recoloração, espelhamento, transformação de arquivo, nova escala ou mudança de rig. O corpo, mãos, cinco chaves e contato vêm da fixture c3fc e do helper7bb. O relógio continua475ms/contato190ms.

`mining_s_materials_source01.gd` recebe o cache S5 aceito já construído. Carrega o profile uma vez e acrescenta somente as três texturas metálicas. São seis texturas únicas: dois atlas corporais e quatro ferramentas. Verifica hash de arquivo, hashRGBA, dimensão200×56 dos tools, alfa idêntico ao starter, geometrias literais de cada uma das cinco vistas contra o profile starter e o equipamento decodificado do ciclo aceito. Somente `dataset_id` é adaptado em memória para a identidade S5. A máscara metálica de77 pixels do head de contato coincide entre os quatro materiais; a paleta do witness corresponde ao PNG real de cada material e exclui madeira. Nada é escrito nas fontes.

`review_main_s5_materials01.gd` estende a classe combinada aceita e substitui as duas apresentações, a preparação/consulta e o witness S. O tier solicitado, o capturado pelo intent e o capturado pela ação precisam coincidir em0..3. A seleção corrente não escolhe o material de um golpe comprometido. Draw, partition, snapshot e witness usam o mesmo cache e o mesmo tier capturado. Outros desenhos delegam ao ancestral. O witness starter de outra vista permanece no caminho ancestral; materiais de outras vistas são recusados sem emprestar máscara starter. O wrapper de dano é herdado literalmente da classe combinada e chama o mesmo `super` normal; a decisão visual nunca concede ou impede o hit.

## Teste novo

`tests/test_s5_materials_main01.gd` abre36 sessões novas: quatro tiers × três aproximações naturais S × deltas fixos30/60/144. Navegação usa60Hz para conservar os endpoints anteriores. `--only-60` limita explicitamente a12sessões e, com `--capture`, a cerca de384 PNGs originais integrais960×540. Cada sessão usa tecla4 real antes de Space.

Os tiers são alcançados por `Game.upgrade()`, com recompensa de custo exato concedida somente no progresso isolado. O teste não altera HP, geometria, posição do herói, inimigos ou força. No cobre originalHP2, força1 parcializa paraHP1; forças2..4 removem a pedra, liberam quatro células e concedem exatamente cobre+1/XPmineração+8 conforme a regra atual, que não contém sorteio para esse minério. Uma única cobrança de4energia, token, efeito e alteração deHP são conferidos; o repouso posterior não duplica recompensas.

Na primeira posição elegível60Hz de cada material: pausa/retoma, troca real para slot1 e upgrade público antes do contato. Nos tiers0..2 a seleção passa ao tier seguinte sem mudar corpo/tool/força capturados; lunar3 verifica que a tentativa de upgrade é recusada sem mutação. Essa passagem não simula um downgrade que o jogo não oferece. Cancelamentos públicos por mapa e título são exercidos por material em outra sessão antes de contato. O total esperado é16registros de lifecycle, e não16gestos danosos extras.

Toda a cadeia estática de scripts/cenas/recursos alcançada pelos testes e pela classe é pinada antes/depois, além das fontes de imagem do profile e fixture. O ancestral `review_main_s5_authored_cycle01.gd`00cc é incluído e conferido explicitamente, corrigindo a lacuna declarada da evidência anterior. Os ancestrais aceitos, helper e cache original têm hashes exigidos. A análise local estática encontrou80arquivos de código/cena/recursos referenciados, todos existentes; isso não substitui sua execução nativa.

## Execução pela coordenação

Usar a pasta ORIGINAL e diretórios de saída novos:

- Headless completo: `--headless --path ORIGINAL --script res://tests/test_s5_materials_main01.gd -- --evidence-root=res://test-results/e1_s5_materials_20261030/headless01/native`
- GPU após o funcional: `--path ORIGINAL --script res://tests/test_s5_materials_main01.gd -- --capture --only-60 --evidence-root=res://test-results/e1_s5_materials_20261030/gpu60_01/native`

O namespace de progresso é exclusivo e seu override é restaurado. O shutdown usa o auxiliar aceito. Os passos de30/60/144 são simulação determinística, não medição de FPS nem vídeo em tempo real. A família compartilha a fonte corporal; aprovação dos materiais e das transições em Main depende das novas capturas. A primeira posição R8 elegível é somente uma amostra caminhando e o contato de quina fechado pode ter área positiva falsa; esta entrega não aprova uma faixa contínua, o alcance normal, outras vistas ou a qualidade geral da mina.
