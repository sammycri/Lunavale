# W0 AI01 — reter a sequência completa por oscilação de orientação

23/10/2026. **Leitura autoral: RETER a sequência completa W0→AI1→AI2→AI3→AI4→idle.** Job único `7e3130c3-bd6e-4847-baf7-28b9d93a12d6`, asset `36a97485-f1f7-5687-87b5-af52ed2657da`; cinco originais, dos quais quatro gerados, consumiram1geração. Nenhum arquivo de jogo foi modificado nesta análise e não houve nova geração, motor, controlador ou escolha de duração.

O lote melhora aspectos concretos da autoria anterior: a roupa revela peito/alça, a manga tem volume e o cuff/palma acompanham uma cadeia de braço mais articulada que o painel B03. A cabeça e a identidade permanecem reconhecíveis, sem capa triangular, membro órfão ou fundo. Isso torna alguns quadros úteis como insumo de estudo, mas não aprova a sequência.

O bloqueador é visível também nas pranchas1× e47px: **AI2/AI3 giram rosto, peito e ombros mais para a câmera que o próprio idle de destino; AI4 recua à orientação3/4 oeste.** A frente branca/alça ocupa um plano mais frontal, a face se abre e o contorno próximo do braço avança à direita, sobretudo no terceiro gerado. Depois o quarto fecha novamente esses planos. O gesto passa por um olhar/giro frontal e volta, em vez de simplesmente receber o repouso oeste. Essa oscilação da cabeça/tórax é o motivo da retenção, não a mera quantidade de pixels diferentes ou a paleta fora da união.

O recorte fixo `head_chest_fixed02_6x.png` localiza a passagem em x18–44/y4–48; a prancha de juntas x19–44/y23–50 mostra ombro/alça/cuff/pelve sem reenquadrar cada pose. O terceiro gerado chega a bbox21,4,45,60, enquanto o idle é18,4,43,60. Essa medida só localiza o volume observado: não será usada para mover/cortar a AI, e não é prova automática de anatomia. Não proponho alongar holds, antecipar idle ou entrar no controlador para esconder a oscilação. A sequência integral permanece retida, com todas as saídas preservadas.

## Integridade real e limites

| Verificação | Resultado real |
|---|---|
| Bookends próprios | W0originaleb110ff7 e idle9ee1831d inalterados; derivada nativa é exatamente o registro históricoW0+(0,1), todos4.096RGBA |
| Entrada retornada0 | PNG byte a byte igual à derivada registrada, SHA1d5e53f1…92526021; não é frame novo pintado pela AI |
| Arquivos | CincoPNG64×64RGBA, quatro gerados; zero alpha parcial ou pixels na borda |
| Chão/registro | Registro0 fixo em todos; sola emy59, linhas60–63 transparentes; suporte0x27–31 e geradosx27–32, sem fitting |
| Paleta | União dos bookends80cores. AI1/2/3/4 têm11/9/13/1cores externas, em39/41/48/4pixels. São dados para leitura de material, não reprovação automática nem licença para quantizar localmente |
| Endpoint | AI4 não é o idle literal:90diferenças visíveis, uma de alpha. O idle original continua endpoint obrigatório |
| Artefatos/execução | Inputs/raws/hashes estáveis; só pranchas analíticas fora de assets. Sem engine, desktop, serviço adicional ou animação temporal testada |

As90diferenças visíveisAI4→idle dividem-se em26na faixa de cabeça/face,46em gola/peito/braço e18em quadril/botas. A única diferença de alpha está em37,6. As3.287diferençasRGBA brutas do auditor01 incluem3.197pares em que ambos os pixels têm alpha0 e só oRGB invisível muda. `visible_witness02.json` separa isso explicitamente, sem alterar nenhuma PNG ou apagar o readback bruto. Não atribuo um defeito óptico a essesRGB invisíveis.

O pedido executado foi verificado em memória: dataURLs contêm exatamente os bytes da W0registrada e do idle literal, `frame_count4`, `no_backgroundtrue`, seed23102301. A API recusou `AI_request01` antes de criar job porque action excedia1.000caracteres. A root condensou para836caracteres em `AI_request02`, preservando a atuação pretendida; não é cópia textual da propostaaction02. O delta real está em `request_witness03.json`. Não há evidência de que a condensação tenha causado o overshoot. O recibo de conclusão declara1geração, sem campo monetário separado.

Não são atribuídos à AI a máscara manual1130/2966, cinco pixels de sola protegidos, camadas body_core/near_arm ou aceite herdado deA04/B03. Nenhum gate antigo foi alterado. **Este parecer não libera sequência, timing, controlador, cobertura, família ou publicação.** É recomendação autoral entregue à coordenação; revisão independente continua separada. Um eventual reaproveitamento estático de quadros deverá ser hipótese nova explícita, sem chamar esta sequência retida de aprovada ou fazer outro job automaticamente.
