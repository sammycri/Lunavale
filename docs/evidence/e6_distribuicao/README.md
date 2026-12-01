# E6 · Distribuição da beta 0.8.0-beta.1

O aceite de 24/11/2026 encerrou a E5. A rodada de distribuição usa a Godot 4.7.2 (`ed1daf0bf`) e conserva o conteúdo da beta. O pacote abre a campanha completa pelo título e grava em um perfil próprio. A E6 corrige o carregamento de arte exportada, a tela cheia e as setas no navegador e uma falha de repetição do áudio. [Aceite da E5](../e5_bl053_beta/README.md) · [Guia de distribuição e manutenção](../../26_distribuicao.md)

## Fechamento de BL-056 e E6

Em 24/11/2026, Sammy transferiu os testes em Mac, Android físico e iPhone para a E7. BL-054 e BL-055 foram concluídos no escopo técnico da E6. Os três testes continuam sendo requisitos de aceite da primeira versão, nos cartões BL-054.01, BL-055.01 e BL-055.02. [Testes nativos da E7](../../26_distribuicao.md#testes-nativos-da-e7)

A coordenação concluiu BL-056 após conferir a versão `0.8.0-beta.1` no projeto, o vínculo dos recibos de teste com a RC4, o tamanho e o SHA-256 dos 15 arquivos inventariados e os avisos de licença em todos os seis diretórios. O guia registra controles, Save5, recuperação, requisitos e manutenção. Resultado da E6: 3 de 3 cartões concluídos. [Backlog](../../21_backlog_producao.md#e6-validação-multiplataforma-e-entrega-futura)

## Integração

- O inventário de produção exclui arquivos de autoria e preserva o PNG original quando o jogo precisa validar seus bytes. Os retratos e atlas dos moradores carregam texturas importadas. O PCK Web passou de 325 MB para aproximadamente 179 MB. [Inventário](../../../addons/lunavale_export/release_inventory.gd) · [Teste do pacote](../../../tests/test_e6_release_boot.gd)
- A regressão da campanha no projeto-fonte partiu de Nova história, atravessou os 18 capítulos e terminou após 63.285 quadros simulados e 61.878 eventos de entrada. A regressão de Célia e Bento terminou após 11.783 quadros e 2.586 eventos, com conversas na praça e na chuva. [Roteiros](../../../tests/test_e3_exteriors.gd)
- O mesmo percurso também passou com o PCK incorporado no executável Windows da RC4. A bancada abriu a cena de distribuição em um diretório isolado, percorreu os 18 capítulos com 18 recibos e entrou no piso 1 do Abismo. [Log da campanha no pacote](campanha-rc4.txt)
- O emulador Android revelou uma queda nativa de áudio ao repetir uma faixa. Uma reprodução mínima isolou a leitura na fronteira do PCM. A correção preserva a duração do ciclo e fornece a primeira amostra do loop para a leitura na fronteira. O teste da correção compara cinco repetições e verifica os efeitos sem loop. [Teste de áudio](../../../tests/test_soundscape_loop.gd) · [Código do reprodutor PCM da Godot](https://github.com/godotengine/godot/blob/ed1daf0bf/scene/resources/audio_stream_wav.cpp)

## Alvos Apple

O ZIP macOS da rodada RC4 foi auditado em Windows. O executável Mach-O é Universal 2 (arm64 e x86-64), o identificador é `com.lunavale.game` e o build é `801`. A extração do PCK confirmou a abertura do título, as assinaturas, a carga de retratos e ferramentas e a proteção do áudio na Godot de teste. A sessão gráfica do aplicativo ainda precisa de um Mac. [Distribuição macOS na Godot](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_macos.html)

O template oficial iOS correspondente à engine foi instalado. A exportação real chegou à verificação do App Store Team ID e parou por falta da equipe Apple no preset. A exportação isolada do PCK iOS passou no mesmo teste de integridade dos dados. O fluxo configurado gera o projeto Xcode e o PCK após configurar a equipe. A compilação para instalar e testar requer um Mac com Xcode e um dispositivo iOS da equipe. [Exportação iOS na Godot](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_ios.html)

## Artefatos locais

O registro da RC4 identifica os arquivos por tamanho e SHA-256. Windows, Linux e Web usam os artefatos de produção locais. O ZIP macOS aguarda teste nativo, o APK Android tem assinatura de depuração e o PCK iOS é um artefato de auditoria dos dados. [Inventário dos pacotes](pacotes.json)

Os executáveis Windows e Linux passaram por título, fazenda, gravação da Aurora, retomada em outro processo e retorno à superfície. Os dois também passaram pela duração da música da mina com um driver de áudio ativo. O Chrome completou a rota de gravação e retorno, confirmou tela cheia e manteve o contexto de áudio ativo após o primeiro loop. O Android emulado completou entrada, retorno, picareta por toque e recuperação após interrupção. [Desktop](../e6_bl054_desktop/README.md) · [Web](../e6_bl054_web/README.md) · [Móvel](../e6_bl055_mobile/README.md)

## Avisos de licença

O registro abaixo foi obtido da Godot 4.7.2 e acompanha os pacotes locais. [Avisos da engine e componentes](GODOT_COPYRIGHT.txt)
