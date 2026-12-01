# Sessão de revisão — sete solturas E

21/10/2026. O launcher inclui E0..6, aceitas individualmente em autoria e controlador. Cobertura7/64; não inclui E7 em revisão, outras vistas de parada ou picareta/minérios experimentais. Título, prólogo e progresso separados permanecem no fluxo normal. Dash8 e três pilotos de enxada continuam disponíveis.

A verificação headless passou com quatro eventos de input, restauração dos catálogos e liberação da cena/áudio. A verificação Windows também passou com os mesmos controles e isolamento. Os relatórios registram os sete estados e os hashes lidos pelo launcher; isso não congela todas as dependências do runtime nem substitui avaliação artística humana.

A primeira verificação preservada em `startup_attempt01/` falhou porque o verificador ainda exigia cinco entradas e imprimia essa contagem antiga. As sete fontes já estavam montadas. O reteste corrige a expectativa para sete e expõe estados/hashes no relatório; não altera a arte ou relaxa isolamento. O progresso de cada verificação usa seu próprio slot temporário.

Use `./tools/play.ps1 -AnimationReview` e escolha Nova história. F8 alterna catálogos em repouso. Os manifestos normais permanecem intactos. A regressão de50suítes foi coletada antes da inclusão de E3/E5 neste launcher; sua prova permanece separada.
