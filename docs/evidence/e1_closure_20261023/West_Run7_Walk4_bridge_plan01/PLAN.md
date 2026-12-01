# Próxima parada oeste: Run7 → Walk4 → ponte própria → idle

**Recomendação: viável como um único piloto artístico, ainda sem candidata ou aprovação temporal.** Li os sprites e as pranchas do diagnóstico anterior em1×/CPU47 e ampliação. R7 já recolhe a perna livre, com braço/cuff baixo; W4 mantém essa fase do braço e recebe o corpo sem iniciar outra passada. O trecho W4→idle exige uma ponte corporal nova. W0, AI1 e AI4 antigos não são fontes da proposta, nem seus aceites se transferem aR7.

| Bookend próprio | SHA inicial | Canvas / pivô / registro | Bbox registrada, exclusiva | Alfa inferior registrado |
|---|---|---|---|---|
| R7 `dash/left/07.png` | `be32a31c…53b38e` |64² /32,60 /0,2|18,7–44,57|y56, x29…33|
| W4 `walk/left/04.png` | `f614d7d4…514ac9` |64² /32,60 /0,2|20,7–41,60|y59, x27…31|
| Idle `idle/left/00.png` | `9ee1831d…81b1e` |64² /32,60 /0,0|18,4–43,60|y59, x27…32|

São medidas de alfa, não contato físico ou rig. R7→W4 desce três pixels nativos na extremidade inferior (≈2,52px com fator47/56); os braços ficam relacionados, mas a recepção ainda precisará de leitura temporal. A região inferior fixa y46…59 passa de bboxx28…44 para24…37: há recolhimento da perna livre, sem licença para mover o ator ou acrescentar quadros de corrida. Não incluirR0 apósR7, percorrer o loop parado ou compensar por bbox.

## Desenho necessário no terminal

W4 é estreito e mais lateral: o tronco/braços em y26…45 ocupam bboxx25…38; idle abre parax24…41. A cabeça registrada começa emy7 e termina emy4 no repouso. A ponte deve distribuir essa recuperação por cabeça/pescoço, ombro curvo, tórax emdois planos, alça, pelve e cadeia braço→cotovelo→cuff/mão. Evitar alongar o corpo inteiro para subir a cabeça ou só colar uma frente nova no último quadro.

Manter o apoio na mesma faixa y59, com os cinco pixels de sola comuns x27…31 como referência visual; não são pins que um serviço AI prometa preservar. O outro pé pode assentar e girar até a postura idle, sem reabrir joelho/novo impulso. W4 e idle compartilham50 cores opacas, união79; W4 tem21 exclusivas e idle8. A exposição de frente oliva/tecido teal precisa acompanhar a rotação, sem troca seca de roupa. Paleta e contagem de alfa não aprovam anatomia. Os metadados `hand24,42/hand_authored=false` são defaults, não medições do punho.

## Menor proposta de autoria, sem executar

1. **Uma cópia nativa gratuita** de W4 para canvas64² registrado, com translação fixa(0,2), sem escala/fitting. RGBA esperado em memória: `dest[x,y]=source[x,y−2]` para y≥2, zero nas duas primeiras linhas. SHA dos4096RGBA esperado `2d10359252952954ea681295107fcdff238699b32cdfc6d04fba0b16ee358d32`. As duas últimas linhas rawW4 são RGBA zero: não se perde pixel visível. O original permanece intacto; nenhum PNG foi criado aqui.
2. **Um job PixelLab animate_image**, first=esse W4 próprio registrado, last=idle literal;64², quatro gerados mínimos, fundo transparente. Solicitar parada curta de corpo inteiro, giro lateral→3/4 contido no destino, braços conectados e sola estável, sem passada extra ou abertura quase frontal além do idle. Serviço devolverá input0+quatro gerados. Não garante último quadro idêntico ao idle; comparar todos e usar endpoint literal se houver futura candidata.

Orçamento proposto:1operação nativa gratuita +1job AI de4×64² = **1 geração incluída**, US$0 previsto na cota; custo real só após autorização/recibo. Nenhuma repetição automática. Se a sequência oscilar como no W0 antigo, reter antes de timing/controlador; não ocultar com hold, crossfade ou seleção silenciosa.

Antes de usar qualquer intermediário: comparar fonte normalizada4096RGBA, alpha/chão/volume/roupa e toda a cadeia corporal em1×/47px, sem inferir igualdadeGPU a partir da translaçãoCPU. A costura W4raw+registro2 versus inputnormalizado+registro0 também precisará de prova gráfica própria. Somente depois decidir fonte7, poses, duração e probe30/60/144. Este plano não gera job, timing, candidata, nova arte, cobertura ou publicação.
