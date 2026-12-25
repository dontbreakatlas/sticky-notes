"""Packs the app files and writes the Windows and Linux installers."""
import base64,io,pathlib,struct,tarfile,zipfile
H=pathlib.Path(__file__).parent;M=H.parent/'mac'
V='45.8.2' # Electron, with the checksums published on its GitHub release
SHA={'win32-x64':'995589212d0daceb6e37e828dcc565765c343aba9bf2b7acbc4f912c8b1be3b3','win32-arm64':'5d12016a128e277d8f765daccd6102ceae349f526b6f77879fb7b75fe8a55e94',
'linux-x64':'fac4e412c83c71d4fe78c098aba46486db84e76e7511bce28dfe914ee2c737a3','linux-arm64':'95495383472fad0dd0ad369db46ec53b59ec74b47ce44efc3f67011b8b31eecc'}
png=(H/'icon-256.png').read_bytes()
ico=struct.pack('<HHH',0,1,1)+struct.pack('<BBBBHHII',0,0,0,0,1,32,len(png),22)+png
files={n:(H/n).read_bytes() for n in ['package.json','main.js','preload.js']}|{'notes.html':(M/'notes.html').read_bytes(),'icon.png':png,'icon.ico':ico}
z=io.BytesIO()
with zipfile.ZipFile(z,'w',zipfile.ZIP_DEFLATED) as f:
    for n,b in files.items():f.writestr(n,b)
t=io.BytesIO()
with tarfile.open(fileobj=t,mode='w:gz') as f:
    for n,b in files.items():
        i=tarfile.TarInfo(n);i.size=len(b);f.addfile(i,io.BytesIO(b))
ps=(H/'install.ps1').read_text();sh=(H/'install.sh').read_text()
for k,v in {'@V@':V,**{f'@{a}@':s for a,s in SHA.items()}}.items():ps=ps.replace(k,v);sh=sh.replace(k,v)
ps=ps.replace('@DATA@',base64.encodebytes(z.getvalue()).decode().strip());sh=sh.replace('@DATA@',base64.encodebytes(t.getvalue()).decode().strip())
assert ps.isascii() # old Windows PowerShell misreads anything else
(H.parent/'install-sticky-notes-windows.ps1').write_text(ps,newline='\r\n');(H.parent/'install-sticky-notes-linux.sh').write_text(sh)
