// node export.js <svg> <outpng> <size>
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch();const jobs=JSON.parse(process.argv[2]);
for(const [svg,out,size] of jobs){const p=await b.newPage({viewport:{width:size,height:size},deviceScaleFactor:1});
const s=fs.readFileSync(svg,'utf8').replace(/<svg /,`<svg style="width:${size}px;height:${size}px;display:block" `);
await p.setContent(`<html><body style="margin:0;background:transparent">${s}</body></html>`);await p.waitForTimeout(150);
await p.screenshot({path:out,omitBackground:true,clip:{x:0,y:0,width:size,height:size}});await p.close();}
await b.close();})();
