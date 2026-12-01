# Aproximação centro/perto — leitura artística diagnóstica

29/10/2026. **`is_gate:false`; `art_accepted:false`.** Esta leitura compara seis condições reais e não aprova qualquer delas como solução. A [retenção do pilotoGPU01 de12 pares](../../runtime_art_QA01/GPU_review01/review01.md) permanece intacta.

Examinei os186 PNGs através das seis pranchas nativas de31 quadros, incluindo aproximação/antecipação/K2/recolhimento/repouso. Abri também os seis K2 originais960×540 em1×, seus vizinhos anterior/posterior em nearest3× e os três comparativos centro/perto. O [manifesto](boards_manifest01.json) fixa todos os186 originais e15 auxiliares. Cada par usa a mesma caixa de recorte nas duas condições, sem rastrear ou reposicionar o conteúdo. As pranchas são cópiasCPU deGPU, não novos renders.

O console identifica Windows/OpenGL Compatibility/NVIDIA RTX3060Ti. A execução nativa2669/0 e a [revisão técnica200/0](../../reference_affordance01/approach_gpu_technical_review01.json) conferem a integridade, foco e equivalência dos dados com o diagnóstico headless; não provam contato óptico. Nenhuma janela ou motor foi usado por este revisor.

| Par/condição | K2 em que HP2→1 | Observação visual |
|---|---|---|
| S direita, centro | f00013/200ms | A cabeça metálica termina acima da borda da massa; há vazio visível entre golpe e minério. |
| S direita, primeira colisão | f00044/200ms | A caminhada aproxima a massa do golpe, mas a cabeça continua separada da borda no instante do efeito. Não leio um impacto coerente resolvido. |
| SE, centro | f00075/200ms | Vão amplo antes do canto da rocha; a ferramenta atinge o espaço entre personagem e minério. |
| SE, primeira colisão | f00106/200ms | Vão menor, porém ainda visível no canto. A posição próxima não resolve a apresentação nem justifica a posição distante. |
| E inferior, centro | f00134/150ms | Metal encosta no contorno frontal/lateral; a resposta amarela aparece mais acima no topo, separada da cabeça da ferramenta. |
| E inferior, primeira colisão | f00165/150ms | O avanço torna a sobreposição frontal mais forte, mas continua havendo separação entre golpe e resposta no topo. |

A mudança percebida emS/SE acompanha o deslocamento real por caminhada. Logo, distância é uma variável causal da apresentação. O que não se segue disso é que aproximar apenas o teste corrige o produto: as duas condições ainda têm problemas, a posição central continua elegível no contrato atual e o restante do domínio contínuo não foi demonstrado. EmE inferior, a resposta da superfície é uma questão distinta do alcance do metal.

Os vizinhos e a sequência completa mantêm o diagnóstico: não usei K3 posterior para certificar K2, nem distância entre âncora e faísca como medida exata de pixels vazios. Não há partes ocultas sendo certificadas nestas três vistas; são observações de metal/massa/efeito visíveis. Este corpus não cobreN/NE/NW ou outros materiais, tamanhos, tiers e taxas.

Próxima decisão deve esclarecer o domínio de contato e a relação entre entidade, superfície visual e efeito, preservando gesto livre e célula inteira. Não há licença aqui para mover o minério/ator, esticar ferramenta, deslocar apenas faísca ou face, trocar a pose publicada ou tornar a condição distante inválida silenciosamente. O [BL-007.08](../../../../21_backlog_producao.md) continua aberto, BL-012.03 bloqueado e o jogo normal sem alteração por este parecer.
