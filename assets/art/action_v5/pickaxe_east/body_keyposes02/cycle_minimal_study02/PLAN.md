# Ciclo E mínimo — proposta, sem autoria autorizada

Recomendo construir a leitura **carregar → levantar → preparar a segunda mão → golpear → retirar**, usando A/B/L/C1/C2/D2. A física de `trajectory_proposal02/profile.gd` permanece literal:0,42s, ativa.40...70, C1→C2→D2, mesma ponta/alcance/PNG/anchors. Não transferir o aceite dos holds para animação. L ainda aguarda seu hold Main.

O limite deste estudo é **14 poses únicas**, não uma autorização para produzi-las:6 existentes e até8 novas propostas. Não gerar14 de uma vez. O primeiro gate solicitado é somente G1; o documento próprio descreve suas máscaras e palmas. Nenhuma arte, job, Godot ou GPU foi executado aqui.

## Apoio e fontes

A/B/C1/D2 vêm de `main_holds01/fixture.json`; C2 de `C2/main_hold01/fixture.json`; L da revisão01 e do fixture com a profundidade corrigida em `late_preparation_main_hold01/`. São as fontes reais, não o ciclo39 retido. Nas seis composições corporais, a última linha opaca é y59 e os pixels opacos nessa linha estão em x30..35. Isso fornece uma referência comum de sola, mas não certifica transferência de peso. Há diferenças legítimas nas botas acima dela. Pivô32,60, registro0,0 e escala47/56 continuam constantes.

O corpo de B mantém a cabeça alta e a carga; C1/L comprimem a coluna e os joelhos; D2 desce mais o conjunto cabeça/ombros. As pontes devem fazer essa compressão progredir. Não mover o canvas inteiro nem deslocar a ferramenta para compensar um corpo rígido.

## Quatro lacunas reais

1. **A→B: levantamento.** Uma mudança direta faria a primária saltar de29,46 para41,23. Proponho duas poses de carga, em torno de.065/.130(27/55ms), com joelhos/quadril conduzindo o levantamento e palmas próprias. Não são IK nem translação de A. A e B são os extremos existentes.
2. **B→L: descida e peso.** A rotação muda de−20° para60° enquanto o corpo comprime. Uma ponte em torno de.25(105ms) deve baixar ombros/cotovelos antes da L em.30(126ms). A secundária permanece livre e visível; o placeholder S=P de B não é uma palma medida.
3. **L→C1: fechamento real.** A mão livre de L(45,35) ainda está separada do grip. Uma ponte em torno de.355(149ms) deve mostrar sua aproximação e fechamento, com cuff completo, antes da C1 de duas mãos. Não ligar `secondary_active` sobre pele inexistente. C1 literal deverá aparecer na ponte anterior à ativa, por exemplo.39, e repetir exatamente na fronteira.40; essa pequena repetição é uma emenda de contrato, não congelamento de relógio.
4. **C1→C2→D2: palmas durante a descida/extensão.** Os três PNGs não cobrem o trecho inteiro. No modelo CPU ideal, existem lacunas abertas aproximadamente.42257...47027 e.54358...67691. As palmas não podem ser interpoladas enquanto o corpo fica parado. A quina em C2 deve ler como fundo de golpe e pressão; o ombro/coluna progride até D2 em vez de parecer um braço deslizando no casaco.

## Cobertura proposta, não fontes prontas

| Marco | Fase | Papel |
|---|---:|---|
|A / carga1 / carga2 / B|0 / .065 / .130 / .20|Preparação de uma mão e transferência de peso.|
|Ponte B–L / L / fechamento|.25 / .30 / .355|Descida da primária, secundária livre aproximando-se e agarrando.|
|C1 ponte / C1 ativa|.39 / .40|Mesma pose/camadas/vista/transform exatos nos dois lados.|
|G1 / C2|centro.451 / .50|Baixar as duas pegas com cotovelos articulados; G1 é o próximo gate único.|
|G2 / G3 / G4 / D2|centros.557 / .580 / .646 / .70|Abrir braços e transferir peso gradualmente para a extensão.|

As fases de G1..G4 são **centros de estudo da palma**, não `start_phase` aprovados. Os limites semiabertos de seleção só poderão ser escolhidos depois de existirem PNGs reais. G1/G2 podem usar o core C1/C2; G3 precisaria uma ponte corporal para a maior compressão de D2; G4 usa o apoio/atuação final de D2 com braços próprios. Não contar simples metadados como poses autoradas.

`measurements.json` divide o modelo ideal em37 partes, incluindo fronteiras singleton e intervalos abertos. As seis poses existentes não bastam; as quatro posições hipotéticas G1..G4, junto a C1/C2/D2, cobrem esse modelo com limiar de planejamento1,9px. **Não é PASS de Renderer:** usa float64 ideal e palmas calculadas que ainda não existem no PNG. O guard real continua2px, e nenhum limite é relaxado. A rasterização float32, pixels de pele, domínio mundial, cantos de round, fases reais de contato e a retirada precisam de preflight nativo posterior. Se14 fontes não resolverem, reter o plano; não abrir lote automático para esconder uma falha.

## Retirada e critério de decisão

O motor mantém a primeira pose atingida até.70 e depois reverte o prefixo percorrido. No vazio, comprime o retorno.70→0 em126ms; isso é mais rápido que os294ms da ida. Em contato cedo, a extração percorre somente o prefixo atingido. Reusar as células pode funcionar como recolhimento rápido, mas também pode parecer um filme rebobinado. Essa é uma limitação artística real: não corrigir com relógio falso, salto de fase, desaparecimento da ferramenta ou desenho diferente escondido no mesmo scalar.

O futuro piloto deve mostrar uma ação no vazio e contatos perto/longe com relógio real, pausa e retorno até A literal/idle. Se a retirada não ler bem, parar e decidir ritmo/gesto com a coordenação; desenhar mais células não corrige uma intenção errada. Antes disso, revisar apenas G1 estática e depois a sequência curta C1→G1→C2. Preparos novos, demais Gs, preenchimento de intervalos, ciclo e publicação continuam sem autorização.

Fontes24 antes/snapshot/depois idênticas. Custo executado neste estudo:0 jobs,0 incluídas,US$0;0 pixels de jogo novos.
