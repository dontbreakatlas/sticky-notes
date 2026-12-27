// Sticky Notes for Windows and Linux: the same notes page as the Mac app, in a see-through window over everything.
const {app,BrowserWindow,Tray,Menu,globalShortcut,ipcMain,nativeImage,screen,session,powerMonitor}=require('electron');
const fs=require('fs'),path=require('path');
app.setName('Sticky Notes');
if(process.env.STICKY_NOTES_DATA)app.setPath('userData',process.env.STICKY_NOTES_DATA);
if(process.platform==='win32')app.setAppUserModelId('local.sticky-notes');
if(process.platform==='linux'){app.commandLine.appendSwitch('ozone-platform','x11');app.commandLine.appendSwitch('enable-transparent-visuals')}
app.commandLine.appendSwitch('disable-component-update');
app.commandLine.appendSwitch('host-resolver-rules','MAP * ~NOTFOUND'); // the app never needs the internet, so its engine cannot reach it
if(!app.requestSingleInstanceLock())app.exit(0);

const dir=app.getPath('userData'),file=path.join(dir,'notes.json'),prefs=path.join(dir,'settings.json');
const read=f=>{try{return fs.readFileSync(f,'utf8')}catch{return''}};
const write=(f,text)=>{fs.mkdirSync(dir,{recursive:true});fs.writeFileSync(f+'.new',text);fs.renameSync(f+'.new',f)};
const USUAL={mods:4608,label:'Ctrl+Shift+9',combo:'4608:Digit9'};
let win,tray,saved=read(file),rects=[],pressed=false,through=null,live=null,wanted=USUAL,ready=false,quitting=false,notice='',backs=[],backLive=[],timer=null;
const usable=text=>{try{const v=JSON.parse(text);return Array.isArray(v.pads)&&!!v.notes&&typeof v.notes==='object'}catch{return false}};
{
  const backup=path.join(dir,'notes-backup.json');
  try{
    if(usable(saved))write(backup,saved); // the notes as they were at this start
    else if(fs.existsSync(file)){ // damaged: put it aside, never write over it, and go back to the last good copy
      fs.renameSync(file,path.join(dir,`notes-damaged-${Date.now()}.json`));
      saved=usable(read(backup))?read(backup):'';
      notice=saved?'Your notes file was damaged, so the last backup was opened':'Your notes file was damaged. It was kept, and a new one was started';
    }
  }catch(e){console.error(e)}
}
try{const g=JSON.parse(read(prefs)).global;if(g&&g.combo)wanted=g}catch{}

const js=(name,...args)=>{if(ready)win.webContents.executeJavaScript(`window.${name}&&${name}(${args.map(a=>JSON.stringify(a)).join()});0`).catch(console.error)};

/* ---- the show/hide shortcut */
const KEY={Enter:'Return',ArrowLeft:'Left',ArrowRight:'Right',ArrowUp:'Up',ArrowDown:'Down',Equal:'=',Minus:'-',BracketLeft:'[',BracketRight:']',Quote:"'",Semicolon:';',Backslash:'\\',Comma:',',Slash:'/',Period:'.',Backquote:'`'};
function accelerator(combo){
  const [m,k]=combo.split(':');
  return [m&4096&&'Control',m&2048&&'Alt',m&512&&'Shift',m&256&&'Super',KEY[k]||k.replace(/^(Key|Digit)/,'')].filter(Boolean).join('+');
}
function useGlobal(g){
  if(live&&live.combo===g.combo)return true;
  let ok=false;try{ok=globalShortcut.register(accelerator(g.combo),toggle)}catch(e){console.error(e)}
  if(!ok)return false;
  if(live)globalShortcut.unregister(accelerator(live.combo));
  live=wanted=g;
  try{write(prefs,JSON.stringify({global:g}))}catch(e){console.error(e)}
  return true;
}
let recording=false,mending=false,under='';
function record(on){ // while a new shortcut is being pressed, the current one must not hide the notes
  recording=on;
  if(on&&live){globalShortcut.unregister(accelerator(live.combo));live=null}
  else if(!on&&!live)useGlobal(wanted);
}

function listenAgain(){ // the shortcut can get lost while the computer sleeps or is locked
  if(live){globalShortcut.unregister(accelerator(live.combo));live=null}
  checkKeys();
}
function checkKeys(){if(!live&&!recording&&useGlobal(wanted))menu()}

/* ---- typing in the app behind while the notes stay on screen, and coming back */
function listenForBack(){ // only taken from other apps while the notes show and the keyboard is somewhere else
  const want=win&&win.isVisible()&&!win.isFocused()?backs.map(accelerator):[];
  if(want.join()===backLive.join())return;
  for(const k of backLive)globalShortcut.unregister(k);
  backLive=want.filter(k=>{try{return globalShortcut.register(k,comeBack)}catch(e){console.error(e);return false}});
}
function leave(){
  if(!win.isVisible())return;
  if(process.platform==='win32')win.blur(); // hands the keyboard to the next window
  else{win.hide();win.showInactive();win.setAlwaysOnTop(true,'screen-saver')}
  listenForBack();
}
function comeBack(){if(!win.isVisible())return;win.focus();win.webContents.focus();js('notesBack')}

/* ---- window */
const area=()=>screen.getDisplayNearestPoint(screen.getCursorScreenPoint()).workArea;
function show(fresh=false){
  if(!ready)return;
  win.setBounds(area());win.show();win.setAlwaysOnTop(true,'screen-saver');win.moveTop();win.focus();win.webContents.focus();
  watch(true);js('notesShow',fresh);checkPage();
}
async function checkPage(){ // no answer within three seconds: load the page again with the notes as they were last saved
  if(mending)return;
  const ok=await Promise.race([win.webContents.executeJavaScript('typeof window.notesShow').then(t=>t==='function',()=>false),new Promise(r=>setTimeout(r,3000,false))]);
  if(ok||quitting||mending)return;
  mending=true;setTimeout(()=>{mending=false},20000);ready=false;record(false);
  try{process.kill(win.webContents.getOSProcessId(),'SIGKILL')}catch(e){console.error(e);win.webContents.forcefullyCrashRenderer()} // render-process-gone loads it again
}
function hide(){record(false);js('notesCancel');watch(false);pass(true);win.hide();listenForBack()}
function toggle(){if(win.isVisible())hide();else show()}
function pass(on){if(through===on)return;through=on;if(on)win.setIgnoreMouseEvents(true);else win.setIgnoreMouseEvents(false)}
function watch(on){clearInterval(timer);timer=on?setInterval(track,16):null}
function track(){ // the window covers the screen; let clicks through everywhere except on a note
  if(!ready||!win.isVisible()||pressed)return;
  const c=screen.getCursorScreenPoint(),b=win.getBounds(),x=c.x-b.x,y=c.y-b.y;
  const now=rects.map(r=>+(x>=r[0]&&x<r[2]&&y>=r[1]&&y<r[3])).join('');
  pass(!now.includes('1'));
  if(now!==under){under=now;js('notesAt',now.includes('1')&&[x,y])} // a note shows its buttons while the mouse is on it
}

ipcMain.on('start',e=>{e.returnValue=[saved,live?live.label:'',live?live.combo:'']});
ipcMain.on('n',(e,m)=>{
  if(!m||typeof m!=='object')return;
  if(m.rects)rects=m.rects;
  if('down' in m){pressed=!!m.down;if(pressed&&!win.isFocused()){win.focus();win.webContents.focus()}} // coming back from another app: take the keyboard too
  if(m.hide)hide();
  if(m.leave)leave();
  if(Array.isArray(m.backs)){backs=m.backs.map(b=>b.combo);listenForBack()}
  if('recording' in m)record(!!m.recording);
  if(m.global){const ok=useGlobal(m.global);menu();js('notesGlobal',[ok,m.global.combo])}
  if(typeof m.save==='string'){
    saved=m.save;
    try{write(file,saved)}catch(err){js('notesTell','Your notes could not be saved: '+err.message)}
  }
});

function menu(){
  tray.setToolTip('Sticky Notes'+(live?'  '+live.label:''));
  tray.setContextMenu(Menu.buildFromTemplate([
    {label:'Show or hide notes'+(live?'  '+live.label:''),click:toggle},
    {label:'New note',click:()=>show(true)},
    {label:'Bring all notes together',click:()=>{show();js('notesGather')}},
    {type:'separator'},
    {label:'Customize shortcuts…',click:()=>{show();js('notesKeys')}},
    {type:'separator'},
    {label:'Restart Sticky Notes',click:()=>{if(!quitting){app.relaunch();quit()}}},
    {label:'Quit Sticky Notes',click:quit}]));
}
async function quit(){ // let the page hand over the last words typed
  if(quitting)return;quitting=true;
  const end=()=>{watch(false);win.removeAllListeners();app.exit(0)}; // nothing may look at the window once it is gone
  setTimeout(end,2000);
  try{await win.webContents.executeJavaScript('window.notesFlush&&notesFlush();new Promise(r=>setTimeout(r,80))')}catch{}
  end();
}

app.on('second-instance',()=>show());
app.on('window-all-closed',()=>{});
app.on('will-quit',()=>globalShortcut.unregisterAll());
app.whenReady().then(()=>{
  Menu.setApplicationMenu(null);
  session.defaultSession.setSpellCheckerEnabled(false); // or it fetches word lists
  const icon=nativeImage.createFromPath(path.join(__dirname,'icon.png'));
  useGlobal(wanted)||useGlobal(USUAL);
  tray=new Tray(icon.resize({width:process.platform==='win32'?16:22,quality:'best'}));tray.on('click',toggle);menu();
  win=new BrowserWindow({...area(),show:false,frame:false,transparent:true,backgroundColor:'#00000000',hasShadow:false,resizable:false,movable:false,minimizable:false,maximizable:false,fullscreenable:false,skipTaskbar:true,alwaysOnTop:true,title:'Sticky Notes',icon,
    webPreferences:{preload:path.join(__dirname,'preload.js'),contextIsolation:true,sandbox:true,nodeIntegration:false,backgroundThrottling:false,spellcheck:false}});
  win.setAlwaysOnTop(true,'screen-saver');
  if(process.platform==='linux')win.setVisibleOnAllWorkspaces(true);
  pass(true);
  win.on('focus',listenForBack);win.on('blur',listenForBack);
  win.on('close',e=>{if(!quitting){e.preventDefault();hide()}});
  win.webContents.on('will-navigate',e=>e.preventDefault());
  win.webContents.setWindowOpenHandler(()=>({action:'deny'}));
  win.webContents.on('did-finish-load',()=>{ready=true;pressed=false;show();if(!live)js('notesTell','No shortcut could be set. Use the icon near the clock.');if(notice)js('notesTell',notice);notice=''});
  win.webContents.on('render-process-gone',()=>{ready=false;setTimeout(()=>win.reload(),500)});
  for(const e of ['resume','unlock-screen'])powerMonitor.on(e,listenAgain);
  for(const e of ['display-removed','display-metrics-changed'])screen.on(e,()=>{if(win.isVisible())win.setBounds(screen.getDisplayMatching(win.getBounds()).workArea)});
  setInterval(checkKeys,30000);
  win.loadFile('notes.html');
});
