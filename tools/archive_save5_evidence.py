"""Preserve Save5 campaign outputs verbatim, including rejected attempts."""
import argparse
import hashlib
import json
from pathlib import Path
import zipfile


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--project-root", type=Path, required=True)
    parser.add_argument("--source", required=True)
    parser.add_argument("--output", required=True)
    args = parser.parse_args()
    root = Path(__file__).resolve().parent.parent
    source_root = args.project_root.resolve()
    assert (source_root / "project.godot").is_file()
    assert args.source.startswith("res://test-results/")
    source = (source_root / args.source[6:]).resolve()
    assert source.is_relative_to((source_root / "test-results").resolve())
    assert source.is_dir()
    assert args.output.startswith("res://docs/evidence/e1_save5_20261029/")
    output = (root / args.output[6:]).resolve()
    assert output.is_relative_to((root / "docs/evidence/e1_save5_20261029").resolve())
    assert output.suffix == ".zip"
    receipt_path = output.with_name(output.name + ".receipt.json")
    assert not output.exists() and not receipt_path.exists()
    output.parent.mkdir(parents=True, exist_ok=True)
    rows = []
    with zipfile.ZipFile(output, "x", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path in sorted(source.rglob("*")):
            assert not path.is_symlink(), "Evidence cannot cross a symlink"
            if not path.is_file():
                continue
            assert path.resolve().is_relative_to(source)
            data = path.read_bytes()
            name = path.relative_to(source).as_posix()
            archive.writestr(name, data)
            rows.append({"name": name, "bytes": len(data), "sha256": digest(data)})
    with zipfile.ZipFile(output) as archive:
        assert set(archive.namelist()) == {row["name"] for row in rows}
        for row in rows:
            recovered = archive.read(row["name"])
            assert len(recovered) == row["bytes"] and digest(recovered) == row["sha256"]
            assert digest((source / row["name"]).read_bytes()) == row["sha256"]
    receipt = {
        "schema": "save5_verbatim_archive01",
        "source_project": str(source_root),
        "source_root": args.source,
        "archive": args.output,
        "archive_sha256": digest(output.read_bytes()),
        "archive_bytes": output.stat().st_size,
        "original_bytes": sum(row["bytes"] for row in rows),
        "files": rows,
        "every_member_roundtrip_verified": True,
        "all_originals_retained": True,
        "publication": False,
    }
    with receipt_path.open("x", encoding="utf-8", newline="\n") as stream:
        json.dump(receipt, stream, indent=2)
        stream.write("\n")
    print(json.dumps({key: receipt[key] for key in ("archive", "archive_sha256", "archive_bytes", "original_bytes")} | {"files": len(rows)}))


if __name__ == "__main__":
    main()
