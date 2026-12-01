# Aviso de minério com os quatro níveis

A camada do aviso usa a pose corrente da família, inclusive o contato oeste nos níveis melhorados. Ela só cria um aviso quando a resolução nativa cria a partícula de recompensa. Cada aviso usa o identificador do minério, segue o relógio original e reserva espaço fora do corpo, da ferramenta, da marca de contato e da interface.

O percurso padrão passou em janela a 60 Hz com a picareta inicial, cobre, ferro e lunar. As 64 ações reproduziram literalmente os resultados da execução sem janela, incluindo célula, HP, energia, recompensa e marca. As 24 quebras dos níveis melhorados produziram 24 avisos, com texto presente já no primeiro quadro de cada quebra. A conferência leu 1.704 amostras de aviso ao longo da vida e verificou foco, dimensões, hash e presença do herói nos 1.984 quadros originais.

O controle da picareta inicial enfraquece as oito pedras. A amostra das quebras da inicial está no [ensaio anterior do aviso](../../notice01/README.md). As pedras de HP 2 dos níveis melhorados já desapareceram no primeiro quadro de impacto. O registro do efeito mede o contorno antes da quebra, e a imagem mostra o efeito depois dela.

A captura leste com a lunar ainda mostra a barra de vida do slime cruzando o herói. O [ensaio seguinte](bars01/README.md) moveu a barra para baixo do slime no preparo, impacto e recolhimento. Sua integração no controlador normal continua em BL-011.04. Os recortes das pranchas centralizam o personagem, por isso podem cortar o aviso na borda do próprio recorte. A prova de legibilidade mede a caixa completa e os glifos no quadro original de 960×540. [Prancha lunar](visual01/lunar_acertos_2x.png) · [Ciclo lunar em câmera lenta](visual01/lunar_ciclo_2x.gif) · [Recibo](visual01/receipt01.json) · [Amostras originais](visual01/native_samples01.zip)

## Reprodução

~~~powershell
$work = 'docs/evidence/e1_mining_joint_scene_20261112/all01/tiers01'
python -B "$work/notice01/run_joint_tiers_notice01.py" --godot $godot --output test-results/e1_tiers_notice_novo --routes standard --gpu
python -B "$work/notice01/archive_joint_tiers_notice01.py" test-results/e1_tiers_notice_novo "$work/native_joint_all_tiers01.zip" test-results/e1_tiers_notice_revisao
~~~
