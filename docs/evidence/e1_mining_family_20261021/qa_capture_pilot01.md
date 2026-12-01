# QA exploratória — dois ciclos sul/norte a 60 Hz

21/10/2026. Li as oito pranchas completas de `capture_pilot01`, 352 quadros em ordem, cobrindo S/N × starter × vazio/minério a 60 Hz. São leituras de quadros/timestamps, **não reprodução assistida de vídeo nem teste humano de sensação em tempo real**. O ensaio ainda não é a captura final do freeze 03.

Auditoria independente em [qa_capture_pilot01_audit.json](qa_capture_pilot01_audit.json): os SHA dos 352 PNGs originais e das oito pranchas coincidem com o manifesto; a timeline também coincide, zero divergências. São quatro casos de 88 quadros, com dois gestos, idle antes/entre/depois. Li o relatório da coordenação: 1.953 verificações, zero falhas, fontes estáveis. Não executei motor.

## Sul

Os dois ciclos mostram carga alta, contato, assentamento, recuperação e idle na ordem esperada. Em minério, ampliei analiticamente os originais f23/24/26/36 usando a mesma janela fixa: em f24 a cabeça inteira da picareta toca a região superior direita da pedra; em f26 desce sobre a face. HP cai 20→19 no primeiro evento e o gesto não é redirecionado. Não há motivo visual neste ensaio para alongar cabo, mover ator/alvo ou gerar corpo S de novo só porque uma âncora fica longe do centro lógico da célula.

Em f36, a recuperação põe o cabeçote atrás da cintura; depois vem idle e nova carga. A mudança está presente nas duas repetições. O corpo volta ao apoio sem ficar preso na pose baixa. O vazio tem fundo ruidoso junto às solas e precisa da leitura mais limpa do ensaio final para fechar o efeito de recolher a ferramenta.

**Correção da identificação do fundo:** inicialmente descrevi a faixa “Mina da Aurora” como HUD e suspeitei que ocultasse a parte baixa. A leitura de Main confirmou uma placa de mundo hardcoded em (846,640), desenhada antes dos atores, mesmo após a arena limpar props/interactions. Não atribuo agora uma perda comprovada de pixels do personagem ao HUD ou à placa. A sobreposição espacial e o texto prejudicam a leitura e justificam refazer a prova em cenário neutro; os originais continuam preservados. O composto de minério ampliado é suficiente para a conclusão limitada de contato acima, sem apagar essa limitação.

## Norte

Nos 176 quadros N, a ferramenta aparece alta em 0/1 e fica oculta nas poses autorais 2/3/4. O corpo ainda mostra mudança de braços/tronco e apoio, uma perna dobra no seguimento e ambos os ciclos retornam ao idle. Não vejo ferramenta pintada, membro extra ou captura presa. O minério fica naturalmente atrás do ator; a contagem observada é nosplit, coerente com o plano e a oclusão. Não certifico pegas escondidas ou contato de uma lâmina que não se vê.

## Limites e próximos gates

O plano S tem alvo depois do ator e registra split/nosplit em fases distintas; N tem alvo antes e só nosplit. Isso é o resultado medido destas aproximações, não licença para fabricar o branch contrário movendo o alvo. A nova arena de floresta e o freeze final devem repetir esses casos, além das outras taxas, tiers e vistas. Este parecer não aprova sozinho recuperação S, todas as direções, interrupções, publicação ou exportação.
