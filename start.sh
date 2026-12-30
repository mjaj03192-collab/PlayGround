#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] || { echo "PORT must be numeric: $PORT" >&2; exit 1; }

# Time every external setup/build/serve command while leaving its output visible.
timed() { /usr/bin/time -p "$@"; }
BUILD_DIR=""

if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    timed npm ci --no-audit --no-fund
  else
    timed npm install --no-audit --no-fund
  fi
  if timed node -e 'const p=require(process.argv[1]); process.exit(p.scripts?.build ? 0 : 1)' "$PROJECT_DIR/package.json"; then
    timed npm run build
    for candidate in "$PROJECT_DIR/dist" "$PROJECT_DIR/build" "$PROJECT_DIR/out"; do
      if [[ -f "$candidate/index.html" ]]; then BUILD_DIR="$candidate"; break; fi
    done
    [[ -n "$BUILD_DIR" ]] || { echo 'Build completed but did not produce dist/, build/, or out/index.html.' >&2; exit 1; }
  elif [[ -f "$PROJECT_DIR/index.html" ]]; then
    BUILD_DIR="$PROJECT_DIR"
  else
    echo 'package.json has no build script and no root index.html.' >&2
    exit 1
  fi
elif [[ -f "$PROJECT_DIR/index.html" ]]; then
  BUILD_DIR="$PROJECT_DIR"
else
  # This repository has no app source yet; create a self-contained playable build.
  BUILD_DIR="$PROJECT_DIR/dist"
  timed mkdir -p "$BUILD_DIR"
  timed bash -c 'cat > "$1"' _ "$BUILD_DIR/index.html" <<'HTML'
<!doctype html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"><meta name="theme-color" content="#101513">
<title>درفت العراق | طريق الصحراء</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=IBM+Plex+Sans+Arabic:wght@400;600;700;800&display=swap');
:root{color-scheme:dark;--gold:#e4ad55;--cream:#f6ead2;--muted:#9a9b91;--glass:#101512d9}*{box-sizing:border-box}body{margin:0;background:#101513;color:var(--cream);font-family:'IBM Plex Sans Arabic',Tahoma,sans-serif;overflow:hidden}button{font:inherit;color:inherit;cursor:pointer}.game{height:100svh;min-height:540px;position:relative;overflow:hidden;background:radial-gradient(ellipse at 50% 70%,#66725d 0,#344038 38%,#171d19 78%)}canvas{position:absolute;inset:0;width:100%;height:100%;display:block}.grain{position:absolute;inset:0;pointer-events:none;opacity:.09;background-image:url("data:image/svg+xml,%3Csvg viewBox='0 0 180 180' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.8' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='.32'/%3E%3C/svg%3E")}.top{position:absolute;top:0;left:0;right:0;padding:24px 4vw;display:flex;align-items:flex-start;justify-content:space-between;pointer-events:none}.brand{display:flex;gap:14px;align-items:center;text-shadow:0 2px 18px #000}.mark{width:44px;height:44px;border:1px solid #e4ad5577;border-radius:50%;display:grid;place-items:center;color:var(--gold);font-size:23px}.brand strong{display:block;font-size:19px;letter-spacing:.02em}.brand small{color:#c1bba8;font-size:11px;letter-spacing:.17em}.badge{direction:ltr;border:1px solid #ffffff24;background:#10151288;padding:9px 14px;border-radius:30px;font:700 11px sans-serif;letter-spacing:.14em;color:#e6c997}.badge i{display:inline-block;width:7px;height:7px;border-radius:50%;background:#c9e091;box-shadow:0 0 10px #c9e091;margin-right:8px}.panel{position:absolute;background:linear-gradient(130deg,#171d19ee,#101512c9);border:1px solid #ffffff1a;box-shadow:0 20px 70px #0005;backdrop-filter:blur(16px);border-radius:16px}.selection{top:24%;right:5%;width:min(360px,39vw);padding:24px}.eyebrow{font:700 10px sans-serif;letter-spacing:.22em;color:var(--gold);direction:ltr;text-align:right}.selection h1{font-size:clamp(25px,3vw,40px);line-height:1.15;margin:8px 0 5px}.selection p{margin:0 0 20px;color:#b1b2a7;font-size:13px}.cars{display:grid;gap:8px}.car{display:flex;align-items:center;gap:12px;width:100%;padding:10px 12px;text-align:right;border-radius:10px;border:1px solid #ffffff12;background:#ffffff06;transition:.2s}.car:hover,.car.active{border-color:#e4ad55aa;background:#e4ad5512;transform:translateX(-2px)}.swatch{width:35px;height:27px;border-radius:7px;position:relative;box-shadow:inset 0 -7px 7px #0006}.swatch:after{content:'';position:absolute;left:5px;right:4px;top:-3px;height:9px;border-radius:8px 8px 2px 2px;background:inherit;filter:brightness(1.3)}.carname{flex:1;font-weight:700;font-size:14px}.carname small{display:block;color:#9b9e91;font-weight:400;font-size:10px;margin-top:1px}.arrow{color:#938b77;font-size:18px}.start{width:100%;margin-top:17px;padding:13px;background:var(--gold);border:0;border-radius:9px;color:#151914;font-weight:800;box-shadow:0 7px 24px #e4ad5522;transition:.2s}.start:hover{background:#f1c778;transform:translateY(-1px)}.stats{position:absolute;top:24%;left:5%;width:205px;padding:20px;direction:ltr}.statlabel{color:#9e9f94;font:700 9px sans-serif;letter-spacing:.19em}.score{font:800 40px/1.2 sans-serif;color:#f5e1b5;margin:6px 0}.meter{height:4px;background:#ffffff1a;border-radius:3px;overflow:hidden;margin:12px 0 16px}.meter b{height:100%;display:block;width:0;background:linear-gradient(90deg,#d18b3f,#f4d28b);transition:width .2s}.statrow{display:flex;justify-content:space-between;color:#a6a69a;font:700 10px sans-serif;margin-top:9px}.statrow strong{color:#eee2c9}.bottom{position:absolute;bottom:22px;left:0;right:0;display:flex;align-items:flex-end;justify-content:space-between;padding:0 4vw;pointer-events:none}.hint{font-size:11px;color:#ded6c2a8;letter-spacing:.03em}.hint b{color:#eee1c5}.controls{display:none;gap:10px;pointer-events:auto;direction:ltr}.pad{width:57px;height:57px;border-radius:50%;border:1px solid #fff4;background:#111a;color:#fff9;font-size:20px;touch-action:none;user-select:none}.pad:active,.pad.on{background:#e4ad5555;border-color:var(--gold)}.overlay{display:none;position:absolute;inset:0;background:#080b09a6;place-items:center}.overlay.show{display:grid}.result{width:min(350px,88vw);padding:27px;text-align:center}.result h2{margin:0 0 8px;font-size:27px}.result p{margin:0 0 18px;color:#aaa99d}.result button{width:100%;padding:12px;border:0;border-radius:9px;background:var(--gold);color:#141812;font-weight:800}.toast{position:absolute;top:15%;left:50%;transform:translate(-50%,-10px);opacity:0;background:#101512df;border:1px solid #e4ad5580;padding:10px 18px;border-radius:24px;font-weight:700;transition:.25s;pointer-events:none}.toast.show{opacity:1;transform:translate(-50%,0)}@media(max-width:700px){.top{padding:16px 18px}.brand strong{font-size:15px}.brand small{font-size:9px}.mark{width:37px;height:37px}.badge{font-size:9px;padding:8px 10px}.selection{top:auto;bottom:105px;right:14px;left:14px;width:auto;padding:16px}.selection h1{font-size:25px}.selection p{margin-bottom:10px;font-size:11px}.cars{grid-template-columns:repeat(5,minmax(0,1fr));gap:5px}.car{display:block;text-align:center;padding:8px 2px}.swatch{width:27px;height:19px;margin:0 auto 6px}.swatch:after{height:6px}.carname{font-size:10px;line-height:1.2}.carname small{display:none}.arrow{display:none}.start{margin-top:10px;padding:10px}.stats{top:83px;left:14px;width:145px;padding:12px}.score{font-size:29px;margin:2px 0}.meter{margin:7px 0}.statrow{margin-top:5px}.bottom{bottom:15px;padding:0 16px}.hint{font-size:9px;max-width:49%}.controls{display:flex}.pad{width:49px;height:49px;font-size:17px}.selection:not(.playing)~.stats{top:17%}.game.running .selection{display:none}.game.running .controls{display:flex}.game.running .stats{top:83px}.overlay{z-index:5}}
</style></head>
<body><main class="game" id="game"><canvas id="scene" aria-label="لعبة درفت على طريق عراقي"></canvas><div class="grain"></div>
<header class="top"><div class="brand"><div class="mark">✦</div><div><strong>درفت العراق</strong><small>IRAQ · DESERT RUN</small></div></div><div class="badge"><i></i> OPEN ROAD · 01</div></header>
<section class="panel selection" id="selection"><div class="eyebrow">اختَر سيارتك</div><h1>ليل بغداد،<br>والطريق إلك.</h1><p>جهّز سيارتك وخلّي الكفرات تحچي.</p><div class="cars" id="cars"></div><button class="start" id="start">ابدأ الدرفت&nbsp; ↗</button></section>
<aside class="panel stats"><div class="statlabel">DRIFT SCORE</div><div class="score" id="score">00000</div><div class="meter"><b id="meter"></b></div><div class="statrow"><span>BEST</span><strong id="best">00000</strong></div><div class="statrow"><span>SPEED</span><strong><span id="speed">0</span> KM/H</strong></div></aside>
<div class="bottom"><div class="hint" id="hint"><b>W A S D</b> أو الأسهم للقيادة &nbsp;·&nbsp; <b>SPACE</b> فرامل اليد</div><div class="controls"><button class="pad" data-key="ArrowLeft">◀</button><button class="pad" data-key="ArrowDown">▼</button><button class="pad" data-key="ArrowUp">▲</button><button class="pad" data-key="ArrowRight">▶</button></div></div>
<div class="toast" id="toast">درفت ممتاز! +<span id="gain">0</span></div><div class="overlay" id="overlay"><div class="panel result"><h2>انتهت الجولة</h2><p>نتيجتك <b id="final">0</b> نقطة — جاهز لجولة ثانية؟</p><button id="again">ارجع للطريق</button></div></div></main>
<script>
(()=>{'use strict';const cars=[['كامري','TOYOTA · 2022','#c9c4b8'],['سوناتا','HYUNDAI · 2023','#536a72'],['فورد','FORD · 1970','#a84635'],['شاص','TOYOTA · 79','#d5a74e'],['مايباخ','MAYBACH · S','#283b36']];let selected=0,active=false,score=0,best=+(localStorage.driftBest||0),speed=0,steer=0,drift=0,curve=0,road=0,last=0,keys={};const $=s=>document.querySelector(s),game=$('#game'),canvas=$('#scene'),ctx=canvas.getContext('2d'),D=()=>Math.min(devicePixelRatio||1,2),carsEl=$('#cars');
cars.forEach((c,i)=>{const b=document.createElement('button');b.className='car'+(!i?' active':'');b.innerHTML=`<span class="swatch" style="background:${c[2]}"></span><span class="carname">${c[0]}<small>${c[1]}</small></span><span class="arrow">›</span>`;b.onclick=()=>{selected=i;document.querySelectorAll('.car').forEach((x,j)=>x.classList.toggle('active',i===j));draw()};carsEl.append(b)});$('#best').textContent=String(best).padStart(5,'0');
function resize(){const d=D();canvas.width=innerWidth*d;canvas.height=innerHeight*d;ctx.setTransform(d,0,0,d,0,0);draw()}addEventListener('resize',resize);
function poly(points,color){ctx.fillStyle=color;ctx.beginPath();points.forEach((p,i)=>i?ctx.lineTo(...p):ctx.moveTo(...p));ctx.closePath();ctx.fill()}
function drawCar(x,y,s,color,angle=0){ctx.save();ctx.translate(x,y);ctx.rotate(angle);ctx.scale(s,s);ctx.shadowColor='#080a09';ctx.shadowBlur=23;ctx.shadowOffsetY=12;ctx.fillStyle=color;ctx.beginPath();ctx.roundRect(-38,-60,76,125,17);ctx.fill();ctx.shadowColor='transparent';ctx.fillStyle='#192422';ctx.beginPath();ctx.roundRect(-27,-43,54,38,12);ctx.fill();ctx.fillStyle='#bfceb9';ctx.globalAlpha=.5;ctx.fillRect(-24,-40,48,3);ctx.globalAlpha=1;ctx.fillStyle='#e7d8b7';ctx.fillRect(-31,49,13,5);ctx.fillRect(18,49,13,5);ctx.fillStyle='#080b0c';ctx.fillRect(-42,-34,5,21);ctx.fillRect(37,-34,5,21);ctx.fillRect(-42,29,5,21);ctx.fillRect(37,29,5,21);ctx.fillStyle='#f7edda';ctx.fillRect(-28,-58,17,4);ctx.fillRect(11,-58,17,4);ctx.restore()}
function draw(){const w=innerWidth,h=innerHeight;ctx.clearRect(0,0,w,h);const sky=ctx.createLinearGradient(0,0,0,h*.65);sky.addColorStop(0,'#1b2526');sky.addColorStop(.65,'#ae805e');sky.addColorStop(1,'#e1b77c');ctx.fillStyle=sky;ctx.fillRect(0,0,w,h);const horizon=h*.47;ctx.fillStyle='#e5c28a';ctx.globalAlpha=.3;ctx.beginPath();ctx.arc(w*.76,horizon-42,44,0,7);ctx.fill();ctx.globalAlpha=1;
// distant ridge and palm silhouettes
poly([[0,horizon+6],[w*.1,horizon-15],[w*.2,horizon+2],[w*.34,horizon-23],[w*.49,horizon+3],[w*.63,horizon-18],[w*.78,horizon+6],[w*.91,horizon-10],[w,horizon+4],[w,h],[0,h]],'#454b3f');ctx.fillStyle='#31382f';for(let i=0;i<8;i++){const x=((i*197+60-road*.08)%(w+80))-30,y=horizon-20-(i%3)*15;ctx.fillRect(x-2,y-35,4,43);for(let a=-2;a<=2;a++)poly([[x,y-35],[x+a*12,y-49+Math.abs(a)*4],[x+a*3,y-32]],'#31382f')}
ctx.fillStyle='#ab8a5c';ctx.fillRect(0,horizon,w,h-horizon);for(let i=0;i<28;i++){const x=((i*89-road*.26)%(w+30))-15;ctx.fillStyle=i%2?'#d5b578':'#8c7655';ctx.fillRect(x,horizon+15+(i*19%Math.max(1,h-horizon)),2+i%3,1)}
const bend=Math.sin(road*.003)*w*.17, vanX=w/2+bend;poly([[vanX-w*.055,horizon],[vanX+w*.055,horizon],[w*1.35,h],[w*-.35,h]],'#3a3e3a');poly([[vanX-w*.042,horizon],[vanX+w*.042,horizon],[w*1.22,h],[w*-.22,h]],'#4b4d48');
// shoulder lines, perspective lane dashes
for(let side of [-1,1]){poly([[vanX+side*w*.046,horizon],[vanX+side*w*.052,horizon],[w/2+side*w*.61,h],[w/2+side*w*.65,h]],'#d2b88b');for(let i=0;i<12;i++){const z=((i/12+road*.0007)%1),y=horizon+(z*z)*(h-horizon),width=.055*w+z*.55*w,x=vanX+bend*z+side*width;ctx.fillStyle=z>.65?'#b9a887':'#8b8068';ctx.fillRect(x,y,Math.max(1,z*5),Math.max(1,z*8))}}
// vignette overlay
const vg=ctx.createRadialGradient(w/2,h*.6,h*.14,w/2,h*.6,h*.8);vg.addColorStop(0,'#0000');vg.addColorStop(1,'#080c0baa');ctx.fillStyle=vg;ctx.fillRect(0,0,w,h);
if(active){const x=w*.5+steer*w*.13,y=h*.78,s=Math.min(w/1050,h/750)*1.13;drawCar(x,y,s,cars[selected][2],steer*.32);if(drift>0.4){ctx.fillStyle='#e6dcc45c';for(let i=0;i<7;i++){const yy=y+40+Math.random()*65;ctx.beginPath();ctx.ellipse(x+(Math.random()-.5)*95,yy,7+Math.random()*15,2+Math.random()*4,0,0,7);ctx.fill()}}}else{drawCar(w*.5,h*.77,Math.min(w/1250,h/900)*.96,cars[selected][2],0)}}
function start(){active=true;game.classList.add('running');$('#selection').style.display='none';$('#overlay').classList.remove('show');$('#hint').innerHTML='<b>W A S D</b> / الأسهم للقيادة &nbsp;·&nbsp; SPACE هاند بريك';last=performance.now();requestAnimationFrame(tick)}$('#start').onclick=start;$('#again').onclick=()=>{score=0;speed=0;drift=0;$('#score').textContent='00000';start()};
function tick(t){if(!active)return;const dt=Math.min(.04,(t-last)/1000);last=t;const gas=keys.ArrowUp||keys.w||keys.W,brake=keys.ArrowDown||keys.s||keys.S,hand=keys[' ']||keys.Space;speed=Math.max(0,Math.min(220,speed+(gas?65:brake?-100:-24)*dt));const target=(keys.ArrowLeft||keys.a||keys.A?-1:0)+(keys.ArrowRight||keys.d||keys.D?1:0);steer+=(target-steer)*Math.min(1,dt*4);road+=speed*dt*1.2;curve=Math.sin(road*.003);drift=Math.max(0,Math.min(1,drift+((hand&&speed>30)||Math.abs(steer)>.5&&speed>55?dt*2:-dt*1.2)));if(drift>.3&&speed>45){const pts=Math.floor(speed*drift*dt*(hand?2:1));score+=pts;$('#score').textContent=String(score).padStart(5,'0');$('#meter').style.width=(drift*100)+'%';if(pts>0&&Math.random()<.05){$('#gain').textContent=pts*8;$('#toast').classList.add('show');setTimeout(()=>$('#toast').classList.remove('show'),700)}}$('#speed').textContent=Math.round(speed);draw();requestAnimationFrame(tick)}
addEventListener('keydown',e=>{keys[e.key]=true;if(['ArrowUp','ArrowDown','ArrowLeft','ArrowRight',' '].includes(e.key))e.preventDefault();if(e.key==='Escape'&&active){active=false;game.classList.remove('running');$('#selection').style.display='block';$('#overlay').classList.add('show');$('#final').textContent=score.toLocaleString('ar-IQ');if(score>best){best=score;localStorage.driftBest=best;$('#best').textContent=String(best).padStart(5,'0')}}});addEventListener('keyup',e=>keys[e.key]=false);document.querySelectorAll('.pad').forEach(b=>{const key=b.dataset.key;for(const ev of ['pointerdown','pointerup','pointercancel','pointerleave'])b.addEventListener(ev,e=>{e.preventDefault();keys[key]=ev==='pointerdown';b.classList.toggle('on',keys[key])})});resize();})();
</script></body></html>
HTML
fi

# Write controller metadata outside the project; the published directory itself stays in PROJECT_DIR.
OPENCODE_WEB_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
timed mkdir -p "$OPENCODE_WEB_DIR"
timed node -e 'const fs=require("node:fs"),path=require("node:path");const project=path.resolve(process.argv[1]),directory=path.resolve(process.argv[2]);if(directory!==project&&!directory.startsWith(project+path.sep))throw Error("Built static directory must stay inside the project");if(!fs.existsSync(path.join(directory,"index.html")))throw Error("Built directory has no index.html");fs.writeFileSync(process.env.OPENCODE_WEB_DIR+"/deployment-output.json",JSON.stringify({project,directory}))' "$PROJECT_DIR" "$BUILD_DIR"

# A small built-in static server keeps the foreground process alive without new runtime dependencies.
timed node - "$BUILD_DIR" "$PORT" <<'NODE'
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[2]);
const port = Number(process.argv[3]);
const types = {'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'text/javascript; charset=utf-8','.json':'application/json','.svg':'image/svg+xml','.png':'image/png','.jpg':'image/jpeg','.webp':'image/webp'};
http.createServer((req,res)=>{
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url,'http://localhost').pathname); } catch { res.writeHead(400).end('Bad URL'); return; }
  const file = path.resolve(root, '.' + pathname);
  if (file !== root && !file.startsWith(root + path.sep)) { res.writeHead(403).end('Forbidden'); return; }
  let target = file;
  try { if (fs.statSync(target).isDirectory()) target = path.join(target,'index.html'); }
  catch { if (pathname === '/') target = path.join(root,'index.html'); else { res.writeHead(404).end('Not found'); return; } }
  fs.readFile(target,(error,data)=>{ if(error){res.writeHead(404).end('Not found');return;}res.writeHead(200,{'Content-Type':types[path.extname(target)]||'application/octet-stream','Cache-Control':'no-cache'});res.end(data); });
}).listen(port,'0.0.0.0',()=>console.log(`Serving ${root} on http://0.0.0.0:${port}`));
NODE
