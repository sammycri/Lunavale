# Referência local — tiles e picareta

Leitura estática em2026-10-21, pela QA. **Nesta cópia, a picareta resolve uma célula/objeto ou footprint de várias células; não exige interseção da ponta desenhada com uma face pequena do minério.** Não se executou Stardew Valley nem se observou uma sessão jogável. Nenhuma regra do Lunavale foi alterada.

## Identidade e instrumentos

Instalação autorizada: `C:/Program Files (x86)/Steam/steamapps/common/Stardew Valley`. Assembly `Stardew Valley.dll`,6.268.416bytes, versão de arquivo/assembly **1.6.15.24356**, MVID `aa1f513a-94f0-4ef6-a35f-2d5b4a3721bf`, SHA256 `7f1e5b8e58d2758b78570ba771bbeb03d33522f62188bf6c32edf0cf626deaee`. O runtimeconfig declara net6.0/6.0.32; isso é metadata, não runtime iniciado.

Li a documentação oficial atual [CLI](https://github.com/morluto/rea/blob/main/docs/cli.md#managed-assemblies-net) e [managed-code](https://github.com/morluto/rea/blob/main/docs/managed-code-analysis.md) antes do uso. REA6.7.0 foi executado via CLI versionado/efêmero com Node24.19.0 empacotado pelo Codex, sem `setup`, instalação global ou configuração MCP. O parser managed é estático e não carrega o alvo no CLR. Inspecionei a identidade e somente os tipos Pickaxe/ResourceClump. A saída inclui referências globais de metadata, conforme o contrato da ferramenta; não houve decompilação integral.

Para selecionar métodos de tipos maiores sem decodificar tudo, usei Python3.12, dnfile0.18.0 e dncil1.0.2 em `--target` isolado. Foram26 corpos escolhidos,10.089bytes CIL, mais janelas de chamadas ao construtor de clumps em três métodos selecionados. Nos sete corpos comuns, o hash CIL dos dois leitores coincidiu. Isso confere os bytes lidos; não transforma interpretação estática em teste de gameplay.

## Fatos observados nesta versão

| Tema | Observação delimitada | Membro/token para reprodução local |
|---|---|---|
| Unidades | Constantes `smallestTileSize=16`, `pixelZoom=4`, `tileSize=64`. A relação16×4=64 é consistente com a unidade de tile no mundo; não significa que todo personagem/ferramenta seja uma imagem16×16. | Constantes de `Game1` |
| Pedra pequena/objeto | A bbox padrão recalculada de Object ocupa64×64 na posição da célula: footprint1×1. Há exceções para outros tipos; não generalizar isso a todos os objetos decorativos. | `Object.RecalculateBoundingBox`, `0x060012e3`; `IsBreakableStone`, `0x0600136b` |
| Bloco grande | ResourceClump guarda largura/altura em tiles; a bbox multiplica ambas por64. Existem chamadas em `MineShaft.populateLevel` com largura2/altura2, portanto128×128 no mundo. A classe aceita outras dimensões; não foi provado que todo clump seja2×2. | construtor `0x060019f5`; bbox `0x060019fc`; populate `0x0600316c` |
| Mundo→célula | DoFunction recebe x/y mundiais, divide os inteiros por64 e consulta a localização e o dicionário de objetos pela célula. Para as coordenadas não negativas usuais, isso identifica o tile; a instrução é divisão inteira, não uma prova de floor para coordenadas negativas. | `Pickaxe.DoFunction`, `0x06001897`, início até lookup |
| Tolerância de seleção | Se o primeiro lookup de objeto está vazio, há sondas transversais de8 unidades de mundo: x−8/x+8 ao olhar verticalmente; y+8/y−8 ao olhar horizontalmente. Cada sonda volta a converter para tile. É tolerância discreta perto da borda, não varredura da ponta ou alcance radial novo. | mesmo DoFunction |
| Footprint grande | GameLocation verifica se o ponto mundial da célula escolhida está dentro da bbox de cada clump e encaminha a ferramenta. Não precisa escolher um único ponto visual no topo do sprite; uma célula contida no footprint pode endereçar o clump. O clump ainda filtra ferramenta/tier compatíveis. | `GameLocation.performToolAction`, `0x06000ff1`; clump ação `0x060019fa` |
| Origem do tile do jogador | A célula do personagem vem de StandingPixel dividido por64. A bbox normal do Farmer sem montaria é48×32, separada da imagem inteira do personagem. | `Character.get_Tile`, `0x06000510`; `Farmer.GetBoundingBox`, `0x06000910` |
| Alcance/seleção do clique | O helper de alcance converte mundo para tiles e compara diferenças absolutas por eixo com o raio, não distância euclidiana. GetToolLocation consulta raio1 no ramo de clique próximo; escolhe posição clicada elegível ou posição direcional de fallback. Esse trecho admite vizinhança por eixos, inclusive diagonais, sob seus demais ramos. | `Utility.withinRadiusOfPlayer`, `0x0600169a`; `Character.GetToolLocation`, `0x06000553` |
| Frente do ator | Há quatro casos direcionais no cálculo. O fallback padrão é construído a48 unidades além da borda correspondente da bbox; existe ramo especial a64 quando o clique está na célula do ator e a ferramenta não aceita essa célula. Não resumir isso como um raio universal de48px a partir dos pés. | mesmo GetToolLocation; overload `0x06000554` |
| Gesto e efeito | Farmer começa o uso com a ferramenta atual, e a cadeia lida da picareta não exige reconhecer uma pedra antes de `beginUsing`. `Farmer.useTool` obtém GetToolLocation e chama DoFunction; é ali que aparecem os lookups e as condições do alvo. Isso separa início do gesto da resolução do efeito. | início `0x06000939`; `Pickaxe.beginUsing`, `0x06001896`; uso `0x06000937` |

## Inferência e limites para a decisão

**Inferência de design:** a tolerância dessa interação vem principalmente de uma célula lógica ampla, footprint e seleção contextual. A aparência da picareta não é a autoridade de colisão no caminho observado. Isso ajuda a explicar por que chegar naturalmente junto da base pode continuar utilizável sem alinhar uma ponta a poucos pixels da face. Não é comparação prática já medida entre os dois jogos.

No Lunavale, manter unidade lógica32 e estudar footprints1×1/2×2 é uma possibilidade própria; equivalência proporcional daria32×32/64×64 de footprint, sem obrigar o sprite a caber nele. Essa é uma proposta a decidir e testar, não regra importada, solução implementada ou prova de encaixe das artes existentes. A instalação não determina nosso alcance, custo, relógio, forma de colher/minerar ou tolerâncias.

Não medi timing da animação, posição real da ponta em vídeo, todas as fontes de input, mods, todas as classes/overrides, navegação ou toda versão/plataforma. A leitura de21/10 está vinculada somente ao hash acima. Não houve investigação de combate/economia. Nenhum executável do jogo foi iniciado, save aberto ou arquivo da instalação modificado.

## Preservação

Inventário delimitado de cinco arquivos DLL/XML/runtimeconfig antes/depois: hashes idênticos. Toda extração, CIL, XML selecionado, cache de instrumentos e análise detalhada permanece **somente** em `.local-checkpoints/stardew-reference/20261021-tiles-tools/`, ignorado pelo Git. O sumário privado é `reference_summary.json`; não duplicar esses dados em assets, scripts ou commits. Este relatório contém apenas medidas e paráfrases, sem copiar implementação ou artes. `project.godot` continua SHA256 `5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06`.
