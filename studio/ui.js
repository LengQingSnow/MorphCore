"use strict";
const el = id => document.getElementById(id);
const draw = el("draw");
let buffer = new Uint8Array(784), selected = null, mode = "int8", active = false, last = null;
const hint = {int4:"两层均使用 INT4 点积扩展。",int8:"两层均使用 4 × 4 主阵列。",int16:"两层均使用 INT16 多周期点积扩展。",mixed:"第一层使用 INT8 主阵列，第二层使用 INT4 点积扩展。"};
const metricDefs = [
  ["cycles", "SoC 周期"], ["npu_busy", "主阵列任务忙周期"], ["mem_wait", "存储等待周期"],
  ["gemm_macs", "主阵列 MAC 数"], ["dma_bytes", "DMA 字节数"], ["bus_wait", "总线等待周期"],
  ["util", "主阵列利用率 · 整段推理"], ["estimated", "按 100 MHz 折算"], ["wall", "电脑仿真墙钟"], ["boot", "CPU 执行固件"]
];
const metricVals = {};
for (const [key,label] of metricDefs) {
  let wrap = document.createElement("div");
  wrap.className = "metric";
  let name = document.createElement("span"); name.textContent = label;
  let val = document.createElement("strong"); val.textContent = "—";
  wrap.append(name,val); el("metrics").append(wrap); metricVals[key] = val;
}
function paint(canvas, values) {
  const ctx = canvas.getContext("2d"), img = ctx.createImageData(28,28);
  for (let i=0; i<784; i++) {
    const t = values[i]/255;
    for (const [j,base,scale] of [[0,20,218],[1,36,216],[2,33,204]]) img.data[i*4+j] = base+t*scale;
    img.data[i*4+3] = 255;
  }
  ctx.putImageData(img,0,0);
}
function markSample(id) {
  selected = id;
  document.querySelectorAll("[data-sample]").forEach(btn=>btn.classList.toggle("on",Number(btn.dataset.sample)===id));
  el("source").textContent = id===null ? "手写输入" : "MNIST 测试集 #" + id;
}
function clearPicture() {buffer.fill(0); markSample(null); paint(draw,buffer);}
function brush(x,y) {
  for (let row=Math.max(0,Math.floor(y-1.7));row<=Math.min(27,Math.ceil(y+1.7));row++){
    for(let col=Math.max(0,Math.floor(x-1.7));col<=Math.min(27,Math.ceil(x+1.7));col++){
      const a = Math.max(0,Math.min(1,1.65-Math.hypot(col-x,row-y)));
      const i=row*28+col; buffer[i]=Math.max(buffer[i],Math.round(255*a));
    }
  }
}
function point(e) {
  const r=draw.getBoundingClientRect(), x=(e.clientX-r.left)*28/r.width-.5, y=(e.clientY-r.top)*28/r.height-.5;
  const start=last||[x,y], n=Math.max(1,Math.ceil(Math.hypot(start[0]-x,start[1]-y)*2));
  for(let j=1;j<=n;j++) brush(start[0]+(x-start[0])*j/n,start[1]+(y-start[1])*j/n);
  last=[x,y]; paint(draw,buffer);
}
draw.addEventListener("pointerdown",e=>{if(active)return;markSample(null);last=null;draw.setPointerCapture(e.pointerId);point(e);});
draw.addEventListener("pointermove",e=>{if(last)point(e);});
for(const event of ["pointerup","pointercancel","lostpointercapture"])draw.addEventListener(event,()=>{last=null;});
el("clear").onclick=clearPicture;
function chooseMode(selectedMode) {
  mode=selectedMode; el("modeHelp").textContent=hint[mode];
  document.querySelectorAll("[data-mode]").forEach(btn=>{const on=mode===btn.dataset.mode;btn.classList.toggle("on",on);btn.setAttribute("aria-pressed",String(on));});
}
document.querySelectorAll("[data-mode]").forEach(btn=>btn.onclick=()=>chooseMode(btn.dataset.mode));
chooseMode(mode);
function bars(scores) {
  const box=el("bars");box.replaceChildren();const mx=scores? Math.max(...scores.map(Math.abs),1):1;
  for(let i=0;i<10;i++){
    const row=document.createElement("div");row.className="bar";
    const label=document.createElement("span");label.textContent=i;
    const track=document.createElement("i"), value=document.createElement("b"), num=document.createElement("em");
    const n=scores?scores[i]:0, len=Math.abs(n)/mx*50;
    value.style.left=(n<0?50-len:50)+"%";value.style.width=len+"%";value.classList.toggle("neg",n<0);
    num.textContent=scores?n:"—";track.append(value);row.append(label,track,num);box.append(row);
  }
}
function setStatus(status,msg) {el("status").className="pill "+status;el("status").textContent=msg;}
function lock(state) {active=state;document.querySelectorAll("button").forEach(b=>b.disabled=state);}
async function request(url,options) {
  const r=await fetch(url,options);const data=await r.json();if(!r.ok)throw Error(data.error||("HTTP "+r.status));return data;
}
function render(run) {
  const labels={passed:"逐项一致", mismatch:"结果有差异",error:"运行失败",running:"仿真中"};
  setStatus(run.status,labels[run.status]);el("runid").textContent=run.id;
  el("uart").textContent=run.uart||run.launch_tail||"等待本次固件输出…";
  if(run.wall_seconds!==undefined)metricVals.wall.textContent=run.wall_seconds.toFixed(2)+" s";
  if(run.status==="error"){el("match").textContent=run.error;return;}
  if(!run.hardware)return;
  const r=run.hardware;
  el("digit").textContent=r.digit;
  el("gold").textContent="黄金 "+run.golden.digit+(run.label==null?"":" · 标签 "+run.label);
  el("match").textContent="隐藏层 "+run.match.hidden+"/32　·　类别得分 "+run.match.scores+"/10　·　预测类别"+(run.match.digit?"一致":"有差异");
  bars(r.scores);
  for(const [key,n] of Object.entries(r.metrics))metricVals[key].textContent=n.toLocaleString();
  metricVals.estimated.textContent=(r.metrics.cycles/100000).toFixed(3)+" ms";
  metricVals.boot.textContent=run.uart.split(/\r?\n/).includes("BOOT OK")?"BOOT OK":"未见启动标记";
  metricVals.util.textContent=r.metrics.cycles? (100*r.metrics.gemm_macs/(16*r.metrics.cycles)).toFixed(4)+"%":"—";
}
async function runSoc() {
  lock(true);el("digit").textContent="—";el("gold").textContent="等待 UART 输出";bars(null);
  Object.values(metricVals).forEach(val=>val.textContent="—");
  el("uart").textContent="正在提交输入…";el("match").textContent="等待本次 RTL 输出与黄金模型核对。";
  el("runid").textContent="正在提交";setStatus("running","正在提交");
  try {
    const payload=selected===null?{mode,pixels:Array.from(buffer)}:{mode,sample:selected};
    let r=await request("/api/runs",{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify(payload)});
    render(r);
    while(r.status==="running") {
      await new Promise(resolve=>setTimeout(resolve,900));
      r=await request("/api/runs/"+r.id);render(r);
    }
  } catch(e) {setStatus("error","运行失败");el("match").textContent=e.message;}
  finally {lock(false);}
}
async function init() {
  bars(null);paint(draw,buffer);el("go").onclick=runSoc;
  try {
    const samples=await request("/api/samples");
    for(const s of samples){
      const b=document.createElement("button"), img=document.createElement("canvas");
      b.dataset.sample=s.index;b.type="button";img.width=28;img.height=28;paint(img,s.pixels);
      b.append(img,document.createTextNode("样本 "+s.index));b.onclick=()=>{buffer=Uint8Array.from(s.pixels);markSample(s.index);paint(draw,buffer);};
      el("samples").append(b);
    }
    el("samples").firstElementChild.click();el("go").disabled=false;
    if(new URLSearchParams(location.search).get("example")==="drawn-mixed") {
      const saved=await request("/api/example");buffer=Uint8Array.from(saved.pixels);markSample(null);paint(draw,buffer);
      chooseMode(saved.result.mode);render(saved.result);
      el("source").textContent="已保存的手写输入";el("status").textContent+=" · 已保存";
    }
  } catch(e) {setStatus("error","载入失败");el("source").textContent=e.message;}
}
init();
