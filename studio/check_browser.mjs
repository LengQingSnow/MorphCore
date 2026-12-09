/* End-to-end Edge/Chromium test. Drives the displayed controls and the production RTL backend. */
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import {fileURLToPath} from "node:url";
import {spawn} from "node:child_process";
const here=path.dirname(fileURLToPath(import.meta.url));
const evidence=path.join(here,"evidence");
const port=Number(process.env.MORPHCORE_STUDIO_TEST_PORT||18719);
const addr="http://127.0.0.1:"+port;
const browser=process.env.CHROME_BIN||"C:\\Program Files (x86)\\Microsoft\\Edge\\Application\\msedge.exe";
const wait=ms=>new Promise(resolve=>setTimeout(resolve,ms));
async function until(fn,ms,msg) {
  const end=Date.now()+ms;
  while(Date.now()<end){const v=await fn();if(v)return v;await wait(220);}
  throw Error(msg);
}
try {const existing=await fetch(addr+"/api/samples"); if(existing.ok)throw Error("Test port is already occupied");}
catch(e) {if(e.message!=="fetch failed")throw e;}
fs.mkdirSync(evidence,{recursive:true});
const server=spawn(process.env.PYTHON||"python",["-B",path.join(here,"studio.py"),"--port",String(port)],{windowsHide:true,stdio:"ignore"});
let edge,ws;
try {
  await until(async()=>{try{return (await fetch(addr+"/api/samples")).ok;}catch{return false;}},20000,"Studio startup timed out");
  const profile=fs.mkdtempSync(path.join(os.tmpdir(),"morphcore-studio-browser-"));
  edge=spawn(browser,["--headless=new","--disable-gpu","--no-first-run","--disable-background-networking",
    "--disable-component-update","--remote-debugging-address=127.0.0.1","--remote-debugging-port=0",
    "--user-data-dir="+profile,"--lang=zh-CN","about:blank"],{windowsHide:true,stdio:"ignore"});
  const file=path.join(profile,"DevToolsActivePort");
  const cdpPort=await until(()=>{try{return fs.readFileSync(file,"utf8").split(/\r?\n/)[0];}catch{return false;}},20000,"Edge startup timed out");
  const tabs=await (await fetch("http://127.0.0.1:"+cdpPort+"/json/list")).json();
  ws=new WebSocket(tabs.find(t=>t.type==="page").webSocketDebuggerUrl);
  await new Promise((ok,fail)=>{ws.addEventListener("open",ok,{once:true});ws.addEventListener("error",fail,{once:true});});
  let seq=0;const pending=new Map();
  ws.onmessage=e=>{const msg=JSON.parse(e.data);if(pending.has(msg.id)){const [ok,fail]=pending.get(msg.id);pending.delete(msg.id);msg.error?fail(Error(msg.error.message)):ok(msg.result);}};
  function cdp(method,params={}){return new Promise((ok,fail)=>{const id=++seq;pending.set(id,[ok,fail]);ws.send(JSON.stringify({id,method,params}));});}
  async function js(expr){const reply=await cdp("Runtime.evaluate",{expression:expr,returnByValue:true});if(reply.exceptionDetails)throw Error(reply.exceptionDetails.text);return reply.result.value;}
  await cdp("Emulation.setDeviceMetricsOverride",{width:1280,height:1060,deviceScaleFactor:1,mobile:false});
  await cdp("Page.navigate",{url:addr});
  await until(()=>js("document.querySelectorAll('[data-sample]').length===3"),10000,"Sample thumbnails unavailable");
  if(process.argv.includes("--replay")) {
    await cdp("Page.navigate",{url:addr+"/?example=drawn-mixed"});
    await until(()=>js("document.getElementById('status')?.textContent.includes('已保存')"),12000,"Archived run not shown");
    const image=await cdp("Page.captureScreenshot",{format:"png",captureBeyondViewport:true});
    fs.writeFileSync(path.join(evidence,"drawn-mixed","studio.png"),Buffer.from(image.data,"base64"));
    console.log("PASS rendering saved real RTL run");
  } else {
  const sampleOk=await js("document.querySelector('[data-sample=\"1\"]').click(); document.getElementById('source').textContent.includes('#1')");
  if(!sampleOk)throw Error("sample selection failed");
  await js("document.getElementById('clear').click(); document.querySelector('[data-mode=\"mixed\"]').click()");
  const box=await js("JSON.parse(JSON.stringify(document.getElementById('draw').getBoundingClientRect().toJSON()))");
  // A freehand-style single stroke. Screen-space pointer events pass through the real brush and quantizer.
  const stroke=[[.25,.34],[.30,.24],[.43,.19],[.57,.19],[.66,.25],[.68,.34],[.64,.42],
                [.58,.49],[.49,.57],[.40,.65],[.31,.74],[.26,.79],[.39,.80],[.53,.79],[.68,.78],[.75,.75]];
  for(let i=0;i<stroke.length;i++){
    const [u,v]=stroke[i], x=box.x+u*box.width, y=box.y+v*box.height;
    await cdp("Input.dispatchMouseEvent",{type:i===0?"mousePressed":"mouseMoved",x,y,button:"left",buttons:1,clickCount:1});
  }
  const [u,v]=stroke.at(-1);
  await cdp("Input.dispatchMouseEvent",{type:"mouseReleased",x:box.x+u*box.width,y:box.y+v*box.height,button:"left",buttons:0,clickCount:1});
  await js("document.getElementById('go').click()");
  const id=await until(()=>js("(/^[0-9]{8}-[0-9]{6}-[a-f0-9]{8}$/).test(document.getElementById('runid').textContent) && document.getElementById('runid').textContent"),20000,"Run not started");
  console.log("Running actual mixed RTL for drawn input",id);
  await until(()=>js("!document.getElementById('go').disabled"),30*60*1000,"SoC run exceeded 30 minutes");
  const state=await (await fetch(addr+"/api/runs/"+id)).json();
  if(state.status!=="passed" || state.sample!==null || state.mode!=="mixed" || state.match.hidden!==32 || state.match.scores!==10 || !state.match.digit)throw Error(JSON.stringify(state));
  const uiDigit=await js("document.getElementById('digit').textContent");
  if(uiDigit!==String(state.hardware.digit))throw Error("Displayed class mismatch");
  const dir=path.join(evidence,"drawn-mixed");fs.mkdirSync(dir,{recursive:true});
  for(const f of ["frame.bin","request.json","uart.log","sim.log","launch.log","result.json"])
    fs.copyFileSync(path.join(here,"runs",id,f),path.join(dir,f));
  const screenshot=await cdp("Page.captureScreenshot",{format:"png",captureBeyondViewport:true});
  fs.writeFileSync(path.join(dir,"studio.png"),Buffer.from(screenshot.data,"base64"));
  console.log("PASS real browser; predicted",state.hardware.digit,"golden",state.golden.digit,"cycles",state.hardware.metrics.cycles,"wall seconds",state.wall_seconds);
  }
} finally {if(ws && ws.readyState===1)ws.close();if(edge)edge.kill();server.kill();}
