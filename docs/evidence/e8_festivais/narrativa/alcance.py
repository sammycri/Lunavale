"""Draw the observed interaction footprints from the release measurements in falas.json."""
import json
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.colors import ListedColormap
from matplotlib.lines import Line2D
from matplotlib.patches import Circle, Patch

HERE = Path(__file__).parent
source = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE/"falas.json"
dest = Path(sys.argv[2]) if len(sys.argv) > 2 else HERE/"alcance.png"
run = json.loads(source.read_text(encoding="utf-8"))
zones = {(s["event"], s["host"]): s
         for c in run["checks"] for s in c["measurements"] if "grid_4px" in s}
ink, grey, paper = "#233541", "#47606C", "#FAF8F1"
palette = {"H": "#90C9DE", "F": "#F0BD67", "o": "#BC778A", "#": "#53575B", ".": paper}
keys = list(palette)
colors = ListedColormap(list(palette.values()))
routes = [
    ("Feira do Retorno", "return_fair", ("celia", "bento")),
    ("Noite das Luzes", "light_night", ("iara", "nara")),
    ("Vigília do Brejo", "marsh_vigil", ("rony", "ema")),
    ("Celebração das Raízes", "root_celebration", ("celia", "dora")),
]

fig = plt.figure(figsize=(11.4, 8.3), facecolor=paper)
def line(x, y, text, size, bold=False, center=False, color=ink):
    fig.text(x, y, text, va="center", ha="center" if center else "left",
             color=color, size=size, weight="bold" if bold else "normal")
line(0.055,0.956,"LUNAVALE   /   PESQUISA DE CAMPO   /   BL-105.04",9,True,color=grey)
line(0.055,0.905,"Quem responde quando você aperta E?",24,True)
line(0.055,0.851,"Cada quadrado mostra o chão em volta de um morador. A cruz marca os pés. Cada ponto mede 4 px.",10)
line(0.055,0.822,"A fração indica em quantos pontos transitáveis, a até 24 px dos pés, o jogo seleciona a pessoa.",10)
for col,(title,event,names) in enumerate(routes):
    x=0.148+col*0.232
    line(x,0.76,title,11,True,True)
    for row,who in enumerate(names):
        rec=zones[event,who]
        board=rec["grid_4px"]
        px=[[keys.index(v) for v in line_] for line_ in board]
        bottom=0.525-row*0.30
        ax=fig.add_axes([x-0.080,bottom,0.16,0.219])
        ax.imshow(px, cmap=colors, vmin=0,vmax=4,interpolation="nearest")
        # Alternative targets are also distinguished by dot and slash patterns.
        for iy,row_ in enumerate(board):
            for ix,v in enumerate(row_):
                if v=="o" and (ix+iy)%3==0:
                    ax.plot(ix,iy,".",ms=1.4,color="#674150",alpha=.8)
                if v=="F" and (ix+iy)%3==0:
                    ax.plot([ix-.32,ix+.32],[iy+.32,iy-.32],lw=.6,color="#9D7138")
        ax.add_patch(Circle((10,10),6,fill=False,ec=ink,ls=(0,(3,2)),lw=1))
        ax.plot(10,10,"+",mew=2,ms=9,color=ink)
        if (event,who)==("return_fair","celia"):
            ax.plot(10,15,"o",ms=5,color=paper,mec=ink,mew=1.0)
        ax.set_xlim(-.5,20.5)
        ax.set_ylim(20.5,-.5)
        ax.set_axis_off()
        c=rec["counts_in_24px"]
        display="Célia" if who=="celia" else who.title()
        line(x,bottom-.025,f"{display}  ·  {c['H']}/{sum(c.values())-c['#']}",10,True,True)
legends=[Patch(fc=palette[k],label=name,hatch=pattern)
         for k,name,pattern in [("H","Morador",None),("F","Atividade da festa","//"),
                                ("o","Outro alvo",".."),("#","Chão bloqueado",None)]]
legends.append(Line2D([0],[0],marker="o",linestyle="",mec=ink,mfc=paper,ms=5,label="Teste de Célia"))
fig.legend(handles=legends, loc="lower left",bbox_to_anchor=(0.043,0.108),frameon=False,ncol=5,
           fontsize=9,handlelength=1.65,columnspacing=1.9,labelcolor=ink)
line(0.055,0.084,"Diante de Célia, na Feira, a mesa comunitária toma 43 dos 85 pontos transitáveis do círculo.",11,True)
line(0.055,0.052,"O ponto branco marca a posição testada. A 20 px ao sul, E abriu a mesa. Na Celebração, a frente de Célia ficou livre.",9)
line(0.055,0.017,"Cena de campanha  ·  Perfil com a Aurora vencida  ·  Meio de cada festa  ·  60 atualizações por segundo",8,color=grey)
fig.savefig(dest, dpi=130,facecolor=paper)
