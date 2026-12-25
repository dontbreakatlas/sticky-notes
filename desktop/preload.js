const {contextBridge,ipcRenderer}=require('electron');
contextBridge.exposeInMainWorld('notesHost',{start:ipcRenderer.sendSync('start'),post:m=>ipcRenderer.send('n',m)});
