# BL-038 — Guardiões da Aurora

Cada arena tem um guardião com silhueta, ritmo e poses próprios. A Câmara das Vigas ensina a sair do arco. O Átrio da Câmara Azul alterna a investida reta e o pulso em volta do guardião. O Guardião Descompassado combina o anel com centro seguro, a varredura e a investida no Anel da Raiz. O contorno do ataque fica ancorado no chão e o ponto de contato segue a mesma geometria. A trajetória termina diante de obstáculos. Na arena, afastar-se pela entrada cancela a preparação e permite voltar ao combate.

| Piso e padrão | Aviso | Esquiva a pé | Contato único |
| --- | --- | --- | --- |
| 4 · Varredura | [Arco](04_sweep_aviso.png) | [Fora do arco](04_sweep_esquiva.png) | [Impacto](04_sweep_contato.png) |
| 8 · Investida | [Faixa](08_charge_aviso.png) | [Saída lateral](08_charge_esquiva.png) | [Impacto](08_charge_contato.png) |
| 8 · Pulso | [Disco](08_pulse_aviso.png) | [Fora do disco](08_pulse_esquiva.png) | [Impacto](08_pulse_contato.png) |
| 12 · Anel | [Centro seguro](12_ring_aviso.png) | [Dentro do anel](12_ring_esquiva.png) | [Impacto](12_ring_contato.png) |
| 12 · Varredura | [Arco](12_sweep_aviso.png) | [Fora do arco](12_sweep_esquiva.png) | [Impacto](12_sweep_contato.png) |
| 12 · Investida | [Faixa](12_charge_aviso.png) | [Saída lateral](12_charge_esquiva.png) | [Impacto](12_charge_contato.png) |

A preparação trava a direção, e a pose de contato aparece quando o ataque se torna ativo. Os três guardiões têm recuperação entre os golpes. A espada reage sem arrastar um guardião para fora da área desenhada durante a preparação ou o contato. Avisos como **Jornada salva** esperam até a recuperação para liberar a leitura do chão. [Derrota no piso 4](04_derrota.png), [piso 8](08_derrota.png), [piso 12](12_derrota.png) e [retorno do jogador após perder no piso 4](04_recuperacao_do_jogador.png)

## Validação

O comando de teste `--e3-preview --aurora-guardian-battles` isola os guardiões reais do restante do elenco. Prepara o acesso aos pontos do elevador e exercita cada um dos seis golpes em duas condições. Primeiro o jogador escapa a pé e permanece dentro da arena. Depois fica na área para confirmar dano e recuperação. O teste impede o aviso de salvamento de encobrir o anel e confirma que ele reaparece na recuperação. [Percurso gráfico](percurso_grafico.txt), [percurso sem janela](percurso_sem_janela.txt) e [teste integrado](../../../tests/test_e3_exteriors.gd)

As três lutas completas começam com os HP originais e são vencidas pela espada inicial. A sequência automatizada usou 8, 11 e 13 golpes nos pisos 4, 8 e 12, com a experiência de combate adquirida normalmente entre as lutas. Cada vitória mantém o ID original, deposita um único saque e continua registrada após salvar e voltar pelo elevador. O ensaio também sofreu uma derrota no piso 4, retomou na fazenda sem perder itens e voltou ao mesmo guardião.

Passaram as regressões da incursão E2, das arenas, dos pisos e elevadores da Aurora, da leitura dos condutos com Clóvis e da reconexão da Raiz-Mãe. A verificação gráfica foi local no Godot. O teste de ritmo e diversão com jogadores segue no BL-048. [Incursão](regressao_e2.txt), [arenas](regressao_arenas.txt), [Aurora](regressao_aurora.txt), [Clóvis](regressao_clovis.txt), [Raiz-Mãe](regressao_raiz_mae.txt)

## Arte

Cada guardião ganhou nove poses com apoio fixo e recorte de transparência. A geração usou o ImageGen integrado e o empacotamento preservou a proporção dos quadros. [Vigas e prompt](../../../assets/art/e4_aurora_foes/beams_poses.provenance.json), [Câmara Azul e prompt](../../../assets/art/e4_aurora_foes/sentinel_poses.provenance.json), [Descompassado e prompt](../../../assets/art/e4_aurora_foes/root_poses.provenance.json)
