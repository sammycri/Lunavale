"""Archive original test outputs losslessly; verify every restored byte in ZIP.

Keeps large repetitive runtime JSON compact without changing or removing the
original evidence. PNGs are stored verbatim. No pixels are transformed.
"""
from pathlib import Path
import argparse,hashlib,io,json,tarfile,zipfile
ROOT=Path(__file__).resolve().parent.parent
def sha(data):return hashlib.sha256(data).hexdigest()
def local(p):return ROOT/p.removeprefix('res://')
def main():
    p=argparse.ArgumentParser();p.add_argument('--source',required=True);p.add_argument('--output',required=True);a=p.parse_args()
    source=local(a.source);output=local(a.output)
    assert source.resolve().is_relative_to((ROOT/'test-results').resolve()) and source.is_dir()
    assert output.resolve().is_relative_to((ROOT/'docs/evidence/e1_closure_20261024').resolve()) and (output.suffix=='.zip' or output.name.endswith('.tar.xz'))
    receipt_path=output.with_name(output.name+'.receipt.json')
    assert not output.exists() and not receipt_path.exists()
    output.parent.mkdir(parents=True,exist_ok=True)
    files=[]
    if output.suffix=='.zip':
        with zipfile.ZipFile(output,'x',compression=zipfile.ZIP_DEFLATED,compresslevel=9)as archive:
            for path in sorted(source.rglob('*')):
                if not path.is_file():continue
                data=path.read_bytes();name=path.relative_to(source).as_posix()
                archive.writestr(name,data,compress_type=zipfile.ZIP_STORED if path.suffix.lower()=='.png' else zipfile.ZIP_DEFLATED,compresslevel=9)
                files.append(dict(name=name,bytes=len(data),sha256=sha(data)))
        with zipfile.ZipFile(output)as archive:
            assert set(archive.namelist())=={r['name']for r in files}
            for row in files:
                recovered=archive.read(row['name']);assert len(recovered)==row['bytes'] and sha(recovered)==row['sha256']
    else:
        # Solid compression shares repeated viewport bytes across PNG members.
        # It is lossless archival, not PNG/image optimization or re-encoding.
        with tarfile.open(output,'x:xz',preset=6)as archive:
            for path in sorted(source.rglob('*')):
                if not path.is_file():continue
                data=path.read_bytes();name=path.relative_to(source).as_posix()
                info=tarfile.TarInfo(name);info.size=len(data);info.mtime=0
                archive.addfile(info,io.BytesIO(data))
                files.append(dict(name=name,bytes=len(data),sha256=sha(data)))
        with tarfile.open(output,'r:xz')as archive:
            assert set(archive.getnames())=={r['name']for r in files}
            for row in files:
                recovered=archive.extractfile(row['name']).read();assert len(recovered)==row['bytes'] and sha(recovered)==row['sha256']
    for row in files:assert sha((source/row['name']).read_bytes())==row['sha256'],'Source changed during archival'
    receipt=dict(schema='lossless_runtime_archive01',source_root=a.source,archive='res://'+output.relative_to(ROOT).as_posix(),archive_sha256=sha(output.read_bytes()),archive_bytes=output.stat().st_size,original_bytes=sum(r['bytes']for r in files),files=files,all_originals_retained=True,every_member_roundtrip_verified=True,image_edits=0,publication=False)
    with receipt_path.open('x',encoding='utf-8',newline='\n')as f:json.dump(receipt,f,indent=2);f.write('\n')
    print(json.dumps({k:receipt[k]for k in ['archive','archive_sha256','archive_bytes','original_bytes']}|dict(files=len(files))))
if __name__=='__main__':main()
