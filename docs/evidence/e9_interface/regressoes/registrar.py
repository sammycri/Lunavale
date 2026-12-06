"""Confere o conjunto, o histórico de tentativas e as mensagens antes de arquivar."""
from argparse import ArgumentParser
from collections import Counter
from hashlib import sha256
import gzip
import json
from pathlib import Path
import re
import sys

sys.dont_write_bytecode = True
from repetir import RECORD, RUNNER, read, roster, source

PRIVATE = re.compile(r"\b[A-Z]:[\\/]|/(home|users)/", re.I)
ERROR = re.compile(r"SCRIPT ERROR|^ERROR:|^FAIL|^FALHA", re.M)
WARNING = re.compile(r"WARNING:|leaked", re.M)


def checksum(path):
    return sha256(path.read_bytes()).hexdigest()


def encoded(data):
    return json.dumps(data, ensure_ascii=False, indent=2) + "\n"


def status(item):
    return not item["exit"] and not item["issues"] and not item["warnings"]


def group(name):
    return name.split("_",2)[1]


def gather(folder, expected, tag):
    report = read(folder/"campanha.json")
    results = {}
    texts = {}
    p95 = []
    for job in report["results"]:
        name = job["name"]
        if name not in expected or name in results:
            raise ValueError(f"Percurso inesperado ou duplicado em {tag} {name}.")
        script = Path("tests")/source(name)
        if checksum(script)!=job["sha"] or expected[name]["sha"]!=job["sha"]:
            raise ValueError(f"O roteiro de {name} diverge do arquivo ensaiado na E8.")
        text = (folder/name.replace(".gd",".log")).read_text(encoding="utf-8")
        if PRIVATE.search(text) or PRIVATE.search(encoded(job)):
            raise ValueError(f"Retire informações privadas de {tag}/{name} antes de arquivar.")
        if not job["output"] or not text or job["output"] not in text:
            raise ValueError(f"Saída de {name} ausente ou incompleta.")
        if (ERROR.search(text) and not job["issues"]) or (WARNING.search(text) and not job["warnings"]):
            raise ValueError(f"O relatório omitiu uma mensagem em {name}.")
        texts[name]=text
        results[name] = {**job, "lote":tag}
        if name=="test_e7_fig_fork.gd":
            for line in text.splitlines():
                if "simulation_p95_ms" in line:
                    p95 = json.loads(line[line.index("[{"):])
    batch = {"nome":tag, "inicio_utc":report["time"], "engine":report["engine"],
             "execucoes":len(results), "rever":[n for n,v in results.items() if not status(v)]}
    if p95:
        batch["clareira"]=p95
    return results, texts, batch


def main():
    p = ArgumentParser(description=__doc__)
    p.add_argument("destino",type=Path)
    p.add_argument("--lote", type=Path, required=True, action="append")
    p.add_argument("--repeticao", type=Path, default=[], action="append")
    a=p.parse_args()
    expected=roster()
    first={}
    latest={}
    logs={}
    batches=[]
    for key,folders in (("lote",a.lote),("repeticao",a.repeticao)):
        for i, folder in enumerate(folders,1):
            tag=f"{key}-{i}"
            jobs, texts, batch=gather(folder,expected,tag)
            if key=="lote":
                if jobs.keys()&first.keys():
                    raise ValueError("Os lotes iniciais devem ser complementares.")
                first.update(jobs)
            elif not jobs.keys()<=first.keys():
                raise ValueError("A repetição contém um percurso fora da seleção inicial.")
            latest.update(jobs)
            logs[tag]=texts
            batches.append(batch)
    if first.keys()!=expected.keys():
        raise ValueError("Os lotes iniciais não cobrem as 65 execuções.")
    if len(set(item["engine"] for item in batches))!=1:
        raise ValueError("Os ensaios usam versões diferentes do Godot.")
    shared = {"referencia":RECORD.as_posix(),"referencia_sha256":checksum(RECORD),
              "executor_sha256":checksum(RUNNER),
              "versao":"campanha normal", "engine":batches[0]["engine"],
              "familias":dict(Counter(group(n) for n in expected)), "lotes":batches}
    dst=a.destino
    dst.mkdir(exist_ok=True,parents=True)
    for stage,cases in (("inicial",first),("final",latest)):
        d={**shared,"aprovados":sum(status(v) for v in cases.values()),
           "resultados":[cases[n] for n in expected]}
        if stage=="inicial":
            d["lotes"]=[v for v in batches if v["nome"].startswith("lote")]
        (dst/f"{stage}.json").write_text(encoded(d),encoding="utf-8")
    (dst/"mensagens.json.gz").write_bytes(gzip.compress(encoded(logs).encode("utf-8"),mtime=0))
    pending=[k for k,v in latest.items() if not status(v)]
    print(f"{len(latest)} percursos, {sum(map(len,logs.values()))} tentativas, {len(pending)} pendências.")
    return int(bool(pending))


if __name__ == "__main__":
    raise SystemExit(main())
