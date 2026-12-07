import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import { spawn } from "node:child_process";
import { setTimeout as wait } from "node:timers/promises";

const [distArg, chrome, outputArg] = process.argv.slice(2);
if (!distArg || !chrome || !outputArg) throw new Error("Use export directory, Chrome executable and a new output directory");
const dist = path.resolve(distArg);
const output = path.resolve(outputArg);
fs.mkdirSync(output);
const mime = {".html":"text/html", ".js":"text/javascript", ".wasm":"application/wasm", ".png":"image/png"};
const server = http.createServer((req, res) => {
  const file = path.join(dist, path.basename(new URL(req.url,"http://localhost").pathname) || "index.html");
  if (!fs.existsSync(file) || !fs.statSync(file).isFile()) { res.writeHead(404); res.end(); return; }
  res.writeHead(200, {
    "Cross-Origin-Embedder-Policy":"require-corp",
    "Cross-Origin-Opener-Policy":"same-origin",
    "Content-Type":mime[path.extname(file)] || "application/octet-stream",
    "Content-Length":fs.statSync(file).size,
  });
  fs.createReadStream(file).pipe(res);
});
await new Promise(resolve => server.listen(0, "127.0.0.1", resolve));
const profile = path.join(output, "browser");
const args = ["--headless=new","--no-first-run","--no-default-browser-check","--disable-extensions",
  "--remote-debugging-port=0","--use-gl=angle","--use-angle=swiftshader","--enable-unsafe-swiftshader",
  "--window-size=1280,780","--disable-background-networking","--mute-audio",
  "--user-data-dir=" + profile,"about:blank"];
const browser = spawn(chrome,args,{windowsHide:true,stdio:"ignore"});
let ws;
try {
  const active=path.join(profile,"DevToolsActivePort");
  for (let i=0;!fs.existsSync(active)&&i<100;i++) await wait(100);
  const [port]=fs.readFileSync(active,"utf8").trim().split(/\r?\n/);
  const tabs=await (await fetch("http://127.0.0.1:"+port+"/json/list")).json();
  ws=new WebSocket(tabs.find(x=>x.type==="page").webSocketDebuggerUrl);
  await new Promise((resolve,reject)=>{ws.onopen=resolve;ws.onerror=reject});
  const waiting=new Map();
  const issues=[];
  let sequence=0;
  ws.onmessage=e=>{
    const data=JSON.parse(e.data);
    if (waiting.has(data.id)) {waiting.get(data.id)(data);waiting.delete(data.id);}
    if (data.method==="Runtime.exceptionThrown") issues.push(data.params.exceptionDetails.text);
    if (data.method==="Runtime.consoleAPICalled" && data.params.type==="error") {
      issues.push(data.params.args.map(x=>x.value||x.description).join(" "));
    }
  };
  function cmd(method,params={}) {
    const id=++sequence;
    return new Promise((resolve,reject)=>{
      waiting.set(id,data=>data.error?reject(data.error):resolve(data.result));
      ws.send(JSON.stringify({id,method,params}));
    });
  }
  async function evaluate(expression) {
    const r=await cmd("Runtime.evaluate",{expression,returnByValue:true});
    if (r.exceptionDetails) throw new Error(JSON.stringify(r.exceptionDetails));
    return r.result.value;
  }
  async function figure(name) {
    const shot=await cmd("Page.captureScreenshot",{format:"png"});
    fs.writeFileSync(path.join(output,name+".png"),Buffer.from(shot.data,"base64"));
  }
  await cmd("Runtime.enable");
  await cmd("Page.enable");
  await cmd("Emulation.setDeviceMetricsOverride",{width:1280,height:720,deviceScaleFactor:1,mobile:false});
  await cmd("Page.addScriptToEvaluateOnNewDocument",{source:`
    window.e10Nodes=[];
    const connect=AudioNode.prototype.connect;
    AudioNode.prototype.connect=function(destination,...args){
      const result=connect.call(this,destination,...args);
      if(destination instanceof AudioDestinationNode){
        const analyser=this.context.createAnalyser();
        analyser.fftSize=1024;
        connect.call(this,analyser);
        window.e10Nodes.push({context:this.context,analyser});
      }
      return result;
    };
  `});
  await cmd("Page.navigate",{url:"http://127.0.0.1:"+server.address().port+"/"});
  for(let i=0;i<100;i++) {
    await wait(400);
    const ready=await evaluate(`Boolean(document.querySelector('canvas')) &&
       (!document.querySelector('#status') || getComputedStyle(document.querySelector('#status')).display==='none')
       && window.e10Nodes.length>0`).catch(()=>false);
    if (ready) break;
    if(i===99)throw new Error("Canvas did not start");
  }
  await wait(350);
  await figure("titulo");
  const read=()=>evaluate(`({nodes:window.e10Nodes.map(({context,analyser})=>{
      const b=new Float32Array(analyser.fftSize); analyser.getFloatTimeDomainData(b);
      return {state:context.state,peak:Math.max(...b.map(Math.abs))};
    })})`);
  const facts={title:await read()};
  const captureStates=async phase=>{
    await wait(350);
    await figure(phase);
    facts[phase]=await read();
  };
  const phaseFile=path.join(output,"comandos.jsonl");
  let visited=0;
  for(let tries=0;tries<240;tries++){
    await wait(500);
    if(!fs.existsSync(phaseFile)) continue;
    const entries=fs.readFileSync(phaseFile,"utf8").trim().split(/\r?\n/).filter(Boolean);
    if(visited>=entries.length)continue;
    const action=JSON.parse(entries[visited++]);
    if(action.done) break;
    if(action.click){
      const [x,y]=action.click;
      await cmd("Input.dispatchMouseEvent",{type:"mousePressed",x,y,button:"left",clickCount:1});
      await cmd("Input.dispatchMouseEvent",{type:"mouseReleased",x,y,button:"left",clickCount:1});
    } else if(action.key){
      const [key,code,vk]=action.key;
      await cmd("Input.dispatchKeyEvent",{type:"keyDown",key,code,windowsVirtualKeyCode:vk});
      await cmd("Input.dispatchKeyEvent",{type:"keyUp",key,code,windowsVirtualKeyCode:vk});
    }
    await captureStates(action.label);
    fs.writeFileSync(path.join(output,"estados.json"),JSON.stringify({facts,issues},null,2));
  }
  fs.writeFileSync(path.join(output,"estados.json"),JSON.stringify({facts,issues},null,2));
} finally {
  ws?.close();
  browser.kill();
  server.close();
}
