# Preparação do validador BL-014

**Estado: especificação proposta, não implementada nem executada.** Leitura em 20/10/2026 dos contratos do doc22, do cartão BL-014 e dos catálogos existentes. Integração e execução aguardam BL-004, BL-011, BL-012 e BL-013 concluídos. Este texto não altera o backlog e não atribui aprovação a entregáveis futuros.

## Escopo mínimo

Validar o lote declarado antes de publicá-lo no catálogo de produção. Não varrer o acervo inteiro e tratar presença de PNG como aprovação. Um lote pequeno deve ser integrável por outro responsável usando seu manifesto, sem descobrir pivôs ou editar constantes espalhadas.

Manter a estrutura AssetManifest/1.0.0 do doc22. O arquivo de handoff do lote referencia os manifests individuais, fixa suas revisões e a matriz de IDs/estados/direções/famílias esperada. Não preencher direções, clipes, revisões de geometria ou evidências inexistentes.

## Separação proposta

1. Validador de metadados puro recebe o manifesto, os perfis aprovados e a cobertura exigida; retorna valid, errors, warnings. Cada erro identifica code, path e message.
2. Scanner Godot separado confere arquivos, imagens, importação e hashes. Não modifica imagens, gera conteúdo ou acessa Game/saves. A leitura não publica o lote.
3. Teste de integração abre uma cena de handoff declarada e usa os adaptadores reais de catálogo/renderer/contato. Uma fixture sintética não é confundida com campanha.
4. A coordenação publica a revisão somente após a validação e uma revisão independente da amostra integrada. Vídeos aprovados precisam identificar os mesmos hashes e perfis.

Arquivos sugeridos, a confirmar no início autorizado: scripts/art_manifest_validator.gd, tools/validate_art_batch.gd e tests/test_art_pipeline.gd. São nomes de implementação futura, não arquivos existentes nesta preparação.

## Verificações automatizáveis

| Área | Regra mínima | Exemplo de erro |
|---|---|---|
| Versão e IDs | Schema/revisões explicitamente suportados; IDs únicos; referências resolvidas no conjunto declarado | unsupported_schema, duplicate_id, unresolved_reference |
| Perfis | Câmera, densidade e contato referenciam revisões aprovadas; mudança invalida evidência anterior | profile_mismatch, stale_evidence |
| Fonte | Caminho res:// normalizado dentro do projeto, arquivo real, SHA-256 e dimensão nativa conferidos | missing_source, unsafe_path, source_hash_mismatch |
| Origem | Original preservado; prompt/recibo/licença ou origem autoral acessível; derivação e custo declarados | missing_provenance, missing_original |
| Importação | Imagem válida; tamanho preservado; sem compressão com perdas, resize ou mipmaps contrários ao perfil; nearest efetivo | invalid_image, import_profile_mismatch |
| Atlas | Rects inteiros positivos dentro da fonte; pivôs/sockets no espaço declarado; alias/reuso explicitamente identificado | rect_out_of_bounds, invalid_socket |
| Props | Reutilizar VisualPropGeometry; chão, porta, passagem, pivô e sort explícitos; nada de colisão derivada do teto | invalid_geometry |
| Clipes | Todas as direções/ações exigidas existem; frames/durações finitos; loop, distância de ciclo e transições explícitos | required_clip_missing, invalid_timing |
| Contato | Eventos pertencem à ação e à sua linha de tempo; revalidação não troca o alvo capturado | invalid_contact_event |
| Equipamento | Família/tier, grip/tip, ordem atrás/à frente e compatibilidade do clipe declarados; variantes usam o mesmo corpo | incompatible_equipment |
| Catálogo | ID/revisão ausente retorna indisponível; não volta silenciosamente ao acervo antigo | silent_fallback |
| Evidência | Captura1×, filme, roteiro, resultado e revisão referenciam fontes e perfis exatos | missing_handoff, stale_review |

Sobre atlas: sobreposição de rects não é automaticamente erro se for um alias explícito legítimo. Entretanto, quatro direções espelhadas não cumprem uma entrega de oito direções nativas. Hashes distintos ou campos de metadados não provam a qualidade ou a autenticidade da animação.

Sobre custos: recibos conhecidos e custos inferidos por saldo devem ser diferenciados. O scanner pode conferir referências e reconciliação declarada; não confirma cobrança externa nem inventa precisão quando só há saldo agregado.

Sobre alpha: comparar limites e ocupação observada, preservando a fonte. Cor RGB sob alpha zero pode ser preenchida pela importação para evitar bordas; isso não equivale a alterar a silhueta. Não confundir esse mecanismo com pintura corretiva de pixels visíveis.

## Casos negativos a criar após o gate

Partir de uma cópia de metadados válida de um lote efetivamente entregue e mudar somente um requisito por caso: remover arquivo referenciado, alterar SHA, usar schema futuro, duplicar ID, retirar uma direção crítica, levar rect/socket para fora do canvas, colocar NaN ou duração negativa, introduzir escala por quadro sem contrato, ligar ferramenta a família errada, invalidar evento de contato, trocar perfil ou reutilizar evidência de outra revisão.

O teste deve exigir o código e o caminho do erro correspondente. Deve confirmar que nenhuma falha publica um catálogo parcial, altera o lote anterior ou recupera arte legada silenciosamente. Não criar um lote fictício completo e concluir que a produção está pronta porque ele passa.

## O que continua exigindo revisão no jogo

Apoio/passagem/emenda, idle neutro, estabilidade de volume, legibilidade do dash, empunhadura, ferramenta atingindo o alvo, contato com margens, oclusão, composição, costuras visíveis e coerência de material não são aprovados por soma de checks ou por metadados. O roteiro deve incluir corpo e ferramenta no cenário real, oito direções e variantes exigidas, mudança de estado, pausa e atualizações30/60/144.

As provas de resolução devem distinguir render target lógico da apresentação física, conferir transformações/área segura e registrar a janela efetivamente recebida. Simulação de notch não certifica aparelho.

## Compatibilidade com os entregáveis atuais

O piloto010 e space_v1 têm fonte, geometria e parte da proveniência; motion_v3/equipment_v3 possuem formatos próprios e ainda não satisfazem todo AssetManifest/1.0.0. Um adaptador de handoff poderá apontar para fontes reais e explicitar lacunas. Não deve inferir aceitação, criar estados faltantes ou reaproveitar um evento de contato incompatível só para cumprir o schema.

BL-011 definirá os novos gestos/sockets; BL-012 entregará o kit; BL-013 fixará perfil e apresentação. Só depois será possível construir a primeira fixture positiva de produção e executar este validador contra um lote completo.
