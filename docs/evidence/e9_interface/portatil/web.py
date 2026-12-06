"""Run a probe in a separate headless Chrome profile. On success reload same origin."""
import argparse, threading, tempfile, subprocess, os, json, base64, re
from pathlib import Path
from http.server import SimpleHTTPRequestHandler,ThreadingHTTPServer

def run(chrome,dist,out,software):
    out.mkdir(parents=True,exist_ok=False)
    dist=dist.resolve()
    assert (dist/'index.html').is_file()
    finished=threading.Event()
    seen={}
    class Handler(SimpleHTTPRequestHandler):
        extensions_map={**SimpleHTTPRequestHandler.extensions_map,'.wasm':'application/wasm'}
        def __init__(self,*a,**k):super().__init__(*a,directory=str(dist),**k)
        def log_message(self,*a):pass
        def end_headers(self):
            self.send_header('Cross-Origin-Embedder-Policy','require-corp')
            self.send_header('Cross-Origin-Opener-Policy','same-origin')
            super().end_headers()
        def do_POST(self):
            n=int(self.headers.get('Content-Length',0))
            if self.headers.get('Origin')!=base or not 0<n<10000000:
                self.send_error(403)
                return
            payload=self.rfile.read(n)
            reply=b'done'
            report=None
            m=re.fullmatch('/pic/([a-z_]{1,32})',self.path)
            if m:
                image=base64.b64decode(payload,validate=True)
                assert image.startswith(b'\x89PNG')
                (out/(m[1]+'.png')).write_bytes(image)
            elif self.path=='/phase':
                report=json.loads(payload)
                stage=int(report['stage'])
                assert stage in (0,1)
                previous=seen.get(stage)
                seen[stage]=report
                (out/('phase%d.json'%stage)).write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf8')
                if stage==0 and not previous and report['status']=='ready':reply=b'reload'
            else:
                self.send_error(404)
                return
            self.send_response(200)
            self.send_header('Content-Length',str(len(reply)))
            self.end_headers()
            self.wfile.write(reply)
            if report and reply==b'done':finished.set()
    with ThreadingHTTPServer(('127.0.0.1',0),Handler) as server:
        base='http://127.0.0.1:'+str(server.server_address[1])
        threading.Thread(target=server.serve_forever,daemon=True).start()
        try:
            with tempfile.TemporaryDirectory(dir=out,ignore_cleanup_errors=True) as tmp:
                opts=[str(chrome),'--headless=new','--mute-audio','--disable-background-networking',
                      '--no-first-run','--no-default-browser-check','--disable-extensions','--window-size=1280,720',
                      '--user-data-dir='+tmp,'--enable-logging=stderr','--use-gl=angle']
                if software:opts+=['--use-angle=swiftshader','--enable-unsafe-swiftshader']
                elif os.name=='nt':opts+=['--use-angle=d3d11','--enable-gpu']
                opts.append(base+'/')
                flags=subprocess.CREATE_NO_WINDOW if os.name=='nt' else 0
                with (out/'navegador.log').open('wb') as f:
                    proc=subprocess.Popen(opts,stdout=f,stderr=f,creationflags=flags)
                    try:
                        if not finished.wait(450):raise RuntimeError('Timeout')
                    finally:
                        if proc.poll() is None:proc.terminate()
                        try:proc.wait(timeout=30)
                        except subprocess.TimeoutExpired:proc.kill();proc.wait(timeout=30)
        finally:server.shutdown()
    for s,r in seen.items():
        print(s,r['status'],r['checks'],r['failures'])
    assert len(seen)==2 and all(r['status']=='ready' for r in seen.values()),'Probe failed'

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('chrome',type=Path)
    parser.add_argument('build',type=Path)
    parser.add_argument('output',type=Path)
    parser.add_argument('--software',action='store_true')
    a=parser.parse_args()
    run(a.chrome,a.build,a.output,a.software)
