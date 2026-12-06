"""Run the full game lighting fixture in an isolated, silent headless browser.
Serves the build on the loopback interface for this process only.
"""
import argparse, http.server, json, os, subprocess, tempfile, threading
from pathlib import Path

def run(exe,dist,output,hardware=False):
    dist=dist.resolve()
    assert (dist/'index.html').is_file()
    done=threading.Event()
    received={}
    class Server(http.server.SimpleHTTPRequestHandler):
        extensions_map={**http.server.SimpleHTTPRequestHandler.extensions_map,'.wasm':'application/wasm'}
        def __init__(self,*args,**kwargs):
            super().__init__(*args,directory=str(dist),**kwargs)
        def log_message(self,*a):pass
        def end_headers(self):
            self.send_header('Cross-Origin-Embedder-Policy','require-corp')
            self.send_header('Cross-Origin-Opener-Policy','same-origin')
            super().end_headers()
        def do_POST(self):
            n=int(self.headers.get('Content-Length',0))
            if self.path.startswith('/pic/') and 0<n<8000000 and self.headers.get('Origin')==base:
                import base64
                key=self.path[5:]
                import re
                permitted=re.fullmatch(r'fair_(compact|wide)_(tap|pad)_(post|linen|boats|stones|broth)_(market|details|active|work|receipt|food|front)',key)
                if not permitted and key not in ('market','table','lamp','tea_day','tea_evening','wharf','forest','farm','water_shrine','leaves_shrine','echo_shrine','yard_spring','yard_summer','yard_autumn','yard_winter','aurora_1','aurora_7','aurora_12','abyss_1','winter_court'):
                    self.send_error(404);return
                image=base64.b64decode(self.rfile.read(n),validate=True)
                if not image.startswith(b'\x89PNG'):
                    self.send_error(400);return
                (output.parent/(key+'.png')).write_bytes(image)
                self.send_response(200);self.end_headers()
                return
            if self.path!='/bench-result' or self.headers.get('Origin')!=base or not 0<n<131072:
                self.send_error(403);return
            r=json.loads(self.rfile.read(n))
            if r.get('platform')!='Web' or 'runs'not in r:
                self.send_error(400);return
            received.update(r)
            received['browser']=self.headers.get('User-Agent')
            self.send_response(200);self.end_headers()
            done.set()
    with http.server.ThreadingHTTPServer(('127.0.0.1',0),Server) as srv:
        base='http://127.0.0.1:'+str(srv.server_port)
        th=threading.Thread(target=srv.serve_forever,daemon=True)
        th.start()
        try:
            with tempfile.TemporaryDirectory(prefix='lunavale-light-chrome-',ignore_cleanup_errors=True) as user:
                args=[str(exe),'--headless=new','--window-size=960,540','--no-first-run','--no-default-browser-check',
                      '--mute-audio','--autoplay-policy=no-user-gesture-required',
                      '--disable-background-networking','--disable-extensions',
                      '--disable-features=MediaRouter','--user-data-dir='+user,
                      '--enable-logging=stderr','--use-gl=angle',
                      *(['--use-angle=d3d11','--enable-gpu','--ignore-gpu-blocklist'] if hardware else ['--use-angle=swiftshader','--enable-unsafe-swiftshader']),
                      base+'/index.html']
                flags=subprocess.CREATE_NO_WINDOW if os.name=='nt' else 0
                with (output.parent/'chrome.log').open('wb') as log:
                    proc=subprocess.Popen(args,creationflags=flags,stdout=log,stderr=log)
                    try:
                        if not done.wait(325):raise RuntimeError('Fixture did not answer')
                    finally:
                        if proc.poll() is None:proc.terminate()
                        try:
                            proc.wait(timeout=62)
                        except subprocess.TimeoutExpired:
                            proc.kill()
                            proc.wait(timeout=62)
        finally:srv.shutdown()
    output.write_text(json.dumps(received,indent=2)+'\n')
    print(received['platform'],received['status'],received['differences'],received['failures'])

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('browser',type=Path)
    p.add_argument('build',type=Path)
    p.add_argument('output',type=Path)
    p.add_argument("--gpu",action="store_true")
    a=p.parse_args()
    run(a.browser,a.build,a.output,a.gpu)

