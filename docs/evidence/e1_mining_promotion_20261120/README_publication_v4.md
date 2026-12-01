# Sucessor da regressão de publicação V4 — 20/11/2026

**PASS: 2.348 verificações, zero falhas e zero avisos.** Executado no Godot 4.7.2 headless, sem iniciar Main nem cena gráfica. O `Game` autoload tem caminho de save isolado; nenhuma transação ou gravação é chamada. Runtime, perfil, ponteiro e teste histórico permaneceram intactos.

- [Fonte para staging](test_mining_family_publication_v4.gd.txt)
- [Recibo com hashes antes/depois](publication_v4_receipt01.json)
- [80 capturas e os três perfis verificados](publication_v4_capture_report01.json)
- [Saída resumida](publication_v4_stdout01.txt)
- [Reprodutor externo](run_publication_v4.py)

## Correção da expectativa do teste

O teste histórico `tests/test_mining_family_publication_v3.gd` continua congelado. O sucessor preserva literalmente seu bloco de negativos do ponteiro, as opções de candidato explícito e a validação V1/V3. A diferença necessária é ler o manifesto selecionado, pois `family_snapshot()` em V4 contém o perfil de base, não o pacote completo. A V4 usa `capture_branch`, enquanto `capture(intent)` recusa com `frame_branch_required`.

A montagem independente usa `FrameBundle.load_manifest` com revisão aprovada. O teste depois inspeciona diretamente as capturas e comandos públicos, sem tratar `_complete_family` como prova suficiente:

- Oito direções × quatro níveis × ramos livre/com alvo: 64 combinações. Três bandas da direção E ampliam a amostra para 80 capturas.
- Origem fracionária `(800.25, 688.25)`, com E também em `y=680.25/696.25`; domínio explícito de uma célula, sem afirmação de acerto de superfície.
- Duas montagens distintas devem produzir comandos iguais em cinco instantes: início, 1 ms antes do contato, contato, 1 ms depois e fim.
- Cabeça de contato só no ramo admitido, vinculada ao comando de equipamento desenhado; pixels metálicos opacos presentes no recorte original.
- Snapshot/alvo externos não alteram captura; tier, origem e região divergentes são rejeitados.
- V4 pendente, identidade divergente, extensão ausente ou hashes de dependências adulterados não expõem família parcial.
- Os perfis aprovados V1 e V3 reais também passam pelo catálogo e pelos seus leitores originais; cada um captura oito direções × quatro níveis.

Isto é regressão de publicação/captura. Não substitui a matriz física de mineração, entrada real nem o parecer visual das animações.

## Pins desta execução

- Main selado: `fbb2ba44ef13ecc45170ecfcbeca9668798c3e25c1a1478205b747baa75b595a`.
- Manifesto V4: `5cc7fe6dc513ae4f7377b504f8e528d74fdf500aafe6d9176929daae85b19e23`.
- Harness sucessor: `9a01350aca7ae907be9a47da7619bbd0a0a871429b58cf6fa0b24086117e47de`.
- Harness V3 preservado: `f018e5d4eba68294569fb152f36ff1fbc802cb4afe460f08b39d9fdb5fd4a093`.

## Reprodução e adoção no índice 29

O arquivo `.gd.txt` é evidência inerte. O runner o copia para `.gd` em uma saída externa, verifica os pins e executa `--script`; não cria arquivos dentro da cópia selada. Na raiz canônica:

```powershell
$godot = (Get-Command '*Godot*console.exe' | Select-Object -First 1 -ExpandProperty Source)
python -B docs/evidence/e1_mining_promotion_20261120/run_publication_v4.py --godot $godot --project test-results/e1_pipeline_sealed_clean02 --output test-results/e1_publication_v4_reproduce01
```

Para a bateria 84, a coordenação pode substituir a entrada histórica de índice 29 pelo caminho externo desse `.gd` ou pelo sucessor em uma cópia privada. Não sobrescrever o teste V3 congelado. O harness é compatível com V1/V3/V4; o reprodutor deste recibo exige o snapshot selado específico e falha se os pins mudarem. Nenhum cartão do backlog foi alterado por esta entrega.
