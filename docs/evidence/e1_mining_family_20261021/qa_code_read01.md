# QA independente — leitura dos consumidores da família

21/10/2026. Revisão somente de leitura, sem executarGodot nem modificar código. O parecer dos corpos está em[qa_raw01.md](qa_raw01.md); integridade numérica não o substitui.

| Fonte lida | SHA256 |
| --- | --- |
| `scripts/main.gd` | `85fd5ae5e7494ec457c2f3ae213b0651317dbb3db3b25021f21b955775a75528` |
| `scripts/review/mining_family.gd` | `f3c5759b216057068771dec8725af4d6eae3508ec8a386a3fb9f324ee7df1f94` |
| `scripts/mining_family_catalog.gd` | `335222681a9e914211cc54e7f995f95016a81033274bd930ec53d97cb07798c6` |
| `tests/test_mining_family_flow.gd` | `622abaa38a0dd72d9153c573fab2a21f6b218b2565481337c38c7b821bcab5fc` |
| `tests/mining_family_review_source.gd` | `e30b364552ec99a43724d76fca89ae00b9dd45eb74f35ddd738dc577aca964df` |

## Achado concreto encaminhado

O loader artístico de família voltou a chamar `decoded.load(source)` para PNGs. Esse caminho já produziuWARNINGImage.load no primeirostaticE e foi substituído por bytesPNG no loaderE. Avisei coordenação/integração para reaplicar apenas `file_exists` + `FileAccess.get_file_as_bytes` + `load_png_from_buffer`, preservandoRGBA, retângulos e hashes. É risco conhecido de diagnóstico/importação com arquivos recém-chegados; não alego que executei e reproduzi no loader atual. Este achado não invalida os35corpos ou exige geração.

**Correção conferida por leitura:** após liberação da coordenação, o loader passou para SHA256`26b56ba250f3637cc1f9ba766909ec66d250c0472eac1dc9b45f99baa95fcc0c`. A leitura agora verifica existência, obtém bytes e decodificaPNG; RGBA8/retângulos/hashes dos recortes continuam iguais. QA não executou motor. Main/harness permanecem no freeze acima; o resultado numérico parcial informado pela coordenação continua separado do aceite artístico.

## Contratos conferidos por leitura

- `configure_family` exige oito direções/quatrotiers completos antes de configurar; perfil de revisão aceita `pending`, publicação exige `approved` em família, clips e equipamento. O gate lê hashes dos arquivos e faz preparo das cinco chaves de todas as combinações. Não aprova arte por booleano.
- Captura mantém cópias profundas de intent/clip/views/hashes por ação e referências próprias das texturas selecionadas. O snapshot externo também duplica valores; trocar perfil/slot/tier depois não deve trocar o gesto corrente. Não há rehash de todos osPNG por quadro.
- Política própria está explícita: N/E/O/NE/NO contato140;S/SE/SO190; todos475. O normalizador só aproxima fronteiras por1ns. Main só usa esse relógio quando há captura da família/piloto; `ActionDefinitions` permanece420/210.
- Main carrega pointer normal desabilitado por padrão. Review completo tem precedência explícita; reviewE/stroke também sobrepõe produção. Pointer habilitado inválido falha fechado ao começar picareta. Limpar review conserva o gesto ativo e o próximo consulta o catálogo normal real.
- O consumidor usa entradas de teclado e a primeira divergência física do passo para encerrar aproximação. Spawn/offset são declarados antes; não há correção de posição/facing depois. Célula inteira é capturada; o efeito segue `resolve_tool_contact`, sem usar borda visual da ferramenta como autoridade estreita de hit.
- O oráculo do harness usa literal direção/tempo e `tick/rate`, não a função de seleção produtiva. Verifica chaves, contato,HP/custo, dois ciclos e liberação do lock. Há checkpoints1µs antes/exatos, pausa/cancelamento/chunk500ms, snapshot/tier/slot e troca/desocupação do ocupante atual da célula.
- HP20 é declarado antes da aproximação, com força real capturada1+tier. Isso conserva o minério para duas observações emlunar. Esses casos não provam quebra/recompensa; são deliberadamente ensaios de golpe/partição.
- Captura recusa fixture/headless e preservaPNG original de todo viewport por quadro. Registra transformação de canvas, pés de tela, destinos/bounds, camada, visibilidade, palmas e plano do minério. Galeria estática usaSemanticRenderer literal com apresentações56/47px e pés fixos; não encaixa ferramenta no alvo.

## Limites a verificar nos resultados reais

O total216casos/72N_A e a existência global de ambos osbranches são asserts do harness; a exclusão72 é decidida pela direção/condição. O relatório também registra o plano real por quadro. Portanto a QA final ainda deve conferir a geometria efetivamente observada por vista e osbranches emE/O, e não tratar a contagemN_A como prova automática da impossibilidade geométrica. `authored_occluded` é aceito pelo schema, mas só o olhar/composição comprova uma oclusão plausível. Cinco hashesRGBA distintos impedem idle repetido, sem provar qualidade, identidade ou mãos reais.

O aviso da coordenação sobreS permanece aberto: edge nativa próxima/acima da sola pode produzir contato baixo sem alcançar visualmente o minério. CorpoS isolado passa; só montagem e aproximação natural poderão julgar esse golpe. Não corrigir com deslocamento do herói/alvo, alongamento do cabo ou ajuste de câmera.

Li também `flow_smoke01/timeline.json` produzido pela coordenação:2835checks/oito casos/zero falhas/784quadros lógicos, `capture=false`, hashes estáveis, Main/harness iguais ao freeze acima. EscopoE/S×starter/lunar×60Hz×vazio/minério; dois tokens por caso e dois hits somente no minério,HP18starter/12lunar a partir20. É prova numérica parcial com fixture, não fonte visual nem execução própria deQA. Na captura futura o contraste deS precisa considerar o cabeçote inteiro e a superfície visível do minério, não só distância de uma âncora ao centro da célula.

Não vejo outro bloqueador concreto por leitura para montar as fontes e executar os gates reais. Não há aqui aprovação de captura artística, percepção humana emtempo real, publicação nem conclusão deBL-011.05.
