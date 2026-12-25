// Figma-Bibliothek "Schrottplatz-Arcade" v4 (Koerper einer async Funktion (figma, ids)). Gibt API zurueck.
// ids: Map Name -> Knoten-ID mit Bildfuellung (s_<symbol>, t_<textur>, scene_<name>)
await figma.loadFontAsync({family:'Fredoka One',style:'Regular'});
const hex=h=>({r:parseInt(h.slice(1,3),16)/255,g:parseInt(h.slice(3,5),16)/255,b:parseInt(h.slice(5,7),16)/255});
const NAVY=hex('#161233'), WHITE={r:1,g:1,b:1};
const H={}; for (const [k,id] of Object.entries(ids)) { const n = await figma.getNodeByIdAsync(id); const f = n && n.fills && n.fills[0]; if (f && f.type==='IMAGE') H[k]=f.imageHash; }
const FAM={
 gruen:['#8DF08F','#4FD85C','#27B03C','#17802A','#0F5C1E'], orange:['#FFD36B','#FFAE2B','#F28A0C','#C45F00','#7A3A00'],
 cyan:['#8BE6FF','#3CC4FF','#1E9BE8','#0F6BB8','#0A4680'], rot:['#FF9A9C','#FF5F63','#EE3A3E','#B8222A','#7A1219'],
 lila:['#E2A8FF','#C277FF','#A04CE8','#7A2CB8','#4F1A78'], gold:['#FFF09A','#FFD84A','#F5B50F','#C98A00','#7A5200'],
 stahl:['#F0F5FB','#CFDAE8','#A6B5C9','#7587A0','#46556B'], rosa:['#FFC6D1','#FF8CA3','#F06380','#C03A5E','#7A2038']};
const BRASS=['#FFF0A8','#F2CB5A','#D9A93B','#A97A18','#6B4A08'];
const solid=(c,a)=>({type:'SOLID',color:c,opacity:a===undefined?1:a});
const grad=(stops)=>({type:'GRADIENT_LINEAR',gradientTransform:[[0,1,0],[-1,0,1]],gradientStops:stops.map(([p,c,a])=>({position:p,color:{...hex(c),a:a===undefined?1:a}}))});
const img=(k,sc,op)=>({type:'IMAGE',imageHash:H[k],scaleMode:'TILE',scalingFactor:sc,opacity:op});
const rect=(p,name,x,y,w,h,r,fills)=>{const n=figma.createRectangle();n.name=name;n.resize(w,h);n.x=x;n.y=y;n.cornerRadius=r;n.fills=fills;p.appendChild(n);return n;};
const box=(p,name,x,y,w,h,r,fills)=>{const n=figma.createFrame();n.name=name;n.resize(w,h);n.x=x;n.y=y;n.cornerRadius=r;n.fills=fills;n.clipsContent=true;p.appendChild(n);return n;};
const free=(p,name,x,y,w,h)=>{const g=figma.createFrame();g.name=name;g.resize(w,h);g.x=x;g.y=y;g.fills=[];g.clipsContent=false;p.appendChild(g);return g;};
const icon=(p,name,x,y,s)=>{const n=figma.createRectangle();n.name='Symbol '+name;n.resize(s,s);n.x=x;n.y=y;n.fills=[{type:'IMAGE',imageHash:H['s_'+name],scaleMode:'FIT'}];p.appendChild(n);return n;};
const ds=(c,a,x,y,r,s)=>({type:'DROP_SHADOW',color:{...c,a:a},offset:{x:x,y:y},radius:r,spread:s||0,visible:true,blendMode:'NORMAL'});
const is=(c,a,x,y,r)=>({type:'INNER_SHADOW',color:{...c,a:a},offset:{x:x,y:y},radius:r,spread:0,visible:true,blendMode:'NORMAL'});
const label=(p,s,size,cx,cy,fam,opt)=>{opt=opt||{};const t=figma.createText();t.fontName={family:'Fredoka One',style:'Regular'};t.fontSize=size;t.characters=s;t.textAutoResize='WIDTH_AND_HEIGHT';t.name='Schrift '+s;
  const f=FAM[fam||'stahl']; t.fills=[grad([[0,'#FFFFFF'],[1,f[0]]])]; t.strokes=[{type:'SOLID',color:NAVY}]; t.strokeWeight=Math.max(3,Math.round(size*0.13)); t.strokeAlign='OUTSIDE';
  t.effects=[ds(NAVY,1,0,Math.max(2,Math.round(size*0.09)),0)];
  p.appendChild(t); t.x=(opt.left!==undefined?opt.left:cx-t.width/2); t.y=cy-t.height/2; return t;};
const dot=(p,x,y,s,txt)=>{const g=free(p,'Merkpunkt',x,y,s,s);const o=figma.createEllipse();o.resize(s,s);o.fills=[grad([[0,'#FF8A8C'],[1,'#E5383B']])];o.strokes=[solid(WHITE)];o.strokeWeight=2;o.strokeAlign='INSIDE';g.appendChild(o);o.effects=[ds(NAVY,1,0,2,0)];if(txt)label(g,txt,Math.round(s*.55),s/2,s/2,'rot');return g;};
const glow=(n,fam,r,a)=>{const f=FAM[fam];const e=[...(n.effects||[])];e.unshift(ds(hex(f[1]),a,0,0,r,2));n.effects=e;};
// Gummi (A)
const A={
 knopf(p,x,y,w,h,fam,txt,pill){const f=FAM[fam],r=pill?h/2:Math.min(16,h*.3);const g=free(p,'A Knopf '+txt,x-4,y-4,w+8,h+14);const ox=4,oy=4;
  rect(g,'Boden',ox-4,oy-4+6,w+8,h+8,r+4,[solid(hex(f[4]))]);
  const au=rect(g,'Aussenkontur',ox-4,oy-4,w+8,h+8,r+4,[solid(NAVY)]);au.effects=[ds(hex(f[1]),.5,0,2,14,1)];
  rect(g,'Hellkontur',ox-1.5,oy-1.5,w+3,h+3,r+1.5,[solid(hex(f[0]),.9)]);
  const ko=box(g,'Koerper',ox,oy,w,h,r,[grad([[0,f[0]],[.42,f[1]],[1,f[2]]])]);ko.effects=[is(hex(f[4]),.7,0,-5,6)];
  rect(ko,'Textur Schraffur',0,0,w,h,0,[img('t_schraffur',.5,.5)]);rect(ko,'Textur Punkte',0,0,w,h,0,[img('t_punkte',.45,.45)]);
  rect(ko,'Kantenlicht',r*.7,3,w-r*1.4,2.5,1.2,[solid(WHITE,.9)]);
  rect(ko,'Glanzbogen',7,6,w-14,h*.40,Math.max(4,r-5),[grad([[0,'#FFFFFF',.62],[1,'#FFFFFF',0]])]);
  if(txt)label(g,txt,Math.round(h*.46),ox+w/2,oy+h/2-1,fam);return g;},
 rund(p,x,y,d,fam,ic){const f=FAM[fam];const g=free(p,'A Rund '+ic,x-4,y-4,d+8,d+14);
  rect(g,'Boden',0,6,d+8,d+8,(d+8)/2,[solid(hex(f[4]))]);
  const au=rect(g,'Aussenkontur',0,0,d+8,d+8,(d+8)/2,[solid(NAVY)]);au.effects=[ds(hex(f[1]),.5,0,2,12,1)];
  rect(g,'Hellkontur',2.5,2.5,d+3,d+3,(d+3)/2,[solid(hex(f[0]),.9)]);
  const ko=box(g,'Koerper',4,4,d,d,d/2,[grad([[0,f[0]],[.45,f[1]],[1,f[2]]])]);ko.effects=[is(hex(f[4]),.7,0,-5,6)];
  rect(ko,'Textur',0,0,d,d,0,[img('t_punkte',.45,.45)]);
  rect(ko,'Glanzbogen',d*.14,d*.07,d*.72,d*.38,d*.2,[grad([[0,'#FFFFFF',.6],[1,'#FFFFFF',0]])]);
  if(ic)icon(g,ic,4+d*.14,4+d*.12,d*.72);return g;},
 kachel(p,x,y,s,fam,ic,txt){const g=A.knopf(p,x,y,s,s,fam,'',false);for(const c of g.findAll(n=>n.name.indexOf('Schrift')===0))c.remove();icon(g,ic,4+s*.1,4+s*.04,s*.8);if(txt)label(g,txt,14,4+s/2,4+s+2,fam);return g;},
 leiste(p,x,y,w,h,frac,fam,ic,txt){const f=FAM[fam];const g=free(p,'A Leiste',x-5,y-4,w+10,h+12);
  rect(g,'Boden',0,5,w+10,h+8,(h+8)/2,[solid(hex('#0A0820'))]);rect(g,'Aussenkontur',0,0,w+10,h+8,(h+8)/2,[solid(NAVY)]);
  const tr=box(g,'Rinne',4,4,w+2,h,h/2,[grad([[0,'#0F1638'],[1,'#27346E']])]);tr.effects=[is(NAVY,.9,0,3,4)];
  const fw=Math.max(h,(w-4)*frac);const fu=box(tr,'Fuellung',2,2,fw,h-4,(h-4)/2,[grad([[0,f[0]],[.5,f[1]],[1,f[3]]])]);
  rect(fu,'Textur',0,0,fw,h,0,[img('t_schraffur',.5,.5)]);rect(fu,'Glanz',4,2,fw-8,(h-4)*.38,(h-4)*.2,[grad([[0,'#FFFFFF',.6],[1,'#FFFFFF',0]])]);
  if(ic)icon(g,ic,-8,-9,h+20);if(txt)label(g,txt,Math.max(14,Math.round(h*.5)),5+w*.6,4+h/2-1,'stahl');return g;},
 pille(p,x,y,w,h,fam,ic,txt,size){const g=A.knopf(p,x,y,w,h,fam,'',true);icon(g,ic,6,-8,h+14);label(g,txt,size||Math.round(h*.56),4+w*.6,4+h/2-1,fam);return g;},
 plakette(p,x,y,w,h,fam,txt,ic,size){const f=FAM[fam];const g=free(p,'A Plakette '+txt,x-4,y-4,w+8,h+14);const r=Math.min(14,h*.3);
  rect(g,'Boden',0,6,w+8,h+8,r+4,[solid(hex(f[4]))]);const au=rect(g,'Aussenkontur',0,0,w+8,h+8,r+4,[solid(NAVY)]);au.effects=[ds(hex(f[1]),.35,0,2,12,0)];
  rect(g,'Hellkontur',2.5,2.5,w+3,h+3,r+1.5,[solid(hex(f[0]),.85)]);
  const ko=box(g,'Koerper',4,4,w,h,r,[grad([[0,f[1]],[1,f[3]]])]);ko.effects=[is(hex(f[4]),.6,0,-4,5)];
  rect(ko,'Textur',0,0,w,h,0,[img('t_punkte',.45,.45)]);rect(ko,'Glanz',6,4,w-12,h*.36,Math.max(3,r-4),[grad([[0,'#FFFFFF',.5],[1,'#FFFFFF',0]])]);
  if(ic)icon(g,ic,-6,-8,h+14);label(g,txt,size||Math.round(h*.46),4+(ic?h*.5:0)+w/2,4+h/2-1,fam);return g;}
};
// Glas (B)
const B={
 knopf(p,x,y,w,h,fam,txt,pill){const f=FAM[fam],r=pill?h/2:h*.42;const g=free(p,'B Knopf '+txt,x,y,w,h);
  const ko=box(g,'Glas',0,0,w,h,r,[grad([[0,f[1],.95],[.5,f[2],.92],[1,f[3],.96]])]);ko.strokes=[solid(hex(f[0]),.95)];ko.strokeWeight=2.5;ko.strokeAlign='INSIDE';
  ko.effects=[ds(hex(f[1]),.8,0,0,20,2),ds(NAVY,.75,0,4,0),is(WHITE,.55,0,3,5),is(hex(f[4]),.6,0,-6,8)];
  const fa=rect(ko,'Facette',w*.12,-h*.2,w*.22,h*1.5,0,[solid(WHITE,.16)]);fa.rotation=18;rect(ko,'Funken',0,0,w,h,0,[img('t_funken',.6,.9)]);
  rect(ko,'Glanzbogen',6,4,w-12,h*.38,Math.max(4,r-4),[grad([[0,'#FFFFFF',.55],[1,'#FFFFFF',0]])]);
  if(txt)label(g,txt,Math.round(h*.46),w/2,h/2-1,fam);return g;},
 rund(p,x,y,d,fam,ic){const f=FAM[fam];const g=free(p,'B Rund '+ic,x,y,d,d);
  const ko=box(g,'Blase',0,0,d,d,d/2,[{type:'GRADIENT_RADIAL',gradientTransform:[[.8,0,.1],[0,.8,.05]],gradientStops:[{position:0,color:{...hex(f[0]),a:.98}},{position:.55,color:{...hex(f[2]),a:.95}},{position:1,color:{...hex(f[3]),a:.98}}]}]);
  ko.strokes=[solid(hex(f[0]))];ko.strokeWeight=2.5;ko.strokeAlign='INSIDE';ko.effects=[ds(hex(f[1]),.8,0,0,20,2),ds(NAVY,.75,0,4,0),is(WHITE,.5,0,3,5)];
  rect(ko,'Funken',0,0,d,d,0,[img('t_funken',.6,.9)]);rect(ko,'Glanzbogen',d*.14,d*.06,d*.72,d*.36,d*.2,[grad([[0,'#FFFFFF',.6],[1,'#FFFFFF',0]])]);
  if(ic)icon(g,ic,d*.14,d*.12,d*.72);return g;},
 kachel(p,x,y,s,fam,ic,txt){const g=B.knopf(p,x,y,s,s,fam,'',false);icon(g,ic,s*.1,s*.04,s*.8);if(txt)label(g,txt,14,s/2,s+4,fam);return g;},
 leiste(p,x,y,w,h,frac,fam,ic,txt){const f=FAM[fam];const g=free(p,'B Leiste',x,y,w,h);
  const tr=box(g,'Rinne',0,0,w,h,h/2,[solid(hex('#0B1030'),.7)]);tr.strokes=[solid(hex(f[0]),.9)];tr.strokeWeight=2;tr.strokeAlign='INSIDE';
  tr.effects=[{type:'BACKGROUND_BLUR',radius:8,visible:true},is(NAVY,.9,0,3,4),ds(NAVY,.7,0,3,0)];
  const fw=Math.max(h,(w-4)*frac);const fu=box(tr,'Fuellung',2,2,fw,h-4,(h-4)/2,[grad([[0,f[0]],[.5,f[1]],[1,f[2]]])]);fu.effects=[ds(hex(f[1]),.9,0,0,10,0)];
  rect(fu,'Funken',0,0,fw,h,0,[img('t_funken',.5,.8)]);rect(fu,'Glanz',4,2,fw-8,(h-4)*.38,(h-4)*.2,[grad([[0,'#FFFFFF',.65],[1,'#FFFFFF',0]])]);
  if(ic)icon(g,ic,-10,-9,h+18);if(txt)label(g,txt,Math.max(14,Math.round(h*.5)),w*.62,h/2-1,'stahl');return g;},
 pille(p,x,y,w,h,fam,ic,txt,size){const g=B.knopf(p,x,y,w,h,fam,'',true);icon(g,ic,8,-8,h+14);label(g,txt,size||Math.round(h*.56),w*.62,h/2-1,fam);return g;},
 plakette(p,x,y,w,h,fam,txt,ic,size){const f=FAM[fam];const g=free(p,'B Plakette '+txt,x,y,w,h);const r=Math.min(14,h*.3);
  const ko=box(g,'Glas',0,0,w,h,r,[grad([[0,f[1],.9],[1,f[3],.92]])]);ko.strokes=[solid(hex(f[0]),.95)];ko.strokeWeight=2.5;ko.strokeAlign='INSIDE';
  ko.effects=[{type:'BACKGROUND_BLUR',radius:10,visible:true},ds(hex(f[1]),.6,0,0,16,1),ds(NAVY,.7,0,4,0),is(WHITE,.4,0,3,5)];
  const fa=rect(ko,'Facette',w*.55,-10,w*.12,h*1.6,0,[solid(WHITE,.12)]);fa.rotation=20;rect(ko,'Funken',0,0,w,h,0,[img('t_funken',.7,.7)]);
  if(ic)icon(g,ic,-8,-9,h+16);label(g,txt,size||Math.round(h*.46),(ic?h*.5:0)+w/2,h/2-1,fam);return g;}
};
// Metall (C)
const C={
 plakette(p,x,y,w,h,fam,txt,ic,size){const f=FAM[fam];const g=free(p,'C Plakette '+txt,x-6,y-6,w+12,h+18);const r=Math.min(14,h*.3);
  rect(g,'Boden',0,8,w+12,h+10,r+6,[solid(NAVY)]);
  const fr=box(g,'Messingrahmen',0,0,w+12,h+10,r+6,[grad([[0,BRASS[0]],[.45,BRASS[2]],[1,BRASS[4]]])]);fr.strokes=[solid(NAVY)];fr.strokeWeight=3;fr.strokeAlign='OUTSIDE';
  rect(fr,'Korn',0,0,w+12,h+10,0,[img('t_korn',.7,.6)]);
  const ko=box(g,'Platte',6,6,w,h-2,r,[grad([[0,f[0]],[.2,f[1]],[1,f[3]]])]);ko.strokes=[solid(NAVY)];ko.strokeWeight=2.5;ko.strokeAlign='OUTSIDE';ko.effects=[is(hex(f[4]),.6,0,-4,5)];
  rect(ko,'Welle',0,0,w,h,0,[img('t_welle',.5,.45)]);rect(ko,'Glanz',6,3,w-12,(h-2)*.34,Math.max(3,r-4),[grad([[0,'#FFFFFF',.45],[1,'#FFFFFF',0]])]);
  for(const [cx,cy] of [[6,6],[w+6,6],[6,h+4],[w+6,h+4]]){const n=figma.createEllipse();n.name='Niete';n.resize(7,7);n.x=cx-3.5;n.y=cy-3.5;n.fills=[grad([[0,'#FFFFFF'],[1,'#7587A0']])];n.strokes=[solid(NAVY)];n.strokeWeight=1.5;g.appendChild(n);}
  if(ic)icon(g,ic,-2,-4,h+12);label(g,txt,size||Math.round(h*.46),6+(ic?h*.5:0)+w/2,6+h/2-1,fam);return g;},
 rund(p,x,y,d,fam,ic){const g=A.rund(p,x,y,d,fam,ic);const ring=figma.createEllipse();ring.name='Messingring';ring.resize(d+16,d+16);ring.x=-4;ring.y=-4;ring.fills=[grad([[0,BRASS[0]],[.5,BRASS[2]],[1,BRASS[4]]])];ring.strokes=[solid(NAVY)];ring.strokeWeight=3;ring.strokeAlign='OUTSIDE';g.appendChild(ring);g.insertChild(0,ring);return g;},
 knopf(p,x,y,w,h,fam,txt,pill){const g=A.knopf(p,x,y,w,h,fam,txt,pill);const r=pill?h/2:Math.min(16,h*.3);const ring=rect(g,'Messingring',-2,-2,w+12,h+12,r+6,[grad([[0,BRASS[0]],[.5,BRASS[2]],[1,BRASS[4]]])]);ring.strokes=[solid(NAVY)];ring.strokeWeight=3;ring.strokeAlign='OUTSIDE';g.insertChild(0,ring);return g;}
};
return {hex,NAVY,WHITE,H,FAM,BRASS,solid,grad,img,rect,box,free,icon,ds,is,label,dot,glow,A,B,C};
