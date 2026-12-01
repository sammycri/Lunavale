# Pedra03: perfil nativo e piloto físico

Evidência de BL-012.01 em 20/10/2026. O backlog único continua em `docs/21_backlog_producao.md`; este pacote preserva verificações e tentativas, sem aprovar E1 ou o conjunto artístico de ferramentas.

## Escopo

`test_resource_profiles.gd` lê os bytes PNG originais, confere SHA, canvas e limites alpha; verifica ocupação da base/face, metadados inválidos, publicação atômica, isolamento de cópias, oito abordagens e invalidação por revisão. O helper geométrico é puro: a checagem de arquivo pertence ao teste e não é confundida com validação de metadados. O plano lógico de 12 unidades é autoria explícita, não altura 3D medida do alpha.

`test_native_resource_flow.gd` instala o perfil candidato antes de construir o mundo. A primeira parte usa stone03 e retém os demais materiais provisórios, exercitando oito direções em 30/60/144 atualizações através de Main e eventos normais. A segunda usa clones **somente geométricos e somente em memória do processo de teste** para cobre/ferro/cristal. O gerador não cria stone nas dungeons. Esses clones preservam o perfil candidato, IDs, HP, distribuição e recompensas originais; não afirmam que as artes desses materiais existem ou estão aprovadas. O catálogo final exige reteste após produzir as variantes.

Cada piso tem sua chegada inicial legítima por `set_region`; depois dela, navegação e ações usam eventos de entrada. Não há atribuição de posição do herói durante o percurso. Inimigos e portais são removidos e energia é restaurada antes dos golpes para isolar geometria. Este teste não mede sobrevivência, campanha conquistada, desempenho, dispositivo físico ou descoberta humana. O piloto gráfico independente está em `assets/art/kit_v1/evidence/stone_contact/`.

## Tentativas preservadas

- `profiles_parse_attempt01.log`: erro de sintaxe do teste ao dividir `PackedVector2Array` por float; corrigido construindo explicitamente o polígono nativo. Não conta como PASS.
- `attempt01_absent_stone.*` e `attempt01_harness.gd`: 24 contatos de arena passaram, mas o teste exigia stone gerada em 12 pisos cujo gerador produz apenas cobre/ferro/cristal. As 12 falhas foram mantidas. A coordenação autorizou o segundo escopo geométrico explícito antes das variantes, sem introduzir pedras no gerador.
- `attempt02_contact_failure.*` e `attempt02_harness.gd`: cinco pisos passaram; o sexto recusou corretamente o golpe depois da caminhada.
- `attempt03_contact_diagnostic.*` e `attempt03_harness.gd`: mesma recusa com diagnóstico detalhado. Origem planejada `(522.6777,347.6777)`, real `(522.6201,346.4289)`, direção noroeste. Cabeça e face se intersectam, mas o LOS real cruza o minério vizinho `ore:1:6:false:12`, em `(512.5327,337.778)`. O LOS planejado era livre. `probe_native_los.gd` reproduz o bloqueador no piso real; o terreno nesse ponto é livre. A recusa acontece antes de iniciar a ação, sem custo/dano. É limite de precisão do planejador do teste, não motivo para ignorar outro minério ou afrouxar corpo/alcance.

O planejamento foi corrigido para priorizar área de interseção e conferir margem de 2,5 unidades com corpo/contato/LOS. A origem real continua precisando de revalidação; uma aproximação planejada não garante que o deslocamento terminou no mesmo ponto.

## Resultado do candidato

- `profiles_final.*`: **118 verificações**, zero falhas/avisos, fonte nativa e publicação atômica.
- `attempt04_geometry_pass.*`: **565 verificações**, 4.103 eventos, 12 minérios gerados minerados em 12 pisos, zero falhas e hashes estáveis. Preservado junto da versão do harness que o produziu.
- `native_flow_final.*`: **606 verificações**, 6.552 eventos, 9.966 atualizações, 12 minérios gerados minerados em 12 pisos, zero falhas/avisos e hashes antes/depois idênticos. A versão final acrescenta direção por passo normal, preview da origem real antes de Espaço e replanejamento se esse preview não corresponder ao ID pretendido. Todas as 12 aproximações concluíram na primeira tentativa, com margem de 2,5 unidades. Não houve atribuição direta de posição/facing durante as rotas.

Esses resultados liberam a produção dos veios preservando base/face/pivô do candidato. Eles não substituem a revisão dos quatro materiais reais e sua integração final sem clones. Tampouco aprovam a imagem da picareta legada.

## Regressão do harness anterior

`integration_before_anchor_fix.*` preserva 14 falhas do teste legado de integração no piso 8, depois de o helper passar a derivar amostras da face. O piloto nativo acima está separado desse resultado. A condição foi reproduzida: depois de minerar `ore:1:8:false:11`, o ator está em `(555,594)`, posição válida, mas o flood de grade 16 arredonda para `(560,592)`, sólido, e retorna zero células. Há um anchor conectado em `(560,608)`. O teste agora caminha até esse anchor por `world.move_actor`, em passos de até 2 unidades, antes de iniciar o flood. O subconjunto do piso 8 passou com 1.032 células alcançadas; `flood_floor8_before_fix.*` e `flood_floor8_after_fix.log` preservam a reprodução e o resultado. A primeira sonda longa interrompida não conta como PASS.

A regressão completa terminou com **683 verificações, zero falhas/avisos**, no perfil legado, incluindo 12 pisos, limites automáticos, combate, reconexão, pesca e rede. `integration_after_anchor_fix.*` preserva log e harness; o snapshot de fontes ao término não é apresentado como um lock antes/depois de todos os arquivos da integração. Nenhuma regra do jogo foi alterada para esse conserto do teste.
