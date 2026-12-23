import {spawn} from 'node:child_process';
import {mkdirSync,openSync,closeSync,readFileSync,appendFileSync,existsSync} from 'node:fs';
import {join} from 'node:path';
import {setTimeout as wait} from 'node:timers/promises';
import {detectAdapter,edgeArgs} from './scripts/edge-graphics.mjs';
process.chdir(import.meta.dirname);
const integrated=process.argv.includes('--integrated');
const base='http://127.0.0.1:3211';
const dir='output/launcher';
mkdirSync(dir,{recursive:true});
const note=text=>{
  console.log(text);
  appendFileSync(dir+'/启动日志.txt',new Date().toISOString()+' '+text+'\n');
};
async function get(path){
  const res=await fetch(base+path,{signal:AbortSignal.timeout(5000)});
  if(!res.ok)throw Error('3211 返回 HTTP '+res.status);
  return res.json();
}
async function health(){
  try{return await get('/api/health')}
  catch(e){if(e.cause?.code==='ECONNREFUSED')return null;throw e}
}
try{
  const edge=['ProgramFiles(x86)','ProgramFiles','LOCALAPPDATA'].map(k=>join(process.env[k]||'','Microsoft/Edge/Application/msedge.exe')).find(existsSync);
  if(!edge)throw Error('未安装 Edge');
  const adapter=integrated?detectAdapter(note):null;
  const expected=JSON.parse(readFileSync('dist/build.json','utf8').replace(/^\uFEFF/,''));
  note('检查千湖护童总台 3211…');
  let info=await health();
  const reuse=!!info;
  if(!info){
    const log=dir+'/server-'+Date.now()+'.log';
    note('总台未运行，正在启动。服务日志 '+log);
    const fd=openSync(log,'a');
    const child=spawn(process.execPath,[join(process.cwd(),'scripts/ensure-subsystems.mjs'),'--start-hub'],{
      detached:true,windowsHide:true,stdio:['ignore',fd,fd],env:{...process.env,HOST:'127.0.0.1',PORT:'3211',RIVER_NO_BROWSER:'1'}
    });
    closeSync(fd);
    let failure;
    child.on('error',e=>{failure=e});
    child.unref();
    for(let n=0;n<90&&!info;n++){
      await wait(500);
      info=await health();
      if(failure)throw failure;
      if(!info&&child.exitCode!==null)break;
    }
    if(!info)throw Error('启动失败，请查看 '+log);
  }else note('复用已运行的总台。');
  if(!info.ok||info.project!=='qianhu-shouwang')throw Error('3211 被其他程序占用，未中止原程序。');
  const build=await get('/build.json');
  if(!build.id||build.id!==expected.id)throw Error('3211 运行版本与本目录不一致。');
  const {ensureSubsystems}=await import('./scripts/ensure-subsystems.mjs');
  const services=reuse?ensureSubsystems(base,note):null;
  note('总台就绪 '+build.id+' '+base);
  const args=edgeArgs(base,integrated,await adapter);
  if(process.argv.includes('--fullscreen')){
    args.pop(); // replace --app with Edge fullscreen kiosk
    args[0]+='-Fullscreen';
    args.push('--kiosk',base,'--edge-kiosk-type=fullscreen');
  }
  const browser=spawn(edge,args,{detached:true,stdio:'ignore'});
  await new Promise((resolve,reject)=>{browser.once('spawn',resolve);browser.once('error',reject)});
  browser.unref();
  note(integrated?'已调用轻薄本独立 Edge 窗口。':'已调用显卡加速窗口。');
  await services;
}catch(e){
  note('启动失败：'+e.message+'。请查看 '+join(process.cwd(),dir));
  process.exitCode=1;
}
