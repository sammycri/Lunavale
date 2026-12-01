# Plano de parada — cobertura real antes de geração

Estado: **plano para revisão da coordenação; nenhuma geração adicional enviada**. Orçamento separado em `assets/art/motion_v5/stop_east/ledger.json`: limite 5 incluídas, 1 consumida, 4 disponíveis, US$ 0. Não usar o saldo do dash nem o da enxada para financiar esta frente.

## O que existe e qual é a maioria

O catálogo real `motion_v4/catalog.json` contém **8 direções × 8 poses de corrida = 64 entradas**. Não há durações por pose; cada entrada ocupa 1/8 da fase. `stop_coverage_inventory.json` enumera os 64 bitmap/recorte/pivô/registros e intervalos reais. A prancha `run_source_poses_1x.png` mostra todos, sem reescala ou recorte pela silhueta.

Só E/6 tem piloto aprovado: **1/64 combinações**. Dentro de E isso corresponde a 12,5% da fase, não a uma maioria demonstrada das solturas de jogadores. Os testes existentes forçam a pose 6 e não fornecem telemetria humana de frequência. Não se deve dizer que a pose 6 é a soltura mais comum.

Prioridade geométrica proposta: poses **0/1/2 e 4/5/6** das oito vistas, os dois meios ciclos com passada exposta, total **48/64 = 75% da cobertura uniforme de fase**. As poses 3/7, próximas à passagem vertical, completam as 16 restantes. Esses grupos ajudam a organizar autoria; não autorizam um clip a entrar em outro bitmap. Nenhuma maioria de uso real é afirmada sem medir uma sessão representativa. O objetivo final continua **64/64**, sem atraso no próximo comando.

## Estrutura para conter custo e preservar anatomia

Cada par `(direção, pose de saída)` terá uma microtransição explícita. O quadro inicial será o próprio frame original com seu recorte/pivô/registro completo; o último será o idle original da direção. Intermediários continuam em canvas/pivô/escala comuns. A seleção não pode pular para uma pose de apoio incompatível, percorrer outra passada em pé no mesmo lugar, mover o ator ou esperar a fase certa antes de parar.

Uma direção pode compartilhar **apenas poses intermediárias já assentadas e compatíveis** entre variantes, depois da revisão de cada entrada. As pontes da pose de corrida até esse assentamento serão autoradas e avaliadas por pose. Isso reduz imagens novas sem emprestar E/6 a outra soltura. Se uma ponte exige redesenhar todo o corpo, não fingir compatibilidade com metadata, esticar membros ou compensar por offset.

Usar Workbench gratuito para as pontes locais que realmente conservem cabeça, tronco e apoio; preservar fonte e receita de cada derivação. O custo monetário pode ser zero, mas há trabalho de autoria e revisão: não se presume que 63 variantes se tornem corretas automaticamente. Nenhuma direção pode ser simulada por espelhamento/reorientação de E.

## Ordem proposta e limites de geração

1. **Fechar primeiro E nas oito poses.** E/6 permanece intacto. O piloto oposto usa **E/2 real** como referência inicial e o idle E exato como destino, cobrindo o outro meio ciclo. Proposta: uma geração v3 de 8 poses, mesma escala nativa, custo esperado **1 incluída** pelo caminho já usado. Antes de enviá-la, salvar pedido com as duas referências reais; após retorno, persistir ID/recibo/reserva. Não usar o texto “exact supplied pose” sem fornecer a imagem correspondente.
2. **Derivar e revisar E/0/1/3/4/5/7 no Workbench**, cada entrada própria. Reaproveitar miolo assentado somente quando a ponte for anatomicamente válida e a sequência não relançar passada. Custo de gerações incluídas **0**. Se a primeira ponte difícil não passar, parar o lote e revisar a estratégia; não produzir dezenas de variantes ruins.
3. **Piloto frontal S/6 próprio**, referência S/6 e idle S, para testar o caso de pernas frontais e impedir rotação indevida para SE. Uma geração esperada **1**. Só depois de aprovado, autoria gratuita das outras sete entradas S e três taxas no controlador.
4. **Piloto W/2 próprio**, referência W/2 e idle W, para validar o apoio lateral oposto sem espelhar E. Uma geração esperada **1**; derivação/revisão das demais entradas W como acima.
5. **N e diagonais:** iniciar por uma única ponte difícil de cada direção no Workbench a partir das próprias fontes; só lotear os meios ciclos depois de esse contato/assentamento ser aceito. Manter a **quarta incluída como reserva** para a primeira vista que não puder ser resolvida com retoque local plausível. Escolher a reserva pela falha observada, não enviar oito trabalhos preventivos.

Plano esperado adicional: **3 incluídas + 1 reserva**, dentro das quatro disponíveis. O custo v3 é calculado sobre o canvas gerado e pode crescer. Por isso a fila é **um piloto por vez**: o recibo e o saldo remanescente prevalecem sobre a previsão de 1. Se um piloto cotar/consumir mais, recalcular os próximos e pedir decisão à coordenação antes de qualquer lote. Não prometer que as quatro incluídas garantem a conclusão artística de todas as vistas. Nenhum job foi solicitado por este plano.

Esta proposta evita 64 gerações e reserva IA para os casos que acrescentam informação: apoio lateral oposto, frontal e vista lateral própria. O restante exige autoria explícita, não um fallback para um gesto de outro pé. Se essa estratégia não conservar a qualidade, a coordenação deve rever orçamento/escopo artístico antes de continuar, mantendo a cobertura faltante documentada.

## Critério de aceite por entrada e fechamento

- Entrada idêntica à pose de corrida original, inclusive em posição fracionária, e saída no idle original; sem pixels movidos pelo importador para esconder emenda.
- Postura assenta uma vez, com pés plausíveis, braços relaxando e cabeça/bolsa sem perda de volume; não cria uma nova passada após assentar. Vídeo e quadros consecutivos em 1×, revisados fora do autor.
- Parada física imediata; a recuperação visual curta não desloca o ator. Movimento, dash, ação incompatível, mapa e título interrompem o estado. Pausa congela a fase, sem consumir a recuperação escondida no menu.
- Controlador precisa escolher a **entrada exata** e rejeitar entradas/direções não autoradas. A cobertura não se amplia só por aceitar índices JSON como `6.0`.
- Matriz **64/64 entradas × 30/60/144**, com poses nos limites de fase e posições fracionárias, snapshots/hashes antes/depois e zero falhas. Uma rodada lógica pode cobrir a matriz inteira; capturas gráficas devem mostrar cada entrada, reunidas em filmes por direção, sem abrir 64 sessões ou criar 64 jobs.

Só depois desses aceites a parada entra no catálogo normal e BL-011.03 pode ser reavaliada como completa. Até lá o estado honesto é: dash completo encaminhado para integração, parada parcial E/6 aprovada e demais entradas em autoria.
