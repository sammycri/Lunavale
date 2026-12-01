# QA independente — captura03, 30 e 60 Hz

**Publicação da família retida.** O contato visual K2 de SE e SW ocorre acima do minério; K3 chega à pedra depois do evento lógico. O defeito existe nos quatro tiers, nas duas taxas e nos dois ciclos. O resultado funcional e a integridade das capturas passaram, mas não substituem esse gate visual.

O parecer restrito das outras seis vistas (E/W/S/N/NE/NW) é favorável para as capturas examinadas. N usa ocultação autoral da ferramenta em K2/K3/K4: essa decisão foi julgada como oclusão de costas, sem certificar palmas invisíveis nem alegar que vi o cabeçote tocar a pedra nessa vista. A conclusão não aprova outras ferramentas, todo o combate, qualquer posição arbitrária ou percepção humana em tempo real.

## Evidência efetivamente examinada

| Lote | Casos | Originais decodificados | Crops únicos lidos visualmente | Pranchas lidas | Pares adjacentes auditados |
| --- | ---: | ---: | ---: | ---: | ---: |
| capture_review03_30 | 72 | 3.240 | 1.532 | 72 | 864 |
| capture_review03_60 | 72 | 6.336 | 2.140 | 72 | 864 |
| Total | 144 | 9.576 | 3.672 | 144 | 1.728 |

Li todas as células únicas das 144 pranchas nativas fornecidas, contemplando oito vistas, quatro tiers (`starter`, `copper`, `iron`, `lunar`), vazio/minério e as condições adicionais `ore_minus4` de E/W. Li a ordem por rótulos, índices, tempos e mapeamento de ocorrências dos originais; repetições byte idênticas não foram apresentadas como novos desenhos. Examinei ainda SE K2/K3 em ampliação analítica literal de 3×, sem interpolação, recentramento, alteração de pixels-fonte ou escrita em assets.

Não reproduzi MP4, não joguei a sessão interativa e não executei Godot. A avaliação é de sequência completa de quadros e cronologia, apoiada pela inspeção anterior ampliada dos rasters e das composições estáticas. Isso não é uma medição de conforto, fluidez percebida ou diversão por uma pessoa jogando.

Os manifestos estão identificados por SHA-256:

- 30 Hz: `68d31dc675a1` (prefixo; SHA integral no respectivo relatório de auditoria).
- 60 Hz: `cf17b738f2f2` (prefixo; SHA integral no respectivo relatório de auditoria).

`qa_manifest_audit_68d31dc675a1.json` e `qa_manifest_audit_cf17b738f2f2.json` registram zero falhas. O utilitário próprio `qa_audit_manifest.py` conferiu cada SHA de PNG, decodificou **todos** os originais e comparou seus pixels ao SHA da `Image` antes da fila do encoder. Conferiu também SHA das pranchas/células, mapeamento integral de ocorrências e transições adjacentes reais. A aprovação desses bytes não foi usada como aprovação de arte.

## Defeito localizado de contato

Em SE/SW K2, há fundo visível entre a extremidade metálica e a coroa do minério quando HP/energia já mudaram e o texto de contato aparece. K3 desce até a pedra. Não é uma exigência de atingir o centro do minério, nem uma proposta de transformar a ponta da arte em autoridade do hit: nas vistas NE/NW, por exemplo, tocar a face frontal é uma leitura válida. Aqui a separação da pedra fica visível na própria fase que comunica o golpe.

Exemplos literais para reprodução no material preservado:

| Vista/taxa | Primeiro contato K2 | Primeiro seguimento K3 | Repetição |
| --- | --- | --- | --- |
| SE 30 | `down_right_starter_30_ore`, único3, f12, 400 ms globais | único4, f13, 433,33 ms | únicos18/19 |
| SW 60 | `down_left_starter_60_ore`, únicos3/4, f24/25, 400/416,67 ms globais | único5, f26, 433,33 ms | únicos25/26→27 |

Os tempos globais incluem a espera inicial de 200 ms. O contato nominal da ação continua em 190 ms; a captura de 30/60 Hz o amostra aos 200 ms da ação. O evento não está atrasado por um erro de relógio: o corpo/composição K2 ainda não comunica o impacto no alvo. Os outros três tiers mantêm a mesma silhueta e o mesmo defeito; somente a rampa do metal muda. As capturas03 e seus originais devem permanecer históricos, inclusive após correção.

## Demais observações visuais

- E/W: cargas altas, mãos ligadas ao cabo, cabeçote chegando à face do minério e leitura de partição coerente nas duas relações naturais de plano examinadas. Sem nova soltura aparente na troca de tier.
- S: contato legível na parte superior da pedra; tronco abaixa e uma bota participa do esforço. K4 recolhe a ferramenta atrás da cintura e retorna ao idle; o cabeçote oculto nesse retorno não foi tratado como perda de textura.
- NE/NW: o cabeçote aparece junto à face frontal da pedra em K2. A revisão NW para projeção média permanece visível no tamanho de jogo. Não repete o espaço acima da pedra observado em SE/SW.
- N: carga visível seguida de atuação de costas e ferramenta oculta em K2/3/4, conforme autoria. Não inferi mãos/pegas por juntas projetadas. O contorno de seleção sobre o ator continua um remanescente conhecido de BL-011.04, separado deste reparo corporal.
- Nos quatro tiers e oito vistas, não observei novo cabeçote sobre rosto, cabo solto das mãos visíveis, arrasto abaixo das botas ou chave de recuperação presa nos dois ciclos e idle. Os materiais continuam legíveis sem mudança do comprimento do cabo. O texto temporário `tic` cobre parte do campo em alguns quadros, mas as poses/cabeçotes também estão examinados nas condições vazias e estáticas.

## Cronologia independente

`qa_boundary_audit.py` usa somente os índices inteiros das amostras e a taxa. O oráculo é literal e não consulta `expected_key`, seletor do motor ou tempos do perfil: 475 ms totais; E/N/W/NE/NW 0/100/140/180/400 ms, contato140; S/SE/SW 0/150/190/230/400 ms, contato190. A adoção desse ritmo nas diagonais é uma decisão própria de Lunavale, não uma medição atribuída ao Stardew Valley.

Os dois relatórios `qa_boundary_audit_68d31dc675a1.json` e `qa_boundary_audit_cf17b738f2f2.json` passaram 16.345 e 31.681 verificações, respectivamente. Conferem todos os ticks de ação, chaves, pendência, tier capturado, HP/energia antes/depois do contato, repetição e desbloqueio/idle. O resultado prova consistência da execução capturada; não elimina o defeito visual de SE/SW.

## Continuidade de evidência após autoria04

É aceitável reutilizar explicitamente a leitura das seis vistas sem defeito se a coordenação provar identidade byte a byte de seus clips completos, fontes, máscaras, metadata/timings e equipamentos, além do caminho relevante de renderização e harness. O perfil global pode mudar para incorporar as duas diagonais, mas não alterar essas seis vistas. Uma matriz funcional216 e estática32 da revisão04 deve confirmar a integração completa. A evidência final precisa identificar quais casos foram capturados03 e quais foram recapturados04; não deve chamar reaproveitamento de recaptura. SE/SW precisam dos novos gates cru→montagem→precisão→captura30/60/144 e da leitura explícita K1→K2→K3→K4/idle antes de publicar a família.
