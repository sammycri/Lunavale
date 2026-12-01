# Ativação reversível da vara

O [ensaio no Main](normal_rehearsal_review02.json), o [raster das oito vistas](vertical_candidate_native_gate02.json) e as [84 suítes com conferência independente](rod84_independent_review01.json) passaram. O Main anterior, a configuração pessoal, a ausência do ponteiro e as 27 saídas fixas foram restaurados ao terminar o ensaio. A ativação permanente segue o procedimento abaixo.

## Conferir a evidência das 84

Da pasta do projeto, após a transação terminar e restaurar os arquivos:

```powershell
python -B ./docs/evidence/e1_rod_normal_support_20261111/review_rod84_rehearsal01.py res://test-results/e1_rod_normal_support_20261111/release84_rehearsal01 --receipt docs/evidence/e1_rod_normal_support_20261111/rod84_independent_review01.json
```

A revisão relê os quatro estágios, a ordem das 84 suítes, cada log e os quatro relatórios nativos finais. Ela verifica os hashes, as 27 saídas fixas, o Main do ensaio e o recibo de restauração. O diretório `test-results/` é ignorado pelo Git. No checkpoint, guardar a revisão resumida com os hashes do recibo e do relatório bruto, além do [roteiro da transação](rehearse_rod84_02.py) e suas [instruções](transaction84_handoff02.md). O worker 02, a ponte, as quatro closures sucessoras, o perfil, as texturas e o leitor já fazem parte do histórico.

## Ativação e encaminhador

1. Conferir o Main base `03559686`, o encaminhador base `a69466b3` e a ausência dos arquivos `assets/art/rod_actions_v1/publication.json` e `tools/test-rod-release-v10.ps1`. Registrar o hash e guardar os bytes de `project.godot` fora do repositório. Conferir a aplicação dos dois patches a partir desses bytes.
2. Em ensaio reversível, preparar o Main `6ce34156`, o ponteiro `c29b80a9` para o perfil 02 `689b7018` e copiar a [proposta do wrapper](test-rod-release-v10_proposed02.ps1.txt) byte a byte para `tools/test-rod-release-v10.ps1`. O wrapper esperado tem SHA-256 `7793d10ba1bec563f9ef6179b1844ba80f464205af3becb19c0f61ee0081ec98`. Usar o [patch do encaminhador](test_forwarder_proposed01.patch) para verificar também a rota padrão.
3. Executar a rota padrão com `-PreflightOnly` e uma pasta de evidência nova. Passar um Godot inexistente para comprovar que o preflight resolve Python e valida Main, ponteiro e plano de 84 sem depender do Godot. Exigir `InstalledReleaseVerified` e `SourcesStable` verdadeiros, `GodotStarted` falso e `GodotResolved` vazio. Para validar o wrapper completo, usar outro diretório e um Godot real sem `-PreflightOnly`. Conferir `wrapper_report.json` e a execução das mesmas 84 suítes.
4. Se houver falha, restaurar o encaminhador e Main pelas inversas conferidas, remover apenas o wrapper e o ponteiro cujos bytes coincidam com os do ensaio e recuperar `project.godot` de sua cópia privada se necessário. Se todos os gates passarem, registrar os quatro caminhos de ativação no mesmo checkpoint. O encaminhador anterior chama o worker v9, que exige Main `03559686`, então os quatro caminhos precisam andar juntos.

Exemplo da conferência do encaminhador já preparado:

```powershell
pwsh -NoProfile -File ./tools/test.ps1 -PreflightOnly -GodotPath 'Z:\invalid-godot.exe' -EvidenceRoot res://test-results/e1_rod_normal_support_20261111/default_wrapper_preflight01
```

O [wrapper sucessor](test-rod-release-v10_proposed02.ps1.txt) passou no parser do PowerShell e em fixture isolada. A fixture verificou preflight com Godot inexistente, recusa de Main ou estado ativo divergente, recusa de ponteiro ausente ou alterado e verificação das contagens. O preflight com os arquivos reais passou durante a ativação temporária da vara. O recibo local `wrapper_preflight01/wrapper_report.json` tem SHA-256 `9eb8b12b7053b0c76739aaf9e49cf111fcfbe214858d46e9bf8fcf20493a5545`. O wrapper registrou Main, ponteiro e script idênticos antes e depois, com Godot ausente e sem importação. A chamada pelo encaminhador padrão continua vinculada à ativação proposta.

## Próximo Main com rede

A [bancada de coexistência proposta](test_rod_net_normal_smoke01.gd.txt) exige o Main conjunto `514a4e22` e a seleção dos dois perfis pela inicialização normal. Ela usa a rota leste verificada do lago e uma chegada declarada no bosque. Verifica a coleta de um peixe, a troca para rede enquanto a vara se recupera, o gesto da rede, a pausa, a troca de volta para vara e o gesto seco. As duas rotas usam a mesma cena e progresso privado. Após o ensaio da vara, copiar a bancada para `tests/test_rod_net_normal_smoke01.gd` e executar com `--evidence-root` novo. O modo gráfico também recebe `--capture` e espera cinco imagens. A bancada é aditiva à matriz de regressão.

Se a vara já estiver ativa ao testar a rede, preservar seu ponteiro byte a byte e testar a ponte da rede sobre o Main da vara. A aprovação do Main conjunto exige repetir a matriz de 84 no novo Main e acrescentar as regressões da abertura da rede e da coexistência. O worker 02 da vara fixa `6ce34156` e serve de fonte histórica para a próxima ponte. Os casos antigos que acertavam fora do novo aro da rede precisam de provas sucessoras de acerto no aro e recusa na posição antiga.
