# Revisão explícita da empunhadura E — ainda sem corpo aprovado

A sonda01 foi rejeitada com fontes preservadas. O guia posicionava o primário acima/atrás do ombro e mantinha o outro braço em profundidade distante. O retorno juntou pele/mãos ao rosto; repetir o mesmo pedido não corrige esse desenho.

## Geometria proposta pela coordenação, conferida nos pixels reais

**Mesma picareta e mesmo M**, sem alterar bitmap, escala47/56, rotação100°, pivô ou alcance. M nativo=(61,787234;45,702128), equivalente a ator+(25,-12).

| Âncora | Antes | Revisão proposta |
|---|---|---|
|Grip primário na madeira|(14,40)|(14,32)|
|Grip secundário na madeira|(14,28)|(14,24)|
|Ponta opaca|(24,9)|(24,9)|
|Punho primário no corpo|(32,995;30,471)|(40,873;31,860)|
|Punho secundário no corpo|(44,812;32,555)|(48,752;33,249)|
|Separação entre punhos|12px nativos|8px nativos /6,714 lógicos|

Os dois novos grips são pixels de madeira opaca originais. A mão primária avança para a frente do ombro, em vez de se dobrar para trás perto do pescoço. A separação8 permite duas palmas pequenas com cabo legível entre elas; ainda exige conferir a pegada em1× com corpo real.

A cauda também precisa de uma revisão explícita de profundidade: **frente y0..32 e cauda y33..55**, com o mesmo transform. Manter o recorte antigo só depois de y40 deixaria a madeira entre os novos grips e a cauda atravessar pescoço/cabeça novamente. Os novos segmentos cobrem integralmente a mesma vista, sem sobreposição ou pixel eliminado.

## Guia corporal alternativo

`geometry_analysis.json` contém todos os18 pontos e os comprimentos. Proposta de contato:

- Fonte protegida literal para o próximo contato: **E/11 do body_atlas, rect(64,128,64,64)**, não E/7 ou E/8. Cabeça/rosto(41,23), pescoço(34,29), conforme o corpo de referência. Não deslocar essa cabeça para acomodar o punho; verificar separação de contorno em1× e rejeitar se a mandíbula se fundir com a mão.
- Ombro próximo(34,31) → cotovelo(34,5;38) → primário(40,873;31,860): braço7,018 +antebraço8,850 =15,868px nativos. Punho está6,873px à frente e0,860px abaixo do ombro.
- Ombro distante(35,32) → cotovelo(42,36) → secundário(48,752;33,249): braço8,062 +antebraço7,290 =15,352px. Cotovelo e punho à frente, sem membro esticado por escala.
- Neste **contato estático** bacia/joelhos/pés de E/11 ficam intactos: bacia(31,45)/(34,43), joelhos(31,52)/(36,47), pés(31,58)/(37,51). O golpe pesado completo ainda exigirá autoria de flexão e inclinação em seu ciclo próprio; não alegar que esta postura de referência já prova esse ciclo.

O antebraço próximo cruza o braço superior distante em aproximadamente(38,60;34,05). Nesse cruzamento o antebraço próximo precisa manter contorno contínuo **à frente**; o membro distante termina e reaparece por oclusão, sem formar um terceiro braço. A revisão independente mediu ângulos internos de cerca de50° no cotovelo próximo e128° no distante: compactos, porém possíveis. Isso favorece testar a autoria estática, não aprova corpo, sockets ou próxima geração.

Trata-se de proposta anatômica a revisar, não de prova de que o modelo desenhará os braços assim. **Nenhuma fonte existente foi declarada compatível só porque a matemática dos sockets passa.** Conferi as poses6..11 da enxada: não há uma que tenha ambas as palmas nos novos pontos. E/8 tem um corpo inclinado útil como referência de peso, mas também precisaria de autoria dos braços; não copiar seu bitmap inteiro como uma pose de picareta aprovada.

## Referência e estratégia corrigidas antes de outra IA

1. Autorizar/produzir primeiro um **único corpo de contato gratuito no Workbench**, com as duas mãos nesses grips e os cotovelos acima propostos. Usar literalmente E/11 como fonte de cabeça/tronco/roupa/bacia/pernas protegidos; E/7 ou E/8 são apenas referências visuais de peso. Redesenhar somente os braços permitidos, a partir das mangas e com espessura constante. Preservar a fonte e a receita. Não misturar pixels/cabeça de outro quadro. Se exigir trocar tronco/cabeça ou inventar um terceiro membro, rejeitar.
2. Compor esse corpo com a mesma picareta em1× no Main, mãos/antebraços frontais em camadas explícitas. Aprovar anatomia/contato e, então, usar **esse corpo vazio, já em postura de contato**, como referência da próxima sonda. O primeiro esqueleto enviado deve corresponder à imagem de referência real; não continuar usando o idle de mãos baixas como âncora visual de poses de duas mãos.
3. Nova sonda, somente após revisão: **três poses próximas ao contato** (pré-impacto, contato, recuo), sem grande overhead nesta verificação de empunhadura. O levantamento completo ficaria para o ciclo após o contato aprovado. Isso separa a falha de anatomia da ambição de três poses muito distantes.
4. Profundidades explícitas no próximo guia: torso central; ambos antebraços/punhos à frente do cabo; cabeça acima deles no eixo de profundidade. O guia anterior deixava LEFT ARM/ELBOW no plano distante do template, contribuindo para o punho oculto. A perspectiva deve ser revisada com os18 pontos reais, não alterando z_index para pôr uma mão errada por cima do rosto.

**Nenhuma nova geração enviada.** Uma segunda sonda custaria2 incluídas: total4/6, deixando2. O ciclo15poses custa4; portanto nova sonda + ciclo levariam a8 incluídas totais, acima do teto atual6. A coordenação precisa rever o plano/orçamento antes dessa combinação; não reservar ou consumir as quatro restantes automaticamente. A opção gratuita de autorar e revisar o contato continua dentro de US$0/0 gerações.

O ciclo4 permanece bloqueado, assim como qualquer catálogo normal, tier ou direção adicional. `geometry_fixture.json` é apenas um diagrama: usa o corpo11 intacto como referência **incompatível** e não o classifica como corpo novo aprovado.
