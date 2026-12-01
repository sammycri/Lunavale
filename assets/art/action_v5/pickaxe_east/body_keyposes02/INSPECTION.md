# Inspeção das fontes brutas: corpo melhor, C retida como impacto

Job `a1290a41-d1d2-4864-92d1-bff66a0292f4` retornou três PNGs64×64. Todos os downloads e SHA-256 estão em `source_frames/downloads.json`; nenhuma fonte foi pintada, deslocada, escalada ou registrada pela bbox. A continua o idle original literal. `evidence/raw_abcd_native_1x.png` é uma prancha de inspeção, não um spritesheet de produção.

**Parecer compartilhado com a coordenação:** B/D têm identidade, inclinação da coluna e joelhos mais convincentes do que o E11 quase estático do ciclo anterior. São referências melhores de atuação, ainda sem aceite de mãos/rig/ciclo. C é retida como impacto pelo punho junto à orelha; sua coluna/joelhos podem servir de base para braços próprios. Não descartar o corpo inteiro por esse erro, nem chamar o punho fundido ao rosto de uma empunhadura aprovada.

## Punhos realmente observáveis

| Fonte | Medição de palma/cuff | Oclusão e limite |
|---|---|---|
|A literal|Palma visível29,46, RGBA250,200,145,255.|O hint legado41,42 é transparente e `hand_authored=false`; não é origem de pegada.|
|B /00.png|Fist separado à frente/direita da face, região39..43×20..24; centro dos pixels de pele41,455;22,773. O ponto41,23 está na palma real, com cuff e manga ligados.|A antiga S37,265;15,558 cai no cabelo (pixel37,15=#5a2e20). Não existe camada de palma oculta recuperada dessa fonte. B só serve de preparo de **uma mão** até ser autorada a mão distante; não inventar segundo grip por estar sob o cabelo.|
|C /01.png|Um candidato de fist em≈31;27,5, região28..33×25..29, encosta/funde sua silhueta à orelha/face.|Sem par independente de duas palmas; a antiga S38,028;29,675 cai em contorno escuro no pixel38,29. Não medir bochecha como mão. **Sem contrato de impacto** nesta pose bruta.|
|D /02.png|Duas regiões de punho distinguíveis: próxima38..43×27..31 e distante47..51×29..34, com cuffs próprios. Centroides de pele≈41,093;29,426 e49,375;32,167.|Pontos propostos para a madeira P40,5;29,5 e S48,108;31,972 caem dentro dos punhos existentes, sem mover palma ou pixel. Foram escolhidos dentro das regiões de mão, não em pele aleatória da face. A composição rígida ainda precisa ser vista.|

`actual_palms_support_and_rig.json` contém os pixels floor/round dos pontos propostos: P deD amostra40,29 e40,30; S amostra48,31 e48,32, todos de pele opaca das regiões de mão. Os centroides são informação de inspeção, não sockets interpolados. As coordenadas antigas do guia não foram adotadas silenciosamente no retorno.

## Apoio: separar contato preservado de sola inteira

Nas três fontes, o alpha de toda a faixa y55..63 coincide com o idle original, e a sola próxima em y59/x30..35 preserva RGBA exatamente. O ponto distal do pé afastado38,52 também mantém RGBA e posição. Não há pé inteiro deslocado para baixo nem correção por offset.

Isso **não comprova os dois apoios inteiros**: o contorno/ink da sola afastada muda. Em y52, x34..35 mudam emB, x34..36 emC, x34..37 emD. Surgem respectivamente1/5/9 pixels de alpha do calcanhar/tornozelo afastado em y53..54. A ponta distal continua no lugar, mas o heel/sola precisa leitura artística de pressão/rotação, sem transformar alfa igual da faixa inferior em certificado de anatomia. Os pixels exatos estão no JSON.

Uma nova correção, se autorizada, deve preservar os contatos/mundo e resolver o desenho da sola localmente. Não mover todo o sprite para fazer a bbox parecer apoiada.

## Decisão e custo

- B/D: referências restritas melhores de carga/golpe; não são ciclo ou impactos aprovados.
- C: impacto retido; manter a coluna/joelhos como insumo possível de braços novos abaixo da mandíbula.
- Todas as três fontes brutas e A permanecem intactas. Sem retry ou nova geração.
- Cobrança confirmada2 incluídas, US$0; saldo845→843. Orçamento E original:4/6 consumidas,0 reservadas,2 restantes **sem nova autorização de gasto**. Ledger geral atualizado depois do checkpoint b5a0d86.

Próximo documento: `RIG_PROPOSAL.md`. Ele compara compor B/D pelas mãos reais com a alternativa75° para braços novos sobre os corpos bons. Nenhuma pintura, nova curva, GPU/input, preenchimento de intervalos ou publicação foi executada.
