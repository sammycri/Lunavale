# MiningVisual — autoria local fixa e compensação única

`attempt01` registra **PASS1257**, saída0, zero warnings/erros,12 fontes iguais antes/snapshot/depois. São fixtures sintéticas opacas e verificações do helper: não é aprovação de arte, Main, input, gesto, contato ou publicação. A suíte independente e a integração Main pertencem ao QA e têm seus próprios dossiês.

O helper exige origem nativa autoral exatamente igual à do bind na fronteira `active_from`, avaliada em `captured_origin`. Recusa `canonical_native_origin_mismatch` mesmo quando uma ULP diferente por acaso gera o mesmo destino raster. A comparação de comandos continua exata após a compensação no feet recebido, sem epsilon ou mudança da tolerância de grips.

Preparo autoral recebe uma soma `(captured_origin-feet)/SCALE`, na mesma ordem Vector2 final do binder. O canônico já compensado não recebe outra soma. `configure` e `resolve` compartilham a rotina privada de composição: fases ativas passam por bind; fases inertes usam autoria compensada depois dos mesmos guards. Fontes fora do domínio físico continuam validadas como arquivos/recortes declarados. Quando um intervalo de frame atravessa o início do domínio, o primeiro ponto alcançável é pré-validado.

O unit agora constrói a autoria pela amostra local com origemZERO e reutiliza o mesmo clip/vistas em origens mundiais diferentes. Exercita configuração já deslocada, novos feet aceitos após a captura, lados da fronteira, retorno por visual_time, registro(0,0)/(0,2), origens negativas/fracionárias, guard acima de0,01, origem canônica nativa diferente mas raster coincidente e fontes fora do domínio. Sockets/camadas/perfis permanecem inalterados.

`before_local_delta/` preserva o helper/unit anteriores e o binder local recém-entregue pelo root. Seu `previous_unit_result.json` é cópia histórica do resultado existente, não uma execução do código antigo sob o binder novo. A tentativa nova é somente `attempt01`, com log real, resultado, execução e auditoria. Nenhum teste anterior foi reclassificado.

Somente `scripts/mining_visual.gd` e `tests/test_mining_visual.gd` foram editados nesta frente de runtime. MiningPose e seu teste são propriedade do root; módulos normais adicionais, fontes de arte, catálogo e `project.godot` foram apenas lidos/hasheados. Após PASS1257, os dois arquivos foram congelados para a medição independente.
