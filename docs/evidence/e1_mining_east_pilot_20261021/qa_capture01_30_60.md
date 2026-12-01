# QA independente — sequência Main30/60Hz

21/10/2026. **Aceite visual limitado favorável das sequências do pilotoE em30/60Hz, com ressalva temporal concreta nas fronteiras100/400ms.** Não encontrei bloqueador visual novo de pega, oclusão, face, cabeçote, apoio, retorno ao idle ou repetição nos quadros examinados. A cadência nominal exata dessas fronteiras não está confirmada por este run; registrar/corrigir o desvio abaixo antes de carimbar o relógio como exato. Não é publicação, aprovação de outras vistas/tiers ou conclusão de BL-011.05/E1.

Li **todas as nove pranchas em1×**, na ordem de cada sequência: três de30Hz (45 quadros cada) e seis de60Hz (88 quadros em duas páginas por caso), total **399 quadros** e12 gestos. Casos: vazio, minério com nosplit e minério com offset inicial[-4,-4]pixels/split, em cada taxa. A avaliação é leitura da sequência completa de quadros e timestamps. **Não assisti reprodução deMP4 nem atribuo a esta leitura uma sessão humana interativa.** Nenhum motor foi executado e nenhuma fonte/arte foi editada por este QA. As12 pranchas de144Hz ficaram com outro revisor, fora deste aceite.

## Proveniência e integridade conferidas

- [capture_review01/timeline.json](capture_review01/timeline.json): SHA256 `b53a96c484e8b8f291ef214aa3aa3f0171407603ad928408d34e4fc614022d48`.
- [capture_review01/manifest.json](capture_review01/manifest.json): SHA256 `c491c6a0abf8dc1e5b4366ef912b56c0ef6ff2c7e1671ac6e52bf776bf986137`.
- Conferi índices0…fim, quantidade e paths de todos os399 registros entre manifest/timeline; recalculei os399 hashes dos PNGs de viewport originais, todos iguais aos registrados. Os timestamps simulados aumentam exatamente1/taxa dentro de tolerância1e−8, sem lacunas/duplicatas nesse recorte. Os crops fixos por caso são96×100; não há resize/tracking/retiming declarado na produção dessas pranchas.
- Li `test-results/mining-east-pilot-20261021/capture01.log`, SHA256 `0dd6b0abe9c0e124094d450dc1ca5bc95c4034de480680a81d11dfe950db2bec`: cabeçalhoGodot4.7.2/OpenGL e PASS4229 checks/9 casos/1032frames/18eventos/0falhas, sem avisos/erros nesse arquivo. Essas contagens abrangem também144Hz e não são a razão do aceite visual deste recorte.
- O timeline registra hashes estáveis e teardown liberado. Nos casos de minério30/60, as contagens de partição são30/58 quadros nosplit e30/58 split por caso correspondente; não deduzi o ramo pelo nome da arena. Em todos esses casos foram dois tokens, HP3→2→1 e energia100→96→92; vazio conservaHP3/energia100.

## Resultado visual da sequência

As cargasE0/E1 mostram as duas mãos erguidas e a picareta única separada, com shaft passando atrás dos punhos. Não vi punho extra, ferramenta fundida no cabelo/face ou quebra de pega ao trocar as fases curtas. E2 eE3 conservam a empunhadura quando descem; o cabeçote aparece sobre a face do minério nos contextos mostrados, sem esconder a continuidade dos braços. O quadro de contato existe mesmo em30Hz, onde é breve; não foi inferido só pelo token lógico.

O corpo atua: a cabeça recolhe/baixa, o tronco acompanha o golpe e a coxa/bota distante se levanta enquanto a próxima sustenta. A mudança entre carga e golpe é intencional e discreta em cinco chaves; não observei o corpo neutro antigo com só o equipamento rodando. A pose longa de assentamento conserva as mãos e não troca o rosto/roupa por outra fonte. Nos contextos split/nosplit vistos, não surge corte novo de mão/cabo ou cabeçote solto.

A recuperação mantém o cabeçote acima das solas e recompõe a postura próxima do idle. O equipamento desaparece na transição de fim da ação; não some no meio do arco nem corta o corpo. Em30Hz, primeiro retorno ao idle éf21; em60Hz éf41. O segundo gesto começa emf24/f47 e repete as mesmas chaves com as mesmas pegas; os retornos finais sãof39/f76. Não vi deslocamento do ator para alcançar a pedra ou salto novo de sola/pivô nas emendas. Esse julgamento é específico das origens caminhadas/frames capturados.

As anotações do portal/célula/feedback que aparecem no cenário são parte da viewport de revisão. Este aceite não aprova a qualidade do cenário, interface, reações de minério ou futura quebra/drop. O feedback `tic` e o cabeçote são visíveis nas imagens; não certifico desenho final de efeitos/impacto por isso.

## Ressalva de tempo — amostra na fronteira ainda usa a chave anterior

O timeline e as pranchas mostram a cargaK0 ainda na amostra rotulada100ms e o assentamentoK3 ainda em400ms, nas duas taxas/ciclos. Exemplos do primeiro ciclo vazio:

| Taxa | Fronteira pretendida | Amostra com chave anterior | Primeira amostra da próxima chave |
| --- | --- | --- | --- |
|30Hz|100ms →K1|f9,100ms,K0|f10,133,333ms,K1|
|60Hz|100ms →K1|f18,≈100ms,K0|f19,116,667ms,K1|
|30Hz|400ms →K4|f18,400ms,K3|f19,433,333ms,K4|
|60Hz|400ms →K4|f36,≈400ms,K3|f37,416,667ms,K4|

O dado é compatível com ruído da subtração acumulada do timer/fase no limiar, mas JSON arredonda os doubles e não revela a diferença binária exata. Não afirmo qual bit causou o atraso só por esse arquivo. O efeito observado é até uma atualização adicional da chave anterior em fronteiras que coincidem matematicamente com o passo. Os testes atuais comparam a chave ao mesmo tempo bruto e, por isso, podem passar apesar desse desvio em relação ao tempo simulado nominal.

Isso não elimina poses nem quebra a empunhadura observada, mas impede declarar inícios100/400ms exatos executados. A coordenação recebeu o achado para correção pontual/registro explícito; não alterar os desenhos ou retimar pranchas para esconder a diferença. O contato140ms é outra situação: ocorre no primeiro update após o limiar, observado166,667ms a30Hz e150ms a60Hz, uma vez por gesto, sem repetir durante recuperação. O fim475ms retorna ao idle observado500/483,333ms, dentro do quantum declarado.

Aceito a leitura visual deste pilotoE nas condições vistas; o gate de cadência exata100/400 fica condicionado à solução/documentação dessa ressalva. Fluidez percebida em reprodução/interação humana,144Hz e demais plataformas/direções permanecem evidências separadas.

## Pranchas lidas

| Arquivo em `capture_review01/` | SHA256 |
| --- | --- |
| `empty_30hz_page00.png` | `7b2e77346c954e041ce8bf2849c65c40bd28ff9866ef9333f8cc88a28dd9bea7` |
| `empty_60hz_page00.png` | `6b8181cc1380b74f914d73a7d3b9cdf949a1c697f06f598a2f21fe86f9311794` |
| `empty_60hz_page01.png` | `3328080ee8e43d4fc1d51ebb682153dea6966c89a626a4445d45dc1a4e410cdb` |
| `ore_30hz_offset_minus4_page00.png` | `dc483558ebd35c5cbdafcffda75354dc4f3ba470b971d1923d6b7f93c0940716` |
| `ore_30hz_page00.png` | `d074ac379d5072d74ad2e64e37a20398aee5330171575b2c4dd516f0b4caf9ce` |
| `ore_60hz_offset_minus4_page00.png` | `fa8047d9c1990b7d4e5b1eff625733944e0c7ca82aa8542505a99d81ec6dfe8f` |
| `ore_60hz_offset_minus4_page01.png` | `0aacd3ed409711eb0b25d80734bb110695380f7b931dbcc1783fe2d723daacbf` |
| `ore_60hz_page00.png` | `0adb63c179ca5e11535003fc059ae7f236086cded78f0e5bdf33f73ddae21a8b` |
| `ore_60hz_page01.png` | `a15f92ff3cf16e96a9596a53acc46980c36409b026c4f2ee3d28c7a915460cf6` |
