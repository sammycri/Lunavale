# Correio de Volta no cenário

A [caminhada de doze segundos](caminhada.mp4) segue o visitante desde a rua até a mesa de escrever. A mala abre às 10h, a lona deixa ver o personagem quando ele passa por trás e os degraus do coreto conduzem ao palco. O teste parte de uma posição preparada às 9h59, oculta a interface e usa as ações de movimento da campanha em 60 passos por segundo. Captura 362 quadros em 30 FPS e amplia a imagem de 576 × 324 px para 1152 × 648 por repetição de pixels. É uma inspeção de movimento do cenário sem som. O [registro da caminhada](caminhada.json) indica as posições, os alvos e a opacidade. O [vídeo da mesa](../../../jogos/correio/mesa.mp4) mostra o gesto de separar e carimbar.

| O que observar | Amostra da cena |
| --- | --- |
| Descoberta | [Convite preso à fachada](visita-convite-porta.webp) e [mala em preparação](visita-post-montagem.webp) |
| Abertura e passagem | [Mala, moradores e carrinho](visita-post-aberto.webp) e [passagem atrás do tecido](visita-post-costas.webp) |
| Coreto | [Palco entre as colunas](visita-coreto-palco.webp) e [postal na grade](visita-coreto-prova.webp) |
| Casa | [Estante acima da cabeceira](visita-estante-0.webp), [postal e marca do segundo ano](album-folha.webp), [verso](album-verso.webp), [papel das andorinhas](album-papeis.webp) |
| Histórico e leitura | [Primeira edição](album-primeira.webp) e [janela pequena com texto ampliado](album-pequeno-reverse.webp) |

As capturas do cenário usam posições preparadas na cena da campanha candidata. A prova do coreto e a peça da estante são registros de apresentação preparados, e o álbum foi aberto com uma coleção de dois anos. O percurso que ganha as peças e as conserva em disco está no estudo de integração. Os [quadros](quadros.json) foram comprimidos sem perda e conferidos por seus pixels RGB.

## Acesso e controles

O [teste dos locais](../../../../../../tests/test_festival_sites.gd) passou por **8.820 verificações** em 72 sementes e três anos. Nos três terrenos examinados por inteiro em passos de 8 px, as bases ocuparam 163 pontos da grade. Todos os pontos restantes que antes se alcançavam continuaram ligados ao mesmo espaço. Houve 1.944 aproximações aos postos. As 216 posições de progresso antigo dentro das bases encontraram chão livre a menos de 30 px. O [registro](acesso.json) inclui a comparação com o mapa usado pelos moradores, o vão das colunas, a grade do coreto, a entrada da casa e as três reformas.

O [teste do álbum](../../../../../../tests/test_festival_album.gd) passou por **538 verificações** com renderização. Inclui controle, teclado e toque simulados, perda de uma seleção, segundo dedo, suspensão no meio da virada, peça comprada antes de participar e escolha entre dois anos. Nas quatro dimensões, de 720 × 400 a 392 × 208, as linhas cabem na página com texto comum e ampliado. Um corte observado no papel das andorinhas levou a uma frase mais breve na menor composição. O [registro do álbum](album.json) permite conferir cada obra e legenda.

## Tempo de quadro enquanto as pessoas chegam

A [medição inicial](tempos.json) compara a base anterior da campanha e a nova praça nas mesmas condições de dia, hora, posição e janela. Três pares alternados na RTX 3060 Ti, com 80 quadros de aquecimento e 600 medidos em cada uma de quatro vistas. Na praça aberta, a mediana dos p95 passou de 4,54 a 5,38 ms. O pico mediano passou de 53,02 a **109,13 ms** quando três pessoas chegaram. A atualização da simulação concentrou o custo. O [estudo de carregamento das passadas](../../../desempenho/passadas/README.md) identificara uma leitura síncrona de textura por morador. O resultado provocou uma investigação antes do aceite. Esta medição é provisória e antecede o fechamento da campanha candidata e de sua trilha.

## Após a revisão das animações dos moradores

[Seis execuções com o mesmo cenário](tempos_apos.json), três pares alternados na RTX 3060 Ti. Na praça durante o Correio, o percentil 95 foi de 5,33 ms e a mediana dos máximos passou de 109,13 para 11,86 ms. O maior intervalo individual foi de 18,91 ms, acima do tempo de um quadro a 60 Hz. O cenário preparado cobre a montagem, moradores e desenho com relógio reproduzível. A música iniciada pela tela de título fica fora dessa medição. [Estudo das animações](../../../desempenho/passadas/README.md). A [jornada da campanha](../../../integracao/jornada_principal.json) exercitou o piloto depois de integrado. Esses números descrevem o computador do ensaio.
