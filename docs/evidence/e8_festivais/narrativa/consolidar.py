"""Consolidate release conversations and make their comparisons reproducible."""
from __future__ import annotations

import argparse
import copy
import json
from pathlib import Path
from typing import Any

DEFAULT_DEST = Path(__file__).parent / "falas.json"
EVENTS = ("return_fair", "light_night", "marsh_vigil", "root_celebration")
DAYS = (7, 23, 39, 55)
DATA = dict[str, Any]


def read(path: Path) -> DATA:
    value = json.loads(path.read_text(encoding="utf-8"))
    assert value["scene"] == "res://scenes/release.tscn", path
    assert not value["issues"] and value["cases"], (path, value.get("issues"))
    return value


def measurements(host: DATA):
    for stage, sample in host["samples"].items():
        for kind in ("dialogue", "after_activity"):
            if kind in sample:
                yield stage, kind, sample[kind]


def case_key(entry: DATA) -> tuple[str, int]:
    return entry["profile"], int(entry["day"])


def count_approaches(grid: list[str], radius: int = 24) -> dict[str, int]:
    assert len(grid) == 21 and all(len(line) == 21 for line in grid)
    counts = dict.fromkeys("#.HFo", 0)
    for y, line in enumerate(grid):
        for x, value in enumerate(line):
            if ((x-10)*4)**2+((y-10)*4)**2 <= radius**2:
                counts[value] += 1
    return counts


def compare_timing(base: DATA, variant: DATA) -> list[DATA]:
    controls = {case_key(c): c for c in base["cases"]}
    comparisons = []
    for c in variant["cases"]:
        master = controls[case_key(c)]
        for name, measured in c["host"].items():
            h = master["host"][name]
            text_a = h["samples"]["during"]["dialogue"]["beats"]
            text_b = measured["samples"]["during"]["dialogue"]["beats"]
            record = dict(event=c["event"], day=c["day"], profile=c["profile"], host=name,
                          other_step=variant["step_seconds"], a=h["arrived"], b=measured["arrived"],
                          same_text=(text_a == text_b))
            if (zone := measured["samples"]["during"]["dialogue"].get("grid_4px")):
                record.update(counts_in_24px=count_approaches(zone), grid_4px=zone)
                for field in ("labels_in_24px", "south_20px"):
                    if field in measured["samples"]["during"]["dialogue"]:
                        record[field] = measured["samples"]["during"]["dialogue"][field]
            comparisons.append(record)
    return comparisons


def compact(src: DATA, controls: list[DATA]) -> DATA:
    """Deduplicate whole dialogue chains byte-for-byte, retaining their options and locations."""
    cases = copy.deepcopy(src["cases"])
    lookup: dict[str, str] = {}
    pages: dict[str, list[DATA]] = {}
    summary: DATA = dict(profiles=len(cases), hosts=0, reached_station=0, walks=0,
                         interactions=0, panels=0, same_after_activity=0, missed=[])
    for case in cases:
        assert len(case["host"]) == 2
        for name, h in case["host"].items():
            summary["hosts"] += 1
            if h["arrived"] is not None:
                summary["reached_station"] += 1
            else:
                summary["missed"].append([case["day"], case["profile"], name])
            steps = 0
            for stage, kind, m in measurements(h):
                steps += 1
                assert m["input"] == "E", (case_key(case), name, stage, kind, m)
                if "walk" in m:
                    assert m["walk"]["success"], m
                    summary["walks"] += 1
                chain = m.pop("beats")
                assert chain and chain[0]["speaker"] == name, (case_key(case), name, chain)
                summary["interactions"] += 1
                summary["panels"] += len(chain)
                key = json.dumps(chain, sort_keys=True, ensure_ascii=False)
                if key not in lookup:
                    tag = f"fala_{len(lookup)+1:03d}"
                    lookup[key] = tag
                    pages[tag] = chain
                m["fala"] = lookup[key]
            assert steps == 4
            here = h["samples"]["during"]
            if here["dialogue"]["fala"] == here["after_activity"]["fala"]:
                summary["same_after_activity"] += 1
    # Compare the same visitor in year one, year two with no receipt, and year two
    # with an actual first-year completion receipt. This is not a passage of time.
    by_key = {case_key(c): c for c in cases}
    annual = []
    for day, event in zip(DAYS, EVENTS):
        channels = (("aurora", day), ("aurora", day+56), ("memoria", day+56))
        if not all(ch in by_key for ch in channels):
            continue
        for name in by_key[channels[0]]["host"]:
            tags = [by_key[ch]["host"][name]["samples"]["during"]["dialogue"]["fala"] for ch in channels]
            annual.append(dict(event=event,host=name,first=tags[0],return_without=tags[1],return_with=tags[2]))
    return dict(scene=src["scene"], godot=src["godot"], step_seconds=src["step_seconds"],
                summary=summary, annual=annual, checks=controls, cases=cases, falas=pages)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("sources", type=Path, nargs="+")
    parser.add_argument("--verify", type=Path, nargs="*", default=[])
    parser.add_argument("--output", type=Path, default=DEFAULT_DEST)
    args = parser.parse_args()
    runs = [read(p) for p in args.sources]
    src = dict(runs[0], cases=[])
    for run in runs:
        assert run["step_seconds"] == src["step_seconds"] and run["godot"] == src["godot"]
        assert run.get("walk_from_board")
        src["cases"].extend(run["cases"])
    assert len(set(case_key(c) for c in src["cases"])) == len(src["cases"])
    controls = []
    for path in args.verify:
        other = read(path)
        controls.append(dict(step=other["step_seconds"], walk=other.get("walk_from_board", False),
                             measurements=compare_timing(src, other)))
    result = compact(src, controls)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
    print(result["summary"])


if __name__ == "__main__":
    main()
