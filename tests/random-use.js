const {chromium}=require('playwright');
// Presses random keys and buttons and checks after every one that nothing is lost and the screen matches what is saved.
// Build first (python3 mac/build.py), then: node tests/random-use.js [seed] [runs] [steps]   (needs: npm install playwright)
const file=require('path').resolve(__dirname,'../mac/notes.html'),seed0=+process.argv[2]||1,runs=+process.argv[3]||6,steps=+process.argv[4]||200;
(async()=>{
 const b=await chromium.launch();const bad=new Map();let total=0;
 await Promise.all([0,1].map(async w=>{
 for(let r=w;r<runs;r+=2){
  const seed=seed0*1000+r;const pg=await b.newPage({viewport:{width:1300,height:800},reducedMotion:r%3?'reduce':'no-preference'});
  const note=(m,s)=>{const k=m.slice(0,900);if(!bad.has(k))bad.set(k,`seed ${seed} step ${s}`)};let step=0;
  pg.on('pageerror',e=>note('ERROR '+e.message+' '+(e.stack||'').split('\n').slice(1,3).join(' '),step));
  await pg.addInitScript(()=>{window.webkit={messageHandlers:{n:{postMessage:m=>{if(m.save)window.SAVED=m.save;if(m.hide)window.HID=1}}}};window.__start=['','x','768:Digit0']});
  await pg.setContent('<p>');await pg.goto('file://'+file);await pg.waitForTimeout(120);
  let a=seed*2654435761>>>0;const rnd=()=>{a|=0;a=a+0x6D2B79F5|0;let t=Math.imul(a^a>>>15,1|a);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296},pick=l=>l[Math.floor(rnd()*l.length)];
  const words=['milk ','eggs','* ','*','a','call bob ',' ','.','really long words here '];
  const log=[];
  for(step=0;step<steps;step++){
   const act=pick(['type','type','type','type','Enter','Backspace','Backspace','Delete','ArrowLeft','ArrowUp','Home','Shift+ArrowLeft','Shift+ArrowLeft','Shift+ArrowRight','Control+a','Shift+Enter','Shift+Enter','Shift+Backspace','Control+z','Control+z','Control+y','Shift+I','Shift+O','Shift+ArrowUp','Shift+ArrowDown','Shift+Alt+ArrowLeft','Control+Meta+ArrowLeft','Control+Meta+ArrowUp','Control+Meta+ArrowDown','Control+Meta+ArrowRight','Meta+Shift+Equal','Meta+Shift+Minus','Shift+Alt+ArrowRight','Meta+Shift+ArrowLeft','Meta+Shift+ArrowRight','Meta+Alt+ArrowLeft','Meta+Alt+ArrowRight','Meta+Alt+ArrowRight','tilt','tilt','Meta+Enter','word','word','click','dbl','drag','btn','title','size','undo8']);
   log.push(act);
   try{
   if(act==='type')await pg.keyboard.type(pick(words));
   else if(act==='undo8')for(let i=0;i<8;i++)await pg.keyboard.press(rnd()<.6?'Control+z':'Control+y');
   else if(act==='word'){await pg.evaluate(q=>{const t=[];document.querySelectorAll('.pad .ed').forEach(e=>{const w=document.createTreeWalker(e,4);let n;while(n=w.nextNode())if(n.data.trim().length>1)t.push(n)});if(!t.length)return;const n=t[Math.floor(q*t.length)];n.parentElement.closest('.ed').focus();getSelection().setBaseAndExtent(n,0,n,Math.max(1,Math.floor(n.length*q)))},rnd());await pg.keyboard.press(pick(['Shift+Enter','Shift+I','Shift+O','Backspace','x']))}
   else if(['click','dbl','drag','btn','title','size','tilt'].includes(act)){
     const sel={click:'.pad .ed div',dbl:'.pad .link,.pad .todo',drag:'.pad .strip,.pad .curl',btn:'.pad button',title:'.pad .title',size:'.pad .size',tilt:'.pad .ed'}[act];
     const p=await pg.evaluate(([s,q])=>{const l=[...document.querySelectorAll(s)].filter(e=>!e.closest('.copy')&&e.offsetParent);if(!l.length)return null;const r=l[Math.floor(q*l.length)].getBoundingClientRect();const x=r.left+Math.min(r.width/2,20),y=r.top+r.height/2;return document.elementFromPoint(x,y)?.closest('.pad,#toast,#keys')?[x,y]:null},[sel,rnd()]);
     if(p){log.push(act+'@'+await pg.evaluate(([x,y])=>{const e=document.elementFromPoint(x,y);return e?e.tagName+'.'+e.className+'#'+e.id:'none'},p));if(act==='drag'||act==='size'||act==='tilt'){if(act==='tilt')await pg.keyboard.down('Meta');await pg.mouse.move(...p);await pg.mouse.down();await pg.mouse.move(p[0]+rnd()*500-250,p[1]+rnd()*300-150,{steps:3});await pg.mouse.up();if(act==='tilt')await pg.keyboard.up('Meta')}else await pg.mouse.click(...p,{clickCount:act==='dbl'?2:1})}
   }else await pg.keyboard.press(act);
   }catch(e){note('DRIVER '+e.message.split('\n')[0],step);break}
   const v=await pg.evaluate(()=>{
     window.notesFlush();const out=[];if(!window.SAVED)return out;const s=JSON.parse(window.SAVED),seen={};
     for(const p of s.pads){if(!p.ids.length)out.push('empty pad');if(!(p.i>=0&&p.i<p.ids.length))out.push('bad index');if(!(p.x>=0&&p.x<=1&&p.y>=0&&p.y<=1))out.push('bad place '+p.x+' '+p.y);
       for(const i of p.ids){if(!s.notes[i])out.push('pad holds a missing note');if(seen[i])out.push('note shown twice');seen[i]=1;if(s.notes[i]?.away)out.push('shown but marked hidden')}}
     const linked=new Set(Object.values(s.notes).flatMap(n=>n.lines.flatMap(l=>(l.k||[]).map(k=>k[2]))));
     for(const i in s.notes){if(!seen[i]&&!s.notes[i].away)out.push('note lost: in no pile and not hidden');if(s.notes[i].away&&!linked.has(i))out.push('hidden note without a word')}
     const els=[...document.querySelectorAll('.pad')].filter(e=>e.style.pointerEvents!=='none');if(els.length!==s.pads.length)out.push('pads on screen '+(els.length-s.pads.length>0?'more':'fewer')+' than saved');
     for(const p of s.pads){const e=els.find(e=>e.dataset.id===p.id);if(!e){out.push('pad not drawn');continue}
       const n=s.notes[p.ids[p.i]],ed=e.querySelector('.sheet>.ed'),t=[...ed.children].map(d=>d.textContent),w=n.lines.length?n.lines.map(l=>l.t):[''];
       if([...ed.childNodes].some(c=>c.nodeName!=='DIV'))out.push('stray node in text');
       if(JSON.stringify(t)!==JSON.stringify(w))out.push('text on screen differs from saved');
       [...ed.children].forEach((d,k)=>{const l=n.lines[k];if(!l)return;const L=[...d.querySelectorAll('.link')].map(x=>x.dataset.n).join(),D=(l.k||[]).map(x=>x[2]).join();if(L!==D)out.push('links differ');
         const st=[...d.querySelectorAll('s')].map(x=>x.textContent).join(''),sd=(l.s||[]).map(([a,b])=>l.t.slice(a,b)).join('');if(st!==sd)out.push('struck text differs '+d.outerHTML.replace(/data-n="\w+"/g,'')+' DATA '+JSON.stringify(l.s)+l.t);
         if(/^\s*\*/.test(l.t)!==!!d.querySelector('.todo'))out.push('dot missing or extra');if(!!l.f!==d.classList.contains('dim'))out.push('fade differs');
         for(const [a,b] of [...(l.s||[]),...(l.k||[])])if(!(a>=0&&b>a&&b<=l.t.length))out.push('range outside the text')});
     }
     if(s.pads.length&&!document.activeElement?.closest?.('.pad'))out.push('nothing has the keyboard');
     return [...new Set(out)]});
   total++;
   if(v.length){for(const m of v)note(m+'  after '+log.slice(-3).join(' > '),step);if(v.some(m=>!m.startsWith('nothing')))break}
  }
  await pg.close();
 }}));
 console.log('actions',total,'problems',bad.size);for(const [k,v] of bad)console.log('-',k,'|',v);await b.close();
})();
