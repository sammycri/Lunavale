# QA independente — delta de promoção E/W01

**Favorável somente à promoção declarativa dos metadados e às 48 fontes atuais.** Foram 222 verificações, zero falhas. O candidato aprovado tem SHA256 `ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867`; o pending revisado continua `7eecb56ff9c8f144efa5d3dcb03e05b0a3a23ba80b19035dd2e9a9c75b3cfb60`. Não são arquivos byteiguais.

O diff independente encontrou exatamente oito caminhos JSON: `family_id` canônico, status superior, cinco status de clips antes pendentes (E/SE/S/SW/W), e o novo `provenance.publication_metadata01`. Os oito clips acabam aprovados. Os outros três clips e todas as **64 definições de ferramenta** já estavam aprovados e permaneceram literais; são 32 combinações direção/tier, não 32 definições. Reverter apenas essas oito alterações reconstrói o JSON pending com os mesmos tipos e valores.

Nenhuma pose, layer, pega, máscara, transformação, dataset, cadence ou definição de equipamento mudou. As 48 declarações de SHA bruto e as 48 de RGBA8 canônico continuam exatas. Decodifiquei cada PNG atual e reconferi ambos os hashes; a normalização apaga RGB somente onde alpha é zero, preservando tudo visível/parcial.

A proveniência nova cita os dois pareceres visuais reais por caminho/SHA e campo aceito, vinculados ao pending7eec. Ela mantém os limites: corpo e fontes no escopo revisado a 60 Hz, sem aprovação de arte/alinhamento mineral, multicélulas, V2, visual30/144, dispositivos, performance, descoberta humana ou conclusão de E1. Proveniência antiga de autoria permanece histórica, sem ser reescrita como novo resultado.

O pointer normal continua intocado no approved04, SHA `219da436d7f2e9fad73c839574fb6955ed6d95c93a25f53c8a4819db9ff97ac4`. Este parecer não executa Godot nem aprova a ativação final: equivalência nativa, preflight, troca atômica do pointer e regressão normal congelada são gates separados do coordenador. JSON irmão e auditor conservam os oito deltas completos, hashes e referências.
