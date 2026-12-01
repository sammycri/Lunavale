# Seleção padrão da bateria de toque

A proposta troca a linha de seleção de `tools/test.ps1` após a validação da correção de toque. O v12 continua no disco com seus hashes e seus resultados originais. O sucessor usa o mesmo inventário, a mesma ordem, os mesmos 31 relatórios protegidos e os mesmos critérios nativos. O comparativo estático encontrou duas mudanças de fonte em 84 posições. [Comparativo dos planos](touch_release84_plan_comparison01.json.txt) · [Manifesto dos sucessores](touch_release84_sources01.json)

## Ensaio integral privado

Com Main `514a4e22`, projeto `5bb294f9`, vara `c29b80a9` e rede03 `3723cd9f`, o seguinte comando verifica os arquivos preparados sem iniciar o Godot. A saída distingue a verificação das fontes preparadas do preflight do candidato ativo.

~~~powershell
python -B docs/evidence/e1_touch_emulation_order_20261112/run_legacy84_touch_candidate01.py --verify-staged
~~~

Em cópia isolada ou numa transação sob coordenação, instalar o adaptador `4b791647` no seu destino, materializar os dois scripts de teste do manifesto e copiar o [template do wrapper](test-touch-net-release84-candidate01.ps1.txt) para `tools/test-touch-net-release84-candidate01.ps1`. Manter `tools/test.ps1` apontando para v12 até a conclusão do ensaio. O wrapper sucessor oferece preflight somente leitura com `-PreflightOnly`. Usar outro caminho novo ao iniciar a bateria com Godot.

~~~powershell
& ./tools/test-touch-net-release84-candidate01.ps1 -GodotPath $godot -EvidenceRoot res://test-results/e1_touch84_candidate01
~~~

Depois do ensaio, restaurar o adaptador `fd781b80` e manter os artefatos nativos. Em cópia isolada, preservar a estrutura e as referências `res://test-results/` ao trazer a prova para o projeto. O relatório do worker deve mostrar 84 execuções, zero falhas, os 31 relatórios restaurados e o hash candidato no teste de toque e nas duas matrizes de plantio e rega. O wrapper também registra o estado antes e depois da importação.

## Aceite e troca do padrão

O [verificador da proposta](prepare_touch_default01.py) exige o ensaio focal restaurado da cena normal e os resultados da bateria integral pelo wrapper candidato. Confere o recibo, os logs, as três imagens do toque, o plano integral e o restauro dos 31 relatórios. A opção sem evidências só prova os hashes e as inversões. Para este ensaio, usar o caminho efetivo do wrapper no segundo argumento.

~~~powershell
python -B docs/evidence/e1_touch_emulation_order_20261112/prepare_touch_default01.py --focal res://test-results/e1_touch_normal_net03_tx01 --full84 res://test-results/e1_touch84_candidate01
~~~

Com `ready: true`, registrar os hashes e as cópias exatas de `scripts/touch_controls.gd` e `tools/test.ps1`, e a existência dos três novos destinos. A coordenação pode executar a troca sem ensaios concorrentes. Preparar os dois leitores e o wrapper, instalar o adaptador `4b791647` e rodar o preflight pelo wrapper explícito. Em seguida, aplicar a única troca de destino do [seletor padrão candidato](test_touch_default_candidate01.ps1.txt), SHA `82a6fbbc…`, e repetir o preflight por `tools/test.ps1` com evidência nova. Exigir as mesmas 84/31, a rede03 ativa e nenhum Godot iniciado nesse preflight. Só registrar a ativação após verificar o Main, o projeto, os dois ponteiros e os bytes do v12 contra os hashes de origem.

Se a transação precisar voltar, restaurar o seletor `9f562e1c` e o adaptador `fd781b80` com a execução de testes suspensa. Recuperar a existência e o hash anteriores dos três destinos novos. Remover apenas arquivos criados na transação que ainda correspondam ao manifesto. O preflight pelo seletor v12 verifica a restauração. O script de proposta prova a inversão exata dos dois arquivos substituídos e a auditoria focal comprova a restauração do adaptador após o ensaio.

## Validação posterior com espada e layout

A espada com layout tem um Main candidato próprio, `a40672cf`, e seu helper. A campanha de teclado com rede03 fixa `fd781b80` no toque. Quando a coordenação preparar a composição, criar uma nova bancada focal para confirmar Usar com o gesto autoral, a área segura, a barra e a cifra, e manter o caso de mouse real. A campanha combinada precisará conferir o adaptador `4b791647`, a mesma publicação da rede, o leitor da vara e os hashes da espada e do layout. [Ponte privada](../e1_sword_rod_net_bridge_20261112/feedback_bridge_handoff03.md) · [Campanha privada](../e1_campaign_sword_input_20261112/handoff_net03.md)

Para testar a composição na bateria integral, revalidar os quatro freezes que referenciam Main, preservando os dois pins de toque do sucessor atual. Rever o alcance da lâmina nas posições 52, 60, 65, 66 e 67, com atenção à linha de visão na integração e à aproximação por input na campanha. Aplicar os testes de contato da espada às versões que já verificam a abertura da rede03. A prova focal e a bateria de toque preservam seu escopo no Main `514a4e22`. [Inspeção das posições da espada](../e1_sword_rod_net_bridge_20261112/handoff01.md)

