# QA independente do Main S/starter — plano 02

Preparado em 23/10/2026. Plano de inspeção, sem execução de engine e sem aceite antecipado. O gate da bancada `qa_S_Lunavale_cycle02_review.json` autoriza somente o próximo Main isolado S/starter, fixture `f18c4dfdbd7d302f9507e5b08367f5b71565f57bada4d54b4e85400eacfa8734`. O aceite N não é transferível. Os arquivos N executados permanecem congelados.

## Antes da captura

1. Revisar código novo S e registrar seus hashes literais. O launcher verifica fixture, gate S, todas as referências diretas e a ligação entre gate e fixture antes de criar Main. Gate ausente, gate N e fixture alterada devem recusar. Carregar Main somente após Game existir.
2. Conferir seleção estrita hero/pickaxe/down/starter e intenção realmente capturada. N/starter, S/copper, NPC, outra ferramenta e idle conservam caminho normal. Falha de uma candidata selecionada aborta; não há fallback silencioso.
3. Conferir reader S literal, PNGs/rects/pivô/47px/rotações/segmentos/flags e relógio normal 475/190 ms. Nenhuma mudança de alcance, corpo, alvo, câmera ou profundidade para fabricar contato. P/S0–3 conservam proveniência; secundária K4 inativa não vira palma observada.
4. Conferir a partição frontal: a mesma pose completa preparada é resolvida com texturas candidatas S e então particionada. DOWN no ramo frontal; depths de ferramenta −10/−10/+10/+10/−10, mãos20, corpo0 e offsets de segmentos0/−20 permanecem literais.
5. Congelar antes da execução scripts do ensaio, reader, fixture/gate, oito PNGs, catálogo/pointer/perfil normal, variante do recurso e scripts reais de relógio/ação/renderer. Verificar todos novamente depois. Save/preferências novos antes de Main; teardown completo antes de restaurar override, sem apagar evidência ou progresso do usuário.

## Captura e releitura

- Quatro casos S/starter/60Hz: normal_catalog/registered_review × empty/ore, dois ciclos cada. Spawn único ao norte da célula25,21; aproximação DOWN por input até primeiro contato físico, sem teleporte posterior. Registrar arena e limpeza declaradas.
- Esperados352 PNGs nativos,88 por caso. Registrar hash do readback antes de codificar e conferir pixels do PNG decodificado. Preservar originais, ledger e fontes. O contato190ms é observado primeiro em200ms/tick12; não inventar GPU exatamente190ms. Endpoint475ms primeiro observado483,333ms/tick29, seguido de idle.
- Minério: HP20→19→18, energia100→96→92, um evento por golpe e sem quebra/recompensa nessa amostra. Vazio: sem custo/recompensa. Intenção, origem, direção, célula e tier imutáveis dentro de cada ação.
- Reler todos os quadros nativos por recorte fixo e estados críticos ampliados; abrir originais completos para contexto. Ver cabo curto, duas pontas próprias, mãos, ferramenta diante do alvo, apoio dos pés, contato/faísca expostos e K3→K4→idle→recarga. Um PASS lógico não dispensa esta leitura.
- Não certificar contato escondido por oclusão, playback humano, outras direções/tiers/tamanhos/FPS, desempenho, mina completa ou família. Novo defeito concreto retém somente o escopo afetado e gera diagnóstico antes de outra geração.

## Sobre o rig N com mãos oclusas

Um rig pode conter sockets autorais inferidos quando a vista não mostra as palmas. A condição é registrar explicitamente essa natureza e demonstrar continuidade de corpo/cabo/apoios nas chaves adjacentes visíveis, comprimento/escala constantes, ordenação legítima e gesto convincente em sequência no cenário. Testes de fechamento geométrico e fontes estáveis são necessários, mas não bastam para aceite artístico. Não criar falsos testemunhos de pele nem converter guias em palmas observadas. O parecer N anterior permanece focal: não libera rig global ou contato oculto por simples extrapolação. Para decidir o rig N, é necessária revisão independente desse contrato e da sequência composta, com limitações explícitas; este plano não concede essa decisão.

## Saída

Parecer novo `qa_S_Main02_review.json` e leitura correspondente, com evidências verificadas e flags delimitadas. No máximo liberar o próximo lote de projeções/tiers caso S passe; `approved_complete_family`, promoção/publicação e fechamento de E1 continuam falsos neste ensaio.
