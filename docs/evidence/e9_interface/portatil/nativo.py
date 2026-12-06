"""Touch the clean game through Android input services on the disposable emulator."""
from pathlib import Path
from PIL import Image,ImageChops,ImageStat
from io import BytesIO
import subprocess,time,sys,json,hashlib,re,zipfile
db,port,serial,folder,apk=sys.argv[1:]
assert re.fullmatch('emulator-[0-9]+',serial)
cmd=[db,'-P',port,'-s',serial]
pkg='org.lunavale.qa.interface.natural'
folder=Path(folder)
dest=folder/'natural'
dest.mkdir()
def call(*args,timeout=60):
    return subprocess.run(cmd+list(args),stdout=subprocess.PIPE,stderr=subprocess.PIPE,check=True,timeout=timeout).stdout
def shell(*args):return call('shell',*args).decode('utf8').strip()
def save(obj):
    (dest/'toques.json').write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
with zipfile.ZipFile(apk) as z:
    assert not any(re.search(r'e9_(probe|catalogue|list)\.gd',name) for name in z.namelist())
assert shell('getprop','ro.kernel.qemu')=='1'
assert not shell('pm','list','packages',pkg)
call('install','--no-incremental',apk,timeout=240)
activity=shell('cmd','package','resolve-activity','--brief',pkg).splitlines()[-1]
assert activity.startswith(pkg+'/')
def start():shell('am','start','-W','-n',activity)
def shutdown():shell('am','force-stop',pkg)
def sha(f):return hashlib.sha256(f).hexdigest()
info={}
for n in (0,1):info.update(json.loads((folder/f'phase{n}.json').read_text())['photos'])
pages=['campo','pausa','mochila','diario','opcoes','mapa','instrucoes']
def sample(pic):return pic.resize((144,90),Image.Resampling.BOX)
def reference(name):return Image.open(folder/(name+'.png')).convert('RGB')
comparisons={p:sample(reference(p)) for p in pages}
steps=[]
state=dict(package=pkg,api=shell('getprop','ro.build.version.sdk'),apk_sha256=sha(Path(apk).read_bytes()),steps=steps,status='running')
def delta(a,b):
    return round(sum(ImageStat.Stat(ImageChops.difference(a,b)).mean)/3,2)
def screenshot():
    raw=call('exec-out','screencap','-p')
    return raw,Image.open(BytesIO(raw)).convert('RGB')
def region(rect,old,new):
    x,y,w,h=rect
    return (round(x*new[0]/old[0]),round(y*new[1]/old[1]),round((x+w)*new[0]/old[0]),round((y+h)*new[1]/old[1]))
def act(expected,target=None,limit=45,system=False):
    original=reference(expected)
    if target:
        rect=info[expected]['anchors'][target]
        left=sample(original.crop(region(rect,original.size,original.size)))
    t=time.monotonic()
    raw=b''
    while True:
        raw,pic=screenshot()
        if expected=='titulo' and 'system_help' not in state:
            # First fullscreen app on a fresh AOSP 35 image. Detect the sheet
            # and its blue acknowledgement before tapping the OS control.
            w,h=pic.size
            light=lambda u,v:min(pic.getpixel((int(w*u),int(h*v))))>213
            r,g,b=pic.getpixel((int(w*.86),int(h*.54)))
            if w>h and all(light(u,v) for u,v in [(0.1,.16),(.9,.16),(.1,.50),(.66,.59)]) and b-r>40:
                state['system_help']={'actual_size':[w,h],'action':'Got it','sha256':sha(raw)}
                (dest/'system-help.png').write_bytes(raw)
                shell('input','tap',str(int(w*.86)),str(int(h*.60)))
                time.sleep(1)
                continue
        if expected in pages:
            thumb=sample(pic)
            scores={nm:delta(thumb,v) for nm,v in comparisons.items()}
            score=scores[expected]
            match=score<24 and score==min(scores.values())
        elif target and expected!='continuar':
            right=sample(pic.crop(region(rect,original.size,pic.size)))
            score=delta(left,right)
            scores={expected:score}
            match=score<22
        else:
            score=delta(sample(pic),sample(original))
            scores={expected:score}
            match=score<22
        if match:break
        if time.monotonic()-t>limit:
            (dest/'unmatched.png').write_bytes(raw)
            raise RuntimeError((expected, target, scores))
        time.sleep(.4)
    filename=f'{len(steps):02d}-{expected}.png'
    (dest/filename).write_bytes(raw)
    event={'screen':expected,'tap':target,'device':pic.size,'image':filename,'sha256':sha(raw),
           'seconds_to_match':round(time.monotonic()-t,2),'rgb_difference':scores}
    if system:
        event['tap']=None
        event['system']='KEYCODE_BACK'
        shell('input','keyevent','KEYCODE_BACK')
    elif target:
        x1,y1,x2,y2=region(rect,original.size,pic.size)
        x,y=(x1+x2)//2,(y1+y2)//2
        assert 0<x<pic.width and 0<y<pic.height
        event['coordinates']=[x,y]
        shell('input','tap',str(x),str(y))
    steps.append(event)
    save(state)
    print(expected,target,score,flush=True)
def surroundings():
    # Use the measured, visible toggle in this specific build.
    # Consult the physical screenshot, then check that both directions work.
    act('mapa')
    original=info['mapa']
    turn=original['anchors']['TurnAtlas']
    w,h=original['size']
    _,before=screenshot()
    x=round((turn[0]+turn[2]/2)*before.width/w)
    y=round((turn[1]+turn[3]/2)*before.height/h)
    shell('input','tap',str(x),str(y))
    t=time.monotonic()
    while True:
        raw,pic=screenshot()
        diff=delta(sample(pic),sample(before))
        if diff>15:break
        if time.monotonic()-t>20:raise RuntimeError(('Arredores',x,y,diff))
        time.sleep(.4)
    filename='arredores.png'
    (dest/filename).write_bytes(raw)
    state['surroundings']={'coordinates':[x,y],'filename':filename,'difference_from_valley':diff,'sha256':sha(raw)}
    shell('input','tap',str(x),str(y))
def restore():
    paths=shell('run-as',pkg,'find','files','-name','state.json').splitlines()
    assert len(paths)==1,paths
    data=call('exec-out','run-as',pkg,'cat',paths[0])
    assert type(json.loads(data)) is dict
    state['save']={'bytes':len(data),'sha256':sha(data)}
    shutdown()
    start()
def back():
    act('campo','HudPause')
    act('pausa','Action_map')
    act('mapa')
    shell('input','keyevent','KEYCODE_BACK')
    time.sleep(3)
    raw,pic=screenshot()
    scores={nm:delta(sample(pic),v) for nm,v in comparisons.items()}
    best=min(scores,key=scores.get)
    if scores[best]>=24:best='outside'
    filename='system-back.png'
    (dest/filename).write_bytes(raw)
    state['system_back']={'event':'KEYCODE_BACK','before':'mapa','after':best,'difference':scores,'filename':filename,'sha256':sha(raw)}
    if best!='pausa':raise RuntimeError(('System Back',best))
    act('pausa',system=True)
    act('campo',system=True)
    act('pausa')
start()
act('titulo','Nova história')
act('filme','Pular filme',system=True)
act('saltar','Sim, pular',system=True)
for expected,target in [('filme','Pular filme'),('saltar','Sim, pular'),
                       ('instrucoes','Abrir a porta'),('campo','HudPause')]:
    act(expected,target)
for name,page in [('inventory','mochila'),('journal','diario'),('map','mapa'),('settings','opcoes')]:
    act('pausa','Action_'+name)
    if page=='mapa':
        surroundings()
        act(page,system=True)
    else:act(page,'CloseScreen')
act('pausa','Action_title')
act('continuar')
restore()
act('continuar','Continuar')
act('campo')
back()
shutdown()
state['status']='ready'
save(state)
