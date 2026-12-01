# A04 — retirar a cunha e desenhar uma manga curva

Fonte retidaA03: SHA`757d04143da6c2f848685652e523f29479c25c04f3e021721e7a888498f1c4ac`. Root eQA identificaram o mesmo defeito do autor: saliência triangular emx38..40/y31..36. Autoriza-se um segundo render deA, semB/timing/controlador.

**Manter:** core03 inteiro, rosto, peito/pelve já abertos, paleta, máscara1130/2966, cinco solas, pivô/registro e cuff/palma emy41..46. Não copiar/comprimir/transladar uma região doPNG.

**Redesenhar:** a manga próxima emy27..40, com tampa pequena entrex32..36, braço descrevendo uma curva até a região do cotovelo(35,35), contorno máximo37 e antebraço retornando à região34 do cuff. A antiga área38..40 deixa de ser asa; sua remoção retorna ao fundo, sem mover o core. O braço ganha uma dobra escura curta e alternância oblíqua dos planos iluminado/médio/escuro, em vez das faixas largas repetidas da cunha.

Os pontos novos ficam dentro do grupo autorado anterior da manga e continuam ligados ao torso pela borda interna. Não há superfície de torso exposta a preencher nesta revisão: o core permanece literal. Se o raster real mostrar abertura entre ombro/manga/core, reter; não esconder com alargamento automático.

`manual_revision04.json` explicita as linhas desenhadas e os deltas. `request04.json` é receita nativa nova, com mesmo transporte/sourceW0 de03, substituindo somente o node`near_arm`. A auditoria compara comandos do core e todos os demais campos, mas **não aprova o desenho por essa igualdade**. Root executa o segundo render; se não melhorar, preservar e parar esta autoria, semB.
