# Origem e integração das artes

## Acervo local reutilizado

Os 22 PNGs de cenário foram copiados, sem edição, do projeto do usuário `C:/Users/Sammy/Documents/ChatGPT/Miaupocalipse/art/generated/`. O usuário pediu explicitamente continuidade com a arte dos mapas desse jogo. Nenhum original foi modificado. Não houve download nem novo job PixelLab.

`manifest.json` relaciona cada arquivo de runtime, caminho de origem completo, tamanho, alpha bbox e SHA-256. `source_manifests/` preserva os manifests de origem com os prompts, provedores, IDs e condições de licença reportadas na produção original. Não se atribui licença aberta a estes arquivos. Assets Imagegen foram gerados anteriormente para o projeto do usuário; objetos PixelLab existentes seguem os termos daquela conta, sem licença específica retornada nos manifests. Revalidar direitos de distribuição ao preparar a publicação comercial.

Famílias de origem:

- `whisker_farm`: grama, terra, macieira, canteiro, casa, cerca, estufa, luminária, poço, galinha, vaca.
- `seven_tails_grove`: carvalho, chão da floresta, água, ponte, arco em ruínas, casa na árvore, arbusto.
- `amber_ruins`: pedra.
- `grove_sanctum`: piso subterrâneo, coluna de raízes, fonte.

## Atlas original de Lunavale

Arquivo: `res://assets/art/characters_atlas_v1.png`. Provedor: ferramenta integrada OpenAI Imagegen, modo built-in; sem API/CLI externa. Gerado para este projeto em 2026-09-26/27. Seed e job ID não retornados. Fonte original preservada em `C:/Users/Sammy/.codex/generated_images/01a0e0c7-7ae4-7072-af2d-db2b768a8633/exec-18cea264-2b7a-4738-a92a-225af7da98a9.png`. Dimensões reais 1254 × 1254, alpha 0–255. A ferramenta não retornou licença adicional.

Contém seis poses do protagonista, Rony, Clóvis, quatro arquétipos humanos e quatro criaturas. As seis poses não constituem conjunto completo de animações: há três poses frontais e uma de costas, esquerda e direita. Não apresentar como animações completas em todas as direções. Os moradores são arquétipos visuais que podem ser atribuídos pelo design narrativo.

O resultado foi inspecionado visualmente e a transparência foi medida. O raster tem resíduos muito sutis de alpha fora das silhuetas: `alpha_bbox_xywh` sem threshold é inadequado para o atlas. Usar exclusivamente `safe_region_xywh`, medido com alpha >128 e margem de dois pixels, ou selecionar `Rect2` equivalente. A medição foi somente leitura; a imagem original não foi alterada. O layout real varia ligeiramente em relação à grade solicitada.

Prompt integral usado:

```text
Use case: stylized-concept. Asset type: single original production pixel-art character atlas for Godot cozy fantasy farming action RPG Lunavale. Square 1024x1024, genuinely transparent RGBA background. EXACT 4 columns by 4 rows of equal 256x256 invisible cells, every sprite centered, feet at 224px inside cell, each full-body sprite about 140px high with abundant clean transparent margins. Crisp low resolution deliberate pixel clusters, warm outlined 16-bit RPG aesthetic, top-down three-quarter camera. No text, grid lines, labels, shadows or ground. Row 1: SAME adult human male hero, short dark brown hair, teal green field jacket over cream shirt, brown trousers and boots, small shoulder satchel: col1 facing down idle, col2 facing down left foot forward, col3 facing down right foot forward, col4 facing up/back. Row 2: col1 hero facing left walking; col2 hero facing right walking; col3 Rony a brave charming green humanoid frog in improvised brown adventurer armor, red scarf, little spear; col4 Clovis a friendly ancient brass and stone humanoid robot with turquoise glowing eyes and small living green roots, bulky rounded hands. Row 3: col1 elderly human woman farmer with grey braid and ochre clothes; col2 young adult woman botanist, auburn hair, green apron; col3 stocky adult male blacksmith, dark skin, leather apron; col4 older adult male fisherman, silver beard, navy vest and straw hat. Row 4: col1 small teal slime with leaf sprout; col2 small purple cave bat; col3 animated rock creature with cyan crystal and short legs; col4 small ancient bronze guardian automaton with glowing cyan core. All original characters, consistent scale and readable silhouettes, fully isolated from all adjacent cells, do not include any words or decoration.
```

## Contrato de integração

### Casas e pet adicionados

`homes_lume_atlas_v1.png` acrescenta três estágios originais da casa e o gato Lume. A geração, prompt integral e limitações estão em `HOMES_LUME_GENERATION.md`. Os quatro recortes seguros estão na entrada `homes_lume.frames` de `manifest.json`. Um único atlas foi gerado; nenhum recurso de terceiro foi empregado nessa geração.

- `manifest.json`: `path` é URI Godot, `size` é `[largura, altura]`, retângulos são `[x, y, largura, altura]`.
- Cenários: `alpha_bbox_xywh` define região útil, não frame animado; `frames: 1`.
- Personagens: `characters.frames.<id>.safe_region_xywh` define recorte seguro.
- Usar nearest, proporção original e pivô nos pés. Não esticar sprites para preencher células quadradas. Escala de humanos sugerida 36–48 unidades de altura; Rony próximo do humano e Clóvis ligeiramente maior.
- Não usar captures `overview` como mapas jogáveis: piso e props devem continuar componentes separados.
- SHA-256 confirma a cópia byte a byte. Nenhum .import ou cache do outro projeto foi copiado.

## Verificação executada

22 fontes locais encontradas e copiadas; dimensões, alpha bbox e hash registrados. Atlas novo copiado para dentro do workspace; 16 recortes medidos. Todos os PNGs foram abertos com Pillow para validação estrutural. Inspeção visual das duas referências e do atlas concluída. Revisão final no runtime Godot cabe à integração do jogo; este inventário não declara testes em Android/iOS/consoles.


## Revisão 0.2: elenco e animação substituídos

O atlas de personagens v1 acima é histórico. A cena atual usa as identidades individuais e os ciclos descritos em [Elenco visual](../../docs/08_elenco_visual.md), com PNGs e manifests de prompts em `npcs/`. Os quatro inimigos usam [seu próprio atlas animado](enemies/PROVENANCE.md); o protagonista usa [24 poses de ataque](hero/PROVENANCE.md), além da caminhada em quatro direções. As novas imagens foram criadas com a ferramenta integrada ImageGen, preservadas em RGBA e analisadas somente para extrair metadados de recorte e pivô. Nenhum sprite comum de morador é reutilizado para outro NPC.

## Revisão 0.3: movimento e equipamento separados

A descrição 0.2 acima documenta a versão anterior. A locomoção atual do herói, Rony e Clóvis está em [movimento nativo](motion_v3/PROVENANCE.md). Os [clipes de ação desarmada](motion_v3/ACTION_PROVENANCE.md) e o [atlas de equipamentos](equipment_v3/provenance.md) substituem as ferramentas pintadas no corpo. O runtime pré-carrega apenas os recursos usados no mapa, incluindo os novos estados do protagonista. As folhas anteriores permanecem como referência de produção, sem serem usadas para suas ações atuais.

Pisos e mobiliário adicionais estão em `outdoor_v3/`. `provenance.json` registra as fontes e hashes dos recursos adaptados do acervo do usuário e das novas imagens dedicadas; `generation_prompts.json` preserva os pedidos de produção. A [revisão de composição](../../docs/12_composicao_dos_exteriores.md) identifica o que mudou e as diferenças de densidade de pixel que ainda precisam de trabalho.
