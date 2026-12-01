# BL-038 — Morcego e autômato da Aurora

O morcego prepara um rasante e trava a trajetória. A faixa no chão mostra a direção antes do voo. Ele passa rente ao piso, abre as asas para frear e volta à altura normal. O autômato planta o apoio, levanta a garra e golpeia uma área frontal. O corpo fica baixo na recuperação antes de voltar a andar.

| Padrão | Preparo | Esquiva e recuperação | Contato | Reação ao corte | Derrota e queda |
| --- | --- | --- | --- | --- | --- |
| Morcego | [Faixa](bat_01_preparo.png) | [Pouso](bat_02_esquiva.png) | [Rasante](bat_03_impacto.png) | [Recuo](bat_04_reacao.png) | [Asas apoiadas](bat_05_derrota.png) |
| Autômato | [Arco](machine_01_preparo.png) | [Garra baixa](machine_02_esquiva.png) | [Impacto](machine_03_impacto.png) | [Proteção do cristal](machine_04_reacao.png) | [Olhos apagados](machine_05_derrota.png) |

Os nove quadros de cada criatura usam posição de apoio constante. O recorte preserva a diferença de tamanho entre as poses. As fases usam animação de voo ou marcha, duas poses de preparação, contato, recuperação, reação a dano e derrota. O chão e a colisão definem o alcance da faixa e do arco, e cada ataque aplica dano no máximo uma vez. Os sprites foram produzidos com o ImageGen integrado e importados pelo Godot. [Morcego e prompt](../../../assets/art/e4_aurora_foes/bat_poses.provenance.json), [autômato e prompt](../../../assets/art/e4_aurora_foes/machine_poses.provenance.json)

## Validação

O teste `--e3-preview --aurora-ordinary-foes` entra pelo elevador no piso 8. Ele isola uma criatura real de cada tipo e mantém a vida original de ambas. Exercita o aviso, a mudança entre as poses de preparação, a esquiva sem mudar o alvo, a perda de vida no contato, o retorno à recuperação, o corte com a espada inicial, o saque no chão e a coleta por caminhada. A rota termina na escadaria de retorno. [Percurso gráfico](percurso_grafico.txt), [percurso sem janela](percurso_sem_janela.txt), [teste integrado](../../../tests/test_e3_exteriors.gd)
