# Tentativa retida: fonte observada inexistente

Esta primeira tomada preserva180 quadros e o snapshot exato do harness que os produziu. Não recebe aceite. `result.json` registra838 checks e uma falha: a lista incluía `res://assets/art/kit_v1/catalog.json`, caminho que não existe. O headless inicial fazia hash vazio sem testar a existência; durante a GPU, a cópia desse caminho foi recusada. A captura prosseguiu e terminou limpa, mas o pacote de snapshot ficou incompleto.

Não foi uma alteração artística/runtime. A coordenação exigiu corrigir somente o harness: obter o manifesto e geometrias por ProductionKit, verificar existência e SHA completo, e abortar antes de qualquer captura caso a auditoria/snapshot recuse. A tentativa seguinte usa diretório novo; estes PNGs/result/fontes não foram regravados.
