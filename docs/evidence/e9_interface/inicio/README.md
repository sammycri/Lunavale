# Início do jogo normal

O projeto deve abrir a campanha atual quando alguém escolhe **Executar projeto** no editor, roda `godot --path .` na raiz ou usa `./tools/play.ps1`. A [configuração](../../../../project.godot) agora seleciona `res://scenes/release.tscn` tanto na chave padrão quanto na chave de distribuição. Antes do ajuste, a abertura direta selecionava a cena histórica da E1. Quem jogava por ela pode continuar nessa cena com `./tools/play.ps1 -LegacyE1`. A mudança de cena conserva os arquivos já existentes em seus respectivos locais.

| Forma de abrir | Cena | Progresso |
|---|---|---|
| **F5** no projeto, `godot --path .` ou `./tools/play.ps1` | `release.tscn` | `user://campaign/state.json` |
| Distribuição com a marca `lunavale_release` | `release.tscn` | `user://campaign/state.json` |
| `./tools/play.ps1 -LegacyE1` ou `godot --path . res://scenes/main.tscn` | `main.tscn` | `user://lunavale_v1.json` |

As preferências da campanha ficam em `user://campaign/preferences.cfg`. As da E1 ficam em `user://preferences.cfg`. Se o editor já estava aberto durante a troca da configuração, reabra o projeto. **F5** segue a cena principal. **F6** executa a cena da aba atual. Parâmetros de ensaio que especificam uma cena ou um roteiro continuam fazendo sua própria seleção.

## O que a capa revela

[Perfil sem campanha](registro/nova.png) · [Perfil com campanha](registro/continuar.png) · [Resultado e assinaturas](registro/resultado.json)

Na abertura direta, o registro da Godot confirmou o carregamento de `res://scenes/release.tscn` sem receber um nome de cena, um pacote ou um roteiro de teste. O [atalho](../../../../tools/play.ps1) encaminhou explicitamente a mesma cena. Passando `-LegacyE1`, o atalho encaminhou `res://scenes/main.tscn`. A cena histórica e a atual compartilham a capa animada. O vigésimo quadro foi idêntico nas três aberturas com um perfil vazio. A aparência da capa isoladamente é insuficiente para identificar a campanha.

Na tomada com progresso exclusivamente da E1, a abertura direta manteve **Nova história** em destaque e **Continuar** desabilitado. O quadro também coincidiu com o do perfil vazio. Depois de criar a campanha corrente, a abertura direta passou a oferecer **Continuar** em primeiro lugar e **Rever prólogo** na parte inferior. Para alguém com um progresso da E1 que deseja retomá-lo, o comando histórico continua disponível.

## Provas e limites

O [condutor](inicio.py) iniciou cinco tomadas gráficas de 20 quadros em Windows com Godot 4.7.2 oficial. O executável recebeu opções de registro, duração, renderização e áudio silencioso. A única opção de seleção nas três tomadas diretas foi `--path .`. As duas tomadas dos atalhos usaram `-GodotPath` para encaminhar os argumentos através de um [registrador](captura.ps1) que os conserva e acrescenta as mesmas opções de captura ao executável. A prova confere a pasta e o caminho de cena emitidos pelo atalho, além da linha de carregamento da própria Godot. O editor usa a chave padrão validada. A tecla F5 física dentro do editor ficou fora do ensaio.

Quatro processos suplementares fizeram [54 verificações de perfil](perfis.gd) em uma única pasta privada. Cada campanha abriu a capa, iniciou pelo filme, chegou à fazenda após a tela de controles, salvou um marcador e um volume próprios e os recuperou ao continuar. O início da sessão atual usa a cena obtida pela configuração de projeto. A sessão histórica seleciona a cena da E1. O teste repetiu a retomada em processos novos. A comparação das assinaturas dos arquivos confirmou que criar e retomar uma sessão preservou os dados da outra. O registro arquivado contém os resumos dos arquivos temporários. Os dados pessoais do jogador permaneceram fora das provas.

A pesquisa nas ferramentas, testes, extensões e scripts encontrou uma leitura explícita da chave no [teste do pacote da E6](../../../../tests/test_e6_release_boot.gd), que exige a cena de distribuição. O inventário de exportação enumera ambas as cenas. Há roteiros históricos que carregam `main.tscn` pelo nome. Esses caminhos explícitos permanecem disponíveis. A alteração no projeto se limita à chave `run/main_scene`. A marca de distribuição, o atalho, as cenas e o código de gravação permanecem intactos.

## Repetir em ambiente separado

Abra um terminal na raiz do projeto. Defina `$godot` com o caminho do executável de console da Godot 4.7.2. O condutor requer Python com pywin32 e PowerShell. Na tomada gráfica, a janela pertence a uma área de trabalho privada. Os perfis temporários são removidos ao concluir. Use uma pasta nova fora do projeto.

```powershell
$inicio = "docs/evidence/e9_interface/inicio"
$local = Join-Path $env:TEMP ([Guid]::NewGuid().ToString())
python "$inicio/inicio.py" $godot "$local/capas" --breve
python "$inicio/inicio.py" $godot "$local/perfis" --perfis
python "$inicio/registrar.py" "$local/registro" "$local/capas" "$local/perfis"
```

O primeiro comando registra as três aberturas com os dados vazios. O segundo registra o comportamento com progresso e verifica a retomada. O terceiro confere os arquivos e arquiva duas imagens, os destinos e as mensagens de carregamento, sem guardar os perfis nem os caminhos particulares da máquina.
