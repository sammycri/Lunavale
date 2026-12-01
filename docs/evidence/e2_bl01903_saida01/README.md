# BL-019.03 — Escadaria norte e retorno confirmado

Na prévia E2, os pisos 1 e 2 da Aurora têm escadaria junto a uma face norte da sala, acessível a partir da chegada. A seleção usa o layout e todo o elenco original do piso, inclusive entidades removidas. A posição permanece estável ao quebrar minério, abrir baú ou carregar o progresso. A busca conserva um caminho transitável entre a chegada e a descida com a célula da escadaria de retorno excluída. Geração, IDs e estado das recompensas continuam usando o registro anterior. [Busca e desenho](../../../scripts/vertical_slice_mine_terrain.gd) · [Integração](../../../scripts/vertical_slice_world.gd)

Ao pisar na entrada, o painel oferece **Continuar na mina** com foco inicial e **Subir para Pedra Clara**. Cancelar mantém a posição e exige sair da entrada para reabrir automaticamente o painel. A interação explícita pela tecla de interação também abre a confirmação perto da escada. A ação de subir registra o retorno e transfere o herói à superfície, onde o capítulo paga uma única vez. [Piso 1](01_escadaria_piso1.png) · [Piso 2](02_escadaria_piso2_toque.png) · [Confirmação com toque](03_confirmacao_piso2_toque.png)

| Ensaio | Resultado |
| --- | --- |
| Layouts gerados | 512 sementes com dois pisos cada. Em 1.024 pisos, a escada encostou em parede norte, ficou alcançável e preservou rota da chegada até a descida com a célula de retorno fechada. |
| Windows Compatibility, teclado e mouse | Novo jogo até a saída do piso 1. Cancelar, salvar na soleira pelo menu, continuar, afastar-se, voltar à escada e confirmar. A recompensa do capítulo foi paga uma vez. |
| Windows Compatibility, toque simulado em paisagem | Novo jogo, descida natural ao piso 2, salvar fora da soleira, continuar, abrir e cancelar a confirmação, salvar na soleira, continuar e retornar à superfície. |
| Outra expedição | A segunda geração em um dia diferente manteve o caminho até a descida, o baú acessível e a saída do primeiro piso. |

[Teste de história](../../../tests/test_e2_opening_story.gd) · [Variante de toque](../../../tests/test_e2_touch_story.gd) · [Teste da incursão](../../../tests/test_e2_mine_incursion.gd)

A amostra cobre o retorno dos dois pisos da fatia. A extensão aos demais pisos e a revisão do kit da mina seguem no BL-033. O teste de descoberta humana e o parecer visual estão em BL-022.03 e BL-022.04, na E7.
