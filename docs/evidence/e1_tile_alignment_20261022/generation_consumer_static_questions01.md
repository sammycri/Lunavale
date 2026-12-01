# Revisão estática root do rascunho de consumidores

22/10/2026. Preparação isolada, **não instalada nem executada**. BL-012.03 bloqueado pelo reparo NW. Esta leitura não aprova parser, fluxo real, migração ou desempenho.

Fontes lidas:

- `game_state.gd`: `6a5f5c3a044c82f734e735ff0e1b549199d5bd4283fbd5a148374bbabd47fd53`.
- `world.gd`: `fb3236e8e2df23d1105a87cca9df5c33e9731f6155ec6a10d6264d7d1ab4214f`.
- `dungeon_persistence.gd`: `d68d18733fef04e2962f6d79ab2e81e53180ce992a32a2548a81ca8e0f1334cf`.
- `test_dungeon_v2_save_flow.gd`: `a3c81a9de4aa7bc08d17028c28e7657dd6c557f27f589a892801d37c70ac41ac`.
- `handoff.md`: `dba62011fbf1d63600e2315f4785583a06ef4ded6b5bf0906e20ff76b75cce61`.

O desenho mantém versão4/V1 por padrão, ativação explícita5/V2, contexto completo antes de autorizar IDs e envelope de layout imutável separado da autoridade única dos deltas. Game/World/Persistence/Main normais permanecem intactos. Três perguntas precisam ser resolvidas antes de uma instalação posterior:

1. `sleep_day` conserva `_save_schema_version=5`, mas redefine `dungeon_state` paraV1 e libera opt-in. Decidir e provar se uma nova expedição mantém a configuraçãoV2. Não degradar silenciosamente a escolha de uma sessãoV2; comportamento4/V1 deve continuar literal.
2. `load_game` pode continuar para backups quando validação estrutural/contextualV2 falha antes do branch específico de incompatibilidade5. Testar arquivo5com contexto adulterado e backup4válido, preservando bytes e estado em falha; esclarecer se recuperação de backup deliberada se aplica ao contrato sem fallback de geração.
3. `progress_valid` novo rejeita HPigualaoHPinicial tambémV1; o validador anterior admite igualdade. Investigar se existe produtor/arquivo4válido nesse limite e garantir preservação de saves anteriormente aceitos. Não relaxar a validaçãoV2 para cobrir essa compatibilidade.

São achados de leitura e questões de contrato, não falhas nativas reproduzidas. Não modificar o primeiro rascunho congelado: eventual correção deve ser sibling com diff/SHAs e teste significativo, depois da dependência. A matriz artística NW permanece prioridade.

Correção da leitura da questão3: produção `dungeon_persistence.gd:65` já recusa `hp>=initial` quando `same_layout=true`; o draft preserva literalmente essa guarda em `_valid_v1`. A observação inicial foi ampla demais. Não foi demonstrada regressão nesse limite do layoutV1compatível; o ramo estrutural de layout divergente/recuperação permanece uma prova de compatibilidade separada. Questões1/2 seguem abertas. Nenhum arquivo de produção ou draft foi modificado para esta correção documental.
