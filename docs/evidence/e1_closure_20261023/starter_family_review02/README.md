# Oito starters após o reparo E/S

23/10/2026. A [comparação conjunta independente](GPU_QA01/review01.json) aprovou a base visual dos oito starters e a próxima derivação de tiers. E02 corrige a leitura da face metálica e do bico descendente em2/3; S03 torna a picareta reconhecível em0/1. As outras seis entradas são literais. Isso não aprova a família8×4, rig global, minerais/mundo, dispositivos ou publicação normal.

## Fontes e provas

- [Manifesto04](manifest_ready04.json): oito valores trocados em E/S, preservando as outras seis entradas e metadados. [Delta](manifest04_delta01.json) e [QA de fonte](source_qa01/review01.json).
- [Main E02](../E_physical_Main01_qa/review01.json) e [Main S03](../S_physical_Main01_independent_qa02/review01.json): quatro casos/352PNG por direção, starter/60Hz, vazio/pedra e dois catálogos. Pareceres portáteis somente normalizam nomes da identidade exigidos pela bancada, sem ampliar esses aceites.
- [Execução da bancada](GPU01_root/execution01.json): headless valida os pins e recusa o renderer como esperado; GPU termina sem erros ou avisos,73PNG,269fontes externas estáveis,40bindings e cinco snapshots. PNGs decodificados preservam os pixels de readback.
- QA visual: nove pranchas originais dos oito em1×/2× e12estados críticos E/S ampliados, além dos dados de integridade. As73amostras registram foco; o harness congelado não possui aquisição ou latch contínuo. Não é um teste Main adicional ou reprodução humana ao vivo.

## Teste

```powershell
./tools/play.ps1 -MiningFamilyReview
```

Espaço: golpe;P: pausa;setas: passo;R: repetição;V: velocidade. A sessão mostra oito picaretas iniciais separadas do jogo/progresso normal. Para somente E ou S, `-MiningProjectionReview E` ou `S` continua disponível. A antiga bancada de nove materiais não contém estas novas bases.

Próximo passo no BL-011.05: retomar a identidade/composição de cobre, ferro e lunar usando esta base, depois expansão, reader8×4, rig e matrizes afetadas. A publicação será conjunta após os critérios da família completa; E1 permanece aberta.
