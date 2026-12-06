"""Describe the archived observations. Run after updating the regular series."""
from pathlib import Path
import json

HERE = Path(__file__).resolve().parent
STORE = HERE / "registro"
PAGES = [
    ("normal-mochila","Mochila com alimento selecionado"),
    ("pequena-bau","Dois recipientes no baú compacto"),
    ("pequena-cozinha","Preparo em tela pequena"),
    ("normal-enxada","Enxada da família"),
    ("normal-colecao","Primeira prancha do caderno"),
    ("ampliada-reserva","Entregas em reserva"),
    ("normal-venda","Caixa de venda"),
    ("ampliada-loja","Balcão de Nilo"),
    ("ampliada-confirma","Revisão da compra"),
    ("catalogo","Catálogo de ícones"),
]
BENCH = {"abrir":"Abrir a mochila cheia","escolher":"Escolher outra célula",
         "mover_e_salvar":"Mover uma pilha e salvar","abrir_baú":"Abrir o baú",
         "abrir_caderno":"Abrir o caderno completo","abrir_cozinha":"Abrir a cozinha",
         "abrir_balcão":"Abrir a ferraria"}


def read(key):
    return json.loads((STORE/f"{key}.json").read_text(encoding="utf8"))


def ms(value):
    return f"{value/1000:.2f}".replace(".",",")


def n(value):
    return f"{int(value):,}".replace(",",".")


def describe(data):
    return "cena de avaliação" if data["candidate"] else "campanha normal"


def main():
    regular=read("execucao-regular")
    a,b,g,t = (read(i) for i in ("acoes","balcao","tamanhos","custo"))
    first,last = (read(i)["records"] for i in ("antes","depois"))
    rows = g["state"]
    modes = len({x["mode"] for x in rows})
    layouts = len({x["profile"] for x in rows})
    old = sum(x["overflow"] for x in first)
    now = sum(x["overflow"] for x in last)
    issues = sum(bool(x["issues"]) for x in rows)
    source=describe(regular)
    out = [
        "# Resultados do estojo de viagem",
        "",
        f'A série regular usou a {source} do Lunavale em Godot {t["godot"]}, com {t["device"]} no Windows. Cada execução teve uma área de trabalho e um perfil descartáveis. Os horários e códigos de saída estão no [registro da execução](registro/execucao-regular.json).',
        "",
        "## O que passou pelo jogo",
        "",
        "| Percurso | Evidência |",
        "| --- | --- |",
        f'| [Mochila, casa e caderno](registro/acoes.json) | {a["assertions"]} verificações, {a["gestures"]} gestos programados e {len(a["failures"])} falhas. Inclui teclado, controle, dois toques, arrasto, leitura, equipamento, cozinha, mudança de baú, limite do saldo e recarga do progresso. |',
        f'| [Comércio](registro/balcao.json) | {b["assertions"]} verificações e {len(b["failures"])} falhas. Uma partida vai da abertura à loja de Nilo pelo mapa, compra, cancela, vende e volta à caixa da fazenda. Cenários adicionais cobrem catálogo fechado, ferraria e isca. |',
        f'| [Disposição](registro/tamanhos.json) | {len(rows)} estados, {modes} situações em {layouts} perfis incluindo mudanças de tamanho durante o uso. {n(g["quality"])} condições geométricas verificadas e {issues} estados com falha. |',
        f'| [Capturas](registro/depois.json) | {len(first)} imagens de referência e {len(last)} atuais. O rodapé ultrapassava a moldura em {old} imagens anteriores. O registro atual tem {now} ocorrências. |',
        "",
        "A matriz abre as páginas em 960×540, 1036×450, 816×612, 640×360, 568×320 e 480×270. Inclui recortes laterais, texto ampliado e organização em toque. Também reduz uma página já aberta e volta a ampliá-la. Verifica a posição do foco, os limites dos botões e dos textos, a área segura, a altura útil de rolagem e as ações fixas. Em índices estreitos, um nome longo pode terminar em reticências. A ficha o mostra por extenso.",
        "",
        "## Comparação visual",
        "",
        "| Situação | Interface anterior | Estojo |",
        "| --- | --- | --- |",
    ]
    for key,label in PAGES:
        out.append(f"| {label} | [Abrir](registro/antes/{key}.png) | [Abrir](registro/depois/{key}.png) |")
    out += [
        "",
        "A pasta [depois](registro/depois/) também contém o [inseto da praça](registro/depois/normal-vitral.png), o [peixe do poço](registro/depois/ampliada-opala.png), a [ficha de mineração](registro/depois/normal-oficio.png) e a [troca em andamento](registro/depois/normal-movendo.png). Os [cinco quadros do balcão](registro/comercio/) vêm da partida percorrida por eventos de entrada.",
        "",
        "## Custo observado",
        "",
        f'O [ensaio pareado](registro/custo.json) usou {t["slots"]} posições e todos os itens disponíveis. Alternou a interface anterior e o estojo na ordem A, B, B, A. As amostras abaixo medem o trabalho síncrono na chamada após aquecimento. A medição de mover inclui o salvamento. Os tempos variam com o dispositivo e a carga da máquina.',
        "",
        "| Operação | Anterior, mediana / p95 | Estojo, mediana / p95 |",
        "| --- | --- | --- |",
    ]
    for key,label in BENCH.items():
        numbers = []
        for v in ("anterior","estojo"):
            sample=t["cpu_us"][v][key]
            numbers.append(f'{ms(sample["p50_us"])} / {ms(sample["p95_us"])} ms')
        out.append(f"| {label} | {' | '.join(numbers)} |")
    previous=t["counts"]["anterior"][0]["open"]
    current=t["counts"]["estojo"][0]["open"]
    after=t["counts"]["estojo"][-1]["closed"]
    out += [
        "",
        f'A mochila cheia passou de {previous["panel_nodes"]} para {current["panel_nodes"]} nós na página. As chamadas de desenho do quadro completo passaram de {int(previous["draw_calls"])} para {int(current["draw_calls"])}. O encerramento da última rodada do estojo deixou {int(after["nodes"])} nós na cena e {int(after["orphans"])} órfãos. A quantidade de nós pertence à árvore da mochila. As chamadas de desenho incluem o mundo atrás dela.',
        "",
        "A inspeção e a troca aproveitam os controles que já estão montados. A ferraria e a cozinha ilustradas exigem mais trabalho na abertura. O tempo de abertura de páginas cheias pode ultrapassar o intervalo de um quadro a 60 Hz. Essa medição justifica repetir o perfil no dispositivo de destino e observar a primeira abertura a frio. Ela não estabelece uma taxa de quadros para toda a campanha.",
        "",
        "## Uso prolongado e limites",
        "",
    ]
    long=STORE/"uso.json"
    smoke=STORE/"ensaio-curto.json"
    if long.exists() or smoke.exists():
        measured=read("uso" if long.exists() else "ensaio-curto")
        doc="uso.json" if long.exists() else "ensaio-curto.json"
        round_=measured["rounds"][-1]
        rendered=n(round_["drawn_total"])
        count=n(round_["keyboard_events"]+round_["other_events"])
        checks=n(round_["slots_checked"])
        seconds=n(measured["elapsed_s"])
        prefix="ensaio prolongado" if long.exists() else "ensaio curto de preparação"
        out.append(f'O [{prefix}](registro/{doc}) rodou na {describe(measured)} por {seconds} s. Completou {len(measured["rounds"])} rodada{"s" if len(measured["rounds"]) != 1 else ""}, {checks} verificações e {count} eventos. O processo registrou {rendered} quadros desenhados e {len(measured["issues"])} falhas. Os tempos de entrada, a memória e os hashes por arquivo estão no relatório.')
        if not measured.get("same_source_at_finish",True):
            out += ["", "Houve mudança em arquivos do projeto com o processo aberto. O relatório identifica a versão de início e a versão na saída. A prova corresponde ao código carregado pelo processo."]
        out.append("")
    if not long.exists():
        out += ["O roteiro de 90 minutos está preparado para a etapa de integração da campanha normal. O comando e o formato do registro estão no [guia](README.md).",""]
    out += ["A geometria de tela pequena e os eventos de toque foram exercitados em janela do Windows. A observação por jogadores, o leitor de tela e a execução em aparelho físico continuam avaliações separadas. O teste de uso destas páginas cobre as transações sob condições conhecidas. Ele não determina a causa de um congelamento observado fora desse percurso.", ""]
    (HERE/"RESULTADOS.md").write_text("\n".join(out),encoding="utf8")


if __name__=="__main__":
    main()
