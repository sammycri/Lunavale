# Suporte inativo da família vertical da rede

O [perfil consolidado](../../../assets/art/net_actions_v1/family01.json) reúne 88 fontes e 88 chaves das quatro fontes privadas validadas, sem duplicar nem redesenhar PNGs. Conserva as oito aberturas físicas, incluindo o registro (0,2) de N. [Recibo](profile_receipt01.json)

O [leitor](../../../scripts/net_motion_family.gd) usa o mesmo caminho de texturas que as famílias existentes. Em desenvolvimento, exige PNG original assinado e dimensão literal. O caminho de recursos importados é usado em template. A família mantém um cache forte de texturas, prepara corpo e aro no mesmo pivô e resolve a abertura com posições correntes e linha de visão fornecidas pelo controlador. O leitor não inicia ações nem cobra energia.

A bancada compara todos os comandos de render e a geometria com o leitor privado, nas oito vistas e amostras 30/60/144 Hz. Ela verifica a ausência do ponteiro, carregamento da família inteira, recusa de uma família parcial, integridade das fontes e o caminho de recursos importados. Com GPU também compara RGBA dos recursos importados. Nenhuma exportação ou modificação de Main faz parte do ensaio.

```powershell
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_motion_family_candidate01.gd --output res://test-results/e1_net_normal_support_cpu01 --mode headless --timeout 180 --import-assets
python tools/run_scoped_candidate.py --godot '<Godot console>' --script res://tests/test_net_motion_family_candidate01.gd --output res://test-results/e1_net_normal_support_gpu01 --mode gpu --timeout 180
```

A futura proposta de Main deve partir do Main que a coordenação efetivamente aprovar. O runner legado e seu preflight são tratados no dossiê da vara. Este incremento mantém o ponteiro `assets/art/net_actions_v1/publication.json` ausente e não muda o jogo normal.
