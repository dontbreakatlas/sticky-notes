#!/bin/bash
# Builds the Sticky Notes app on this Mac and puts it in your own Applications folder.
set -e
[ "$(uname)" = Darwin ] || { echo "This installer is for a Mac."; exit 1; }
if [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 13 ]; then echo "Sticky Notes needs macOS 13 or newer."; exit 1; fi
if ! xcode-select -p >/dev/null 2>&1; then
  echo "Your Mac needs Apple's free Command Line Tools first."
  echo "Click Install in the window that opens, wait for it to finish, then run this same command again."
  xcode-select --install || true
  exit 1
fi
APP="$HOME/Applications/Sticky Notes.app"
OLD="$HOME/Applications/Paper Notes.app"
ours() { [ "$(defaults read "$1/Contents/Info" CFBundleIdentifier 2>/dev/null)" = local.paper-notes ]; }
if [ -e "$APP" ] && ! ours "$APP"; then
  echo "The first Sticky notes app (the one installed from Claude) is still here:"
  echo "  $APP"
  echo "Quit it, drag it to the Trash, then run this same command again. Nothing was changed."
  open -R "$APP" || true
  exit 1
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
NEW="$TMP/Sticky Notes.app/Contents"
mkdir -p "$NEW/MacOS" "$NEW/Resources"
cat > "$NEW/Info.plist" <<'END_OF_PART'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Sticky Notes</string>
<key>CFBundleIconFile</key><string>icon</string>
<key>CFBundleIdentifier</key><string>local.paper-notes</string>
<key>CFBundleExecutable</key><string>StickyNotes</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>2.5</string>
<key>CFBundleVersion</key><string>26</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
END_OF_PART
cat > "$NEW/Resources/notes.html" <<'END_OF_PART'
<!DOCTYPE html>
<html lang="en" class="float"><head><meta charset="utf-8">
<title>Sticky notes</title>
<meta name="viewport" content="width=device-width,initial-scale=1">
<style>
@font-face{font-family:"Nanum Pen Script";src:url(data:font/woff2;base64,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)}
.ed::-webkit-scrollbar{display:none}
:root{color-scheme:light dark;--wall:light-dark(#1f6f78,#123f46);--ink:#1d2b5c}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box}
html,body{margin:0;height:100%;overflow:hidden;background:transparent}
body{font:16px/1.5 system-ui,sans-serif;color:#fff;user-select:none;-webkit-user-select:none}
body.page{background:var(--wall)}
/* floating: a dark page inside a light window gets a solid black backdrop, so never go dark here */
html.float,html.float body{color-scheme:light!important;background:transparent!important}
body.off #board,body.off #toast{visibility:hidden}
#intro{position:absolute;left:max(24px,6vw);top:max(24px,9vh);width:min(400px,calc(100vw - 48px));display:none}
body.page #intro{display:block}
h1{font-size:clamp(32px,4.4vw,48px);line-height:1.05;margin:0 0 14px;font-weight:700;text-wrap:balance}
#intro p{margin:0 0 18px}
#intro button{font:600 16px system-ui;min-height:44px;padding:0 20px;border:0;border-radius:6px;background:#ffe95c;color:#1c2a2c;cursor:pointer}
#intro button[hidden]{display:none}
#board{position:absolute;inset:0;pointer-events:none}
.pad{position:absolute;width:var(--w,300px);height:var(--h,300px);pointer-events:auto;perspective:var(--eye,900px);transform:rotate(var(--tilt));transition:scale .15s,transform .5s}
.pad.drag{scale:1.04}
.pad::before,.pad::after{content:"";position:absolute;bottom:13px;width:46%;height:28px;box-shadow:0 14px 13px rgb(0 0 0/.42)}
.pad::before{left:9px;transform:rotate(-4deg)}
.pad::after{right:12px;transform:rotate(5deg)}
.pad.drag::before,.pad.drag::after{box-shadow:0 26px 20px rgb(0 0 0/.34)}
.sheet,.under{position:absolute;inset:0;background-color:var(--c);
 background-image:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='160' height='160'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.75' numOctaves='3'/%3E%3CfeColorMatrix values='0 0 0 0 .3 0 0 0 0 .25 0 0 0 0 .1 0 0 0 .22 -.04'/%3E%3C/filter%3E%3Crect width='160' height='160' filter='url(%23n)'/%3E%3C/svg%3E"),
 linear-gradient(176deg,rgb(90 70 0/.13),rgb(90 70 0/.03) 17%,rgb(255 255 255/.24) 46%,rgb(255 255 255/.05) 74%,rgb(90 70 0/.12))}
.sheet{z-index:3;transform-origin:50% 0;clip-path:polygon(0 0,100% 0,100% calc(100% - 38px),calc(100% - 38px) 100%,0 100%);display:flex;flex-direction:column}
.under{z-index:1;filter:brightness(.93)}
.under.a{transform:rotate(1.3deg) translate(2px,2px)}.under.b{transform:rotate(-1.1deg) translate(-1px,4px)}
.strip{height:40px;flex:none;display:flex;justify-content:flex-end;align-items:center;padding:0 4px;cursor:grab;touch-action:none}
body.shift .pad,body.shift .pad *{cursor:grab!important}
.pad.drag,.pad.drag *{cursor:grabbing!important}
.strip button{width:32px;height:32px;border:0;border-radius:50%;background:none;color:#3b3510;opacity:.3;padding:7px;cursor:pointer;transition:opacity .15s}
.pad:hover .strip button,.pad:focus-within .strip button{opacity:.65}
.strip button:hover,.strip button:focus-visible{opacity:1!important;background:rgb(60 50 0/.12)}
.strip svg{width:18px;height:18px;display:block;fill:none;stroke:currentColor;stroke-width:1.8;stroke-linecap:round;stroke-linejoin:round;pointer-events:none}
.ed{flex:1;min-height:0;overflow:auto;scrollbar-width:none;padding:0 16px 36px 30px;font-family:"Nanum Pen Script","Bradley Hand","Segoe Print",cursive;font-size:32px;line-height:1.02;color:var(--ink);outline:0;overflow-wrap:anywhere;white-space:pre-wrap;cursor:text;user-select:text;-webkit-user-select:text;caret-color:var(--ink);filter:url(#pen)}
.ed div{position:relative;transform-origin:0 50%}
.ed div:nth-child(3n+1){transform:rotate(-.9deg)}.ed div:nth-child(3n+2){transform:rotate(.5deg) translateX(2px)}.ed div:nth-child(4n){transform:rotate(-.3deg) translateX(-2px)}
.ed .dim{opacity:.5}
.ed.empty div:first-child::after{content:"write something…";white-space:nowrap;position:absolute;left:0;top:0;opacity:.33;pointer-events:none}
.pad{transition:scale .15s,transform .5s,opacity .15s}
.pad.turn-it{transition:scale .15s,opacity .15s}
.pad.join{scale:1.09}.pad.over{scale:.92}
.stamp{position:relative}
.stamp:not(:empty)::after{content:"";position:absolute;left:8px;right:-3px;bottom:-1px;height:6px;background:url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 6' preserveAspectRatio='none'%3E%3Cpath d='M1 3.6C18 1.6 34 4.6 52 3S84 1.8 99 3.2' fill='none' stroke='%231d2b5c' stroke-width='2' stroke-linecap='round' vector-effect='non-scaling-stroke'/%3E%3C/svg%3E") 0 0/100% 100% no-repeat}
.size{position:absolute;z-index:5;left:0;bottom:0;width:24px;height:24px;cursor:nesw-resize;touch-action:none;opacity:.3;transition:opacity .15s}
.size::before{content:"";position:absolute;left:5px;bottom:5px;width:12px;height:12px;background:linear-gradient(45deg,#3b3510 0 2px,#0000 2px 5px,#3b3510 5px 7px,#0000 7px)}
.pad:hover .size{opacity:.7}
.nav{position:absolute;left:20px;bottom:3px;display:flex;align-items:center;color:#3b3510}
.nav[hidden]{display:none}
.nav button{width:34px;height:32px;border:0;border-radius:50%;background:none;color:inherit;opacity:.6;padding:7px 8px;cursor:pointer}
.nav button:hover,.nav button:focus-visible{opacity:1;background:rgb(60 50 0/.12)}
.nav svg{width:18px;height:18px;display:block;fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round;pointer-events:none}
.count{font:20px "Nanum Pen Script",cursive;opacity:.65}
.curl{position:absolute;z-index:4;right:0;bottom:0;width:52px;height:52px;border:0;padding:0;background:none;cursor:pointer;touch-action:none}
.curl::before{content:"";position:absolute;right:7px;bottom:7px;width:31px;height:31px;background:linear-gradient(135deg,color-mix(in srgb,var(--c),#fff 45%) 10%,color-mix(in srgb,var(--c),#000 9%) 49%,transparent 50%);border-top-left-radius:7px;filter:drop-shadow(-2px -2px 2px rgb(60 50 0/.3));transition:.15s}
.curl:hover::before{width:38px;height:38px;right:0;bottom:0}
.curl:focus-visible{outline:2px solid var(--ink);outline-offset:-4px}
.turn,.copy,.cast{position:absolute;inset:0;pointer-events:none}
.copy{height:var(--h,300px);width:var(--w,300px)}.copy .ed{filter:none}.copy *,.copy ::before{transition:none!important}
.front{transform:translateZ(.1px)}.back{transform:translateZ(-.1px)}
.turn,.strip3{transform-style:preserve-3d}
.strip3{position:absolute;left:0;width:100%;transform-origin:50% 0}
.face{position:absolute;inset:0;overflow:hidden}
.copy i{position:absolute;inset:0;z-index:9;background-repeat:no-repeat;clip-path:polygon(0 0,100% 0,100% calc(100% - 38px),calc(100% - 38px) 100%,0 100%)}
.blank{background:color-mix(in srgb,var(--c),#fff 22%);clip-path:polygon(0 0,100% 0,100% calc(100% - 38px),calc(100% - 38px) 100%,0 100%)}
.cast{z-index:8;opacity:0;background:linear-gradient(#0000,rgb(50 38 0/.75));clip-path:polygon(0 0,100% 0,100% calc(100% - 38px),calc(100% - 38px) 100%,0 100%)}
#toast{position:absolute;left:50%;bottom:36px;translate:-50% 0;background:#fffdf2;color:#222;padding:6px 8px 6px 16px;border-radius:4px;box-shadow:0 5px 16px rgb(0 0 0/.35);display:flex;gap:10px;align-items:center;z-index:99999}
#toast[hidden],#toast button[hidden]{display:none}
#toast button{font:600 15px system-ui;min-height:36px;border:0;border-radius:4px;background:#ffe95c;color:#222;padding:0 12px;cursor:pointer}
@media(prefers-reduced-motion:reduce){*{transition:none!important}}
#keys{position:absolute;left:50%;top:50%;translate:-50% -50%;width:min(440px,calc(100vw - 24px));max-height:calc(100vh - 24px);overflow:auto;z-index:99998;background:#fffdf2;color:#22242c;border-radius:10px;padding:22px 24px 18px;box-shadow:0 18px 50px rgb(0 0 0/.45);font:15px/1.4 system-ui,sans-serif}
#keys{cursor:grab;touch-action:none}#keys.drag,#keys.drag *{cursor:grabbing!important}
#keys[hidden]{display:none}
#keys h2{margin:0 0 4px;font-size:20px}#keys p{margin:0 0 12px;color:#5b5a50}
#keys .row{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:2px 0;border-top:1px solid #ece7cf}
#keys button{font:600 15px system-ui,sans-serif;min-height:30px;border:1px solid #d5cead;border-radius:7px;background:#fff;color:inherit;padding:0 12px;cursor:pointer}
#keys .row button{min-width:128px}#keys button:hover{background:#fff6c4}#keys button:focus-visible{outline:2px solid #1d2b5c;outline-offset:1px}
#keys button.rec{background:#ffe95c;border-color:#c9a800}
#keys .end{display:flex;justify-content:space-between;margin-top:14px}#keys #done{background:#ffe95c;border-color:#e2c62e}
#keys #kmsg{min-height:21px;margin:10px 0 0;color:#8a2b12}
.stamp{margin-right:auto;padding-left:10px;font:31px/1 "Nanum Pen Script","Bradley Hand",cursive;color:var(--ink);white-space:nowrap;pointer-events:none;transform:rotate(-1.2deg)}
.title{flex:1 1 0;min-width:0;height:36px;margin:0 8px 0 12px;padding:0;border:0;outline:0;background:none;font:35px/36px "Nanum Pen Script","Bradley Hand",cursive;color:var(--ink);caret-color:var(--ink);text-align:center;text-overflow:ellipsis;transform:rotate(-.6deg);cursor:grab}
.title:focus{cursor:text;border-radius:4px;box-shadow:inset 0 -2px rgb(29 43 92/.3)}.title::placeholder{color:var(--ink);opacity:.3}
.strip button,.stamp{flex:none}
.todo{position:relative;color:transparent;letter-spacing:.34em}
.todo::before{content:"";cursor:pointer;position:absolute;left:.08em;top:.36em;width:.38em;height:.38em;background:var(--ink);border-radius:50% 47% 52% 48%}
.ed s{text-decoration-line:line-through;text-decoration-thickness:2px}
.link:not(.gone){cursor:pointer;border-radius:4px;background:rgb(29 43 92/.13);box-shadow:0 0 0 2px rgb(29 43 92/.13)}
.link.off:not(.gone){background:none;box-shadow:0 2px 0 -.5px rgb(29 43 92/.45)}
.strip button{width:28px;padding:5px}.strip button.on{opacity:.9!important}
/* the buttons make room for the title until the mouse is on the note */
@media(hover:hover){.pad:not(.at):not(:has(.strip button:focus-visible)) .strip button{width:0;padding:0;opacity:0!important;pointer-events:none;overflow:hidden}}
</style></head><body>
<svg width="0" height="0" style="position:absolute" aria-hidden="true"><filter id="pen" x="-5%" y="-5%" width="110%" height="110%"><feTurbulence type="fractalNoise" baseFrequency=".045" numOctaves="2" seed="4"/><feDisplacementMap in="SourceGraphic" scale="2.2"/></filter></svg>
<main id="board"></main>
<section id="keys" role="dialog" aria-labelledby="ktitle" hidden><h2 id="ktitle">Shortcuts</h2><p>Click a shortcut, then press the keys you want.</p><div id="rows"></div><p id="kmsg" role="status"></p><div class="end"><button id="reset">Reset all</button><button id="done">Done</button></div></section>
<div id="toast" role="status" hidden><span id="tmsg"></span><button id="undo">Undo</button></div>
<script>
{
const $=i=>document.getElementById(i),board=$('board'),body=document.body,SIZE=300;
const COLORS=['#fdea6b','#ff9ec0','#8fd8f2','#b9e67c','#ffb765'];
const uid=()=>Math.random().toString(36).slice(2,10);
const host=window.notesHost,mac=!host,KEY='sticky-notes-v1';
const still=matchMedia('(prefers-reduced-motion:reduce)').matches;
const ICON={date:'<rect x="2.5" y="4" width="13" height="11.5" rx="1.5"/><path d="M2.5 7.8h13M6 2.2v3M12 2.2v3"/>',age:'<circle cx="9" cy="9" r="6.7"/><path d="M9 5v4.2l2.8 1.8"/>',plus:'<path d="M9 3v12M3 9h12"/>',color:'<circle cx="9" cy="9" r="6.5"/><path d="M9 2.5v13A6.5 6.5 0 0 0 9 2.5" fill="currentColor"/>',bin:'<path d="M3 5h12M7 5V3h4v2M4.5 5l.8 10h7.4l.8-10M7.5 8v4.5M10.5 8v4.5"/>'};

/* state: pads are the stacks on screen (x, y are 0..1 of the free space), notes are the sheets */
let S={t:0,pads:[],notes:{}},active=null,persist=false,cloud=null,saveTimer,cloudTimer;
const els=new Map();
const note=(c=0,lines=[],stamp='')=>{const id=uid();S.notes[id]={c,lines,tilt:+(Math.random()*4-2).toFixed(2),made:Date.now(),stamp};return id};
/* counted in calendar days, so a note from last night is "yesterday" this morning */
const dayNo=t=>{const d=new Date(t);return Math.round(Date.UTC(d.getFullYear(),d.getMonth(),d.getDate())/864e5)};
function stampText(n){
  if(!n.stamp||!n.made)return'';
  if(n.stamp==='age'){const k=dayNo(Date.now())-dayNo(n.made);return k<1?'today':k===1?'yesterday':k+' days ago'}
  const d=new Date(n.made),o={month:'short',day:'numeric'};if(dayNo(Date.now())-dayNo(n.made)>300)o.year='numeric';
  return d.toLocaleDateString('en-US',o);
}
const pen=document.createElement('canvas').getContext('2d');
const titleOf=n=>n.title??'To-do';
function stamps(p){
  const e=els.get(p.id),n=top(p),t=e.querySelector('.stamp'),h=e.querySelector('.title'),text=titleOf(n);
  t.textContent=stampText(n);if(h.value!==text)h.value=text;h.title=text;
  /* both shrink together, the title always a little bigger than the date; what still does not fit ends in dots */
  const full=wide(p)-8-(n.stamp?20:12),beside=full-5*28,date=t.textContent;pen.font='100px "Nanum Pen Script","Bradley Hand",cursive';
  const a=date?pen.measureText(date).width/100:0,b=pen.measureText(text).width/100;
  let f=31;while(f>21&&(date&&a*f+10>beside||f>25&&(date?a*f+10:0)+b*(f+4)+6>full))f--; /* the date also has to fit next to the buttons */
  t.style.fontSize=f+'px';h.style.fontSize=f+4+'px';
  for(const a of ['date','age'])e.querySelector(`[data-a=${a}]`).classList.toggle('on',n.stamp===a);
}
setInterval(()=>S.pads.forEach(p=>{if(els.has(p.id))stamps(p)}),30000);
const addPad=(x,y,ids)=>{const p={id:uid(),x,y,i:ids.length-1,ids};S.pads.push(p);return p};
const top=p=>S.notes[p.ids[p.i]];
const padOf=()=>S.pads.find(p=>p.id===active)||S.pads.at(-1);
const wide=p=>p.w||SIZE,tall=p=>p.h||SIZE,MIN=[240,180];
const clamp=v=>Math.max(0,Math.min(1,v));

/* undo and redo: whole-board snapshots, with a run of typing kept as one step */
let hist=[],at=-1,lastKind='',lastAt=0;
const shot=()=>({s:JSON.stringify({pads:S.pads,notes:S.notes}),active});
function record(kind='act'){
  const now=Date.now(),same=at>=0&&(kind==='flip'||(kind==='type'||kind==='nudge')&&lastKind===kind&&now-lastAt<700&&hist[at].active===active);
  if(same)hist[at]=shot();else{hist.length=at+1;hist.push(shot());if(hist.length>200)hist.shift();at=hist.length-1}
  if(kind!=='flip'){lastKind=kind;lastAt=now}
}
function travel(d){
  if(at+d<0||at+d>=hist.length)return;
  const was=S.notes;at+=d;lastKind='';lost=null;$('toast').hidden=true;
  const h={...JSON.parse(hist[at].s),active:hist[at].active};S.pads=h.pads;S.notes=h.notes;drawAll();save(null);
  /* go to the note that changed, or came back */
  const p=S.pads.find(p=>p.ids.some(i=>JSON.stringify(was[i])!==JSON.stringify(S.notes[i])))||S.pads.find(p=>p.id===h.active);
  if(!p){if(S.pads.length)focus(padOf());return}
  const i=p.ids.findIndex(i=>JSON.stringify(was[i])!==JSON.stringify(S.notes[i]));if(i>=0&&i!==p.i){p.i=i;draw(p)}
  focus(p);
  const old=was[p.ids[p.i]],now=top(p);
  if(old){const k=now.lines.findIndex((l,j)=>l.t!==old.lines[j]?.t),line=els.get(p.id).querySelectorAll('.ed div')[k];if(line){const g=getSelection();g.selectAllChildren(line);g.collapseToEnd()}}
}
window.notesUndo=()=>travel(-1);window.notesRedo=()=>travel(1);

const post=m=>host?host.post(m):window.webkit?.messageHandlers.n.postMessage(m);
function writeLocal(){clearTimeout(saveTimer);saveTimer=0;post({save:JSON.stringify(S)})}
function save(kind){if(kind!==null){const back=comeBack();record(kind);if(kind!=='type'||back)marks()}else marks();S.t=Date.now();if(!persist)return;clearTimeout(saveTimer);saveTimer=setTimeout(writeLocal,250)}
window.notesFlush=()=>{if(saveTimer)writeLocal()};

const eye=h=>Math.max(900,h*3.5); /* viewing distance: big sheets need more, or they would swing into your face */
function place(p){
  const e=els.get(p.id);
  e.style.left=16+p.x*Math.max(0,innerWidth-wide(p)-32)+'px';
  e.style.top=12+p.y*Math.max(0,innerHeight-tall(p)-40)+'px';
  e.style.setProperty('--w',wide(p)+'px');e.style.setProperty('--h',tall(p)+'px');e.style.setProperty('--eye',eye(tall(p))+'px');
}
function fit(ed){ /* the biggest writing that fits, between 19 and 32 */
  const fits=f=>{ed.style.fontSize=f+'px';return ed.scrollHeight<=ed.clientHeight};
  if(fits(32))return;let lo=19,hi=32;while(hi-lo>1){const m=lo+hi>>1;if(fits(m))lo=m;else hi=m}ed.style.fontSize=lo+'px';
}
function lineEl(l){
  const d=document.createElement('div'),bit=(c,t)=>{const w=document.createElement('span');w.className=c;w.textContent=t;d.append(w);return w};
  if(l.t){
    const add=(to,x,y)=>{ /* text from x to y, with its struck parts */
      for(const [a,b] of l.s||[]){const p=Math.max(a,x),q=Math.min(b,y);if(q<=p)continue;if(p>x)to.append(l.t.slice(x,p));const e=document.createElement('s');e.textContent=e.dataset.t=l.t.slice(p,q);to.append(e);x=q}
      if(y>x)to.append(l.t.slice(x,y));
    };
    let at=0;const m=l.t.match(/^(\s*)\*/);if(m){if(m[1])d.append(m[1]);bit('todo','*');at=m[0].length}
    for(const [a,b,id] of l.k||[]){if(a<at||b<=a)continue;if(a>at)add(d,at,a);const w=bit('link','');w.dataset.n=id;add(w,a,b);at=b}
    if(at<l.t.length)add(d,at,l.t.length);
  }else d.append(document.createElement('br'));
  d.className=l.f?'dim':'';return d;
}
const redo=new WeakSet(); /* lines whose marks no longer match the text, to be drawn again */
const spot=(d,o)=>{const w=document.createTreeWalker(d,4);let t,last;while(t=w.nextNode()){last=t;if(o<=t.length)return[t,o];o-=t.length}return last?[last,last.length]:[d,0]};
const before=(d,node,o)=>{const g=document.createRange();g.setStart(d,0);g.setEnd(node,o);return g.toString().length};
/* typing right next to a linked word must not become part of it; changing the word itself changes the title */
function tidy(ed){
  const seen=new Set();
  for(const w of ed.querySelectorAll('.link')){
    const n=S.notes[w.dataset.n],t=w.textContent;if(!n?.word||!t||t===n.word||seen.has(n))continue;
    seen.add(n);const s=getSelection(),caret=w.contains(s.anchorNode)?before(w,s.anchorNode,s.anchorOffset):-1;
    let a=0,b=t.length;
    if(t.endsWith(n.word))a=t.length-n.word.length;
    else{
      const m=t.match(new RegExp(`^\\s*\\S+(\\s+\\S+){0,${n.word.split(/\s+/).length-1}}`));if(m)b=m[0].length;
      const end=t.slice(0,b).match(/[.,!?;:)]+$/);if(end&&end[0].length<b&&!/[.,!?;:)]$/.test(n.word))b-=end[0].length;
    }
    if(a||b<t.length){
      const head=document.createTextNode(t.slice(0,a)),tail=document.createTextNode(t.slice(b));
      const g=document.createRange();
      if(b<t.length){g.setStart(...spot(w,b));g.setEnd(w,w.childNodes.length);g.deleteContents();w.after(tail)}
      if(a){g.setStart(w,0);g.setEnd(...spot(w,a));g.deleteContents();w.before(head)}
      if(caret>=0){if(a&&caret<=a)s.collapse(head,caret);else if(caret>b)s.collapse(tail,caret-b);else s.collapse(...spot(w,caret-a))}
    }
    const now=w.textContent.trim();
    if(now&&now!==n.word){if(n.title===n.word)n.title=now;n.word=now;const q=S.pads.find(q=>top(q)===n);if(q)stamps(q)}
  }
}
/* a star at the start of a line is drawn as a filled to-do circle */
function circles(ed,lines){
  [...ed.children].forEach((d,i)=>{
    const m=d.textContent.match(/^\s*\*/),c=d.querySelectorAll('.todo');
    if(!redo.has(d)&&(m?c.length===1&&c[0].textContent==='*'&&before(d,c[0],0)===m[0].length-1:!c.length))return;
    const s=getSelection();let o=d.contains(s.anchorNode)?before(d,s.anchorNode,s.anchorOffset):-1;
    const now=lineEl(lines[i]);d.replaceWith(now);marks(now);if(o<0)return;
    s.collapse(...spot(now,o));
  });
}
function readEd(ed){
  /* keep one div per line even after the browser has rearranged them */
  for(const n of [...ed.childNodes])if(n.nodeName!=='DIV'){
    if(n.nodeName==='BR'&&ed.childNodes.length>1){n.remove();continue}
    const s=getSelection(),had=s.anchorNode===n||s.anchorNode===ed,o=s.anchorOffset,d=document.createElement('div');
    n.replaceWith(d);d.append(n);if(had)s.collapse(n.nodeType===3?n:d,n.nodeType===3?Math.min(o,n.length):0);
  }
  if(!ed.firstChild){const d=lineEl({t:''});ed.append(d);if(document.activeElement===ed)getSelection().collapse(d,0)}
  const seen=new Set();
  const lines=[...ed.children].map(d=>{
    const t=d.textContent,k=[],from=(t.match(/^\s*\*/)||[''])[0].length;if(!t)d.className=''; /* marks never cover the circle */
    for(const w of d.querySelectorAll('.link')){
      const id=w.dataset.n;if(!w.textContent){w.remove();continue}
      if(seen.has(id)){w.replaceWith(...w.childNodes);continue} /* a word split over two lines stays linked in the first */
      seen.add(id);const a=before(d,w,0),b=a+w.textContent.length;if(a<from)redo.add(d);if(b>from)k.push([Math.max(a,from),b,id]);
    }
    const l={t,d:d.classList.contains('done')},cut=[];if(d.classList.contains('dim'))l.f=true;if(k.length)l.k=k;
    for(const e of d.querySelectorAll('s')){
      const x=e.textContent,was=e.dataset.t||x;if(!x){e.remove();continue}
      /* what is typed next to a struck word is not struck, apart from more letters of the same word */
      let a=0,b=x.length;if(x.length>was.length){if(x.endsWith(was))a=x.length-was.length;else if(x.startsWith(was))b=was.length+x.slice(was.length).match(/^[^\s.,!?;:)]*/)[0].length}
      const o=before(d,e,0);if(a||b<x.length)redo.add(d);else e.dataset.t=x;
      const x0=Math.max(o+a,from);if(o+a<from)redo.add(d);if(o+b<=x0)continue;
      if(cut.length&&cut.at(-1)[1]===x0)cut.at(-1)[1]=o+b;else cut.push([x0,o+b]);
    }
    if(cut.length)l.s=cut;return l;
  });
  ed.classList.toggle('empty',lines.length===1&&!lines[0].t);
  return lines;
}
function draw(p){
  let e=els.get(p.id);
  if(!e){e=document.createElement('div');e.className='pad';e.dataset.id=p.id;els.set(p.id,e);board.append(e)}
  const n=top(p),len=p.ids.length;
  e.style.setProperty('--c',COLORS[n.c]);e.style.setProperty('--tilt',n.tilt+'deg');
  e.innerHTML=`${len>2?'<div class="under b"></div>':''}${len>1?'<div class="under a"></div>':''}<div class="sheet"><div class="strip"><span class="stamp"></span><input class="title" aria-label="Title" placeholder="title" spellcheck="false" autocomplete="off"><button data-a="date" aria-label="Show the date it was made" title="Show the date it was made"><svg viewBox="0 0 18 18">${ICON.date}</svg></button><button data-a="age" aria-label="Show how long ago it was made" title="Show how long ago it was made"><svg viewBox="0 0 18 18">${ICON.age}</svg></button><button data-a="color" aria-label="Change color" title="Change color">${'<svg viewBox="0 0 18 18">'+ICON.color+'</svg>'}</button><button data-a="bin" aria-label="Throw away" title="Throw away (Shift+Delete)"><svg viewBox="0 0 18 18">${ICON.bin}</svg></button><button data-a="new" aria-label="New note" title="New note (Shift+Enter)"><svg viewBox="0 0 18 18">${ICON.plus}</svg></button></div><div class="ed" contenteditable="plaintext-only" role="textbox" aria-multiline="true" aria-label="Note" spellcheck="false"></div><div class="nav"><button data-a="back" aria-label="Previous note" title="Previous note"><svg viewBox="0 0 18 18"><path d="M11 3.5 5.5 9l5.5 5.5"/></svg></button><span class="count"></span><button data-a="next" aria-label="Next note" title="Next note"><svg viewBox="0 0 18 18"><path d="M7 3.5 12.5 9 7 14.5"/></svg></button></div></div><div class="size" title="Drag to change the size"></div><button class="curl" data-a="flip" aria-label="Previous note" title="Click: previous note. Drag: peel off"></button>`;
  const under=(k,i)=>{const u=e.querySelector('.under.'+k);u?.style.setProperty('--c',COLORS[S.notes[p.ids[(p.i-i+len)%len]].c])};
  under('a',1);under('b',2);
  const ed=e.querySelector('.ed');
  (n.lines.length?n.lines:[{t:''}]).forEach(l=>ed.append(lineEl(l)));
  e.querySelector('.count').textContent=`${p.i+1} of ${len}`;e.querySelector('.nav').hidden=len<2;
  place(p);readEd(ed);fit(ed);titles(e);stamps(p);marks(e);
}
function drawAll(){for(const e of els.values())e.remove();els.clear();S.pads.forEach(draw);levels()}
/* S.pads runs from the lowest level to the highest */
function levels(){S.pads.forEach((q,i)=>{const e=els.get(q.id);if(e)e.style.zIndex=2*i+2})}
function pick(p){active=p.id;levels()} /* using a note leaves its level alone */
function lift(p){S.pads=S.pads.filter(q=>q!==p).concat(p);pick(p)}
const overlap=(p,q)=>{const a=els.get(p.id),b=els.get(q.id);return a.offsetLeft<b.offsetLeft+b.offsetWidth&&b.offsetLeft<a.offsetLeft+a.offsetWidth&&a.offsetTop<b.offsetTop+b.offsetHeight&&b.offsetTop<a.offsetTop+a.offsetHeight};
const pileOf=p=>{const pile=new Set([p]);for(const a of pile)for(const q of S.pads)if(!pile.has(q)&&overlap(a,q))pile.add(q);return pile};
function level(p,d){ /* go round the pile of overlapping notes: up brings the lowest to the top, down puts the top one underneath */
  const pile=pileOf(p);
  if(pile.size<2)return;
  const list=S.pads.filter(q=>pile.has(q));if(d>0)list.push(list.shift());else list.unshift(list.pop());
  S.pads=S.pads.map(q=>pile.has(q)?list.shift():q);
  const now=S.pads.filter(q=>pile.has(q)).at(-1);focus(now);save();
  if(!still)els.get(now.id).animate([{scale:1},{scale:1.06},{scale:1}],{duration:220,easing:'ease-out'});
}
function jump(p,d){ /* to the next pile on the screen, left to right, then round again */
  const at=q=>els.get(q.id),list=[...S.pads].sort((a,b)=>at(a).offsetLeft-at(b).offsetLeft||at(a).offsetTop-at(b).offsetTop||(a.id<b.id?-1:1));
  if(list.length<2)return;
  const now=list[(list.indexOf(p)+d+list.length)%list.length];
  if(S.pads.slice(S.pads.indexOf(now)+1).some(q=>overlap(now,q))){lift(now);focus(now);save()}else focus(now); /* never write on a note that is covered */
  if(!still)at(now).animate([{scale:1},{scale:1.06},{scale:1}],{duration:220,easing:'ease-out'});
}
function focus(p){
  pick(p);const ed=els.get(p.id).querySelector('.ed');ed.focus({preventScroll:true});
  const s=getSelection();s.selectAllChildren(ed.lastElementChild);s.collapseToEnd();
}
const TURN=720;
/* a copy of the note as it looks now, folded corner included */
function copyTop(e,c){
  const w=document.createElement('div');w.className='copy';w.style.setProperty('--c',c);
  for(const q of ['.sheet','.curl'])w.append(e.querySelector(q).cloneNode(true));
  w.inert=true;w.querySelector('.ed').removeAttribute('contenteditable');return w;
}
/* paper cut into thin strips, each hinged on the one above, so the sheet bends as it turns over its glued edge */
function paper(copy,H){
  const N=20,cut=k=>Math.round(k*H/N),far=eye(H),root=document.createElement('div'),strips=[];root.className='turn';
  for(let k=0,at=root;k<N;k++){
    const h=cut(k+1)-cut(k);
    const st=document.createElement('div');st.className='strip3';st.style.cssText=`top:${k?cut(k)-cut(k-1):0}px;height:${h}px`;
    const shades=['back','front'].map(side=>{
      const f=document.createElement('div');f.className='face '+side;f.style.height=h+(k<N-1?2.5:0)+'px';
      let c;if(side==='front'){c=copy.cloneNode(true);if(cut(k+1)<H-56)c.querySelector('.curl').remove()}else{c=document.createElement('div');c.className='copy blank';c.style.setProperty('--c',copy.style.getPropertyValue('--c'))}
      c.style.top=-cut(k)+'px';const d=document.createElement('i');d.style.backgroundPosition=`0 ${cut(k)-2}px`;d.style.backgroundSize=`100% ${h+6}px`;c.append(d);f.append(c);st.append(f);return d;
    });
    at.append(st);at=st;strips.push([st,shades,h]);
  }
  root.pose=t=>{
    let last=0,above=0,y=0,z=0;
    const tint=(el,a,b)=>el.style.backgroundImage=`linear-gradient(rgb(58 44 0/${a.toFixed(3)}),rgb(58 44 0/${b.toFixed(3)}))`;
    strips.forEach(([st,[back,front],h],k)=>{
      const lead=k/(N-1),u=clamp(t*1.24-.24*(1-lead)),a=360*u*u*(3-2*u); /* the free bottom edge leads */
      st.style.transform=`rotateX(${(a-last).toFixed(2)}deg)`;last=a;
      const sin=Math.sin(a*Math.PI/180),cos=Math.cos(a*Math.PI/180),s=Math.abs(sin);
      /* draw only the side facing the eye (level with the middle) so the other never shows at a seam */
      const facing=cos*(far-z)-sin*(H/2-y)>0;y+=cos*h;z+=sin*h;
      front.parentNode.parentNode.style.visibility=facing?'visible':'hidden';back.parentNode.parentNode.style.visibility=facing?'hidden':'visible';
      if(!k)above=s;tint(front,.36*above,.36*s);tint(back,.08+.32*above,.08+.32*s);above=s; /* shade runs smoothly from strip to strip */
      if(k===N>>1)root.style.zIndex=a<180?9:0; /* past the top it goes behind the stack */
    });
  };
  return root;
}
function flip(p,step=-1){
  if(p.ids.length<2)return focus(p);
  const e=els.get(p.id),old=copyTop(e,COLORS[top(p).c]),n=p.ids.length,back=step<0;
  p.i=(p.i+step+n)%n;draw(p);focus(p);save('flip');
  if(still)return;
  const sheet=paper(back?old:copyTop(e,COLORS[top(p).c]),tall(p)),cast=document.createElement('div');cast.className='cast';
  const extra=[sheet,cast];if(!back){old.style.zIndex=5;extra.push(old)}
  sheet.pose(back?0:1);e.append(...extra);
  let q=0,seen=0,frames=0;
  const step1=now=>{
    if(!sheet.isConnected)return;
    if(++frames>2)q=clamp(q+Math.min(now-seen,40)/TURN); /* a slow frame delays the turn, never skips it */
    seen=now;const t=back?q:1-q;
    sheet.pose(t);cast.style.opacity=t<.5?(.5*Math.sin(t*2*Math.PI)).toFixed(3):0;
    if(q<1)requestAnimationFrame(step1);else extra.forEach(x=>x.remove());
  };
  requestAnimationFrame(step1);
}
function create(){
  let p=padOf();
  if(!p)p=addPad(.86,.08,[note()]);
  else{p.ids.push(note(top(p).c,[],top(p).stamp));p.i=p.ids.length-1}
  draw(p);focus(p);save();
  if(!still)els.get(p.id).querySelector('.sheet').animate([{transform:'translateY(-26px) rotate(4deg)',opacity:0},{transform:'none',opacity:1}],{duration:200,easing:'ease-out'});
}
/* a note that belongs to a word: made from the selection, hidden and shown by double-clicking the word */
function marks(e=board){
  for(const w of e.querySelectorAll('.link')){const n=S.notes[w.dataset.n];w.classList.toggle('gone',!n);w.classList.toggle('off',!!n?.away)}
}
/* a hidden note whose word is gone could never be opened again, so it comes back by itself */
function comeBack(){
  const hid=Object.keys(S.notes).filter(i=>S.notes[i].away);if(!hid.length)return false;let back=false;
  const kept=new Set(Object.values(S.notes).flatMap(n=>n.lines.flatMap(l=>(l.k||[]).map(k=>k[2]))));
  for(const id of hid)if(!kept.has(id)){const {x,y,w,h}=S.notes[id].away;delete S.notes[id].away;const q=addPad(x,y,[id]);q.w=w;q.h=h;draw(q);levels();back=true}
  return back;
}
const pop=(e,out)=>still?null:e.animate(out?[{scale:1,opacity:1},{scale:.75,opacity:0}]:[{scale:.75,opacity:0},{scale:1,opacity:1}],{duration:160,easing:'ease-out'});
function chosen(p){
  const s=getSelection(),ed=els.get(p.id).querySelector('.ed'),out=[];
  if(s.isCollapsed||!s.rangeCount||!ed.contains(s.anchorNode)||!ed.contains(s.focusNode))return out;
  const g=s.getRangeAt(0);
  for(const [j,d] of [...ed.children].entries()){
    if(!g.intersectsNode(d))continue;
    let a=d.contains(g.startContainer)?before(d,g.startContainer,g.startOffset):0,b=d.contains(g.endContainer)?before(d,g.endContainer,g.endOffset):d.textContent.length;
    const t=d.textContent;a=Math.max(a,(t.match(/^\s*\*/)||[''])[0].length);while(a<b&&/\s/.test(t[a]))a++;while(b>a&&/\s/.test(t[b-1]))b--;
    if(b>a)out.push({j,a,b,t:t.slice(a,b)});
  }
  return out;
}
const picked=p=>chosen(p)[0];
const selPad=()=>{const n=getSelection().anchorNode,e=(n?.nodeType===1?n:n?.parentElement)?.closest('.pad');return e&&get(e)};
/* draw a line over the selected words, or take it away again */
function over(){
  const p=selPad(),list=p?chosen(p):[];if(!list.length)return false;
  const n=top(p),ed=els.get(p.id).querySelector('.ed'),on=(l,i)=>(l.s||[]).some(([a,b])=>i>=a&&i<b);
  const all=list.every(({j,a,b})=>{for(let i=a;i<b;i++)if(!on(n.lines[j],i))return false;return true});
  for(const {j,a,b} of list){
    const l=n.lines[j],cut=[];
    for(let i=0;i<l.t.length;i++)if(i>=a&&i<b?!all:on(l,i)){if(cut.length&&cut.at(-1)[1]===i)cut.at(-1)[1]++;else cut.push([i,i+1])}
    if(cut.length)l.s=cut;else delete l.s;
    ed.children[j].replaceWith(lineEl(l));
  }
  const x=list[0],y=list.at(-1);getSelection().setBaseAndExtent(...spot(ed.children[x.j],x.a),...spot(ed.children[y.j],y.b));
  save();return true;
}
function createFor(p,{j,a,b,t}){
  const n=top(p),line=n.lines[j],hit=(line.k||[]).filter(k=>k[0]<b&&k[1]>a),had=hit.find(k=>S.notes[k[2]]);
  if(had)return open(had[2]); /* this word already has its note */
  const id=note(n.c,[],n.stamp);S.notes[id].title=S.notes[id].word=t;
  line.k=(line.k||[]).filter(k=>!hit.includes(k)).concat([[a,b,id]]).sort((x,y)=>x[0]-y[0]);
  const e=els.get(p.id),w=Math.min(Math.max(wide(p),340),innerWidth-32),h=tall(p),gap=20;
  /* beside the note it came from, on the side with room, and never exactly on another one */
  let x=e.offsetLeft+wide(p)+gap,y=e.offsetTop;
  if(x+w>innerWidth-16)x=e.offsetLeft-gap-w;
  if(x<16){x=e.offsetLeft+wide(p)/2>innerWidth/2?16:innerWidth-16-w}
  for(let k=0;k<12&&[...els.values()].some(o=>Math.abs(o.offsetLeft-x)<30&&Math.abs(o.offsetTop-y)<30);k++)y=y+46>innerHeight-28-h?12:y+46;
  const q=addPad(clamp((x-16)/Math.max(1,innerWidth-w-32)),clamp((y-12)/Math.max(1,innerHeight-h-40)),[id]);q.w=w;q.h=h;
  draw(p);draw(q);lift(q);focus(q);save();pop(els.get(q.id));
}
/* bring a word's note to the front, wherever it is */
function open(id){
  const n=S.notes[id];let q=S.pads.find(q=>q.ids.includes(id));
  if(!q){
    const {x,y,w,h,pad}=n.away||{x:.5,y:.3};delete n.away;
    q=S.pads.find(r=>r.id===pad);
    if(q)q.ids.push(id);else{q=addPad(x,y,[id]);q.w=w;q.h=h}
  }
  q.i=q.ids.indexOf(id);draw(q);lift(q);focus(q);save();pop(els.get(q.id));
}
function toggleNote(id,from){
  const q=S.pads.find(q=>q.ids.includes(id));
  if(!q||q.ids[q.i]!==id)return open(id);
  S.notes[id].away={x:q.x,y:q.y,w:q.w,h:q.h,...(q.ids.length>1&&{pad:q.id})};
  q.ids.splice(q.i,1);
  if(q.ids.length){q.i=Math.max(0,q.i-1);draw(q)}
  else{const e=els.get(q.id),a=pop(e,true);els.delete(q.id);S.pads=S.pads.filter(r=>r!==q);e.style.pointerEvents='none';if(a)a.onfinish=()=>e.remove();else e.remove()}
  pick(from);save();
}
const linkAt=e=>{const w=e.target.closest?.('.ed .link:not(.gone)');return w&&!mask(e)&&get(w)?w:null};
board.addEventListener('mousedown',e=>{ /* the parts that are neither text nor button leave the keyboard in the note */
  const p=get(e.target);if(!p||e.target.closest('.ed,.title,button'))return;
  e.preventDefault();if(!els.get(p.id).contains(document.activeElement))focus(p);
});
$('toast').addEventListener('mousedown',e=>e.preventDefault());
board.addEventListener('focusout',e=>{if(e.target.matches('.title'))e.target.scrollLeft=0});
/* the circle: one click fades the line or brings it back; a double click draws a line over its words or takes it away.
   A click beside the circle places the caret there. The clicks are timed here rather than trusting the system's count. */
function dotAt(e){
  const ed=e.target.closest?.('.ed');if(!ed||e.button||mask(e))return null;
  const [px,py,box]=upright(ed.closest('.pad'),e);
  for(const d of ed.children){
    const c=d.querySelector('.todo');if(!c)continue;
    const a=box(d),b=box(c),em=parseFloat(getComputedStyle(c).fontSize);
    if(py<a.top||py>=Math.min(a.bottom,b.bottom+4))continue;
    const x=px-b.left-.27*em; /* from the middle of the circle */
    if(Math.abs(x)<=.19*em+5)return{d,on:true};
    if(x<0||px<b.right+3)return{d,on:false};
  }
  return null;
}
/* the mouse and the boxes of things on a note as they would be if the note hung straight */
function upright(el,e){
  const plain=q=>q.getBoundingClientRect(),d=parseFloat(el.style.getPropertyValue('--tilt'))||0;if(Math.abs(d)<=2)return[e.clientX,e.clientY,plain];
  const a=-d*Math.PI/180,o=plain(el),ox=(o.left+o.right)/2,oy=(o.top+o.bottom)/2,back=(x,y)=>[ox+(x-ox)*Math.cos(a)-(y-oy)*Math.sin(a),oy+(x-ox)*Math.sin(a)+(y-oy)*Math.cos(a)];
  return[...back(e.clientX,e.clientY),q=>{const r=plain(q),[x,y]=back((r.left+r.right)/2,(r.top+r.bottom)/2),w=q.offsetWidth/2,h=q.offsetHeight/2;return{left:x-w,right:x+w,top:y-h,bottom:y+h}}];
}
let tap=null;
const toStart=d=>{const t=d.textContent;getSelection().collapse(...spot(d,t.match(/^(\s*\*\s?)?/)[0].length))}; /* after the circle, if there is one */
function dotClick(d,now){
  const ed=d.parentNode,p=get(ed),id=p.ids[p.i],k=[...ed.children].indexOf(d);
  if(document.activeElement!==ed)focus(p);
  if(tap&&tap.id===id&&tap.k===k&&now-tap.at<300){d.classList.toggle('dim',tap.dim);tap=null;strike(d)} /* the fade of the first click is put back, and both are one step to undo */
  else{tap={id,k,at:now,dim:d.classList.contains('dim')};lastKind='';fade([d])}
}
/* on mousedown, not pointerdown: redrawing the line in between would make the browser drop the caret */
board.addEventListener('mousedown',e=>{
  const ed=e.target.closest('.ed'),p=ed&&get(ed);if(!p||e.button||holds('move',e)||holds('peel',e))return;
  const dot=dotAt(e);
  if(dot?.on){e.preventDefault();dotClick(dot.d,e.timeStamp)} /* beside it, the caret goes right before or after the circle, like any other letter */
});
board.addEventListener('mousedown',e=>{if(e.target.matches('.title')&&e.target!==document.activeElement||e.detail>1&&linkAt(e))e.preventDefault()}); /* no selection flash on the second click */
board.addEventListener('dblclick',e=>{const w=linkAt(e);if(w){e.preventDefault();toggleNote(w.dataset.n,get(w))}});
let lost,toastTimer;
function bin(p){
  const id=p.ids[p.i];lost={id,n:S.notes[id],pad:p.id,x:p.x,y:p.y,w:p.w,h:p.h,i:p.i};
  const blank=!lost.n.lines.some(l=>l.t.trim())&&(!lost.n.title||lost.n.title===lost.n.word);
  delete S.notes[id];p.ids.splice(p.i,1);
  if(p.ids.length){p.i=Math.max(0,p.i-1);draw(p);focus(p)}
  else{ /* carry on with the next note of the same pile, or else the top one on screen */
    const pile=pileOf(p);els.get(p.id).remove();els.delete(p.id);S.pads=S.pads.filter(q=>q!==p);active=null;
    const next=S.pads.filter(q=>pile.has(q)).at(-1)||S.pads.at(-1);if(next)focus(next);
  }
  save();if(!active&&S.pads.length)focus(S.pads.at(-1));if(blank)return;
  $('tmsg').textContent='Note thrown away';$('undo').hidden=false;$('toast').hidden=false;
  clearTimeout(toastTimer);toastTimer=setTimeout(()=>$('toast').hidden=true,8000);
}
$('undo').onclick=()=>{
  $('toast').hidden=true;if(!lost)return;
  const {id,n,pad,x,y,w,h,i}=lost;lost=null;S.notes[id]=n;
  let p=S.pads.find(q=>q.id===pad);
  if(p){p.ids.splice(i,0,id);p.i=i}else{p=addPad(x,y,[id]);p.w=w;p.h=h}
  draw(p);save();focus(p);
};
/* a line over all the words of one line, exactly as over() does for selected words; or take it away again */
function strike(d){
  const ed=d.parentNode,k=[...ed.children].indexOf(d),l=readEd(ed)[k],a=l.t.match(/^\s*\*?\s*/)[0].length,b=l.t.trimEnd().length;if(b<=a)return void ed.dispatchEvent(new Event('input',{bubbles:true}));
  const s=getSelection(),caret=d.contains(s.anchorNode)?before(d,s.anchorNode,s.anchorOffset):-1;
  let all=true;for(let i=a;i<b;i++)if(!(l.s||[]).some(([x,y])=>i>=x&&i<y))all=false;
  if(all)delete l.s;else l.s=[[a,b]];
  const now=lineEl(l);d.replaceWith(now);if(caret>=0)s.collapse(...spot(now,caret));
  ed.dispatchEvent(new Event('input',{bubbles:true}));
}
function fade(list){ /* lines */
  const on=!list.every(d=>d.classList.contains('dim'));list.forEach(d=>d.classList.toggle('dim',on));
  list[0].parentNode.dispatchEvent(new Event('input',{bubbles:true}));
}

const get=t=>{const e=t.closest?.('.pad');return e&&S.pads.find(p=>p.id===e.dataset.id)};
board.addEventListener('input',e=>{const p=get(e.target);if(!p)return;
  if(e.target.matches('.title')){top(p).title=e.target.value;stamps(p);return save('type')}
  if(!e.isComposing)tidy(e.target);const lines=top(p).lines=readEd(e.target);if(!e.isComposing)circles(e.target,lines);fit(e.target);save('type')});
let tookLine=false;
board.addEventListener('keydown',e=>{
  if(e.target.matches('.title')&&e.key==='Enter'&&!e.isComposing&&e.keyCode!==229){e.preventDefault();return focus(get(e.target))}
  const ed=e.target.closest('.ed');if(!ed)return;
  if(e.key==='Backspace'&&!mask(e)&&!e.isComposing){ /* an empty first line has nothing above to join, so take it out */
    const s=getSelection();let d=s.anchorNode;if(d===ed)d=ed.children[Math.min(s.anchorOffset,ed.children.length-1)];while(d&&d.parentNode!==ed)d=d.parentNode;
    if(!e.repeat)tookLine=false;
    if(s.isCollapsed&&d&&!d.textContent&&d===ed.firstElementChild&&d.nextElementSibling){
      e.preventDefault();const next=d.nextElementSibling;d.remove();toStart(next);tookLine=true;lastKind='';ed.dispatchEvent(new Event('input',{bubbles:true}));
    }else if(tookLine)e.preventDefault(); /* holding the key down stops here instead of eating the next line */
    return;
  }
  if(e.key==='Enter'&&!(e.metaKey||e.ctrlKey||e.altKey)&&!e.isComposing&&e.keyCode!==229){e.preventDefault();splitLine(ed)}
});
/* start a new line at the caret, one div per line whatever the browser would do */
function splitLine(ed){
  const s=getSelection(),r=s.getRangeAt(0);r.deleteContents();
  let c=r.startContainer,o=r.startOffset,n=c;
  if(c===ed){n=ed.children[Math.min(o,ed.children.length-1)];c=n;o=0}
  while(n.parentNode!==ed)n=n.parentNode;
  const tail=document.createRange(),d=document.createElement('div');tail.setStart(c,o);tail.setEnd(n,n.childNodes.length);
  d.append(tail.extractContents());if(d.textContent)d.className=n.className;else d.replaceChildren(document.createElement('br'));
  if(!n.textContent){n.className='';n.replaceChildren(document.createElement('br'))}
  n.after(d);s.collapse(d.firstChild.nodeType===3?d.firstChild:d,0);d.scrollIntoView({block:'nearest'});
  ed.dispatchEvent(new Event('input',{bubbles:true}));
}
board.addEventListener('paste',e=>{
  const ed=e.target.closest('.ed');if(!ed)return;e.preventDefault();
  e.clipboardData.getData('text/plain').replace(/\r\n?/g,'\n').split('\n').forEach((t,i)=>{if(i)splitLine(ed);if(t)document.execCommand('insertText',false,t)});
});
board.addEventListener('click',e=>{
  if(swallow){swallow=false;return} /* the end of a drag that began on a button */
  const a=e.target.closest('[data-a]')?.dataset.a,p=get(e.target);if(!a||!p)return;
  if(a==='new'){pick(p);create()}
  if(a==='bin')bin(p);
  if(a==='date'||a==='age'){const n=top(p);n.made=n.made||Date.now();n.stamp=n.stamp===a?'':a;stamps(p);focus(p);save()}
  if(a==='color'){top(p).c=(top(p).c+1)%COLORS.length;draw(p);save();focus(p)}
  if(a==='back')flip(p,-1);
  if(a==='next')flip(p,1);
  if(a==='flip'&&(e.detail===0))flip(p); /* keyboard; the mouse is handled on release */
});
let dragging=false,swallow=false;
/* while one note is dragged over others it fades as it nears the closest one; that one lifts once letting go will stack them */
function target(p){
  let best=null,near=9;
  const mid=e=>[e.offsetLeft+e.offsetWidth/2,e.offsetTop+e.offsetHeight/2];
  if(p){const [x,y]=mid(els.get(p.id));for(const q of S.pads)if(q!==p&&overlap(p,q)){
    const e=els.get(q.id),[a,b]=mid(e),far=Math.hypot(x-a,y-b)/Math.max(70,Math.min(e.offsetWidth,e.offsetHeight)*.32);if(far<=near){near=far;best=q}
  }}
  const ready=!!best&&near<1;
  for(const e of els.values()){e.classList.remove('join','over');e.style.opacity=''}
  if(!best)return null;
  const e=els.get(p.id);e.style.opacity=ready?.5:Math.min(1,.72+(near-1)*.2).toFixed(2);
  e.classList.toggle('over',ready);els.get(best.id).classList.toggle('join',ready);
  return ready?best:null;
}
/* the bottom left corner: the top right one stays where it is */
/* moving and resizing with the keyboard; holding the keys keeps going, and is one step to undo */
function put(p,x,y){p.x=clamp((x-16)/Math.max(1,innerWidth-wide(p)-32));p.y=clamp((y-12)/Math.max(1,innerHeight-tall(p)-40));place(p)}
const where=p=>[16+p.x*Math.max(0,innerWidth-wide(p)-32),12+p.y*Math.max(0,innerHeight-tall(p)-40)];
function nudge(p,dx,dy){
  const [x,y]=where(p);put(p,x+dx*24,y+dy*24);
  if(S.pads.slice(S.pads.indexOf(p)+1).some(q=>overlap(p,q)))lift(p);
  save('nudge');
}
function grow(p,d){ /* around its middle */
  const w=wide(p),h=tall(p),[x,y]=where(p),k=d>0?1.08:1/1.08;
  p.w=Math.round(Math.max(MIN[0],Math.min(w*k,innerWidth-32)));p.h=Math.round(Math.max(MIN[1],Math.min(h*k,innerHeight-40)));
  put(p,x+(w-p.w)/2,y+(h-p.h)/2);fit(els.get(p.id).querySelector('.ed'));stamps(p);save('nudge');
}
/* tilting: every note keeps its own angle; straight is easy to hit */
const LEAN=45;
function setTilt(p,d){top(p).tilt=+Math.max(-LEAN,Math.min(LEAN,d)).toFixed(1);els.get(p.id).style.setProperty('--tilt',top(p).tilt+'deg')}
function lean(p,by){const t=top(p).tilt;setTilt(p,t*(t+by)<0?0:t+by);save('nudge')}
function turn(p,e){ /* turned around its middle, like paper held by the place you grab */
  e.preventDefault();dragging=true;
  const el=els.get(p.id),cx=el.offsetLeft+wide(p)/2,cy=el.offsetTop+tall(p)/2,sx=e.clientX,sy=e.clientY,was=top(p).tilt,near=Math.hypot(sx-cx,sy-cy)<45,ac=new AbortController(),on=(t,f)=>addEventListener(t,f,{signal:ac.signal});
  let moved=false,last=Math.atan2(sy-cy,sx-cx),sum=0;
  on('pointermove',m=>{
    if(!moved&&Math.hypot(m.clientX-sx,m.clientY-sy)<4)return;
    if(!moved){moved=true;el.classList.add('turn-it')}
    if(near)sum=(m.clientX-sx)*.3; /* too close to the middle to turn it: sideways does it */
    else{const a=Math.atan2(m.clientY-cy,m.clientX-cx);let d=a-last;if(d>Math.PI)d-=2*Math.PI;if(d<-Math.PI)d+=2*Math.PI;last=a;sum+=d*180/Math.PI}
    const t=was+sum;setTilt(p,Math.abs(t)<1.5?0:t);
  });
  const end=()=>{ac.abort();dragging=false;el.classList.remove('turn-it');if(moved){swallow=true;save()}focus(p)};
  on('pointerup',end);on('pointercancel',end);
}
/* the note the mouse is on shows its buttons; typing hides them again until the mouse moves */
let over_=null;
const setAt=e=>{if(e===over_)return;over_?.classList.remove('at');over_=e;e?.classList.add('at')};
let mx=-1,my=-1;
addEventListener('pointermove',e=>{if(e.clientX===mx&&e.clientY===my)return;mx=e.clientX;my=e.clientY;if(!dragging)setAt(e.target.closest?.('.pad')||null)},true);
addEventListener('pointerdown',e=>setAt(e.target.closest?.('.pad')||null),true);
document.addEventListener('mouseleave',()=>setAt(null));
window.notesAt=at=>{if(!dragging)setAt(at&&document.elementFromPoint(...at)?.closest('.pad')||null)};
function resize(p,e){
  e.preventDefault();dragging=true;
  const el=els.get(p.id),ed=el.querySelector('.ed'),sx=e.clientX,sy=e.clientY,w=wide(p),h=tall(p),right=el.offsetLeft+w,y=el.offsetTop,a=top(p).tilt*Math.PI/180,cos=Math.cos(a),sin=Math.sin(a),ac=new AbortController(),on=(t,f)=>addEventListener(t,f,{signal:ac.signal});let moved=false;
  on('pointermove',m=>{
    if(!moved&&Math.hypot(m.clientX-sx,m.clientY-sy)<3)return;moved=true;
    const mx=m.clientX-sx,my=m.clientY-sy,dx=cos*mx+sin*my,dy=cos*my-sin*mx; /* along the note's own sides */
    p.w=Math.round(Math.max(MIN[0],Math.min(w-dx,right-16)));p.h=Math.round(Math.max(MIN[1],Math.min(h+dy,innerHeight-28-y)));
    const gw=(w-p.w)/2,gh=(p.h-h)/2,x1=right-p.w-gw+cos*gw-sin*gh,y1=y-gh+sin*gw+cos*gh;
    p.x=clamp((x1-16)/Math.max(1,innerWidth-p.w-32));p.y=clamp((y1-12)/Math.max(1,innerHeight-p.h-40));
    place(p);fit(ed);stamps(p);
  });
  const end=()=>{ac.abort();dragging=false;focus(p);if(moved)save()};
  on('pointerup',end);on('pointercancel',end);
}
board.addEventListener('pointerdown',e=>{
  if(e.button)return;
  let p=get(e.target);if(!p)return;pick(p);swallow=false;
  const whole=holds('move',e),single=holds('peel',e); /* grab anywhere: the whole stack, or only the top note */
  if(!whole&&!single&&holds('tilt',e))return turn(p,e);
  const ed=e.target.closest('.ed');
  if(ed&&!whole&&!single)return;
  const name=!whole&&!single&&e.target.closest('.title');if(name&&name===document.activeElement)return;
  if(!whole&&!single&&e.target.closest('.size'))return resize(p,e);
  const curl=single||!whole&&e.target.closest('.curl');
  if(!whole&&!curl&&(!e.target.closest('.strip')||e.target.closest('button')))return;
  e.preventDefault();
  const sx=e.clientX,sy=e.clientY,el0=els.get(p.id),ox=el0.offsetLeft,oy=el0.offsetTop;let moved=false;
  const ac=new AbortController(),on=(t,f)=>addEventListener(t,f,{signal:ac.signal});let aim=null;
  dragging=true;
  on('pointermove',m=>{
    const dx=m.clientX-sx,dy=m.clientY-sy;
    if(!moved&&Math.hypot(dx,dy)<6)return;
    if(!moved){
      moved=true;
      if(curl&&p.ids.length>1){const id=p.ids.splice(p.i,1)[0],from=p;p.i=Math.max(0,p.i-1);draw(from);p=addPad(p.x,p.y,[id]);p.w=from.w;p.h=from.h;draw(p)}
      lift(p);
      els.get(p.id).classList.add('drag');
    }
    p.x=clamp((ox+dx-16)/Math.max(1,innerWidth-wide(p)-32));p.y=clamp((oy+dy-12)/Math.max(1,innerHeight-tall(p)-40));place(p);
    if(p.ids.length===1)aim=target(p);
  });
  const end=()=>{
    ac.abort();dragging=false;
    if(!moved&&name){name.focus({preventScroll:true});return name.select()} /* a click edits the title, a drag moves the note */
    if(!moved)return whole||single?undefined:flip(p);
    swallow=true;
    const el=els.get(p.id);el.classList.remove('drag');
    const q=aim;aim=target(null);
    if(q){ /* dropped on another stack: slide into place on top of it */
      const o=els.get(q.id),dx=el.offsetLeft-o.offsetLeft,dy=el.offsetTop-o.offsetTop;
      q.ids.push(p.ids[0]);q.i=q.ids.length-1;el.remove();els.delete(p.id);S.pads=S.pads.filter(r=>r!==p);p=q;draw(q);lift(q);
      if(!still)o.querySelector('.sheet').animate([{transform:`translate(${dx}px,${dy}px)`},{transform:'none'}],{duration:170,easing:'ease-out'});
    }
    save();focus(p);
  };
  on('pointerup',end);on('pointercancel',()=>{moved=true;end()});
});
addEventListener('resize',()=>S.pads.forEach(place));
document.fonts?.ready.then(()=>{board.querySelectorAll('.ed').forEach(fit);S.pads.forEach(stamps)});
document.fonts?.load('30px "Nanum Pen Script"').then(()=>S.pads.forEach(stamps));

let hideAll=()=>{};
for(const t of ['keydown','keyup','mousemove'])addEventListener(t,e=>body.classList.toggle('shift',['move','peel','tilt'].some(a=>holds(a,e))),true);
addEventListener('blur',()=>body.classList.remove('shift'));
/* shortcuts: "modifiers:key", where modifiers are the Mac's own numbers and a key is KeyA..KeyZ by letter, or its place on the keyboard */
const CMD=256,SHIFT=512,OPT=2048,CTRL=4096;
const VK={KeyA:0,KeyS:1,KeyD:2,KeyF:3,KeyH:4,KeyG:5,KeyZ:6,KeyX:7,KeyC:8,KeyV:9,IntlBackslash:10,KeyB:11,KeyQ:12,KeyW:13,KeyE:14,KeyR:15,KeyY:16,KeyT:17,Digit1:18,Digit2:19,Digit3:20,Digit4:21,Digit6:22,Digit5:23,Equal:24,Digit9:25,Digit7:26,Minus:27,Digit8:28,Digit0:29,BracketRight:30,KeyO:31,KeyU:32,BracketLeft:33,KeyI:34,KeyP:35,Enter:36,KeyL:37,KeyJ:38,Quote:39,KeyK:40,Semicolon:41,Backslash:42,Comma:43,Slash:44,KeyN:45,KeyM:46,Period:47,Tab:48,Space:49,Backquote:50,Backspace:51,F5:96,F6:97,F7:98,F3:99,F8:100,F9:101,F11:103,F10:109,F12:111,Home:115,PageUp:116,Delete:117,F4:118,End:119,F2:120,PageDown:121,F1:122,ArrowLeft:123,ArrowRight:124,ArrowDown:125,ArrowUp:126};
const CODE=Object.fromEntries(Object.entries(VK).map(([c,v])=>[v,c]));
const NAME={Equal:'=',Minus:'-',BracketRight:']',BracketLeft:'[',Enter:'↩',Quote:"'",Semicolon:';',Backslash:'\\',IntlBackslash:'§',Comma:',',Slash:'/',Period:'.',Tab:'⇥',Backquote:'`',Backspace:'⌫',Delete:'⌦',Home:'↖',End:'↘',PageUp:'⇞',PageDown:'⇟',ArrowLeft:'←',ArrowRight:'→',ArrowDown:'↓',ArrowUp:'↑',Drag:' + drag',Plus:'+',Dash:'-'};
const ACTIONS=[['toggle','Show or hide notes'],['new','New note'],['bin','Throw note away'],['undo','Undo'],['redo','Redo'],['prev','Previous note'],['next','Next note'],['up','Bring the bottom note to the top'],['down','Put the top note at the bottom'],['left','Jump to the note on the left'],['right','Jump to the note on the right'],['bigger','Make the note bigger'],['smaller','Make the note smaller'],['goleft','Move the note left'],['goright','Move the note right'],['goup','Move the note up'],['godown','Move the note down'],['tiltl','Tilt the note to the left'],['tiltr','Tilt the note to the right'],['move','Move from anywhere'],['peel','Pull off one note'],['tilt','Tilt with the mouse'],['strike','Cross off a line'],['word','Draw a line over selected words'],['fade','Fade the selected line'],['away','Switch between notes and app'],['back','The same, with another key']];
const TOGGLE=mac?CMD+SHIFT+':Digit0':CTRL+SHIFT+':Digit9'; /* Windows keeps Ctrl+Shift+0 for itself */
const DEFAULTS={new:[SHIFT+':Enter',CMD+':KeyN'],bin:[SHIFT+':Backspace'],undo:[CMD+':KeyZ',CTRL+':KeyZ'],redo:[CTRL+':KeyY',CMD+':KeyY',CMD+SHIFT+':KeyZ',CTRL+SHIFT+':KeyZ'],prev:[CMD+SHIFT+':ArrowLeft',CMD+':BracketLeft'],next:[CMD+SHIFT+':ArrowRight',CMD+':BracketRight'],up:[SHIFT+':ArrowUp'],down:[SHIFT+':ArrowDown'],left:[SHIFT+OPT+':ArrowLeft'],right:[SHIFT+OPT+':ArrowRight'],move:[SHIFT+':Drag'],peel:[CMD+SHIFT+':Drag'],tilt:[CMD+':Drag'],strike:[CMD+':Enter',CTRL+':Enter'],word:[SHIFT+':KeyI'],fade:[SHIFT+':KeyO'],away:[CMD+SHIFT+':ArrowDown'],back:[CMD+SHIFT+':ArrowUp'],bigger:[CMD+SHIFT+':Plus',CMD+':Plus'],smaller:[CMD+SHIFT+':Dash',CMD+':Dash'],goleft:[CTRL+CMD+':ArrowLeft'],goright:[CTRL+CMD+':ArrowRight'],goup:[CTRL+CMD+':ArrowUp'],godown:[CTRL+CMD+':ArrowDown'],tiltl:[OPT+CMD+':ArrowLeft'],tiltr:[OPT+CMD+':ArrowRight']};
if(!mac)for(const a in DEFAULTS)DEFAULTS[a]=[...new Set(DEFAULTS[a].map(c=>{const i=c.indexOf(':'),m=+c.slice(0,i);return(m&CMD?m-CMD|CTRL:m)+c.slice(i)}))];
if(!mac)for(const [a,k] of [['goleft','Left'],['goright','Right'],['goup','Up'],['godown','Down']])DEFAULTS[a]=[OPT+':Arrow'+k]; /* Ctrl with the arrows goes word by word there */
if(!mac){DEFAULTS.tiltl=[SHIFT+OPT+':ArrowUp'];DEFAULTS.tiltr=[SHIFT+OPT+':ArrowDown']} /* Ctrl+Alt with the arrows can turn the whole screen or change desktop there */
let keys={...DEFAULTS},toggleKey=TOGGLE,rec=null;
const split=c=>{const i=c.indexOf(':');return[+c.slice(0,i),c.slice(i+1)]};
const WORD={Enter:'Enter',Backspace:'Backspace',Delete:'Delete',Tab:'Tab',Home:'Home',End:'End',PageUp:'Page Up',PageDown:'Page Down',Plus:'Plus',Dash:'Minus'};
const show=c=>{const [m,k]=split(c),key=(!mac&&WORD[k])||NAME[k]||k.replace(/^(Key|Digit)/,'');
  return mac?(m&CTRL?'⌃':'')+(m&OPT?'⌥':'')+(m&SHIFT?'⇧':'')+(m&CMD?'⌘':'')+key:[m&CTRL&&'Ctrl',m&OPT&&'Alt',m&SHIFT&&'Shift',m&CMD&&'Win',key].filter(Boolean).join('+').replace('+ +',' +')};
const MODS=mac?'⌘, ⌃ or ⌥':'Ctrl or Alt';
const mask=e=>(e.metaKey?CMD:0)|(e.shiftKey?SHIFT:0)|(e.altKey?OPT:0)|(e.ctrlKey?CTRL:0);
const holds=(a,e)=>keys[a].includes(mask(e)+':Drag');
const letter=k=>/^[a-z]$/i.test(k)?'Key'+k.toUpperCase():'';
/* plus and minus go by what is printed on the key, which sits elsewhere on a Nordic or German keyboard; with Shift those give ? * and _ */
const sign=(k,code)=>k==='+'||k==='='&&!code.startsWith('Digit')||k==='?'&&code==='Minus'||k==='*'&&code==='BracketRight'?'Plus':k==='-'||k==='_'?'Dash':'';
function shareKeys(){ /* the app itself catches the ones with Command in them */
  const m={};for(const a in keys)for(const c of keys[a]){const [q,k]=split(c);if(q&CMD&&k!=='Drag')m[q+':'+(k.startsWith('Key')||k==='Plus'||k==='Dash'?k:'#'+VK[k])]=a}
  /* both switch keys also have to work while another app has the keyboard, but never one that is needed for typing there */
  const backs=['back','away'].map(a=>keys[a][0]).filter((c,i,l)=>{const [q,k]=split(c);return l.indexOf(c)===i&&k in VK&&(q&~SHIFT||/^F\d/.test(k))});
  post({keys:m,backs:backs.map(c=>{const [q,k]=split(c);return{vk:VK[k],mods:q,combo:c}})});
}
function run(a,again){
  if(dragging||rec||!$('keys').hidden)return;
  if(a==='away'||a==='back')return void(again||post({leave:1,vk:VK[split(keys[a][0])[1]]??-1}));
  if(a==='undo')return travel(-1);if(a==='redo')return travel(1);
  const p=S.pads.find(p=>p.id===active),go={goleft:[-1,0],goright:[1,0],goup:[0,-1],godown:[0,1]}[a];
  if(go)return void(p&&nudge(p,...go));if(a==='bigger'||a==='smaller')return void(p&&grow(p,a==='bigger'?1:-1));if(a==='tiltl'||a==='tiltr')return void(p&&lean(p,a==='tiltr'?3:-3));
  if(again)return;
  if(a==='word')return void over();
  if(a==='fade'){const q=selPad(),list=q?chosen(q):[];if(list.length){const ed=els.get(q.id).querySelector('.ed');lastKind='';fade(list.map(c=>ed.children[c.j]))}return}
  if(a==='new'){const from=selPad()||p,g=from&&picked(from);if(g)createFor(from,g);else create()}
  else if(!p)return;
  else if(a==='bin')bin(p);
  else if(a==='prev')flip(p,-1);
  else if(a==='next')flip(p,1);
  else if(a==='up')level(p,1);
  else if(a==='down')level(p,-1);
  else if(a==='left')jump(p,-1);
  else if(a==='right')jump(p,1);
  else if(a==='strike'){const ed=els.get(p.id).querySelector('.ed');let n=getSelection().anchorNode;while(n&&n.parentNode!==ed)n=n.parentNode;if(n?.textContent){lastKind='';strike(n)}}
}
window.notesRun=run;
window.notesBack=()=>{if($('keys').hidden&&S.pads.length&&!document.activeElement?.closest('.ed,.title'))focus(padOf())};
addEventListener('keydown',e=>{
  if(e.isComposing||e.keyCode===229)return;
  if(rec){
    e.preventDefault();e.stopPropagation();
    if(/^(Shift|Control|Alt|Meta|CapsLock|Fn)/.test(e.key)){held|=mask(e)|({Shift:SHIFT,Control:CTRL,Alt:OPT,Meta:CMD}[e.key]||0);return}
    if(e.key==='Escape'&&!mask(e))return stopRec();
    return press(e.code,mask(e),letter(e.key)||sign(e.key,e.code));
  }
  if(e.key==='Escape'){e.preventDefault();if($('keys').hidden)hideAll();else closeKeys();return}
  if(!$('keys').hidden)return;
  if(!/^(Shift|Control|Alt|Meta)/.test(e.key))setAt(null);
  const find=k=>Object.keys(keys).find(a=>keys[a].includes(mask(e)+':'+k)),s=sign(e.key,e.code),a=find(letter(e.key)||e.code)||s&&find(s);
  if((a==='word'||a==='fade')&&(e.target.matches?.('.title')||!selPad()||!chosen(selPad()).length))return; /* nothing selected: just type the letter */
  if(a&&!e.target.closest?.('button')){
    e.preventDefault();e.stopPropagation();
    if(!mac&&(a==='away'||a==='back')){if(!e.repeat)leaving=[a,e.code]} /* switch when the key is let go, or holding it would switch back again */
    else run(a,e.repeat);
  }
},true);
let leaving=null;
addEventListener('keyup',e=>{if(leaving?.[1]===e.code){const [a]=leaving;leaving=null;run(a)}},true);
addEventListener('blur',()=>{leaving=null});

/* the settings card */
function rows(){
  $('rows').replaceChildren(...ACTIONS.map(([a,t])=>{
    const d=document.createElement('div'),l=document.createElement('span'),b=document.createElement('button');d.className='row';l.textContent=t;l.id='k-'+a;
    b.textContent=rec===a?(isDrag(a)?'Hold keys…':'Press keys…'):show(a==='toggle'?toggleKey:keys[a][0]);b.className=rec===a?'rec':'';b.dataset.k=a;b.setAttribute('aria-describedby',l.id);
    b.onclick=()=>{const was=rec;stopRec();if(was!==a){rec=a;$('kmsg').textContent='';post({recording:true});rows();$('rows').querySelector('.rec').focus()}};
    d.append(l,b);return d;
  }));
}
/* the three drags are set by holding modifier keys and letting go */
const isDrag=a=>a==='move'||a==='peel'||a==='tilt';let held=0;
function setDrag(m){
  const a=rec,c=m+':Drag',other=['move','peel','tilt'].find(b=>b!==a&&keys[b].includes(c)),say=t=>{$('kmsg').textContent=t};held=0;
  if(mac&&m&CTRL)return say('⌃ with a click is a right click on a Mac. Try ⇧, ⌘ or ⌥.');
  if(other)return say(`${show(c)} is already used for “${ACTIONS.find(([b])=>b===other)[1]}”.`);
  stopRec();keys={...keys,[a]:[c]};S.keys=keys;save(null);rows();say('');
}
addEventListener('keyup',()=>{if(rec&&isDrag(rec)&&held)setDrag(held)},true);
function stopRec(){held=0;if(!rec)return;const a=rec;rec=null;post({recording:false});rows();$('rows').querySelector(`[data-k=${a}]`).focus()}
const wide_=a=>a==='toggle'||a==='back'||a==='away'; /* these go by the place of the key, and need more than Shift */
function press(code,m,let_){
  const a=rec,say=t=>{$('kmsg').textContent=t},k=wide_(a)?code:let_||code,c=m+':'+k;
  if(isDrag(a))return say(`Hold only ${mac?'⇧, ⌘ or ⌥':'Shift, Ctrl or Alt'}, then let go.`);
  if(!(code in VK))return say('That key cannot be used. Try another.');
  const fkey=/^F\d/.test(code),types=/^(Key|Digit|Space|Equal|Minus|Bracket|Quote|Semi|Back(slash|quote)|Intl|Comma|Slash|Period)/.test(code);
  if(!fkey&&(!m||(types&&!((a==='word'||a==='fade')&&m)||wide_(a))&&!(m&~SHIFT)))return say(types||wide_(a)?`Add ${MODS}, so it does not get in the way of typing.`:`Add Shift, ${MODS} to that key.`);
  if(m===(mac?CMD:CTRL)&&['KeyC','KeyX','KeyV','KeyA'].includes(k))return say(show(c)+' is kept for copy, paste and select all.');
  const other=ACTIONS.find(([b])=>b!==a&&(b==='toggle'?[toggleKey]:keys[b]).includes(c));
  if(other)return say(`${show(c)} is already used for “${other[1]}”.`);
  stopRec();
  if(a==='toggle')return setToggle(c);
  keys={...keys,[a]:[c]};S.keys=keys;save(null);shareKeys();titles();rows();say('');
}
const setToggle=c=>{const [m,k]=split(c);post({global:{vk:VK[k],mods:m,label:show(c),combo:c}})};
window.notesPress=(vk,m,ch)=>{if(!rec)return;if(vk===53)return stopRec();press(CODE[vk]||'',m,letter(ch)||(ch==='Plus'||ch==='Dash'?ch:''))};
window.notesGlobal=([ok,c])=>{if(ok)toggleKey=c;$('kmsg').textContent=ok?'':show(c)+' is taken by another app.';rows()};
window.notesKeys=()=>{$('keys').hidden=false;$('kmsg').textContent='';rows();putKeys();areas();$('done').focus()};
window.notesCancel=()=>{rec=null;$('keys').hidden=true};
function closeKeys(){stopRec();$('keys').hidden=true;const p=padOf();if(p)focus(p)}
$('done').onclick=closeKeys;
/* the card can be dragged by anything that is not a button, and stays where it was put */
let spotXY=null;
function putKeys(){
  if(!spotXY)return;const k=$('keys');
  const x=Math.max(8,Math.min(spotXY[0],innerWidth-k.offsetWidth-8)),y=Math.max(8,Math.min(spotXY[1],innerHeight-k.offsetHeight-8));
  k.style.translate='none';k.style.left=x+'px';k.style.top=y+'px';
}
$('keys').addEventListener('pointerdown',e=>{
  if(e.button||e.target.closest('button'))return;e.preventDefault();
  const k=$('keys'),r=k.getBoundingClientRect(),dx=e.clientX-r.left,dy=e.clientY-r.top,ac=new AbortController(),on=(t,f)=>addEventListener(t,f,{signal:ac.signal});
  k.classList.add('drag');
  on('pointermove',m=>{spotXY=[m.clientX-dx,m.clientY-dy];putKeys()});
  const end=()=>{ac.abort();k.classList.remove('drag')};on('pointerup',end);on('pointercancel',end);
});
$('keys').addEventListener('mousedown',e=>{if(!e.target.closest('button'))e.preventDefault()}); /* keeps the keyboard where it is */
addEventListener('resize',putKeys);
$('reset').onclick=()=>{stopRec();keys={...DEFAULTS};delete S.keys;save(null);shareKeys();titles();rows();setToggle(TOGGLE)};
addEventListener('blur',stopRec);
const titles=(e=board)=>{for(const [a,t] of [['new','New note'],['bin','Throw away']])e.querySelectorAll(`[data-a=${a}]`).forEach(b=>b.title=`${t} (${show(keys[a][0])})`)};
function heal(){ /* put right whatever would keep a note from showing */
  const seen=new Set(),num=(v,d)=>Number.isFinite(v)?clamp(v):d;
  for(const [id,n] of Object.entries(S.notes))if(!n||typeof n!=='object')delete S.notes[id];else{n.lines=(Array.isArray(n.lines)?n.lines:[]).filter(l=>typeof l?.t==='string');if(!COLORS[n.c])n.c=0;n.tilt=n.tilt||0}
  S.pads=S.pads.filter(p=>{
    if(!Array.isArray(p?.ids))return false;
    p.ids=p.ids.filter(i=>S.notes[i]&&!seen.has(i)&&seen.add(i));if(!p.ids.length)return false;
    p.id=p.id||uid();p.x=num(p.x,.9);p.y=num(p.y,.1);p.i=Math.max(0,Math.min(p.ids.length-1,p.i|0));return true;
  });
  for(const id in S.notes){if(seen.has(id))delete S.notes[id].away;else if(!S.notes[id].away)addPad(.5,.3,[id])}
}
const first=()=>{addPad(.92,.08,[note(0,[{t:'my first note',d:false}])])};
const tell=t=>{$('tmsg').textContent=t;$('undo').hidden=true;$('toast').hidden=false;clearTimeout(toastTimer);toastTimer=setTimeout(()=>$('toast').hidden=true,6000)};
hideAll=()=>{notesFlush();post({hide:1})};
window.notesTell=tell;
window.notesShow=fresh=>{S.pads.forEach(stamps);if(!$('keys').hidden&&!fresh)return;$('keys').hidden=true;S.pads.forEach(place);if(fresh||!S.pads.length)create();else focus(padOf())};
window.notesGather=()=>{S.pads.forEach((p,i)=>{p.x=clamp(.95-(i%6)*.05);p.y=clamp(.06+(i%6)*.09);place(p)});save()};
/* tell the app where the notes are, so clicks anywhere else go to what is underneath */
let sent='';
/* a tilted note is told as a pile of thin strips, or its empty corners would swallow clicks */
function strips(e){
  const r=e.getBoundingClientRect(),d=parseFloat(e.style.getPropertyValue('--tilt'))||0;if(Math.abs(d)<4)return[[r.left,r.top,r.right,r.bottom]];
  const a=d*Math.PI/180,cx=(r.left+r.right)/2,cy=(r.top+r.bottom)/2,w=e.offsetWidth/2+3,h=e.offsetHeight/2+3,c=[[-w,-h],[w,-h],[w,h],[-w,h]].map(([x,y])=>[cx+x*Math.cos(a)-y*Math.sin(a),cy+x*Math.sin(a)+y*Math.cos(a)]);
  const N=16,t=Math.min(...c.map(q=>q[1])),k=(Math.max(...c.map(q=>q[1]))-t)/N;
  return Array.from({length:N},(_,i)=>{
    const u=t+i*k,v=u+k,xs=[];
    c.forEach(([x1,y1],n)=>{const [x2,y2]=c[(n+1)%4];if(y1>=u&&y1<=v)xs.push(x1);for(const y of [u,v])if((y1-y)*(y2-y)<0)xs.push(x1+(x2-x1)*(y-y1)/(y2-y1))});
    return[Math.min(...xs),u,Math.max(...xs),v];
  });
}
const areas=()=>{const a=[...document.querySelectorAll('.pad,#toast:not([hidden]),#keys:not([hidden])')].flatMap(strips).map(r=>r.map(Math.round)),j=JSON.stringify(a);if(j!==sent){sent=j;post({rects:a})}};
let until=0,ticking=false;
const tick=()=>{areas();if(performance.now()<until)requestAnimationFrame(tick);else ticking=false};
const poke=()=>{until=performance.now()+700;if(!ticking){ticking=true;requestAnimationFrame(tick)}}; /* long enough for every movement to settle */
{const o=new MutationObserver(poke),what={attributes:true,attributeFilter:['style','class','hidden'],childList:true};
 o.observe(board,{...what,subtree:true});for(const i of ['toast','keys'])o.observe($(i),{...what,subtree:i==='toast'})}
addEventListener('resize',poke);setInterval(areas,2000);
if(host)for(const [t,v] of [['pointerdown',true],['pointerup',false],['pointercancel',false]])addEventListener(t,()=>post({down:v}),true);
{const [state,key,combo]=window.__start||host?.start||['','',''];if(combo)toggleKey=combo;
 try{const v=JSON.parse(state);if(v.pads&&v.notes){S=v;heal()}}catch{}
 if(S.keys)for(const a in DEFAULTS)if(Array.isArray(S.keys[a])&&S.keys[a].every(c=>typeof c==='string'))keys[a]=S.keys[a];
 for(const [a,old] of [['prev','256:BracketLeft'],['next','256:BracketRight']])if(keys[a].length===1&&keys[a][0]===old)keys[a]=DEFAULTS[a];
 for(const n of Object.values(S.notes))for(const l of n.lines)if(l.d){l.d=false;const a=l.t.match(/^\s*\*?\s*/)[0].length,b=l.t.trimEnd().length;if(b>a)l.s=[[a,b]];l.f=true}
 /* the standard keys of earlier versions, saved along with someone's own changes */
 for(const [a,k,b] of [['prev','ArrowLeft','BracketLeft'],['next','ArrowRight','BracketRight']])if(keys[a].join()===[SHIFT+':'+k,(mac?CMD:CTRL)+':'+b].join()&&!ACTIONS.some(([o])=>o!==a&&(o==='toggle'?[toggleKey]:keys[o]).includes(DEFAULTS[a][0])))keys[a]=DEFAULTS[a];
 /* someone's own shortcut goes before a new standard one */
 for(const [a,k] of [['away','ArrowDown'],['back','ArrowUp'],['left','ArrowLeft'],['right','ArrowRight']])if(!S.keys?.[a]&&ACTIONS.some(([o])=>o!==a&&(o==='toggle'?[toggleKey]:keys[o]).includes(keys[a][0])))keys[a]=[(mac?CMD:CTRL)+SHIFT+OPT+':'+k];
 {const own=(a,c)=>Object.keys(S.keys||{}).some(o=>o!==a&&S.keys[o]?.includes?.(c)),free=(a,c)=>{if(!S.keys?.[a]&&own(a,keys[a][0]))keys[a]=[c]};
  free('tiltl',mac?CTRL+OPT+CMD+':ArrowLeft':CTRL+SHIFT+OPT+':ArrowUp');free('tiltr',mac?CTRL+OPT+CMD+':ArrowRight':CTRL+SHIFT+OPT+':ArrowDown');free('tilt',OPT+':Drag')}
 shareKeys();
 if(!S.t&&!S.pads.length)first();
 persist=true;drawAll();record();areas();if(key)tell(key+' shows and hides your notes')}
}
</script></body></html>
END_OF_PART
cat > "$NEW/main.m" <<'END_OF_PART'
// Sticky Notes: paper notes above every window, on every desktop and over full-screen apps.
#import <Cocoa/Cocoa.h>
#import <WebKit/WebKit.h>
#import <Carbon/Carbon.h>

@interface NotesWebView : WKWebView
@end
@implementation NotesWebView
- (BOOL)acceptsFirstMouse:(NSEvent *)event { return YES; }
@end

// A non-activating panel takes typing without making this app the active one,
// so macOS never slides away from the app you are in.
@interface NotesPanel : NSPanel
@property (weak) WKWebView *web;
@property (copy) NSDictionary *keys; // shortcuts with Command in them, from the page
@property BOOL recording;
@end
@implementation NotesPanel
- (BOOL)canBecomeKeyWindow { return YES; }
- (BOOL)canBecomeMainWindow { return NO; }
- (NSRect)constrainFrameRect:(NSRect)frame toScreen:(NSScreen *)screen { return frame; }
- (BOOL)run:(NSString *)script {
    [self.web evaluateJavaScript:[script stringByAppendingString:@";0"] completionHandler:nil];
    return YES;
}
- (BOOL)performKeyEquivalent:(NSEvent *)event {
    NSEventModifierFlags flags = event.modifierFlags;
    if (event.type != NSEventTypeKeyDown || !(flags & NSEventModifierFlagCommand)) return [super performKeyEquivalent:event];
    unsigned mods = cmdKey;
    if (flags & NSEventModifierFlagShift) mods |= shiftKey;
    if (flags & NSEventModifierFlagOption) mods |= optionKey;
    if (flags & NSEventModifierFlagControl) mods |= controlKey;
    NSString *typed = event.charactersIgnoringModifiers.lowercaseString ?: @"";
    unichar c = typed.length == 1 ? [typed characterAtIndex:0] : 0;
    NSString *letter = c >= 'a' && c <= 'z' ? typed.uppercaseString : @"";
    // Plus and minus go by what is printed on the key: they sit in other places on other keyboards.
    NSString *plain = [event charactersByApplyingModifiers:0];
    NSString *sign = [plain isEqual:@"+"] || [plain isEqual:@"="] ? @"Plus" : [plain isEqual:@"-"] ? @"Dash" : @"";
    if (self.recording) return [self run:[NSString stringWithFormat:@"notesPress(%d,%u,'%@')", (int)event.keyCode, mods, letter.length ? letter : sign]];
    NSString *key = letter.length ? [@"Key" stringByAppendingString:letter] : [NSString stringWithFormat:@"#%d", (int)event.keyCode];
    NSString *name = self.keys[[NSString stringWithFormat:@"%u:%@", mods, key]] ?: self.keys[[NSString stringWithFormat:@"%u:%@", mods, sign]];
    if (name) return [self run:[NSString stringWithFormat:@"notesRun('%@',%d)", name, (int)event.isARepeat]];
    if (mods == cmdKey) {
        SEL action = NULL;
        if (c == 'c') action = @selector(copy:);
        else if (c == 'x') action = @selector(cut:);
        else if (c == 'v') action = @selector(paste:);
        else if (c == 'a') action = @selector(selectAll:);
        if (action) return [NSApp sendAction:action to:self.web from:self];
    }
    return [super performKeyEquivalent:event];
}
@end

@interface AppDelegate : NSObject <NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate>
@property (strong) NotesPanel *panel;
@property (strong) NotesWebView *web;
@property (strong) NSStatusItem *item;
@property (strong) NSTimer *timer;
@property (copy) NSString *saved;
@property (copy) NSArray *rects;
@property (copy) NSDictionary *global; // the show/hide shortcut: vk, mods, label, combo
@property BOOL quitting;
@property BOOL mending; // the page was loaded again because it gave no answer
@property BOOL moved; // the notes moved since the last look at the mouse
@property NSPoint mouse;
@property NSUInteger under; // which notes are under the mouse, one bit each
@property (copy) NSString *notice;
@property (copy) NSArray *backs; // the shortcuts that give the keyboard back to the notes: vk, mods
@property int held; // the key that was just used to leave the notes, until it is let go
- (void)toggle;
- (void)comeBack;
@end

static EventHotKeyRef hotKey = NULL, backKeys[2] = {NULL, NULL};
static OSStatus onHotKey(EventHandlerCallRef next, EventRef event, void *data) {
    EventHotKeyID ident = {0, 0};
    GetEventParameter(event, kEventParamDirectObject, typeEventHotKeyID, NULL, sizeof ident, NULL, &ident);
    BOOL back = ident.id >= 2;
    dispatch_async(dispatch_get_main_queue(), ^{
        AppDelegate *app = (AppDelegate *)NSApp.delegate;
        if (back) [app comeBack]; else [app toggle];
    });
    return noErr;
}

// Notes that can be opened: readable, with piles and notes in it.
static BOOL usable(NSString *text) {
    NSData *data = [text dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *all = data.length ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    return [all isKindOfClass:NSDictionary.class] && [all[@"pads"] isKindOfClass:NSArray.class] && [all[@"notes"] isKindOfClass:NSDictionary.class];
}

@implementation AppDelegate

- (NSURL *)file {
    NSURL *base = [NSFileManager.defaultManager URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask].firstObject;
    NSURL *dir = [base URLByAppendingPathComponent:@"Paper Notes"];
    [NSFileManager.defaultManager createDirectoryAtURL:dir withIntermediateDirectories:YES attributes:nil error:nil];
    return [dir URLByAppendingPathComponent:@"notes.json"];
}

- (void)open {
    NSURL *dir = self.file.URLByDeletingLastPathComponent, *backup = [dir URLByAppendingPathComponent:@"notes-backup.json"];
    self.saved = [NSString stringWithContentsOfURL:self.file encoding:NSUTF8StringEncoding error:nil] ?: @"";
    if (usable(self.saved)) { // keep the notes as they were at this start
        [self.saved writeToURL:backup atomically:YES encoding:NSUTF8StringEncoding error:nil];
        return;
    }
    if (![NSFileManager.defaultManager fileExistsAtPath:self.file.path]) return;
    // Damaged: put it aside, never write over it, and go back to the last good copy.
    NSString *name = [NSString stringWithFormat:@"notes-damaged-%.0f.json", NSDate.date.timeIntervalSince1970];
    [NSFileManager.defaultManager moveItemAtURL:self.file toURL:[dir URLByAppendingPathComponent:name] error:nil];
    NSString *last = [NSString stringWithContentsOfURL:backup encoding:NSUTF8StringEncoding error:nil];
    self.saved = usable(last) ? last : @"";
    self.notice = self.saved.length ? @"Your notes file was damaged, so the last backup was opened" : @"Your notes file was damaged. It was kept, and a new one was started";
}

- (void)applicationDidFinishLaunching:(NSNotification *)note {
    self.held = -1;
    self.rects = @[];
    [self open];

    self.panel = [[NotesPanel alloc] initWithContentRect:[self area] styleMask:NSWindowStyleMaskBorderless | NSWindowStyleMaskNonactivatingPanel backing:NSBackingStoreBuffered defer:NO];
    self.panel.releasedWhenClosed = NO;
    self.panel.opaque = NO;
    self.panel.backgroundColor = NSColor.clearColor;
    self.panel.hasShadow = NO;
    self.panel.hidesOnDeactivate = NO;
    self.panel.ignoresMouseEvents = YES;
    self.panel.level = NSStatusWindowLevel;
    self.panel.collectionBehavior = NSWindowCollectionBehaviorCanJoinAllSpaces | NSWindowCollectionBehaviorFullScreenAuxiliary | NSWindowCollectionBehaviorStationary | NSWindowCollectionBehaviorIgnoresCycle;

    WKWebViewConfiguration *config = [WKWebViewConfiguration new];
    [config.userContentController addScriptMessageHandler:self name:@"n"];
    self.web = [[NotesWebView alloc] initWithFrame:self.panel.contentView.bounds configuration:config];
    self.web.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.web.navigationDelegate = self;
    [self.web setValue:@NO forKey:@"drawsBackground"];
    [self.panel.contentView addSubview:self.web];
    self.panel.web = self.web;

    for (NSString *name in @[NSWindowDidBecomeKeyNotification, NSWindowDidResignKeyNotification])
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(keyboardMoved:) name:name object:self.panel];

    EventTypeSpec type = {kEventClassKeyboard, kEventHotKeyPressed};
    InstallEventHandler(GetApplicationEventTarget(), onHotKey, 1, &type, NULL, NULL);
    self.item = [NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
    self.item.button.image = [self menuIcon];
    self.item.button.toolTip = @"Sticky Notes";
    NSDictionary *wanted = [NSUserDefaults.standardUserDefaults dictionaryForKey:@"global"];
    NSDictionary *usual = @{@"vk": @(kVK_ANSI_0), @"mods": @(cmdKey | shiftKey), @"label": @"⇧⌘0", @"combo": @"768:Digit0"};
    if (![self useGlobal:wanted ?: usual] && wanted) [self useGlobal:usual];
    [self buildMenu];

    // The shortcut can get lost while the Mac sleeps or another user is logged in, so ask for it again afterwards.
    for (NSString *name in @[NSWorkspaceDidWakeNotification, NSWorkspaceSessionDidBecomeActiveNotification])
        [NSWorkspace.sharedWorkspace.notificationCenter addObserver:self selector:@selector(listenAgain) name:name object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(screensChanged) name:NSApplicationDidChangeScreenParametersNotification object:nil];
    [NSTimer scheduledTimerWithTimeInterval:30 target:self selector:@selector(checkKeys) userInfo:nil repeats:YES].tolerance = 10;

    [self loadPage];
}
// Opening the app while it is already running shows the notes.
- (BOOL)applicationShouldHandleReopen:(NSApplication *)app hasVisibleWindows:(BOOL)any { [self show:NO]; return NO; }
- (void)listenAgain {
    if (self.panel.recording) return;
    if (hotKey) UnregisterEventHotKey(hotKey);
    hotKey = NULL;
    [self checkKeys];
    [self stopListening];
    [self listenForBack];
}
- (void)checkKeys {
    if (hotKey || self.panel.recording) return;
    NSDictionary *wanted = self.global ?: [NSUserDefaults.standardUserDefaults dictionaryForKey:@"global"];
    if (wanted && [self useGlobal:wanted]) [self buildMenu];
}
- (void)screensChanged {
    if (self.panel.visible) [self.panel setFrame:(self.panel.screen ?: NSScreen.mainScreen).visibleFrame display:YES];
}

- (NSImage *)menuIcon { // a sticky note with its corner turned up
    NSImage *image = [NSImage imageWithSize:NSMakeSize(18, 18) flipped:NO drawingHandler:^BOOL(NSRect rect) {
        NSBezierPath *line = [NSBezierPath bezierPath];
        [line moveToPoint:NSMakePoint(2.5, 15.5)];
        [line lineToPoint:NSMakePoint(15.5, 15.5)];
        [line lineToPoint:NSMakePoint(15.5, 7.5)];
        [line lineToPoint:NSMakePoint(10.5, 2.5)];
        [line lineToPoint:NSMakePoint(2.5, 2.5)];
        [line closePath];
        [line moveToPoint:NSMakePoint(15.5, 7.5)];
        [line lineToPoint:NSMakePoint(10.5, 7.5)];
        [line lineToPoint:NSMakePoint(10.5, 2.5)];
        [line moveToPoint:NSMakePoint(5.5, 12)];
        [line lineToPoint:NSMakePoint(12.5, 12)];
        [line moveToPoint:NSMakePoint(5.5, 9)];
        [line lineToPoint:NSMakePoint(8.5, 9)];
        line.lineWidth = 1.4;
        line.lineJoinStyle = NSLineJoinStyleRound;
        line.lineCapStyle = NSLineCapStyleRound;
        [NSColor.blackColor setStroke];
        [line stroke];
        return YES;
    }];
    image.template = YES;
    image.accessibilityDescription = @"Sticky Notes";
    return image;
}

- (NSRect)area {
    NSPoint mouse = NSEvent.mouseLocation;
    for (NSScreen *screen in NSScreen.screens)
        if (NSMouseInRect(mouse, screen.frame, NO)) return screen.visibleFrame;
    return NSScreen.mainScreen.visibleFrame;
}

// The panel covers the screen; let clicks through everywhere except on a note. Only while the notes are showing.
- (void)watch:(BOOL)on {
    self.moved = YES;
    if (on && !self.timer) {
        self.timer = [NSTimer timerWithTimeInterval:1.0 / 60 target:self selector:@selector(track) userInfo:nil repeats:YES];
        [NSRunLoop.mainRunLoop addTimer:self.timer forMode:NSRunLoopCommonModes];
    } else if (!on) {
        [self.timer invalidate];
        self.timer = nil;
    }
}
- (void)track {
    if (!self.panel.visible || NSEvent.pressedMouseButtons) return; // never switch in the middle of a drag
    NSPoint mouse = NSEvent.mouseLocation;
    if (!self.moved && NSEqualPoints(mouse, self.mouse)) return;
    self.moved = NO;
    self.mouse = mouse;
    NSRect frame = self.panel.frame;
    CGFloat x = mouse.x - NSMinX(frame), y = NSMaxY(frame) - mouse.y;
    NSUInteger under = 0, bit = 1;
    for (NSArray *r in self.rects) {
        if (x >= [r[0] doubleValue] && x < [r[2] doubleValue] && y >= [r[1] doubleValue] && y < [r[3] doubleValue]) under |= bit;
        bit = bit << 1 ?: 1;
    }
    BOOL over = under != 0;
    if (under != self.under) [self call:@"notesAt" with:over ? (id)@[@(x), @(y)] : (id)@NO]; // a note shows its buttons while the mouse is on it
    self.under = under;
    if (self.panel.ignoresMouseEvents == over) self.panel.ignoresMouseEvents = !over;
}

- (void)loadPage {
    if (self.panel.recording) [self record:NO];
    NSData *json = [NSJSONSerialization dataWithJSONObject:@[self.saved ?: @"", self.global[@"label"] ?: @"", self.global[@"combo"] ?: @""] options:0 error:nil];
    NSString *list = [[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding];
    WKUserContentController *scripts = self.web.configuration.userContentController;
    [scripts removeAllUserScripts];
    [scripts addUserScript:[[WKUserScript alloc] initWithSource:[@"window.__start=" stringByAppendingString:list] injectionTime:WKUserScriptInjectionTimeAtDocumentStart forMainFrameOnly:YES]];
    NSString *html = [NSString stringWithContentsOfURL:[NSBundle.mainBundle URLForResource:@"notes" withExtension:@"html"] encoding:NSUTF8StringEncoding error:nil];
    [self.web loadHTMLString:html ?: @"" baseURL:nil];
}
- (void)webView:(WKWebView *)view didFinishNavigation:(WKNavigation *)navigation {
    [self show:NO];
    if (self.notice) [self tell:self.notice];
    self.notice = nil;
}
- (void)webViewWebContentProcessDidTerminate:(WKWebView *)view { [self loadPage]; }

- (void)userContentController:(WKUserContentController *)controller didReceiveScriptMessage:(WKScriptMessage *)message {
    NSDictionary *body = message.body;
    if (![body isKindOfClass:NSDictionary.class]) return;
    if (body[@"rects"]) { self.rects = body[@"rects"]; self.moved = YES; }
    if (body[@"hide"]) [self hide];
    if (body[@"keys"]) self.panel.keys = body[@"keys"];
    if (body[@"backs"]) {
        [self stopListening];
        self.backs = body[@"backs"];
        [self listenForBack];
    }
    if (body[@"leave"]) [self leave:[body[@"vk"] intValue]];
    if (body[@"recording"]) [self record:[body[@"recording"] boolValue]];
    if (body[@"global"]) {
        BOOL ok = [self useGlobal:body[@"global"]];
        [self buildMenu];
        [self call:@"notesGlobal" with:@[@(ok), body[@"global"][@"combo"] ?: @""]];
    }
    if (body[@"save"]) {
        self.saved = body[@"save"];
        NSError *error = nil;
        if (![self.saved writeToURL:self.file atomically:YES encoding:NSUTF8StringEncoding error:&error])
            [self tell:[@"Your notes could not be saved: " stringByAppendingString:error.localizedDescription ?: @""]];
    }
}

- (void)call:(NSString *)function with:(id)value {
    NSData *json = [NSJSONSerialization dataWithJSONObject:@[value] options:0 error:nil];
    NSString *list = [[NSString alloc] initWithData:json encoding:NSUTF8StringEncoding];
    [self.web evaluateJavaScript:[NSString stringWithFormat:@"window.%@&&%@(%@[0]);0", function, function, list] completionHandler:nil];
}
- (void)tell:(NSString *)text { [self call:@"notesTell" with:text]; }

- (void)show:(BOOL)fresh {
    [self.panel setFrame:[self area] display:YES];
    [self.panel orderFrontRegardless];
    [self.panel makeKeyWindow];
    [self.panel makeFirstResponder:self.web];
    [self watch:YES];
    [self call:@"notesShow" with:@(fresh)];
    [self checkPage];
}
// If the page gives no answer within three seconds, load it again with the notes as they were last saved.
- (void)checkPage {
    if (self.mending) return;
    __block BOOL answered = NO;
    [self.web evaluateJavaScript:@"typeof window.notesShow" completionHandler:^(id result, NSError *error) { answered = [result isEqual:@"function"]; }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if (answered || self.quitting) return;
        self.mending = YES; // once, not over and over
        [self loadPage];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 20 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ self.mending = NO; });
    });
}
- (void)hide {
    if (self.panel.recording) [self record:NO];
    [self call:@"notesCancel" with:@0];
    [self watch:NO];
    self.panel.ignoresMouseEvents = YES;
    [self.panel orderOut:nil];
    [self listenForBack];
}
// Taking the panel off the screen returns the keyboard to the app in front; it comes straight back without asking for it.
- (void)leave:(int)key {
    if (!self.panel.visible) return;
    self.held = key;
    [self.panel orderOut:nil];
    [self.panel orderFrontRegardless];
    [self released:0];
}
// Holding the key down must not switch straight back, so wait until it is let go (two seconds at most).
- (void)released:(int)times {
    if (self.held >= 0 && times < 66 && CGEventSourceKeyState(kCGEventSourceStateHIDSystemState, (CGKeyCode)self.held)) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 30 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ [self released:times + 1]; });
        return;
    }
    self.held = -1;
    [self listenForBack];
}
- (void)comeBack {
    if (!self.panel.visible) return;
    [self.panel orderFrontRegardless];
    [self.panel makeKeyWindow];
    [self.panel makeFirstResponder:self.web];
    [self call:@"notesBack" with:@0];
}
- (void)keyboardMoved:(NSNotification *)note { dispatch_async(dispatch_get_main_queue(), ^{ [self listenForBack]; }); }
// Only taken from other apps while the notes are on screen and the keyboard is somewhere else.
- (void)listenForBack {
    if (!self.panel.visible || self.panel.isKeyWindow) return [self stopListening];
    if (self.held >= 0 || backKeys[0] || backKeys[1]) return;
    for (NSUInteger i = 0; i < MIN(self.backs.count, (NSUInteger)2); i++) {
        EventHotKeyID ident = {'PNot', 2 + (UInt32)i};
        if (RegisterEventHotKey([self.backs[i][@"vk"] unsignedIntValue], [self.backs[i][@"mods"] unsignedIntValue], ident, GetApplicationEventTarget(), 0, &backKeys[i]) != noErr) backKeys[i] = NULL;
    }
}
- (void)stopListening {
    for (int i = 0; i < 2; i++) if (backKeys[i]) {
        UnregisterEventHotKey(backKeys[i]);
        backKeys[i] = NULL;
    }
}
// Notes that are on a screen or desktop nobody can see are brought here instead of hidden.
- (BOOL)inSight {
    if (!self.panel.visible || !self.panel.onActiveSpace) return NO;
    for (NSScreen *screen in NSScreen.screens) if (NSIntersectsRect(screen.frame, self.panel.frame)) return YES;
    return NO;
}
- (void)toggle { if ([self inSight]) [self hide]; else [self show:NO]; }
- (void)newNote { [self show:YES]; }
- (void)customize { [self show:NO]; [self call:@"notesKeys" with:@0]; }
- (void)gather { [self show:NO]; [self call:@"notesGather" with:@0]; }

- (BOOL)useGlobal:(NSDictionary *)wanted {
    EventHotKeyRef fresh = NULL;
    EventHotKeyID ident = {'PNot', 1};
    EventHotKeyRef old = hotKey;
    if ([wanted[@"combo"] isEqual:self.global[@"combo"]] && old) return YES;
    if (RegisterEventHotKey([wanted[@"vk"] unsignedIntValue], [wanted[@"mods"] unsignedIntValue], ident, GetApplicationEventTarget(), 0, &fresh) != noErr) return NO;
    if (old) UnregisterEventHotKey(old);
    hotKey = fresh;
    self.global = wanted;
    [NSUserDefaults.standardUserDefaults setObject:wanted forKey:@"global"];
    return YES;
}
// While a new shortcut is being pressed, the current one must not hide the notes.
- (void)record:(BOOL)on {
    self.panel.recording = on;
    if (on && hotKey) {
        UnregisterEventHotKey(hotKey);
        hotKey = NULL;
    } else if (!on && !hotKey && self.global) [self useGlobal:self.global];
}

- (NSMenuItem *)add:(NSString *)title action:(SEL)action to:(NSMenu *)menu {
    NSMenuItem *entry = [menu addItemWithTitle:title action:action keyEquivalent:@""];
    entry.target = self;
    return entry;
}
- (void)buildMenu {
    NSMenu *menu = [NSMenu new];
    [self add:[@"Show or hide notes  " stringByAppendingString:self.global[@"label"] ?: @""] action:@selector(toggle) to:menu];
    [self add:@"New note" action:@selector(newNote) to:menu];
    [self add:@"Bring all notes together" action:@selector(gather) to:menu];
    [menu addItem:NSMenuItem.separatorItem];
    [self add:@"Customize shortcuts…" action:@selector(customize) to:menu];
    [menu addItem:NSMenuItem.separatorItem];
    [self add:@"Restart Sticky Notes" action:@selector(restart) to:menu];
    [self add:@"Quit Sticky Notes" action:@selector(quit) to:menu];
    self.item.menu = menu;
}
- (void)restart { // a helper waits until this one is gone, then opens the app again
    if (self.quitting) return;
    NSTask *task = [NSTask new];
    task.executableURL = [NSURL fileURLWithPath:@"/bin/sh"];
    task.arguments = @[@"-c", @"while kill -0 \"$1\" 2>/dev/null; do sleep 0.2; done; open \"$2\"", @"sh",
        [NSString stringWithFormat:@"%d", NSProcessInfo.processInfo.processIdentifier], NSBundle.mainBundle.bundlePath];
    if ([task launchAndReturnError:nil]) [self quit]; else [self tell:@"The app could not restart. Quit it and open it again."];
}
- (void)quit { // let the page hand over the last words typed
    if (self.quitting) return;
    self.quitting = YES;
    [self.web evaluateJavaScript:@"window.notesFlush&&notesFlush();0" completionHandler:^(id result, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{ [NSApp terminate:nil]; });
    }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [NSApp terminate:nil]; });
}
@end

int main(void) {
    @autoreleasepool {
        static AppDelegate *delegate;
        NSApplication *app = NSApplication.sharedApplication;
        delegate = [AppDelegate new];
        app.delegate = delegate;
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        [app run];
    }
    return 0;
}
END_OF_PART
cat > "$NEW/icon.txt" <<'END_OF_PART'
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
GnAdK/BCQgKTB1oNJM/mYaUb5MbaOlrdzOljSQuIWrySlHwGPXHl5NosxTx9dGhGb/jKytRP0tLf
fmysV75roke/cCLevf/0XZf1E7fbrls/dJse/pwlvfitE/3VRyb60n+NtTf/lSb6HGbGb6V//ssj
nfJ+v2h57Uj394uWG91vpB+/tXTD+0514h+O9Kw/mfoFxEh8px0vTMppjnPE8SRvfbT+eZ3hTvCj
k/I2obYasUrs+G5LrawvNKdFzBjXtmvsxoja8BZfu7Qmz8gLuX/4nOJ/zfvdZ67qN+63oqvdelW3
f/iqnvSSqf7sPdIXvyKtrDi5tN3q8J1a/2X9TfVVriT9xI+O9LPXGulaVxvpqlcZ6cpXGOkyfg+7
/bvwj9ncwy/QL31J35YecR4SgxzMjkKMGi4mEI7hY/itoTVGGdZIG7put7xU/jGgDZNLgm+H4h1V
0DwqbKHj9gf6B7Pa3XtWXOGrIopAWzzQGuNB0tjnoUfB2s5pQTaFJYm+XMCB1vgolgdkkDnQW8SP
SXo7evSkSqNHMs8RucZ825YcJBdkHjDTKE+/j8RK7l5/B/+xz470/DdMdOffX9LVb7fNH71v033+
cElPfdVEb3n3RJ/457HOOpcmFB4ZxpPbV7420ns+Kr3kbSM94jnSrR4y0k/eTrruXaQ7Pkp69PO7
X5t7z99P9eX/4VOD5tjj/PmcLEQHuG2ixHmB7IpfQNxu8hbXj7GOTDB6iLwZlJDEFjqODd/GP//6
iX9e9ZP5qp73hlU99JkrfoJf0c/caUU/cZtV3emRK3rKK6b68/dP/SLOdcfGumfgOH/OfM2rjnSz
G4z1QH8N9QcPXtJLn7Csd75wmz78hu368l/t0Fffd5w++67j9JE3Hqe/eeUOveP5O3TaS4/T+/70
OP3DW47T5045Xl9+9/HOO15/9fIdetkTt+vk+y7rDjeZ6JpX/fY8dF/JLzwe7Bfv6x7cXNAXUFxc
fczEVkfztQ5ETTjdjjS8IUTbyKjF3H5SXgDwrh/pmA2fgW/PVTQ816Gqvjn1Lf0i4M5dB3ovABYs
hQusDfV5rMQJILGF6KCHM/0Oy46H4knfSltjWgd6JQMOPQZkcSfinaPYSlIB5RNK5c5hniHeak5T
4Xv3SR/+9EjPfcM43tlf9TbbdedHL+v5b5roY58da+++kkjNUWpnniN93O+Q3/LukZ7+mlF8SnCj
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
5PgYfAjRimVpoRWGSslNPRPhWPIWU49zA1nPKHTcA09xp5cUtc3ElUsR871SbJHiYlCgHXINUMWT
g/SfX1vR3/3jfr3ltL167p/4o92nXaA7P3yXbvmAnfr1e5+nX7zrefrp252rn7zF2brKDTu7xi3O
1XV/8zz90t3O1W/89nm6lXPv+NBduuejd+n+TzpfD33a+fr951yoP/zjC/WsV+3W8/70Ij3t5Rfq
8S+8UL/3zAv0wD84X/f+/fN1p4ft9DznxTzXv8u5uo7nudrNzvE8Z+nHb3qWrn3bs3X9u5yjG93z
HOedq7s+/Dw95Mnn66kvvUCvfOtu/fn79uij/7RX//7VA9p1Pg/6Pk6OnePUVAqUN3TMrjaJ/TS3
o5q2oi880PNyzsN3Roumkht5iPOdKG9RX9BQB3oldqgxdKMNZqDBCJt7KOYNx66RGGuTN9D8zHNW
dOrf7tbjX7BTN/E7+2vc7HTd45Hn6CVvvEAf/8w+J27NcckTOF4by+e8g30r4U6eIZ20mX2WrYcZ
i34mce7BECS4Wq7e5hjxsDbkG1BDRg66kevSEGnrYU0gaWPbtm0ULwAyc3Xq7/xtnm50Mf0iIAdN
+z6iHZZ2OL0AmH4nztBo1F01+/dNe58Z+DabYr1V9FfllF4Gny5ZcmAm19zq2oAP2VqG4s5Cjrxl
s+SWGEmHEK1vWUM7YnOImEngkJFjo7aGkxtDa9E+5zKOhyC8IIBFL+u+QaBqcO/eVX35qyv6wMf3
6Q2n7tUzX3GhTnrKBbrtg3fpenfgifZs/crdd+rujzpfj/YT9gtfv8fv3vfpY/90QJ/70or+7b9W
9T+nr+qsc6e6YHd0/47t9uyRzjlv6o+ZfQz/varPfXFFf//p/fp/79urV77tIj31ZRfqd59yvu7i
FxG/ds9zdc1bnq0fv8mZ+qW7nqXbn3SOHvDEnXriC3fpj994od7+7ov8znav/tXfUZ/tTxn8QFWO
w+ctvBbxbXHeHUxszmtc+U7p0A4xbge7nea6/iCGtgiJYRnHT+trzMdEqQcvyWhlLfv3r+q/vu4X
eB/fE9/bP/1lO/XAJ56jW5x4pv7vLU739/dn6KQnn6fXv+tCn5v9/pi39NjicOUrLKu7H/hkxLkx
apFpbSNljW3slfPMTRHt41pxk8QQzSs2LamFJuJvaCSnLUrux5Ovh4t6DevLS7M/CTyc1agH94VB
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
AAAAAElFTkSuQmCC
END_OF_PART
echo "Building Sticky Notes..."
xcrun clang -fobjc-arc -O2 -mmacosx-version-min=13.0 -framework Cocoa -framework WebKit -framework Carbon -o "$NEW/MacOS/StickyNotes" "$NEW/main.m"
make_icon() {
  local set="$TMP/icon.iconset"; mkdir "$set" && base64 --decode < "$NEW/icon.txt" > "$TMP/icon.png" || return 1
  for n in 16 32 128 256; do
    sips -z $n $n "$TMP/icon.png" --out "$set/icon_${n}x${n}.png" >/dev/null || return 1
    sips -z $((n*2)) $((n*2)) "$TMP/icon.png" --out "$set/icon_${n}x${n}@2x.png" >/dev/null || return 1
  done
  iconutil -c icns -o "$NEW/Resources/icon.icns" "$set"
}
make_icon || echo "(The app icon could not be made. The app still works.)"
rm "$NEW/main.m" "$NEW/icon.txt"
codesign --force --sign - "$TMP/Sticky Notes.app"
for name in PaperNotes StickyNotes; do if pkill -x "$name"; then sleep 1; fi; done
mkdir -p "$HOME/Applications"
rm -rf "$APP"
mv "$TMP/Sticky Notes.app" "$APP"
if [ -e "$OLD" ] && ours "$OLD"; then rm -rf "$OLD"; fi
touch "$APP"
open "$APP"
echo "Done. Sticky Notes is running: press Command+Shift+0 in any app."
