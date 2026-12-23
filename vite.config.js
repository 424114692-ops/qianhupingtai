import fs from 'node:fs';
import path from 'node:path';
import {defineConfig} from 'vite';
import react from '@vitejs/plugin-react';
const BUILD_ID = Date.now().toString(36);
function buildStamp(){return {name:'qianhu-build-stamp',apply:'build',writeBundle(options){const dir=options.dir||'dist';
 fs.copyFileSync('subsystems/uav-gcs/index.html',path.join(dir,'uav-gcs.html'));
 try{fs.writeFileSync(path.join(dir,'build.json'),JSON.stringify({id:BUILD_ID,at:new Date().toISOString()}));}catch{}}};}
export default defineConfig({plugins:[react(),buildStamp()],worker:{format:'es'},define:{CESIUM_BASE_URL:JSON.stringify('/cesium/'),__BUILD_ID__:JSON.stringify(BUILD_ID)},server:{proxy:{'/ai-workbench':'http://127.0.0.1:3211','/sub':'http://127.0.0.1:3211','/api':'http://127.0.0.1:3211','/media':'http://127.0.0.1:3211'}},build:{chunkSizeWarningLimit:2200,rollupOptions:{input:{main:'index.html',yoloTest:'_yolo-test.html'},output:{manualChunks:{cesium:['cesium']}}}}});
