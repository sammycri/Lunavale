# Alternativa2: ponto25 e foco derivado deP — somente proposta

A correção explícita da coordenação fica incorporada: **selecionar pelo pontoP e limitar o próprioP ao interior do tile**, não limitar os pés como no planner01. Nada foi implementado.

Para a vista canônica entre as oito existentes, definirP=origem+25d em escala lógica própria; célulaC=floor(P/32), inclusive em negativos. Cada célula é meio aberta. O focoF=clamp(P,32C+[6,26]²); esforçoE=F−origem. C pode ser atual, lateral ou diagonal conforme a fração dos pés. Não promete sempre o vizinho diagonal. Ocupante/alpha/ID/tier não participam; a célula vazia produz os mesmos dados.

Se q=P−32C, então q∈[0,32)² e δ=clamp(q,6,26)−q tem componentes no envelope[−6,6]. LogoE=25d+δ:

| Vistas canônicas | Envelope fechado da distância | Maior desvio angular |
| --- | --- | --- |
| Cardinais |19..√997=31.575307 |atan(6/19)=17.525568° |
| Diagonais |25−6√2..25+6√2=16.514719..33.485281 |atan(6√2/25)=18.747791° |

O teto global real33,485281 é exato como envelope; alguns extremos de uma vista assinada são apenas limites por causa da borda superior excluída. Os desvios ficam abaixo22,5°: **o foco continua no mesmo setor8**, e não há esforço0, mesmo selecionando a célula atual. Isso não certifica contato de arte.

**Precisão proposta:** origemF32 capturada, contas lógicas escalaresF64 usando célula/remaindercurtos antes dofloor; nunca somarP emVector2 primeiro. Declarar domínio|origem.x/y|≤4096, suficiente para exteriores1600×1088, mina1280×832 e interiores1024×704. Foco/esforço escalares são dados; eventual projeçãoVector2 é representação, não seleção. Fora desse domínio o protótipo retorna indisponibilidade explícita, sem alterar dano normal.

A ressalva é necessária: em IEEE754F32, origem(16777262,16777262)+offsetdiagonal(17,677669525...) arredondaP para(16777280,16777280); clampP dá esforço(24,24), distância33,941125, maior que o teto real. É contraprova numérica fora do domínio proposto, sem Godot. Não gastar prova universal de mundo gigante nem introduzir epsilon/R2 para escondê-la. No domínio4096, as fronteiras inteiras inset6 são representáveis; o arredondamento de uma projeçãoF32 é de até0,000244 por eixo, separado da lógica.

**Ponteiro recomendado, sujeito à decisão Root:** a região clicável é a célula inteira que contenha pelo menos um dos oito pontos canônicos25. FormalmenteW(C)={h:floor((origem+25h)/32)=C}; admitir seW não vazio. Escolher entre as testemunhas a vista mais próxima da direção ao centro da célula, com desempate fixo. Assim cliques diferentes dentro do mesmo tile têm a mesma geometria, P continua25 e dentro deC, e os limites/setor acima permanecem válidos. Não usar raio ao pixel clicado ou corpo de minério. A célula atual também precisa de testemunha, não é sempre elegível.

SeW for vazio, recomendo manter o gesto livre com seleção direcional25 da mira capturada, registrando **pointer_target_accepted=false/fallback explícito** e mostrando a célula realmente escolhida na prévia. Não preservar a célula distante nem fazer fallback silencioso; essa política de rejeição/feedback precisa de aprovação antes do código. Admitir por mera distância25 à caixa do tile seria outro domínio: pode não conter nenhuma testemunha canônica e não deve ser acrescentado implicitamente.

Dependências: novo esquema opt-in e validador próprio, preservando WorkIntent3/planner01. O antigo validador rejeita este alvo próprio/min<6; não forjar intenção antiga. Primeiro piloto puro8vistas, negativos/frações/bordas, transições self/lado/diagonal, tiers/vazio, ponteiro/desempate/fallback, dados adulterados e limite de precisão. Só após decisão e QA, revalidar prévia/captura e consumidores, preservando LOS/evento/custo/tier/recompensa/save/cancel e famílias agrícolas já publicadas. Não tocar pesca/espada/rede. Anatomia, contato/oclusão, ciclos e família permanecem gates separados. **Nenhum módulo, testeGodot, arte, normal ou contrato vigente foi alterado.**
