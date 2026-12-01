# Instalação conjunta no Main de ensaio

O [catálogo privado](../catalog01/README.md) carregou v3 pelo ponteiro normal ao iniciar a cena. A mesma cópia do Main recebeu, em progresso isolado, a família, as superfícies compiladas e o observador de contato do pacote de ensaio. Um pacote sem observador foi recusado antes de expor a família ou trocar a arte da pedra. O estado público da seleção levou somente os metadados.

As duas ordens do piso 1 passaram em 128 gestos a 60 Hz. Foram 64 acertos com marca e 48 quebras, nas oito direções e quatro picaretas. O cancelamento pelo menu e o retorno por Continuar passaram nas oito sessões. [Recibo](native01/receipt01.json) · [Laudos](native01/native_bundle_main01.zip)

O comando padrão de testes fixa os bytes do catálogo instalado. O despacho novo está materializado em uma cópia de ensaio. O catálogo instalado e seu ponteiro seguem na seleção v3.

O [ensaio com as rochas autorais](../authored01/main01/README.md) usa o mesmo ponto de instalação e as mesmas rotas.

~~~powershell
$work = 'docs/evidence/e1_mining_frame_integration_20261112/bundle01/main01'
python -B "$work/run_bundle_main01.py" --godot $godot --output test-results/e1_frame_bundle_main_repro
python -B "$work/archive_bundle_main01.py" test-results/e1_frame_bundle_main_repro test-results/e1_frame_bundle_main_archive_new
~~~
