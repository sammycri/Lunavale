# QA independente — congelamento e corpus V1

**Favorável somente ao congelamento e à compatibilidade do corpus finito.** A origem ativa tem 7.772 bytes e o módulo V1 tem 7.744: removidos exatamente os 28 bytes iniciais `class_name DungeonGenerator\n`, todo o restante é byte a byte idêntico, sem normalizar newline ou alterar algoritmo, RNG, ordinais ou HP. Os hashes atuais, a referência preservada e os recibos nativos conferem.

Li o probe e o teste: o probe usa somente Generator/Persistence ativos com SHA fixo e recusa saída existente; o teste importa apenas Frozen e compara contra JSON preservado, sem atualizar a baseline ou pedir ao Persistence ativo a resposta esperada. As duas listas contêm exatamente os mesmos 18 pedidos literais conferidos separadamente: negativos, limites de módulo, seeds além de 2^53, valores próximos de int64 com margem de soma, story/endless e clamps. Não há teste de overflow.

Reconferi com inteiros Python o seed efetivo, o módulo/XOR local, os clamps, a identidade, todos os vínculos ordinais de ID/célula/material/HP/tipo e os exemplos de dano parcial/remoção. O digest foi recalculado dos bytes UTF-8 da string canônica nativa, sem reserializar números ou Vector2i. Os logs da coordenação mostram probe 76/18 e compatibilidade 921/18/zero falhas em Godot 4.7.2. Não regenerei layouts nem implementei outro RNG, e não executei Godot.

O corpus continua finito e dependente do contrato de RNG/serialização do motor. Os exemplos são contratos puros de dados, não saves reais migrados. Não existe aqui dispatcher V1/V2, load/save roundtrip, recuperação segura dos deltas, distribuição retangular ou migração implementada. Pedidos diretos clampados usam o andar efetivo; não comprovam recuperação de save story no andar 0/13. O caminho antigo que limpa deltas não se tornou seguro por haver uma cópia do gerador.

Os consumidores ativos continuam inalterados; o módulo novo ainda não é selecionado por eles. Estes arquivos não participaram do Full03 anterior e não aprovam V2, arte, dispositivos/exportação, desempenho, publicação ou E1 concluída. O JSON irmão registra todos os hashes, casos, contagens independentes e limites.
