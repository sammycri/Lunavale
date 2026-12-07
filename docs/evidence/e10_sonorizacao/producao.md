# Música e sons da campanha

[Avaliação do áudio anterior](README.md) · [Partituras e fontes](../e10_audio/partituras/) · [Ambientes e gravações de teste](../e10_audio/ambientes/) · [Tomadas e gestos](efeitos/)

## A música pertence ao lugar

A primeira manhã recupera de ouvido a relação ré–lá–fá♯ do antigo tema do vale. Piano, flauta e harpa passam a frase entre si. Na praça, o clarinete responde à marimba e ao pizzicato. A pedra e a água pedem densidades diferentes e o arranjo abre espaço para reconhecer o que acontece no cenário.

| Onde | Faixa | Duração aproximada |
| --- | --- | ---: |
| Fazenda do Recomeço | Fazenda do Recomeço | 73 s |
| Praça | Praça de Lunavale | 75 s |
| Aurora | Mina da Aurora | 83 s |
| Lago Sereno e Brejo Manso | Margens serenas | 71 s |
| Bosque e Verdelume | Entre folhas | 67 s |
| Pedra Clara | Pedra Clara | 68 s |
| Abismo | Sob a Aurora | 91 s |
| Superfície depois das 19h | Luzes acesas | 80 s |
| Casas | Sob o mesmo teto | 66 s |

O [controlador de áudio da campanha](../../../scripts/audio/campaign_sound.gd) faz a troca entre arranjos em duas vozes e guarda o ponto ao sair. A área precisa permanecer estável por 550 ms antes de trocar. Um retorno imediato pela porta conserva a frase. A música da festa toma a frente enquanto durar a visita e devolve espaço ao arranjo do lugar ao fechar. O prólogo conserva sua própria trilha. Sair para o título limpa os áudios da sessão. As novas faixas são composições originais e usam os instrumentos em CC0 registrados nas partituras.

## O gesto tem som e consequência

Ação, contato e resultado são momentos distintos. A mesma rocha recebe material próprio no toque e na quebra, enquanto o minério no chão só produz o sinal de coleta quando entra na mochila. A pesca diferencia linha, água, beliscão, fisgada, recolhimento, fuga e captura. A rede tem respostas próprias. Madeira, chão, pedra e relva têm tomadas alternadas. A mochila usa couro ao abrir e fechar. O item tem som quando a troca realmente acontece. O diário e a carta usam papel. Portas, baús e compras têm feedback local.

O catálogo de [efeitos](../../../scripts/audio/gameplay_cues.gd) indica variantes, prioridade e intervalos por tipo. Os quatro reprodutores de ação continuam compartilhados. O aviso de ameaça, a fisgada e o dano têm prioridade sobre passos, gestos comuns e confirmação de coleta. O armazenamento recente dos efeitos é limitado. O aviso visual da pesca e do combate permanece disponível com efeitos em zero.

## Profundidade e distância também se ouvem

O [ambiente do vale](../../../scripts/audio/world_ambience.gd) separa fundo de lugar, clima, fonte próxima e fauna. A chuva no chão muda ao atravessar para um abrigo. Na neve, o ambiente fica mais contido. Perto de água ou do poço, a posição muda o nível. Na mina, biomas e água ganham camadas próprias, separadas da trilha. Esquilo, lebre e pato usam gestos da própria simulação. Os festivais conservam o som de suas mesas e a prioridade de escuta da sequência de pedras.

## Provas

Os registros da entrega usam a campanha padrão e perfis descartáveis. O teste de [integração](../../../tests/test_e10_campaign_audio.gd) passou em 27 verificações de título, prólogo, foco, continuidade, sinais prioritários, retomada e festas. Também passaram 230 verificações de materiais e gatilhos, 23 de ambiência no jogo normal, 33 do componente de ambiência, 542 de som das festas e 369 de visitas e mesas. [Regressões](regressoes.json) · [Prova de materiais](efeitos/resultado.json) · [Prova de ambiência](../e10_audio/ambientes/prova_campanha.txt)

O [gravador de mistura](registrar.gd) usa o áudio enviado pela própria Godot, com posições e pedidos de efeitos controlados para que a demonstração possa ser repetida. Os dois trechos foram feitos com música em 50% e efeitos em 70%. A versão atual apresentou pico de amostra de 0,196 em escala de 0 a 1, com zero recortes ao longo do trecho. [Como soava antes](como-soava-antes.mp3) · [Um passeio pelo vale](um-passeio-pelo-vale.mp3) · [Medições](mistura.json)

A [prova do pacote](conferir_pacote.gd) carrega os recursos por caminho na versão exportada. A primeira passagem revelou a falta do parâmetro de repetição nos arquivos de ambiente. A campanha garantia a repetição pelo código. Os metadados agora também a indicam nas 23 camadas contínuas, e os seis gestos de fauna permanecem avulsos. Windows e Web passaram a verificação dos 204 recursos após a reexportação.

A versão Web completa abriu no Chrome em perfil separado. Um clique em Nova história iniciou o áudio do filme. Abrimos a confirmação de pular, chegamos à fazenda, pausamos, salvamos, voltamos ao título e retomamos pelo menu. A saída do navegador apresentou sinal no filme, na fazenda e na retomada. Os dois estados de título tiveram pico zero na janela medida. O medidor observou a saída do navegador e o Chrome rodou com o áudio do dispositivo silenciado. [Roteiro](navegador.mjs) · [Oito estados e validação dos pacotes](distribuicao.json)

A escuta final no computador do jogador, a resposta de cada aparelho físico e a leitura subjetiva dos arranjos continuam avaliações distintas das medições de nível, emenda, silêncio residual e sincronismo.
