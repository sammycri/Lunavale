"""Exercise the offline index using a fresh headless Chromium profile."""
import argparse, tempfile, subprocess, json, hashlib, gzip, re
from pathlib import Path
from PIL import Image
ap=argparse.ArgumentParser()
ap.add_argument('chrome',type=Path)
ap.add_argument('report',type=Path)
args=ap.parse_args()
root=Path(__file__).resolve().parent
html=(root/'galeria.html').read_text(encoding='utf8')
inject="""
<script>
let paths=[],ok=0;
function fail(msg){document.title='FAIL '+msg;throw new Error(msg)}
for (const size of s.options) for (const page of p.options) for(const id of ['old','current']){
  p.value=page.value;p.dispatchEvent(new Event('change'));
  s.value=size.value;s.dispatchEvent(new Event('change'));
  q(id).click();
  const expected=(id==='old'?'antes/':'depois/')+s.value+'/'+p.value+'.webp';
  if (ph.getAttribute('src')!==expected || ph.src!==q('full').href ||
      q(id).getAttribute('aria-pressed')!=='true' ||
      !q('title').textContent.includes(page.text))fail(expected);
  paths.push(expected);
}
let listing=document.createElement('pre'); listing.id='tested-paths';
listing.textContent=JSON.stringify(paths);document.body.append(listing);
</script>
"""
with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
    where=Path(tmp)
    page=where/'compare.html'
    page.write_text('<base href="'+root.as_uri()+'/">'+html+inject,encoding='utf8')
    opts=[str(args.chrome),'--headless','--no-first-run','--disable-background-networking',
          '--user-data-dir='+str(where/'profile'),'--dump-dom',page.as_uri()]
    proc=subprocess.run(opts,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,timeout=60,check=True)
    dom=proc.stdout.decode('utf8','replace')
    names=json.loads(dom.split('<pre id="tested-paths">',1)[1].split('</pre>',1)[0])
assert len(names)==len(set(names))==186
for path in names:
    width,height=map(int,Path(path).parent.name.split('x'))
    with Image.open(root/path) as image:
        image.load()
        assert image.size==(width,height),path
focus_count=0
for folder in ("960x540","640x360","leitura/640x360"):
    parent=root/"depois"/folder
    w,h=map(int,parent.name.split("x"))
    with gzip.open(parent/"medidas.json.gz","rt",encoding="utf8") as f:
        layouts=json.load(f)
    assert len(layouts)==31
    for name,layout in layouts.items():
        if name=="mundo":continue
        choices=[q for q in layout["controls"] if q["focus"]]
        assert len(choices)==1, (folder,name)
        x,y,dx,dy=map(float,re.findall(r'-?\d+(?:\.\d+)?',choices[0]["rect"]))
        assert 0<=x<x+dx<=w and 0<=y<y+dy<=h,(folder,name)
        focus_count+=1
report={'focused_in_viewport':focus_count,'images':len(names),'sizes':3,'scenes':31,'steps':2,
        'selected_in_chromium':len(names),'files_decoded':len(names),
        'html_sha256':hashlib.sha256(html.encode('utf8')).hexdigest()}
args.report.write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
print(report)
