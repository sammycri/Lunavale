# QA — quatro projeções curtas/quatro materiais

21/10/2026. **Favorável a usar as16fontes na montagem experimental.** As rampas preservam a leitura da ferramenta curta e distinguem os quatro materiais na prancha examinada. É aceite de fonte/material, não de corpo, palma, composição em47px, ciclo ou publicação. Nenhum motor foi executado e nenhuma PNG foi criada/editada por este QA.

| Artefato examinado | SHA256 |
| --- | --- |
| `assets/art/action_v6/mining_family01/equipment/manifest.json` | `8b3c1ea364199ee14450e5b58a7d7c338770d32c3934837242ed86c0bf5156a6` |
| [equipment_16_native2x.png](equipment_16_native2x.png) | `4c040794671263807a0a8a158d8bbda0d77b0c65e8b5d415c1c55e9d93208078` |
| [qa_equipment_audit.json](qa_equipment_audit.json) | `e4410fe3460bda0c804e72d91d570c9858ba1927bcd2fcdf6a21300f584168b2` |

Vi a prancha literal2× por `view_image`, comE/Nlong/Nmiddle/Nshort emstarter/copper/iron/lunar. Starter conserva metal cinza; cobre usa sombra castanha e luz dourada; ferro usa sombra azulada/luz clara; lunar usa azul/ciano e luz verde muito clara. O cabeçote mantém sua silhueta/volume, sem virar mancha plana ou receber brilho alheio ao desenho. Madeira, cauda curta e contorno continuam visualmente os mesmos. As cores são reconhecíveis na fonte; o contraste do ferro/lunar claro contra minério/cenário ainda precisa da montagem real, sem aprovar contexto que esta prancha de fundo escuro não mostra.

## Conferência independente de pixels/metadados

Executei apenas o utilitário analítico próprio `qa_verify_equipment.ps1`: lêPNG viaSystem.Drawing, não escreve imagem, e grava somente o JSON de auditoria nesta pasta. Recalculei hashes dos16arquivos/manifest, comparei cada variante com seu starter literal e reconferi os arquivos no fim. Resultado: **16fontes,960pixels de metal modificados,zero falhas de invariantes**. Alfa e dimensões são exatos, madeira/contorno e todos os pixels fora das três cores de metal permanecem byte-equivalentes emRGBA; mapas de cor são consistentes nas quatro projeções. Anchors/canvas/escala de cada variante correspondem aos do starter. Antes/depois dos arquivos lidos permanecem iguais.

| Material | Sombra `49585d` → | Meio `788c8f` → | Luz `b9c8bd` → |
| --- | --- | --- | --- |
|Copper|`6e3727`|`b56b3a`|`f4b96b`|
|Iron|`687e91`|`abbcc8`|`edf1e9`|
|Lunar|`23516a`|`39adc1`|`bef3dc`|

Os quatro tiers reais sãostarter/copper/iron/lunar; não hásteel. As distâncias nativasP→S também diferem por projeção: E8px, Nlong√53≈7,280px, Nmiddle√45≈6,708px eNshort5px. Não usar a distância8 do pilotoE como regra para todos os corpos. Comparar a palma real com a projeção escolhida; números/cores de pele não certificam empunhadura. Cada fonte de equipamento mantém seu próprio anchor/aresta/cauda, sem alongar cabo ou deformar para encaixar em mão.

As12edições exatas de material e custo0incluídas/US$0 são declaradas pelo manifest/coordenação; este QA não submeteu serviço nem auditou saldo monetário. O ledger corporal42 é separado. Não derive desta auditoria autorização de gerar arte adicional.

## Gate posterior

Montar em56e47px as8vistas×4tiers, examinando peso, mãos, cabeça/face e a ordem de equipamento/corpo em cada chave. Nlong/Nmiddle/Nshort não são apenas escalas interpoladas deE: a vista escolhida e sua visibilidade devem ser coerentes com o movimento/projeção. Quando a ferramenta estiver oclusa por pose, registrar o motivo e não afirmar que a palma oculta foi vista. Depois, rever contexto real de minério, contraste e ciclo/retorno com troca de tiers mantendo o mesmo corpo. Nenhum desses aceites se transmite por invariantes numéricos ou pela existência da prancha.
