"""Restore verified original evidence into its declared test-results directory.

Never overwrites differing files or modifies images. Accepts only a checked-in
receipt and its exact lossless archive; no tar/zip path is used as shell code.
"""
from pathlib import Path, PurePosixPath
import argparse
import hashlib
import json
import tarfile
import zipfile

ROOT = Path(__file__).resolve().parent.parent


def digest(data):
    return hashlib.sha256(data).hexdigest()


def local(reference):
    assert reference.startswith('res://') and '\\' not in reference
    relative = PurePosixPath(reference[6:])
    assert not relative.is_absolute() and '..' not in relative.parts
    return ROOT.joinpath(*relative.parts)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--receipt', required=True)
    args = parser.parse_args()
    receipt_path = local(args.receipt)
    assert receipt_path.resolve().is_relative_to((ROOT / 'docs/evidence/e1_closure_20261024').resolve())
    receipt = json.loads(receipt_path.read_text(encoding='utf-8-sig'))
    assert receipt['schema'] == 'lossless_runtime_archive01' and receipt['every_member_roundtrip_verified'] is True
    archive_path = local(receipt['archive'])
    assert archive_path.resolve().is_relative_to(receipt_path.parent.resolve())
    assert digest(archive_path.read_bytes()) == receipt['archive_sha256']
    destination = local(receipt['source_root'])
    assert destination.resolve().is_relative_to((ROOT / 'test-results').resolve())
    assert destination.resolve() != (ROOT / 'test-results').resolve()
    rows = receipt['files']
    names = [row['name'] for row in rows]
    assert len(names) == len(set(names))
    targets = {}
    for row in rows:
        relative = PurePosixPath(row['name'])
        assert not relative.is_absolute() and '..' not in relative.parts and '\\' not in row['name']
        target = destination.joinpath(*relative.parts)
        assert target.resolve().is_relative_to(destination.resolve())
        if target.exists():
            assert target.is_file() and digest(target.read_bytes()) == row['sha256'], f'Differing existing file: {target}'
        targets[row['name']] = target
    archive = zipfile.ZipFile(archive_path) if archive_path.suffix == '.zip' else tarfile.open(archive_path, 'r:xz')
    with archive:
        actual_names = archive.namelist() if isinstance(archive, zipfile.ZipFile) else archive.getnames()
        assert len(actual_names) == len(names) and set(actual_names) == set(names)
        # Verify every member before any write. Existing differing evidence is
        # rejected above, so recovery cannot silently replace another attempt.
        for row in rows:
            data = archive.read(row['name']) if isinstance(archive, zipfile.ZipFile) else archive.extractfile(row['name']).read()
            assert len(data) == row['bytes'] and digest(data) == row['sha256']
        restored = 0
        for row in rows:
            target = targets[row['name']]
            if target.exists():
                continue
            data = archive.read(row['name']) if isinstance(archive, zipfile.ZipFile) else archive.extractfile(row['name']).read()
            target.parent.mkdir(parents=True, exist_ok=True)
            with target.open('xb') as output:
                output.write(data)
            assert digest(target.read_bytes()) == row['sha256']
            restored += 1
    print(json.dumps(dict(files_verified=len(rows), files_restored=restored, source=receipt['source_root'], image_edits=0)))


if __name__ == '__main__':
    main()
