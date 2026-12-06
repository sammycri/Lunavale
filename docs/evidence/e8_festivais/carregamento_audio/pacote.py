from pathlib import Path
import zipfile,hashlib,json,sys
b=Path(sys.argv[1]); r={}
for kind in ('baseline','release'):
 a=b/(kind+'.apk');p=b/(kind+'-web/index.pck')
 t={'apk_bytes':a.stat().st_size,'pck_bytes':p.stat().st_size,'packaging':[]}
 with zipfile.ZipFile(a) as z:
  for n in z.namelist():
   if 'vale_bank' in n or 'prepared_vale' in n or 'sons_do_vale' in n:
    info=z.getinfo(n)
    t['packaging'].append({'entry':n,'unpacked':info.file_size,'stored':info.compress_size,'sha256':hashlib.sha256(z.read(n)).hexdigest()})
 r[kind]=t
print(json.dumps(r,indent=2))
