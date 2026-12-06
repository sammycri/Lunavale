"""Run the QA executable twice on a private Win32 desktop with one isolated profile."""
import os,subprocess,uuid,shutil,json,argparse
from pathlib import Path
import win32con,win32event,win32process,win32service
def run(engine,out,project=None,compare=False):
    out.mkdir(exist_ok=False,parents=True)
    work=out/'dados'
    work.mkdir()
    desk_name='LunavalePortatil'+uuid.uuid4().hex
    env={**os.environ,'APPDATA':str(work),'LUNAVALE_E9_PROBE':'enabled'}
    env['LUNAVALE_COMPARISON']='enabled' if compare else ''
    access=win32con.DESKTOP_CREATEWINDOW | win32con.DESKTOP_READOBJECTS | win32con.DESKTOP_WRITEOBJECTS
    desktop=win32service.CreateDesktop(desk_name,0,access,None)
    startup=win32process.STARTUPINFO()
    startup.lpDesktop=desk_name
    if engine.stem.endswith('_console'):engine=engine.with_name(engine.stem.removesuffix('_console')+engine.suffix)
    try:
        for i in range(1 if compare else 2):
            log=out/('game%d.log'%i)
            args=[str(engine),'--audio-driver','Dummy','--log-file',str(log),'--resolution','960x540']
            if project:args+=['--path',str(project),'res://scenes/release.tscn']
            proc,thread,pid,t=win32process.CreateProcess(str(engine),subprocess.list2cmdline(args),None,None,False,win32con.CREATE_NO_WINDOW|win32con.CREATE_UNICODE_ENVIRONMENT,env,str(project or engine.parent),startup)
            thread.Close()
            try:
                if win32event.WaitForSingleObject(proc,160000)==win32event.WAIT_TIMEOUT:raise TimeoutError(log)
                status=win32process.GetExitCodeProcess(proc)
            finally:
                if win32event.WaitForSingleObject(proc,0)==win32event.WAIT_TIMEOUT:
                    win32process.TerminateProcess(proc,124)
                    win32event.WaitForSingleObject(proc,5000)
                proc.Close()
            result=next(work.rglob('phase%d.json'%i),None)
            if result:
                shutil.copy(result,out/result.name)
                for f in result.parent.glob('*.png'):shutil.copy(f,out/f.name)
                r=json.loads(result.read_text(encoding='utf8'))
                print(i,r['status'],r['checks'],r['failures'])
            assert status==0 and result and r['status']=='ready',log
            if log.exists():
                s=log.read_text(encoding='utf8',errors='replace')
                if 'SCRIPT ERROR:' in s or '\nERROR:' in s:raise ValueError(log)
    finally:desktop.CloseDesktop()
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('engine',type=Path)
    p.add_argument('dest',type=Path)
    p.add_argument('--project',type=Path)
    a=p.parse_args()
    run(a.engine.resolve(),a.dest.resolve(),a.project.resolve() if a.project else None)
