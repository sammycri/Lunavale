# Nilo na prévia E3

Nilo tem repouso, partida, caminhada e parada nas oito direções. O norte conserva a folha e a bolsa de sementes no lado esquerdo do personagem. No perfil leste, o boné encobre a folha e o corpo encobre a bolsa distante. Sul e oeste preservam os desenhos do catálogo. [Oito vistas capturadas na loja](oito_vistas.png) · [Fontes e prompts](../../../assets/art/e3_nilo/provenance.json)

## Loja e praça

No balcão, Nilo pinça as sementes, devolve a porção ao saquinho e fecha a abertura. A conversa interrompe a triagem. No retrato, ele ergue um envelope antes de o jogador escolher se quer ver o estoque. “Outros assuntos” abre as opções de pedidos, presentes e lembranças. [Triagem na chuva](triagem.gif) · [Retrato animado](atendimento.gif) · [Diálogo em jogo](nilo_retrato_loja_seeds_2.png)

O percurso comprou quatro sementes por 48 ouros, recarregou na loja e conferiu a mochila. Nilo saiu pela porta na hora da pausa e voltou ao balcão na chuva. O percurso do quarto verificou o batente interno, a recarga à noite, a volta ao trabalho e a opção de recebimento. O reteste do depósito de Rui repetiu a entrega do frete à loja. [Comércio](03_sementes.png) · [Fachada](01_fachada.png) · [Volta ao balcão](05_trabalho_abrigado.png) · [Percurso gráfico](grafico.txt) · [Percurso da moradia](moradia.txt) · [Reteste do frete](frete.txt)

## Apoio em movimento

O ensaio conferiu 24 trechos retos nas oito direções a 30, 60 e 144 Hz. Em 17 das 21 viradas, o mesmo pé manteve contato com diferença projetada de até 1 px. Uma virada coincidiu com a troca de pé, e três soltaram o apoio que saiu do alcance da passada. Na retomada após parada curta, o apoio ficou no mesmo ponto. As 224 poses da caminhada têm sola de apoio visível no atlas. [Auditoria do atlas](auditoria.txt)

Para testar pela interface, abra `./tools/play.ps1 -E3Preview` e visite a loja de sementes no lado leste da praça antes das 11h25. Em tempo seco, Nilo sai para a pausa às 11h25. Na chuva, ele permanece no balcão durante esse horário.
