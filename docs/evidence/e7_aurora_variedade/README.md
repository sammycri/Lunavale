# Três encontros na Mina da Aurora

Em 128 sementes, a distribuição percorreu os 12 pisos de cada mina, num total de 1.536 pisos narrativos. Em todas as sementes as estreias aconteceram nos pisos 2, 5 e 9. Os três encontros apareceram juntos no piso 10. O piso de entrada, as arenas e os IDs dos guardiões ficaram livres das substituições. [Contagens por piso](distribuicao.json) · [Verificador](distribuicao.gd)

A [bateria de combate](../../../tests/test_e7_aurora_roster.gd) abriu a cena de distribuição por **Continuar**, a partir de uma cópia da manhã 6 da [partida de vinte dias](../e7_comparativo_20_dias/lunavale/partida-validada.zip). Esse save antecede os três inimigos. O teste entrou nos doze pisos da Aurora, leu o elenco gerado, isolou um adversário de cada vez e posicionou os combatentes em áreas transitáveis do próprio piso. As espadadas usaram o atalho e a ação da distribuição. Os deslocamentos de esquiva usaram a colisão da mina. [Registro da execução](combate.txt)

| Encontro | Primeira aparição | Acerto e resposta observados |
| --- | ---: | --- |
| Escavador de Veios | Piso 2 | Uma investida na linha anunciada descontou 9 de vida. Caminhar para o lado durante a preparação evitou o contato. A parede encurtou o trajeto. Na recuperação, a espada reduziu a vida do escavador de 20 para 4,6. |
| Cospe-estilhaços | Piso 5 | O disparo descontou 10 de vida enquanto o atirador permaneceu no lugar. Uma esquiva lateral e uma cobertura real do piso evitaram o dano em provas separadas. Em outra prova, a espada matou o atirador com o estilhaço em voo. O projétil seguiu seu curso e ainda atingiu a personagem. |
| Sentinela de Ardósia | Piso 9 | A varredura descontou 13 de vida. A esquiva lateral evitou o golpe. Uma espadada frontal produziu a indicação **Bloqueio** e preservou a vida da sentinela. Golpes pela lateral reduziram a vida, e um contra-ataque pela frente durante a recuperação reduziu-a de 41 para 25,6. |

Cada ataque contra a personagem foi repetido em 30, 60 e 144 Hz, com contato e com esquiva. Para detectar contatos duplicados por golpe, a prova retirou a invulnerabilidade temporária do jogador entre as atualizações medidas. Ao ficar na área anunciada, o jogador sofreu exatamente um contato em cada caso. Nos seis cenários de cada inimigo, a direção comprometida se conservou até a recuperação.

O piso 10 apresentou as três espécies juntas. O primeiro piso e os pisos 4, 8 e 12 conservaram seus encontros anteriores. Após a derrota da sentinela, o recibo e a pilha de saque permaneceram ao salvar e escolher **Continuar**, e o elenco de sobreviventes voltou com os mesmos IDs e espécies. O teste percorreu também os 24 pisos de uma expedição de controle, que manteve os dois especialistas do Abismo. A regressão separada dos três guardiões passou com 9.339 quadros simulados e 6.780 eventos de entrada.

Além desses confrontos isolados, o [percurso da campanha](../../../tests/test_e3_exteriors.gd) partiu de **Nova história**, derrotou os guardiões dos pisos 4, 8 e 12 e chegou ao Abismo com os 18 capítulos e 18 recibos. A execução registrou 63.128 quadros e 60.588 eventos de entrada com o novo elenco integrado.

Para reproduzir a bateria, aponte `LUNAVALE_AURORA_ROSTER_PROFILE` e `APPDATA` (Windows) ou `XDG_DATA_HOME` (Linux) para a mesma pasta temporária vazia. O comando usa a pasta atual do projeto.

```sh
godot --headless --path . --script res://tests/test_e7_aurora_roster.gd
```
