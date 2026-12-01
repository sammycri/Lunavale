# Espada 8×4 no jogo normal

Proposta de suporte e patch inativo. O perfil candidato contém as 72 poses e os 380 PNGs já usados pelos três leitores privados. O preparo mantém as nove chaves, a densidade 47/56, o pivô e o registro norte. A troca de material muda somente o caminho de equipamento. O perfil candidato permanece com status `candidate` e a seleção normal exige um perfil inteiro aprovado com hash.

- `scripts/sword_action_family.gd` valida todo o conjunto antes de expor poses ou contatos. Decodifica uma vez e usa os helpers normais de textura e composição. O caminho de desenvolvimento verifica os PNGs de origem. O caminho de template existente verifica as texturas importadas.
- `scripts/sword_contact_geometry.gd` usa as quatro caixas estáveis e a interseção F32 no mundo com cálculo F64. O perfil guarda os números de autoria. O leitor calcula o raio N a partir da largura nativa para preservar o mesmo f64 do oráculo aprovado.
- `Main_disabled_proposal01.diff.txt` propõe só os pontos de chamada. O fluxo nativo de energia, recuo, som, recibos, recompensa e remoção mantém os mesmos bytes nas transações. O contexto capturado recusa reentrada e preserva tier e dano. Os efeitos vivem apenas no golpe corrente e são limpos no mapa, título e fim de ação. O corpo de `_draw` continua normal.
- A barra e o texto sobrepostos, os três flashes com distância da silhueta e o contato com a folha decorativa do guardião ficam no escopo conjunto BL-011.04. O patch conserva o comportamento observado do piloto até esse trabalho.

A bancada de ponte compara 2.592 preparações de pose e 2.304 contatos aos leitores e perfis já aceitos, inclusive antes/no/depois das chaves, origens fracionárias, fontes malformadas e ponteiro para perfil candidato recusado. A validação final no Main normal depende da revisão da ponte e do patch, do teste selecionado e da regressão normal na fila única. Nenhum teste anterior foi alterado e nenhum ponteiro foi criado.

