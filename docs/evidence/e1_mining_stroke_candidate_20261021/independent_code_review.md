# BL-007.04 — leitura independente do gancho opt-in

21/10/2026. **Estrutura adequada para o piloto restrito E; aceite temporal/render continua separado.** Não executei Godot ou testes normais nesta leitura. Consultei Main, MiningStroke, perfil E, subclass da guia e `test_mining_stroke_flow.gd`. O perfil continua explicitamente opt-in: sem `mining_stroke_review_profile`, a produção usa Q25 anterior; nenhuma vista, corpo ou ferramenta foi publicada por este gancho.

MiningStroke captura cópias profundas das chaves e da ferramenta e não recebe alvo para decidir a trajetória. A posição das duas pegadas é reconstruída da mesma ponta/rotação/escala que serve à colisão; os limites da trajetória são locais à origem capturada. `intervals` recorta o tempo por nós e inclui a entrada no instante exato. No Main, segmentos são processados em ordem e candidatos dentro do segmento são comparados por tempo absoluto, com desempate estável por ID. O consumo precede os callbacks, e recusa por capacidade não deixa a tentativa repetir. A validação de origem/região, cancelamento e limpeza do estado preserva a intenção da ação; o perfil E incompleto não finge suporte às outras vistas.

## Achado confirmado e correção em andamento

A versão Main `ea9277eaf00a97227fd74f1eb1c0ea46a288de7527d9ad0c6deaef45bd292604` preenchia `active_mining_contact` com **preview futuro**, incluindo `contact_elapsed`. A subclass passava esse valor a `visual_time` como se já tivesse ocorrido impacto. Remover/mover o alvo no preparo podia congelar a ponta na antiga previsão enquanto a física continuava. A coordenação confirmou o achado e preservou pilot01, sem aprová-lo como reação dinâmica.

Na leitura posterior, Main `12eacc299a679da24fa9e5bba8486fce957e15dbd443fa419e467c84b217936f` introduziu `mining_stroke_contact_elapsed=-1`: ele só é preenchido após toque real e é limpo no começo/fim/cancelamento. A guia passou a ler esse estado confirmado. Isso corrige a autoridade pelo código; o parecer visual de alvo movido/removido ainda depende de pilot02. O relatório headless pilot02 lido no disco contém148 checks/zero falhas, mas não o executei nem usei suas contagens para aprovar imagens.

Há um resíduo de apresentação comunicado: quando a janela termina em MISS, `mining_preview` ainda devolve `active_mining_contact` inicial se `pending_tool_action` está vazio. Isso pode manter um retículo de minério removido na recuperação. Sem tempo confirmado, esse ramo deveria produzir preview vazio; com toque confirmado, pode conservar a marca do impacto. É separado da transação e da correção de congelamento.

## Limite ainda não reproduzido

O teste de LOS é feito no primeiro contato geométrico de cada recurso/segmento. Se só esse ponto estiver encoberto e uma porção posterior da mesma passagem tiver visibilidade, rejeitar a consulta inteira pode diferir entre um dt grande e trechos menores. **Hipótese de cobertura, não defeito demonstrado nesta leitura.** O caso de parede que encobre todo o percurso não resolve essa questão; requer um caso restrito de face parcialmente encoberta antes de afirmar invariância geral com LOS. Não foi sugerido ignorar obstáculo ou ampliar volume.

O fallback inclusivo do SAT já teve parecer próprio de61 verificações; aqui não se estende essa garantia automaticamente a visibilidade, mudanças de cena ou camadas gráficas. A guia desenhada depois do mundo e o corpo cinza são calibração explícita, não validação de braços, oclusão, anatomia, oito vistas ou ciclo artístico. A recuperação só deve inverter o prefixo efetivamente percorrido depois do toque **confirmado**, sem consultar dano novamente.

MiningStroke lido SHA256 `66bbadd15c45d19c30e5501793880a37bdeeea888d1171e8cdc596f1079d9cae`; Geometry `7927d5efe7a6244f6bc852d898396f7a01a58d77048003b11f5fcd1353bb7d2d`. Main e harness foram alterados pela coordenação entre as duas leituras acima, portanto não declaro estabilidade global desta revisão. O arquivo local `project.godot` do usuário permaneceu `5bb294f9`; nenhuma fonte normal, teste, arte ou runner foi alterado por QA.
