# Sete vistas de dash — produção após o piloto E

Autorização de coordenação em 20/10/2026, após aceite independente do dash E corrigido no controlador. Esta pasta cobre sul, sudeste, nordeste, norte, noroeste, oeste e sudoeste; não modifica a pasta E ou o catálogo de produção.

O orçamento pertence a `motion_v5/ledger.json`: limite total de 20 incluídas e US$0, com duas já consumidas pelas tentativas E. A reserva máxima para estas sete vistas é de 14 incluídas. A parada de corrida E tem orçamento e ledger próprios em `stop_east/`; seu consumo compartilhado não é atribuído a este lote nem ao kit BL-012.

## Recuperação e rastreabilidade

Cada subpasta tem o `request.json` salvo antes da chamada. O recibo e o ID são persistidos imediatamente depois, antes de aguardar. Não reenviar geração se o computador desligar: consultar o personagem/grupo e recuperar os quadros do job existente. `character_before.txt` registra o inventário anterior; `character_poll_*.txt` preservam consultas posteriores e `character_latest.txt` é a referência da ferramenta de recuperação.

`recover_sources.py <direção>` baixa somente URLs observadas de animações concluídas. Preserva os bytes de PNG originais e seus hashes em `downloads.json`, sem desenhar, reescalar, reposicionar ou alterar paleta. Reutiliza arquivos já baixados, conferindo o SHA registrado quando há um manifesto anterior. A referência neutra da própria vista deve coincidir exatamente em alpha/RGBA visível com uma posição única de padding. Um recorte comum 64×64 só é admitido se todos os nove quadros tiverem alpha zero fora dele; se não houver essa condição, o script recusa a construção do candidato, preservando as fontes para diagnóstico. Não há recorte por bounding box de cada quadro.

O candidato inicial mostra os quadros gerados 0–7 e fecha com a referência neutra00 exata. A fonte08 gerada permanece intacta para inspeção, mesmo quando tem deriva de paleta. `candidate.json` é entrada de uma bancada de arte, não integração do controlador. A seleção responsiva de poses e `phase_starts` deve ser escrita após inspeção de cada vista; índices e tempos do piloto E não são aceitos automaticamente para as outras vistas.

## Bancada e limites

`render_direction_review.gd -- --direction=north` (ou outra vista) usa `direction_gallery.gd`, que herda o Main real e chama `Main.draw_character` a 47 pixels lógicos. A única substituição de clip ocorre na memória do processo. A bancada mostra repouso, candidato e corrida lado a lado; três repetições de ação finita0,30s em90 quadros/30fps. Capturas e relatório ficam em `../evidence/directions/<direção>/`. A importação headless das fontes deve terminar antes da captura GPU; falta de textura ou qualquer erro no console invalida a tomada mesmo que os hashes sejam estáveis.

É uma bancada estacionária de fases controladas. Não certifica translação, input, colisão, pausa, campanha, desempenho ou dispositivos. O renderer, Main e sampler de produção continuam sob a coordenação. O lote só será integrado após revisão temporal independente; fontes antigas não são removidas.

O comando `--check-only` isolado da galeria não reconheceu o autoload `Game` herdado de Main. O smoke posterior instanciou a galeria com os autoloads reais do projeto, passou e liberou a cena. A captura GPU do norte também compilou e terminou sem erros. Essa limitação do modo de checagem não foi corrigida alterando runtime.

## Estado inicial

- Sul: job `8157711c-b1da-4a7d-8061-d06889ea1589`; fontes recuperadas, uma incluída; bancada/revisão pendentes.
- Norte: job `5088bbdc-92b0-483e-b683-977858010fca`; fontes recuperadas, uma incluída; primeira bancada90 quadros com fontes estáveis, parecer independente pendente.
- Outras cinco vistas: solicitações preparadas com a referência neutra própria e texto direcional correto; ainda não submetidas enquanto S/N são examinados.

S/N têm nove canvases originais64×80, referência exata em(0,8) e todas as margens do recorte comum(0,8,64,64) transparentes. Os contatos centrais e a compressão são analisados visualmente, não aprovados por contagem de alpha ou apenas pelo resultado técnico da captura. Nenhum novo dash foi publicado.
