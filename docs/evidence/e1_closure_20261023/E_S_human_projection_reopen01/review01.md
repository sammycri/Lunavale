# Reabertura artística — projeção da picareta E/S

**Concordo com o feedback: E K2/K3 e S K0 precisam ser corrigidos antes de usar E/S como base artística fechada ou derivar a família.** As duas capturas humanas foram preservadas verbatim, com hashes do original e da cópia. São da bancada interativa CONTROL03, que usa os PNGs01; não mostram os novos encaixes02.

## Observação nas imagens

Na captura `e1e74485…` (SHA7595246fd1cbca742b072d95832be63efcb79359a8baad4a5d16a936d986eda1), E K2/150ms mantém o cabeçote quase lateral/deitado à frente das mãos. A ponta não comunica claramente a descida no plano do golpe; em1× parece um pequeno implemento horizontal. Na `d76806ca…` (SHA03288563f2782059334162a9781e0ca289c156a9cb88099d94f8df597a9621a7), a leitura persiste em E K3/250ms. A repetição entre starter/cobre/ferro/lunar demonstra um problema da base/projeção, não só de cor ou colar.

Em S K0/150ms, a parte metálica exposta acima/à direita das mãos parece uma lâmina/gancho inclinado; não comunica bem as extremidades, soquete e cabo da mesma picareta. Oclusão legítima pode esconder partes, mas a parte exposta ainda precisa sustentar a identidade do objeto. Não exigir a ferramenta toda visível através do personagem. O rótulo150ms é arredondado: não é prova de um bug de boundary nem de que deveria ser K1.

O E atual tem desenho de ferramenta compartilhado K2/K3 e rotações descritas90°; isso ajuda a localizar a revisão, mas não torna90° uma falha matemática universal. Trocar um número sem reconstruir a orientação do volume pode apenas deslocar o defeito.

## Referência e critérios de correção

Li `reference_motion.md`25a6c0a1… e a prancha privada já existente de base+braços. A referência documenta E−15/15/45/105/105, S0/−7,5/0/0/0 e recortes verticais próprios, além de preparo/golpe/pós-golpe diferentes. Isso sustenta planos e ação coordenados, não copiar rotações, pivôs, sprites ou escala para nosso atlas. Não vi vídeo/gameplay novo nem ferramenta composta nessa prancha corporal; não houve nova extração.

- E deve mostrar o bico conduzido para baixo no plano de ataque à frente do ator. Isso não restaura a antiga exigência de acertar só a face estreita superior: contato convincente com a massa sólida do minério continua válido.
- S deve explicar o cabeçote em perspectiva na carga, com pitch/foreshortening e soquete coerentes. Não preservar uma lâmina ambígua só porque as coordenadas das pegas coincidem.
- Primeiro definir e revisar as cinco projeções próprias como o mesmo sólido; depois conferir corpo/mãos em1×/47px e2× diagnóstico, sem depender de rótulos. As pontas curvas/oposta, soquete, madeira e cauda curta devem manter identidade nas faces expostas; não igualar bboxes ou usar contagem como critério artístico.
- Julgar K1→K2→K3 e recolhimento→idle: sem salto de eixo/volume, haste solta, torção injustificada de punhos ou comprimento que muda sem perspectiva. As duas estáticas não certificam fluidez temporal.
- Se a projeção correta exigir novas P/S/aresta ou relação com o corpo, documentar uma revisão versionada antes de produzir/integrar. O rig antigo é uma base testável, não razão para conservar uma pose visualmente errada.
- Após revisão de fontes, repetir ciclos e Main próprios, com golpe vazio e aproximação natural/minério, e os controles afetados de contato/tiles/tier. Só então revisar novamente o conjunto starter completo e a derivação.

## O que reabrir e o que preservar

Reabro a confiança **artística** dos gates focais E (`fa4c8d58…`, incluindo a aparência favorável do contato/assentamento) e S (`7d5b5698…`, incluindo carga e autorização artística de derivação). Reabro também `approved_starter_master_visual` e `approved_for_tier_derivation` do master `caa70897…`. O gate antigo fica imutável como registro histórico; este parecer é o bloqueio atual. As seis outras vistas não são automaticamente declaradas falhas por estas duas imagens, mas o conjunto já não pode ser tratado como master fechado.

Preservo o valor dos hashes/readbacks, fontes congeladas, relógios/efeitos, isolamento, footprints, estados e teardown efetivamente testados. São evidência técnica útil, não defesa de uma projeção ruim. Se pixels/rig mudarem, repetir os checks afetados. Leitor/adapter podem continuar diagnósticos; não transformar os antigos pins true em aprovação de arte atual.

A retenção de ferro/lunar GPU02 continua; a leitura de cor do cobre não aceita a projeção da base. O gate das receitas02 autorizou estudos delimitados de material, não uma solução da perspectiva. Os outputs02 podem ser inspecionados como bytes diagnósticos, mas nenhum encaixe deve ser presumido como correção do cabeçote E/S.

A medição GPU02↔CONTROL03/rodapé é outra frente e permanece separada. Sem aceite final de materiais, expansão, família, E1 ou publicação. Sem motor, desktop, geração de imagem ou mudança de fontes nesta revisão; apenas cópias verbatim das capturas solicitadas.
