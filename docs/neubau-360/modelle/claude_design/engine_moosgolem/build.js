// node build.js <refImage>  <outHtml> [engineUrlForArtboard refUrl phasesUrl]
const fs = require('fs'), path = require('path'), D = __dirname;
const read = f => fs.readFileSync(path.join(D, f), 'utf8');
const [ref, outHtml, engineUrl, refUrl, ref2, ref3] = process.argv.slice(2); // refUrl, ref2, ref3: asset urls for the artboard
const review = fs.existsSync(path.join(D, 'review.js')) ? read('review.js') : '';
const engine = review + '\n' + read('model.js') + '\n' + read('view.js');
fs.writeFileSync(path.join(D, 'engine.js'), engine);
const board = read('board.html');
if (engineUrl) {
  // the engine travels inside the artboard's own logic block, so it runs even where uploaded scripts do not load
  fs.mkdirSync(path.join(D, 'root/project'), { recursive: true });
  const art = board.replace('<script src="__ENGINE__"></script>\n', '').replace(/(<script type="text\/x-dc" data-dc-script[^>]*>)/, (m) => m + '\n' + engine.replace(/<\/script/gi, '<\\/script'))
    .split('__REF__').join(refUrl).split('__REF2__').join(ref2).split('__REF3__').join(ref3);
  fs.writeFileSync(path.join(D, 'root/project/Main.dc.html'), art);
}
// Standalone page: the same template and logic, run by a very small stand-in for support.js
const tpl = board.split('<x-dc>')[1].split('</x-dc>')[0];
const style = tpl.match(/<style>([\s\S]*?)<\/style>/)[1];
const logic = board.match(/data-dc-script[^>]*>([\s\S]*?)<\/script>/)[1];
const shim = `
class DCLogic { constructor(){ this.props={}; this.state={}; } setState(s){ Object.assign(this.state,s); this.__render&&this.__render(); } }
function mount(C, tpl, host){
  const app=new C(); const get=(s,p)=>{p=p.trim(); if(p==='true')return true; if(p==='false')return false; return p.split('.').reduce((o,k)=>o==null?o:o[k],s);};
  const text=(str,s)=>str.replace(/\\{\\{([^}]*)\\}\\}/g,(_,p)=>{const v=get(s,p);return v==null?'':v;});
  function make(node,parent,ups){
    if(node.nodeType===3){const t=document.createTextNode('');parent.appendChild(t);const src=node.textContent;ups.push(s=>{const v=text(src,s);if(t.data!==v)t.data=v;});return;}
    if(node.nodeType!==1||node.nodeName==='HELMET')return;
    const tag=node.nodeName.toLowerCase();
    if(tag==='sc-for'||tag==='sc-if'){const box=document.createElement('div');box.style.display='contents';parent.appendChild(box);let kids=[],n=-1;
      const attr=tag==='sc-for'?'list':'value';const path=node.getAttribute(attr).replace(/[{}]/g,'');const as=node.getAttribute('as');
      ups.push(s=>{const v=get(s,path);const want=tag==='sc-for'?(v||[]).length:(v?1:0);
        if(want!==n){box.textContent='';kids=[];n=want;for(let i=0;i<want;i++){const u=[];for(const c of node.childNodes)make(c,box,u);kids.push(u);}}
        kids.forEach((u,i)=>{const sc=tag==='sc-for'?Object.assign(Object.create(s),{[as]:v[i],$index:i}):s;u.forEach(f=>f(sc));});});return;}
    const svg=node.namespaceURI==='http://www.w3.org/2000/svg';const el=svg?document.createElementNS(node.namespaceURI,node.localName):document.createElement(tag);
    const later=[];
    for(const a of node.attributes){const name=a.name,val=a.value,whole=val.match(/^\\{\\{([^}]*)\\}\\}$/);
      if(name.startsWith('on')){let scope;const ev=name==='onchange'?'input':name.slice(2);el.addEventListener(ev,e=>get(scope,whole[1])(e));ups.push(s=>{scope=s;});}
      else if(name==='ref'){let done=false;ups.push(s=>{if(!done){done=true;get(s,whole[1])(el);}});}
      else if(val.includes('{{')){const f=s=>{const v=whole?get(s,whole[1]):text(val,s);
          if(name==='value'){if(el.value!==String(v)&&document.activeElement!==el)el.value=v;}else if(name==='disabled')el.disabled=!!v;else if(el.getAttribute(name)!==String(v))el.setAttribute(name,v);};
        name==='value'?later.push(f):ups.push(f);}
      else el.setAttribute(name,val);}
    parent.appendChild(el);for(const c of node.childNodes)make(c,el,ups);ups.push(...later);
  }
  const ups=[];for(const c of tpl.content.childNodes)make(c,host,ups);
  app.__render=()=>{const v=app.renderVals();ups.forEach(f=>f(v));};app.__render();app.componentDidMount();
}`;
const data = f => 'data:image/jpeg;base64,' + fs.readFileSync(f).toString('base64');
const safe = s => s.replace(/<\/script/gi, '<\\/script');
const html = '<!doctype html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n<meta name="viewport" content="width=device-width,initial-scale=1">\n<title>MoosGolem showcase</title>\n<style>' + style + '</style>\n</head>\n<body>\n<div id="host"></div>\n<template id="tpl">' +
  tpl.replace(/<helmet>[\s\S]*?<\/helmet>/, '').split('__REF__').join(data(ref)).split('__REF2__').join(data(ref.replace('ref_01', 'ref_02'))).split('__REF3__').join(data(ref.replace('ref_01', 'ref_03'))) + '</template>\n<script>' + safe(engine) + '</script>\n<script>' + shim + '\n' + safe(logic) + '\nmount(Component, document.getElementById("tpl"), document.getElementById("host"));</script>\n</body>\n</html>\n';
fs.writeFileSync(outHtml, html);
console.log('standalone', html.length, 'bytes; engine', engine.length);
