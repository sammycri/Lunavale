# Emenda E com fontes reais e origens variáveis

O [probe final](attempt03_half_pixel/audit.json) passou **403/403 configurações**, com21 fontes estáveis e sem erros/avisos:256 origens de uma grade e147 próximas de limiares de arredondamento de meia unidade. Usa C1 literal, com a mesma pose/pega em todas as posições; não calcula novos sockets para cada origem.

O script lê a fixture dos holds E, duplica metadados somente em memória e acrescenta o predecessor literal da chave ativa. O perfil global C1/C2/D2 é o já usado na caminhada E. Este é um teste de compatibilidade do **endpoint** e do novo contrato. A agenda temporária não representa um ciclo completo ou aprovado; intervalos, atuação e entrada normal continuam com gates próprios. Não houve GPU, pintura, modificação de PNG, catálogo normal ou exportação.

Tentativas preservadas:

- `real_e_seam_attempt01.json`/`real_e_seam_engine01.log`:256 recusas `invalid_clip_metadata` expuseram o guard que exigia `int` onde a leitura JSON produz `float` integral. O diagnóstico de origem pegava por índice uma camada corporal e escrevia null; o campo `commands_equal` e a recusa continuam válidos, mas esse campo de origem não é evidência de posição. A versão do probe daquela leitura está preservada separadamente.
- [attempt02](attempt02_raw_integral/audit.json):256 configurações passaram após a correção dos números, mas9 avisos do leitor `Image.load_from_file` invalidaram o aceite dessa tomada. Foram corrigidos somente no leitor do probe, usando bytes PNG; não suprimir avisos do motor.
- [attempt03](attempt03_half_pixel/audit.json):403 configurações passaram com leitor corrigido, limiares adicionais e fontes congeladas antes/depois. Inclui snapshots do roteiro, helper, decoders, binder, renderer, perfil, fixture, PNGs e configuração do projeto.

A evolução do helper, incluindo comparação exata da matriz desenhada em vez de exigir igualdade dos últimos bits de um ângulo double, está no [dossiê técnico](../e1_mining_visual_contract_20261021/README.md). Nenhuma tolerância de pega foi ampliada.
