# Alcance sudoeste na borda direita do cobre 2×2

Nos dois corredores de teste, o aço chegava até 8,94 px aquém da rocha. A extensão move a picareta rígida e as duas palmas 5 px para a esquerda e 8 px para baixo. Dois recortes localizados conectam os punhos às mangas no impacto e no início da volta. O restante do corpo conserva a silhueta original.

O recolhimento passa por (−3,+4), (−1,+2), (−1,+1) e retorna ao quadro original aos 290 ms. A revisão de pixels encontrou as pegas conectadas e o aço fora da superfície depois do impacto. A janela de contato continua em 190 ms. O descanso e os pés mantêm o mesmo registro.

Em Godot, as duas sementes produziram 24 novos contatos na célula selecionada e preservaram os 544 contatos anteriores. Os 24 golpes pagos gastaram 4 de energia cada, com dano e recompensa esperados, uma marca e retorno ao repouso. Os 288 quadros antes do impacto mantiveram o corpo e a ferramenta originais, sem contato antecipado. Os gestos livres em todas as caminhadas continuaram sem custo, marca ou XP. [Prancha a 2×](southwest_2x.png) · [Auditoria das poses](raster01.json) · [Recibo nativo](native_receipt01.json)

O executor usa o projeto privado de sementes da décima rodada e o Godot em modo headless. O arquivo run_southwest_copper02.py recebe --godot e --suffix para criar novas saídas. As funções update_southwest, update_family e update_bundle integram a extensão com o atlas assinado e o resolvedor normal da bancada. A revisão local usou uma cópia isolada. [Pinos do atlas](art_receipt01.json)
