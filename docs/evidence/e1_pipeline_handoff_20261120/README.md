# Handoff integrado do BL-014

Use o [manifesto de adoção do kit](../e1_kit_adoption_20261120/adoption_manifest.json) em conjunto com o perfil `lv47-pixel-camera1`. O viewport lógico mede 960×540, com escala inteira de janela e filtro nearest. O corpo de 56 pixels de fonte ocupa 47 unidades no mundo. Mantenha a mesma escala de fonte para props, arte de personagem e ferramenta. Uma mudança de câmera, densidade, proporção ou pivô exige revisão das fontes afetadas e uma nova amostra integrada.

- **Terreno e composição.** Use `path_tiles` e `water_tiles` do catálogo `pilot_v1`. Cada atlas tem 16 máscaras de canto em recortes nativos 32×32. `grass_tiles` é o nome do inventário histórico. A entrada ativa é `path_tiles`.
- **Props.** Use os IDs `house`, `workshop`, `arch`, `well` e `forest_tree` com `ProductionKitCatalog`. O pivô e as aberturas ficam no canvas. O apoio é relativo ao pivô e governa a colisão. Preserve a abertura do arco e as passagens atrás da copa e da casa. [Contrato de espaço visual](../../24_espaco_visual.md)
- **Minérios.** A reserva de 32 unidades por célula vem de `WorldGrid`. Cada fonte tem seu próprio apoio, face, sort, impacto e posição no canvas. A geometria arredonda o destino raster uma vez e mapeia todos os pontos pelo mesmo retângulo. Use apenas capacidades presentes no manifesto ativo ao compor um piso. A prova V4 carrega as quatro fontes 1×1 e cobre 2×2 pelo ponteiro. Pedras 2×2, 2×1 e 1×2 são fontes de bancada declaradas separadamente. Ferro 2×2 e cristal 2×2 ainda faltam para distribuir reservas maiores em todos os pisos. [Contrato de grade](../../25_grade_e_interacao.md)
- **Animação e contato.** Use o identificador e os hashes do [lote de mineração](../e1_mining_release_verification_20261120/README.md). A ferramenta rígida acompanha as duas mãos e a mesma célula até o marco de contato. Use os eventos do jogo para dano e efeitos, com composição e máscaras assinadas para verificar onde o aço aparece.
- **Fonte e custo.** O [inventário de 11/11](../e1_kit_handoff_20261111/README.md) mantém fontes, catálogos e pivôs das sete famílias de ação. Os [pins do kit](../e1_kit_adoption_20261120/asset_pins.json) registram a revisão atual. A adoção reaproveitou originais e camadas, com zero novas gerações, créditos ou dólares.

## Prova independente

Execute o reprodutor com o executável do Godot. Ele usa `test-results/e1_pipeline_handoff_independent01` por padrão. Para verificar uma montagem já importada, forneça seu caminho privado e outro diretório de saída sob `test-results`.

```powershell
python docs/evidence/e1_pipeline_handoff_20261120/reproduce_handoff01.py --godot $godot
python docs/evidence/e1_pipeline_handoff_20261120/reproduce_handoff01.py --godot $godot --replay --mirror $copia --output $saida
$seal = Get-Content docs/evidence/e1_pipeline_release_handoff_20261120/candidate_sources_manifest01.json -Raw | ConvertFrom-Json
python docs/evidence/e1_pipeline_handoff_20261120/reproduce_handoff01.py --godot $godot --replay --sealed-runtime --main-revision-sha $seal.changes.'scripts/main.gd'.after_sha256 --mirror $copia --output $saida
```

A primeira forma usa a receita histórica de montagem, que depende das suas bases intermediárias sob `test-results`. A segunda valida a cópia montada pelo pacote fonte sem recriar aquelas bases. O verificador usa a importação padrão, confere hashes, resolve os pivôs no motor e testa ausência de forma e quebra de assinatura. Reexecuta o percurso do kit e a mina de prova em slots privados e compara os comandos raster com as imagens arquivadas. As composições são reproduções offline dos comandos do jogo.

A ausência de uma forma no manifesto ativo precisa ser tratada antes de compor a cena. O contrato geométrico recusa `missing_variant` e o gerador recusa capacidades ausentes antes de criar o piso. Um manifesto ativo com hash ou atlas inválido recusa o lote e impede o golpe. A [contraprova da revisão anterior](fallback_visual_before01.json) registrou uma rocha legada de 34×34 dentro da reserva 2×2 quando um atlas foi recusado. O modo selado com a revisão assinada exige o marcador dentro do contorno da reserva nesse caso e testa a recusa de uma forma não registrada em V4 saudável. A seleção íntegra continua com os cinco materiais e tamanhos declarados. [Pacote fonte](../e1_pipeline_release_handoff_20261120/candidate_sources_manifest01.json)

A cópia selada passou em 464 verificações de mineração e Save5, 63 verificações de composição e circulação exterior e oito comparações RGB pixel a pixel. A correção manteve a reserva de cobre 2×2 no mesmo lugar e desenhou o marcador de indisponibilidade no seu contorno, com o progresso preservado ao fim da prova. A captura offline registrou 22 comandos de texto de mineração e a reprise terminou sem erros em cinco logs. A composição dos avisos na camada de interface é verificada pelo ensaio nativo do HUD. [Recibo independente](independent_handoff_receipt01.json)
