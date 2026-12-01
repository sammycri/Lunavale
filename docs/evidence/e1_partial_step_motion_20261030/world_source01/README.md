# Último passo parcial no World real — fonte01

**Preparado, não executado pelo autor.** O World normal e Main não foram alterados.

O derivado `world_partial_step01.gd` troca somente `move_actor` pelo helper experimental, usando `walkable` herdado. Expõe o algoritmo original via `super` exclusivamente como controle. Não lê alvo, arte, alcance ou ferramenta. O harness carrega o derivado depois da inicialização dos autoloads, evitando preload de Game antes de existir.

O ensaio reutiliza literalmente os controles já existentes de formas de contato (tronco, casas, arco e parede), rotas exteriores e travessia/parede nos12 pisos V1. Acrescenta início sobreposto em três pontos de tronco, quatro paredes da casa, margens realmente encontradas no lago e entrada da mina fechada/aberta. A geometria vem do World e dos catálogos reais; os controles isolados de formas continuam declarados como fixtures, sem fingir cenário Main.

Para cobre2×2 usa o piso V2 real, ID `ore:1:1:false:1`,12 pares de célula/direção, três offsets iniciais declarados,30/60/144Hz e velocidades112/176/420:324 aproximações de deslocamento. Começa no centro da célula exterior acrescido da fase e avança até o primeiro subpasso restringido. Não é caminhada por InputEvent nem simulação de inimigos. Cada atualização verifica pés transitáveis, distância não superior ao comando e igualdade bit a bit ao movimento normal quando todos os subpassos originais eram livres. Canonical layout, recursos e ledgers devem permanecer intactos.

R2 é apenas observação: registra a célula **realmente escolhida** pelo WorkIntent, distância corpo/célula, ocupante consultado pelo Grid e eventual mudança de seleção. Casos desfavoráveis permanecem nos dados e não são convertidos em sucesso. PASS de colisão não significa que R2, contato óptico, dano ou gameplay foram aprovados. Não modifica Q25, reserva, colisores, hitbox ou silhueta; nenhuma recompensa é concedida.

A sessão usa exclusivamente um caminho `user://partial_step_world_PID_TICKS/state.json`, novo, e exige Save5 privado salvar/carregar no domínio numérico. Restaura o autoload inicial e o save_override ao terminar, preservando os arquivos diagnósticos. Nenhum arquivo de progresso pessoal é consultado.

## Executar pela coordenação

```text
--headless --path ORIGINAL --script res://tests/probe_partial_step_world01.gd -- --evidence-root=res://test-results/e1_partial_step_motion_20261030/world01/native
```

Usar diretório novo. Não há modoGPU, screenshot ou fonte de arte nesta etapa. O relatório separa guardas de colisão e denominador das324 seleções R2. O índice congelado cobre referências literais GDScript/JSON; não é uma promessa de fechamento universal. Main, configuração pessoal e manifest normal são medidos antes/depois, sem pin histórico que bloqueie a publicação independente da enxada.

## Revisão do helper e limites

O helper mantém subpassos4px e ordemX/depoisY. Uma rejeição começa com posição transitável e oito bissecções guardam apenas pontos legais; não autoriza movimento por alvo. Destinos livres mantêm o caminho original. Partidas já em colisão conservam o passo normal em controles de um subpasso. O método continua baseado no predicado discreto de World e não prova varredura matemática contra geometria arbitrária menor que4px. Os testes usam a geometria existente e seus controles de não atravessamento.

Não se medemFPS nem se validam rotinas completas de NPCs, transições Main, minas com combate ativo ou contato metal/pedra. Esses são gates seguintes. Para testar em Main, a proposta mínima é extrair a criação do World em uma fábrica virtual (retorno `ValeWorld`, default `WorldScript.new()`), substituindo a chamada atual por essa fábrica. Um Main de revisão retornaria o derivado antes da configuração normal; isso evita copiar `_ready`, trocar nós já configurados ou perder referências de rotinas. É proposta somente: **não há mudança em Main neste lote** e a família de enxadas em publicação permanece independente.
