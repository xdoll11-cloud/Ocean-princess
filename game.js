'use strict';
/* ============================================================
   SOLSTICE — Les Cinq Profondeurs
   Prototype de la PARTIE 1 : LES PROFONDEURS (sous terre)
   Zelda-like top-down · combat tour par tour · récit chaîné
   ============================================================ */

/* ---------------- utils ---------------- */
const $ = id => document.getElementById(id);
const clamp=(v,a,b)=>Math.max(a,Math.min(b,v));
const rand=(a,b)=>a+Math.random()*(b-a);
const pick=arr=>arr[Math.floor(Math.random()*arr.length)];
const wait=ms=>new Promise(r=>setTimeout(r,ms));

/* ---------------- audio ---------------- */
let AC=null;
function sfx(kind){
  try{
    if(!AC) AC=new (window.AudioContext||window.webkitAudioContext)();
    if(AC.state==='suspended') AC.resume();
    const t=AC.currentTime;
    const tone=(f0,f1,dur,type,vol)=>{
      const o=AC.createOscillator(),g=AC.createGain();
      o.type=type; o.frequency.setValueAtTime(f0,t); o.frequency.exponentialRampToValueAtTime(Math.max(f1,1),t+dur);
      g.gain.setValueAtTime(vol,t); g.gain.exponentialRampToValueAtTime(0.0001,t+dur);
      o.connect(g); g.connect(AC.destination); o.start(t); o.stop(t+dur);
    };
    if(kind==='hit') tone(220,70,.14,'square',.16);
    else if(kind==='crit') tone(400,90,.2,'sawtooth',.2);
    else if(kind==='heal'){tone(520,780,.16,'sine',.14);tone(660,990,.2,'sine',.1);}
    else if(kind==='coin'){tone(880,880,.07,'square',.12);tone(1175,1175,.1,'square',.1);}
    else if(kind==='select') tone(660,660,.05,'square',.07);
    else if(kind==='open') tone(300,600,.12,'triangle',.12);
    else if(kind==='boom'){tone(120,40,.4,'sawtooth',.24);tone(80,30,.5,'square',.18);}
    else if(kind==='light') {tone(700,1400,.3,'sine',.12);}
    else if(kind==='boss') {tone(90,45,.9,'sawtooth',.22);}
    else if(kind==='lose') tone(300,60,.5,'sawtooth',.16);
  }catch(e){}
}

/* ---------------- données : compagnons ---------------- */
const COMP = {
  brak:{id:'brak', name:'Brak', race:'Taupe contremaître', emoji:'⛏️', hp:62, atk:11,
    skill:{name:'Éboulement', cd:4, aoe:1.15, type:'aoe', desc:'Dégâts ×1,15 sur TOUS les ennemis — casse aussi les murs fissurés'},
    passive:'Cassee les murs fissurés (appuyer E devant).',
    lines:['Mon marteau. BRAISE-MARTEAU. Quelqu’un l’a traîné dans l’alcôve du nord, derrière le mur fissuré.',
           'Rapporte-le et je viens. Pas pour te remercier. Pour râler en spectacle.',
           '… D’accord. D’ACCORD. Tu es pas complètement inutile. On y va.']},
  pix:{id:'pix', name:'Pix', race:'Champignonne lumineuse', emoji:'🍄', hp:44, atk:7,
    skill:{name:'Sporlumière', cd:2, heal:20, buff:true, type:'healbuff', desc:'Soigne un allié de 20 PV + +30% d’ATK au tour suivant'},
    passive:'Élargit la lumière de la lanterne et ouvre les portes d’ombre.',
    lines:['Pouf ! Oh. Oh ! Une personne ! Avec une lanterne ! Avec des BRASES !',
           'Tout le monde dort ici. Moi je dors pas. Je brille. C’est différent.',
           'Pouf. Je viens avec toi. La haut, il paraît qu’il y a du... ciel ? C’est quoi, un ciel ?']},
};
const HERO={name:'Luce', emoji:'🏮', post:'Creusoise', hp:60, atk:12,
  skill:{name:'Souffle de Braise', cd:3, mult:2.0, type:'dmg', desc:'Dégâts ×2,0 — fait revivre les lumières mortes'},
  passive:'La cicatrice orange ne se voit pas sous cet angle.'};

/* ---------------- données : ennemis ---------------- */
const FOES={
  rongelot:{key:'rongelot', name:'Rongelot', emoji:'🐀', hp:24, atk:6, xp:14},
  spore:{key:'spore', name:'Crache-Spore', emoji:'🟣', hp:30, atk:7, xp:18},
  mygale:{key:'mygale', name:'Mygale de Cristal', emoji:'🕷️', hp:38, atk:9, xp:26},
  gardien:{key:'gardien', name:'LE GARDIEN ÉTEINT', emoji:'🗿', hp:96, atk:11, xp:80, boss:true},
};

/* ---------------- état ---------------- */
let S=null, scene='title', keys={}, uiBusy=false, T=0;
function newState(){
  return {hero:{...HERO, maxHp:60, xp:0, level:1},
    crew:[], inv:{pain:2},
    flags:{}, opened:{}, walls:[],
    fins:0, part2:false};
}
function save(){try{localStorage.setItem('solstice_save',JSON.stringify(S));}catch(e){}}
function load(){try{const d=JSON.parse(localStorage.getItem('solstice_save'));if(d){S=d;return true;}}catch(e){}return false;}
const has=id=>S.crew.includes(id);

/* ---------------- carte (30 x 17) ---------------- */
const MW=30, MH=17, TILE=32;
// 0 sol · 1 mur · 2 champignon lumineux (marchable) · 3 cristal (solide)
// 4 zone noire (marchable) · 5 porte d'ombre (solide sans Pix) · 6 mur fissuré (solide, Brak)
// 7 ponton (marchable) · 9 fresque (solide) · 10 panneau (solide)
const MAP=[];
(function buildMap(){
  for(let y=0;y<MH;y++){ MAP[y]=[]; for(let x=0;x<MW;x++){
    MAP[y][x]=(x<2||x>MW-3||y<2||y>MH-3)?1:0;
  }}
  // village du Creux (ouest)
  [[4,3],[9,3],[3,8],[10,8],[3,12],[9,12]].forEach(p=>MAP[p[1]][p[0]]=1);
  [[5,5],[8,5],[6,10]].forEach(p=>MAP[p[1]][p[0]]=2);
  [[3,4],[10,11]].forEach(p=>MAP[p[1]][p[0]]=3);
  // couloir central
  [[13,3],[16,7],[12,7],[16,9]].forEach(p=>MAP[p[1]][p[0]]=1);
  [[13,6],[14,10]].forEach(p=>MAP[p[1]][p[0]]=2);
  // salle des fresques (nord-est) — entrées en colonnes 19 et 22
  for(let x=18;x<=27;x++){ MAP[2][x]=1; }
  MAP[2][19]=0; MAP[2][22]=0;
  for(let x=18;x<=27;x++){ MAP[6][x]= (x===19||x===22) ? 0:1; }
  [[20,3],[23,3],[26,3]].forEach(p=>MAP[p[1]][p[0]]=9);
  // alcôve du marteau : derrière le mur fissuré (15,2), accès depuis le couloir nord
  MAP[2][15]=6;
  MAP[3][14]=1; MAP[3][16]=1; MAP[4][15]=1;
  // bosquet noir (sud-centre)
  for(let y=8;y<=13;y++) for(let x=12;x<=18;x++) if(MAP[y][x]===0) MAP[y][x]=4;
  [[12,8],[18,13],[15,8]].forEach(p=>MAP[p[1]][p[0]]=2);
  // porte d'ombre vers les docks (19,11) — colonne 19 étanche ailleurs
  MAP[11][19]=5;
  for(let y=8;y<=13;y++) if(y!==11) MAP[y][19]=1;
  // zone des docks (est)
  for(let x=20;x<=27;x++){ if(x===19) continue; MAP[13][x]= (x>=22&&x<=26)?7:1; }
  for(let y=8;y<=12;y++) for(let x=20;x<=27;x++) if(MAP[y][x]!==5) MAP[y][x]=(MAP[y][x]===4)?4:0;
  MAP[8][20]=1; MAP[8][27]=1; MAP[12][20]=1; MAP[12][27]=1;
  MAP[9][24]=1; MAP[10][24]=1; // quai central
  [[21,9],[26,10]].forEach(p=>MAP[p[1]][p[0]]=3);
  MAP[10][22]=7; MAP[10][23]=7; MAP[11][22]=7; MAP[11][23]=7; MAP[11][24]=7; MAP[11][25]=7; MAP[10][25]=7;
})();
const TILE_SOLID = t => (t===1||t===3||t===5||t===6||t===9||t===10);
function tileAt(x,y){ return (x<0||y<0||x>=MW||y>=MH)?1:MAP[y][x]; }
function solid(x,y){
  const t=tileAt(x,y);
  if(t===5) return !has('pix');          // porte d'ombre
  if(t===6) return !S.walls.includes(x+','+y); // mur fissuré
  return TILE_SOLID(t);
}

/* ---------------- entités ---------------- */
let ENTS=[];
function spawnEntities(){
  ENTS=[];
  ENTS.push({kind:'npc',id:'fenn',name:'Ancien Fenn',x:6*32+16,y:9*32+16,emoji:'🧙'});
  ENTS.push({kind:'npc',id:'brak',name:'Brak',x:7*32+16,y:6*32+16,emoji:'⛏️'});
  ENTS.push({kind:'npc',id:'pix',name:'Pix',x:15*32+16,y:11*32+16,emoji:'🍄'});
  ENTS.push({kind:'sign',id:'s1',name:'Panneau',x:5*32+16,y:11*32+16,
    txt:'ICI ON NE CREUSE PAS.\nSIGNÉ : CEUX QUI ONT CRÉUSÉ TROP VITE.'});
  ENTS.push({kind:'sign',id:'s2',name:'Panneau',x:23*32+16,y:3*32+16,
    txt:'SALLE DES FRESQUES.\nMERCI DE NE PAS RÉVEILLER LES GRAVURES.'});
  ENTS.push({kind:'mural',id:'m1',name:'Fresque I — Les Deux Étoiles',x:20*32+16,y:3*32+16});
  ENTS.push({kind:'mural',id:'m2',name:'Fresque II — Le Bateau-Lanterne',x:23*32+16,y:4*32+16});
  ENTS.push({kind:'mural',id:'m3',name:'Fresque III — La Princesse de l’Eau',x:26*32+16,y:3*32+16});
  ENTS.push({kind:'autel',id:'autel',name:'Autel de Flamme',x:4*32+16,y:10*32+16});
  if(!S.opened.hammer) ENTS.push({kind:'chest',id:'hammer',name:'Coffre scellé',x:15*32+16,y:3*32+16,loot:'hammer'});
  if(!S.opened.c1) ENTS.push({kind:'chest',id:'c1',name:'Coffre',x:9*32+16,y:4*32+16,loot:'pain'});
  if(!S.opened.c2) ENTS.push({kind:'chest',id:'c2',name:'Coffre',x:26*32+16,y:11*32+16,loot:'pain2'});
  ENTS.push({kind:'sub',id:'plongeon',name:'Le Plongeon',x:23*32+16,y:11*32+16});
  const foes=[
    ['rongelot',8,4],['rongelot',13,5],['spore',16,12],['spore',14,9],
    ['mygale',13,11],['mygale',17,12],['rongelot',25,4],
  ];
  foes.forEach((f,i)=>{ if(!S.flags['foe'+i]) ENTS.push({kind:'foe',key:f[0],idx:i,x:f[1]*32+16,y:f[2]*32+16,homeX:f[1]*32+16,homeY:f[2]*32+16,wanderT:rand(0,1200)}); });
  if(!S.flags.boss) ENTS.push({kind:'boss',key:'gardien',x:23*32+16,y:8*32+16});
}

/* ============================================================
   RENDU
   ============================================================ */
const cv=$('game'), ctx=cv.getContext('2d');
const THEME={floor:'#2a2137', floor2:'#251d31', wall:'#171226', wallTop:'#3a2f52',
  mush:'#6fe3a8', crystal:'#f28c5a', dark:'#120e1c', door:'#8f6fe8', crack:'#4a3a66',
  dock:'#5a4630', mural:'#c9a86a'};

function drawWorld(){
  for(let y=0;y<MH;y++) for(let x=0;x<MW;x++){
    const t=tileAt(x,y), px=x*TILE, py=y*TILE;
    let c = (x+y)%2? THEME.floor : THEME.floor2;
    if(t===4) c=THEME.dark;
    if(t===7) c=THEME.dock;
    ctx.fillStyle=c; ctx.fillRect(px,py,TILE,TILE);
    if(t===1){ ctx.fillStyle=THEME.wallTop; ctx.fillRect(px,py,TILE,6); ctx.fillStyle=THEME.wall; ctx.fillRect(px,py+6,TILE,TILE-6); }
    if(t===2){ ctx.fillStyle=THEME.mush+'33'; ctx.beginPath(); ctx.arc(px+16,py+16,12+Math.sin(T*0.003+x)*2,0,7); ctx.fill();
      ctx.fillStyle=THEME.mush; ctx.beginPath(); ctx.arc(px+16,py+12,6,Math.PI,0); ctx.fill(); ctx.fillStyle='#c9f5dd'; ctx.fillRect(px+14,py+12,4,8); }
    if(t===3){ ctx.fillStyle=THEME.crystal; ctx.beginPath(); ctx.moveTo(px+16,py+6); ctx.lineTo(px+24,py+26); ctx.lineTo(px+8,py+26); ctx.closePath(); ctx.fill(); }
    if(t===6){ ctx.fillStyle=THEME.crack; ctx.fillRect(px,py,TILE,TILE);
      ctx.strokeStyle=THEME.wallTop; ctx.beginPath(); ctx.moveTo(px+6,py+4); ctx.lineTo(px+16,py+16); ctx.lineTo(px+10,py+28); ctx.moveTo(px+16,py+16); ctx.lineTo(px+26,py+10); ctx.stroke(); }
    if(t===5){ const open=has('pix'); ctx.fillStyle=open?THEME.door+'44':THEME.door; ctx.fillRect(px+6,py,20,TILE);
      if(!open && Math.sin(T*0.004)>0){ ctx.fillStyle='#fff5'; ctx.fillRect(px+8,py+10,16,3); } }
    if(t===9){ ctx.fillStyle=THEME.mural; ctx.fillRect(px+4,py+4,24,24); ctx.fillStyle='#2a2137'; ctx.fillRect(px+8,py+8,16,16); ctx.fillStyle=THEME.mural; ctx.fillRect(px+12,py+12,8,8); }
    if(t===10){ ctx.fillStyle='#4a3a2c'; ctx.fillRect(px+10,py+8,12,20); }
  }
  // entités
  ENTS.forEach(e=>{
    const bob=Math.sin(T*0.004+e.x)*2;
    if(e.kind==='chest'){ ctx.fillStyle='#c9973b'; ctx.fillRect(e.x-11,e.y-9,22,16); ctx.fillStyle='#8a6a2a'; ctx.fillRect(e.x-11,e.y-13,22,6); }
    else if(e.kind==='autel'){ ctx.fillStyle='#3a2f52'; ctx.fillRect(e.x-10,e.y-4,20,10);
      const f=Math.sin(T*0.01)*2; ctx.fillStyle='#f2b63c'; ctx.beginPath(); ctx.ellipse(e.x,e.y-12+bob,5,8+f,0,0,7); ctx.fill(); ctx.fillStyle='#f28c5a'; ctx.beginPath(); ctx.ellipse(e.x,e.y-9,3,5,0,0,7); ctx.fill(); }
    else if(e.kind==='sub'){ ctx.fillStyle='#8f6f3a'; ctx.beginPath(); ctx.ellipse(e.x,e.y+6,30,14,0,0,7); ctx.fill();
      ctx.fillStyle='#c9a86a'; ctx.beginPath(); ctx.ellipse(e.x,e.y-4,18,10,0,0,7); ctx.fill();
      ctx.fillStyle='#6fe3a8'; ctx.fillRect(e.x+8,e.y-8,8,6); ctx.fillStyle='#3a2f52'; ctx.fillRect(e.x-4,e.y-18,8,10); }
    else if(e.kind==='foe'){ ctx.font='22px serif'; ctx.textAlign='center'; ctx.fillText(FOES[e.key].emoji,e.x,e.y+bob); }
    else if(e.kind==='boss'){ ctx.font='34px serif'; ctx.textAlign='center';
      ctx.fillStyle='#00000066'; ctx.beginPath(); ctx.ellipse(e.x,e.y+12,16,5,0,0,7); ctx.fill();
      ctx.fillText(FOES[e.key].emoji,e.x,e.y+bob);
      const lit=Math.sin(T*0.002)>0; ctx.fillStyle=lit?'#f2b63c':'#333'; ctx.fillRect(e.x-3,e.y+6,6,6); }
    else { ctx.font='22px serif'; ctx.textAlign='center'; ctx.fillText(e.emoji||'❓',e.x,e.y+bob); }
  });
  // héros + suiveurs (compagnons embarqués)
  const trail=[{x:S.hero.x,y:S.hero.y},...trailPos];
  drawHero(S.hero.x,S.hero.y);
  const companions=S.crew.map(id=>COMP[id]);
  companions.forEach((c,i)=>{ const p=trail[Math.min(trail.length-1,(i+1)*6)]; if(p) drawFollower(p.x,p.y,c.emoji); });
  // prompt
  if(promptTxt){ ctx.fillStyle='#f2b63c'; ctx.font='bold 13px Verdana'; ctx.textAlign='center'; ctx.fillText(promptTxt, S.hero.x, S.hero.y-38); }
  // obscurité + lanterne
  const g=ctx.createRadialGradient(S.hero.x,S.hero.y-6, 10, S.hero.x,S.hero.y-6, has('pix')?210:140);
  g.addColorStop(0,'rgba(4,6,12,0)'); g.addColorStop(0.75,'rgba(4,6,12,0.25)'); g.addColorStop(1,'rgba(4,6,12,0.9)');
  ctx.fillStyle=g; ctx.fillRect(0,0,960,544);
  // lueurs des champignons (traverse l'obscurité)
  ctx.globalCompositeOperation='lighter';
  for(let y=0;y<MH;y++) for(let x=0;x<MW;x++) if(tileAt(x,y)===2){
    const r=34+Math.sin(T*0.003+x*2)*4;
    const gg=ctx.createRadialGradient(x*TILE+16,y*TILE+12,2,x*TILE+16,y*TILE+12,r);
    gg.addColorStop(0,'#6fe3a822'); gg.addColorStop(1,'transparent');
    ctx.fillStyle=gg; ctx.fillRect(x*TILE-20,y*TILE-20,72,72);
  }
  ctx.globalCompositeOperation='source-over';
}
let trailPos=[];
function drawHero(x,y){
  const bob=Math.sin(T*0.01)*1.5;
  ctx.fillStyle='#00000044'; ctx.beginPath(); ctx.ellipse(x,y+9,9,4,0,0,7); ctx.fill();
  ctx.fillStyle='#c9a227'; ctx.fillRect(x-7,y-6+bob,14,15);
  ctx.fillStyle='#e8b98c'; ctx.beginPath(); ctx.arc(x,y-11+bob,6.5,0,7); ctx.fill();
  ctx.fillStyle='#f2ede2'; ctx.beginPath(); ctx.arc(x,y-14+bob,6.5,Math.PI,0); ctx.fill();
  ctx.fillStyle='#f28c33'; ctx.fillRect(x+3,y-11+bob,2,2);   // cicatrice orange (jamais commentée)
  ctx.fillStyle='#f2b63c'; ctx.fillRect(x+6,y-2+bob,5,7);    // lanterne
  ctx.fillStyle='#fff8'; ctx.fillRect(x+7,y-1+bob,3,4);
}
function drawFollower(x,y,emoji){ ctx.font='17px serif'; ctx.textAlign='center'; ctx.fillText(emoji,x,y); }
function drawPart2Teaser(){
  const g=ctx.createLinearGradient(0,0,0,544); g.addColorStop(0,'#03283e'); g.addColorStop(1,'#021019');
  ctx.fillStyle=g; ctx.fillRect(0,0,960,544);
  for(let i=0;i<40;i++){ const bx=(i*167+T*0.05)%980-10, by=560-((i*97+T*0.12)%620);
    ctx.strokeStyle='#7fd4ff55'; ctx.beginPath(); ctx.arc(bx,by,3+(i%3),0,7); ctx.stroke(); }
  const bob=Math.sin(T*0.003)*6;
  ctx.fillStyle='#8f6f3a'; ctx.beginPath(); ctx.ellipse(480,340+bob,70,26,0,0,7); ctx.fill();
  ctx.fillStyle='#c9a86a'; ctx.beginPath(); ctx.ellipse(480,320+bob,42,20,0,0,7); ctx.fill();
  ctx.fillStyle='#f2b63c'; ctx.beginPath(); ctx.arc(480,306+bob,10+Math.sin(T*0.005)*2,0,7); ctx.fill();
  ctx.fillStyle='#fff'; ctx.font='bold 22px Verdana'; ctx.textAlign='center';
  ctx.fillText('PARTIE 2 — L’ABÎME LUMINEUX', 480, 120);
  ctx.font='14px Verdana'; ctx.fillStyle='#9fc6e0';
  ctx.fillText('La lumière du Plongeon s’affaiblit à mesure que l’on remonte.', 480, 160);
  ctx.fillText('Quelque part sous ces eaux dort une princesse qui n’a jamais vu le soleil.', 480, 182);
  ctx.fillStyle='#5f88a8'; ctx.font='12px Verdana';
  ctx.fillText('— SUITE AU VERTICAL SLICE GODOT (voir docs/ROADMAP.md) —', 480, 480);
}

/* ============================================================
   DIALOGUES
   ============================================================ */
let dlgQ=[], dlgDone=null, dlgIdx=0;
function say(lines, who, done){ dlgQ=lines.map(t=>({who,t})); dlgIdx=0; dlgDone=done||null; $('dialog').classList.add('open'); showDlg(); }
function showDlg(){ const d=dlgQ[dlgIdx]; $('dialog-who').textContent=d.who; $('dialog-txt').textContent=d.t.replace(/\n/g,' · '); }
function advanceDlg(){ sfx('select'); dlgIdx++;
  if(dlgIdx>=dlgQ.length){ $('dialog').classList.remove('open'); const cb=dlgDone; dlgDone=null; if(cb)cb(); }
  else showDlg(); }
$('dialog-box').addEventListener('click',advanceDlg);

/* ============================================================
   COMBAT TOUR PAR TOUR
   ============================================================ */
let B=null;
function buildUnit(def,isFoe){
  return {name:def.name, emoji:def.emoji, post:def.race||'Ennemi',
    hp:def.hp, maxHp:def.hp, atk:def.atk, isFoe, def, skill:def.skill||null, skillCur:def.skill?99:0,
    buffTurns:0, xp:def.xp||0, boss:!!def.boss, enraged:false};
}
function heroUnit(){ const h=S.hero;
  return {name:h.name, emoji:h.emoji, post:'Creusoise', hp:h.hp, maxHp:h.maxHp, atk:h.atk,
    isFoe:false, hero:true, skill:HERO.skill, skillCur:0, buffTurns:0}; }
async function startBattle(foes){
  uiBusy=true;
  B={party:[heroUnit(),...S.crew.map(id=>buildUnit(COMP[id],false))],
     foes:foes.map(f=>buildUnit(FOES[f],true)), round:1, over:false, roundHits:{}};
  $('battle').classList.add('open');
  blog('— '+B.foes.map(f=>f.name).join(', ')+' —','sys');
  if(B.foes.some(f=>f.boss)) sfx('boss');
  renderBattle();
  await battleLoop();
}
function blog(t,cls){ const el=document.createElement('div'); el.className=cls||''; el.textContent=t; $('blog').appendChild(el); $('blog').scrollTop=1e6; }
const alive=l=>l.filter(u=>u.hp>0);
function teamBuff(){ return B.party.some(u=>!u.isFoe&&u.def===undefined)?1:1; }
function renderBattle(){
  const pz=$('party-zone'); pz.innerHTML='';
  B.party.forEach(u=>{ const d=document.createElement('div');
    d.className='card'+(u.hp<=0?' dead':'');
    d.innerHTML=`<div class="emo">${u.emoji}</div><div class="nm">${u.name}</div><div class="rl">${u.post}</div>
      <div class="bar"><i style="width:${100*u.hp/u.maxHp}%"></i></div>
      <div style="font-size:11px;color:#7288ad;margin-top:2px;">${Math.max(0,u.hp)} / ${u.maxHp} PV</div>`;
    pz.appendChild(d); });
  const fz=$('foe-zone'); fz.innerHTML='';
  B.foes.forEach(u=>{ const d=document.createElement('div');
    d.className='card foe'+(u.hp<=0?' dead':'')+(B.pickFoe?' pick':'');
    d.innerHTML=`<div class="emo">${u.emoji}</div><div class="nm">${u.name}</div><div class="rl">Ennemi</div>
      <div class="bar foe"><i style="width:${100*u.hp/u.maxHp}%"></i></div>
      <div style="font-size:11px;color:#7288ad;margin-top:2px;">${Math.max(0,u.hp)} / ${u.maxHp} PV</div>`;
    d.onclick=()=>{ if(B.pickFoe&&u.hp>0){ const r=B.pickFoe; B.pickFoe=null; r(u); } };
    fz.appendChild(d); });
  const ts=$('turnstrip'); ts.innerHTML='';
  const chips=[...alive(B.party).map(u=>'⚓ '+u.name), ...alive(B.foes).map(u=>'☠ '+u.name)];
  chips.forEach(t=>{ const c=document.createElement('span'); c.className='chip'; c.textContent=t; ts.appendChild(c); });
}
function actions(u){
  return new Promise(res=>{
    const z=$('bactions'); z.innerHTML='';
    const info=document.createElement('div'); info.className='info'; info.textContent='Tour de : '+u.name; z.appendChild(info);
    const mk=(l,cb,dis,title)=>{ const b=document.createElement('button'); b.className='btn'; b.textContent=l;
      b.disabled=!!dis; if(title)b.title=title;
      b.onclick=()=>{sfx('select'); z.innerHTML=''; cb();}; z.appendChild(b); };
    mk('⚔️ Attaquer',()=>res({a:'atk'}));
    mk('✨ '+u.skill.name,()=>res({a:'skill'}), u.skillCur<u.skill.cd, u.skill.desc);
    mk('🍞 Pain des Profondeurs ('+S.inv.pain+')',()=>res({a:'item'}), S.inv.pain<=0, 'Rend 25 PV');
    mk('🛡️ Défendre',()=>res({a:'def'}));
    mk('🏃 Fuir',()=>res({a:'flee'}), !!B.foes.some(f=>f.boss));
  });
}
function chooseFoe(){ return new Promise(res=>{ B.pickFoe=res; renderBattle(); blog('→ Choisissez une cible.','sys'); }); }
function chooseAlly(){ return new Promise(res=>{ const z=$('bactions'); z.innerHTML='';
  const i=document.createElement('div'); i.className='info'; i.textContent='Choisissez un allié :'; z.appendChild(i);
  B.party.filter(p=>p.hp>0).forEach(p=>{ const b=document.createElement('button'); b.className='btn';
    b.textContent=p.emoji+' '+p.name+' ('+p.hp+'/'+p.maxHp+')';
    b.onclick=()=>{sfx('select'); z.innerHTML=''; res(p);}; z.appendChild(b); }); }); }
const dmgCalc=b=>Math.max(1,Math.round(b*rand(0.85,1.15)));
async function hitFoe(attacker,foe,amount,label){
  foe.hp-=amount;
  blog(label+' → '+foe.name+' subit '+amount+' dégâts !','good');
  renderBattle(); flash(foe); sfx(amount>=30?'crit':'hit');
  if(foe.boss&&!foe.enraged&&foe.hp<foe.maxHp/2){
    foe.enraged=true; foe.atk+=4; foe.skill={name:'Poing de Cendre',cd:2,mult:1.6,type:'dmg'}; foe.skillCur=0;
    blog('🔥 La lanterne du Gardien s’embrase ! Il entre en frénésie (+4 ATK).','combo');
  }
  await wait(420);
  if(foe.hp<=0){ blog('☠️ '+foe.name+' est vaincu !','combo'); renderBattle(); await wait(300); }
}
function flash(u){ const idx=B[u.isFoe?'foes':'party'].indexOf(u);
  const card=$(u.isFoe?'foe-zone':'party-zone').children[idx];
  if(card){ card.classList.add('hurt'); setTimeout(()=>card.classList.remove('hurt'),360); } }

async function battleLoop(){
  while(!B.over){
    B.roundHits={};
    for(const u of [...B.party]){
      if(B.over||u.hp<=0) continue;
      renderBattle();
      let act=null;
      while(!act){ act=await actions(u);
        if(act.a==='skill'&&u.skillCur<u.skill.cd) act=null;
        if(act.a==='item'&&S.inv.pain<=0) act=null; }
      if(act.a==='flee'){
        if(Math.random()<0.65){ blog('Vous vous glissez dans un tunnel latéral…','sys'); await endBattle('flee'); return; }
        blog('La fuite échoue !','bad'); await wait(400); continue; }
      if(act.a==='def'){ u.guard=true; blog(u.name+' lève la garde (dégâts subis -50% ce tour).','sys'); await wait(350); continue; }
      if(act.a==='item'){ S.inv.pain--; u.hp=Math.min(u.maxHp,u.hp+25);
        blog('🍞 Pain des Profondeurs ! +25 PV pour '+u.name+'.','good'); sfx('heal'); renderBattle(); await wait(450); continue; }
      if(act.a==='atk'){ const foe=await chooseFoe();
        let d=dmgCalc(u.atk*(u.buffTurns>0?1.3:1));
        await hitFoe(u,foe,d,u.name+' attaque');
        (B.roundHits[foe.name]=B.roundHits[foe.name]||[]).push(u.atk); }
      if(act.a==='skill'){ const s=u.skill; u.skillCur=0;
        if(s.type==='healbuff'){ const ally=await chooseAlly();
          ally.hp=Math.min(ally.maxHp,ally.hp+s.heal); ally.buffTurns=2;
          blog('✨ '+s.name+' ! '+ally.name+' : +'+s.heal+' PV et enflammé (+30% ATK).','good'); sfx('heal'); renderBattle(); await wait(450); }
        else if(s.type==='aoe'){ blog('✨ '+s.name+' ! L’ensemble du couloir s’effondre sur les ennemis.','good');
          for(const f of alive(B.foes)){ if(f.hp>0){ await hitFoe(u,f,dmgCalc(u.atk*s.mult), '⛏️');
            (B.roundHits[f.name]=B.roundHits[f.name]||[]).push(u.atk); } } }
        else { const foe=await chooseFoe(); const d=dmgCalc(u.atk*s.mult);
          await hitFoe(u,foe,d,'✨ '+s.name);
          (B.roundHits[foe.name]=B.roundHits[foe.name]||[]).push(u.atk); } }
      u.skillCur=Math.min(u.skill.cd,u.skillCur+1);
      if(!alive(B.foes).length){ await endBattle('win'); return; }
    }
    for(const fname in B.roundHits){ if(B.roundHits[fname].length>=2){
      const foe=B.foes.find(f=>f.name===fname&&f.hp>0);
      if(foe){ const bonus=Math.round(0.4*B.roundHits[fname].reduce((a,b)=>a+b,0));
        await hitFoe(null,foe,bonus,'⚔️ ATTAQUE COMBINÉE !');
        if(!alive(B.foes).length){ await endBattle('win'); return; } } } }
    for(const f of [...B.foes]){
      if(B.over||f.hp<=0) continue;
      const target=pick(alive(B.party));
      if(!target){ await endBattle('lose'); return; }
      if(f.skill&&f.skillCur>=f.skill.cd){ f.skillCur=0;
        const d=dmgCalc(f.atk*f.skill.mult); target.hp-=d;
        blog('✨ '+f.name+' — '+f.skill.name+' ! '+target.name+' subit '+d+' dégâts !','bad'); }
      else { let d=dmgCalc(f.atk); const crit=Math.random()<0.1; if(crit)d=Math.round(d*1.5);
        if(target.guard) d=Math.round(d/2);
        target.hp-=d; blog(f.name+(crit?' CRITIQUE':'')+' frappe '+target.name+' : '+d+' dégâts !','bad'); }
      renderBattle(); flash(target); sfx('hit'); await wait(480);
      if(target.hp<=0){ blog('💀 '+target.name+' s’effondre…','bad'); renderBattle(); }
      if(!alive(B.party).length){ await endBattle('lose'); return; }
    }
    B.party.forEach(u=>{ u.guard=false; if(u.buffTurns>0)u.buffTurns--; });
    B.foes.forEach(f=>f.skillCur++);
    B.round++;
  }
}
async function endBattle(result){
  B.over=true;
  S.hero.hp=Math.max(1,B.party[0].hp);
  if(result==='win'){
    const xp=B.foes.reduce((a,f)=>a+f.xp,0);
    S.hero.xp+=xp;
    blog('🏆 Victoire ! +'+xp+' XP','combo');
    while(S.hero.xp>=S.hero.level*30){
      S.hero.xp-=S.hero.level*30; S.hero.level++; S.hero.atk+=2; S.hero.maxHp+=8; S.hero.hp=S.hero.maxHp;
      blog('⭐ Luce passe niveau '+S.hero.level+' ! (+2 ATK, +8 PV max)','combo'); }
    S.hero.hp=Math.min(S.hero.maxHp,S.hero.hp+Math.round(S.hero.maxHp*0.25));
    S.hero.hp=Math.max(S.hero.hp,Math.round(S.hero.maxHp*0.4));
    sfx('coin'); await wait(900);
    if(B.foes.some(f=>f.boss)){ S.flags.boss=true; await endOfPart1(); return; }
  } else if(result==='lose'){
    sfx('lose'); blog('💀 L’équipage s’évanouit… et se réveille à l’autel de flamme.','bad');
    S.hero.hp=Math.max(1,Math.round(S.hero.maxHp*0.5));
    S.hero.x=4*32+16; S.hero.y=10*32+48; await wait(1500);
  }
  $('battle').classList.remove('open'); $('bactions').innerHTML=''; $('blog').innerHTML='';
  uiBusy=false; save(); syncHUD();
}

/* ============================================================
   FIN DE PARTIE 1 → DÉBUT DE LA PARTIE 2 (chaînage)
   ============================================================ */
async function endOfPart1(){
  $('battle').classList.remove('open'); $('blog').innerHTML=''; $('bactions').innerHTML='';
  uiBusy=true; save();
  say(['… Le Gardien tombe à genoux. Dans sa poitrine éteinte, une voix — minuscule, fatiguée — murmure :',
       '« Elle dort encore… la Princesse de l’eau. »',
       'Brak : « … J’ai pas tout suivi, mais j’aime pas cette phrase. »',
       'Derrière le quai, sous les fresques : LE PLONGEON. Le bateau-lanterne des gravures. À l’identique.'],
      'Les Profondeurs');
  // on attend la fin du dialogue via polling léger
  const iv=setInterval(()=>{
    if(!$('dialog').classList.contains('open')){
      clearInterval(iv);
      S.fins=1; save(); syncHUD();
      openFin();
    }
  },300);
}
function openFin(){
  const f=$('fin-text');
  f.innerHTML='Luce rallume la lanterne du Plongeon de son Souffle de Braise.<br><br>'+
    'Le submersible s’enfonce dans les eaux noires du puits central —<br>'+
    'et <b>la Partie 2 s’ouvre sous l’eau, dans la même respiration</b>.<br><br>'+
    '🏆 Récompense débloquée : <b>Skin n°1 de Luce — « Braise »</b> (écran Récompenses).';
  const w=$('finwater');
  for(let i=0;i<14;i++){ const b=document.createElement('div'); b.className='bub';
    b.style.left=(4+Math.random()*92)+'%'; b.style.animationDuration=(4+Math.random()*5)+'s';
    b.style.animationDelay=(Math.random()*4)+'s'; w.appendChild(b); }
  $('fin').classList.add('open');
}
$('btn-part2').onclick=()=>{ sfx('light'); $('fin').classList.remove('open'); scene='part2'; save(); };

/* ============================================================
   RÉCOMPENSES
   ============================================================ */
const SKINS=['Braise','Lanterne d’Or','Marée','Fanal','Nuée','Cendré','Irradié','Éclipse','Allumeur','Solstice'];
function openRewards(){
  const tr=$('tiers');
  tr.innerHTML='<h3>Paliers d’achèvement</h3>'+
    '<div>Fins complétées : <b>'+S.fins+'</b></div>'+
    '<div>🏁 <b>1 fin</b> → +1 skin au choix '+(S.fins>=1?'— ✔ (Skin « Braise » débloqué)':'')+'</div>'+
    '<div>🥉 <b>3 fins</b> → Perso exclusif jouable : Brak Bras-de-Fer '+(S.fins>=3?'— ✔':'')+'</div>'+
    '<div>🥈 <b>5 fins</b> → Perso exclusif jouable : l’Amirale Vex '+(S.fins>=5?'— ✔':'')+'</div>'+
    '<div>🥇 <b>10 fins</b> → Perso exclusif jouable : le Comte Éclipse '+(S.fins>=10?'— ✔':'')+'</div>'+
    '<div>🌑 <b>15 fins</b> → Mode « Le Siècle Sans Soleil » (NG+) '+(S.fins>=15?'— ✔':'')+'</div>';
  const row=$('skinrow'); row.innerHTML='';
  SKINS.forEach((n,i)=>{
    const d=document.createElement('div');
    d.className='skin'+(i<S.fins?' unlocked':'');
    d.innerHTML='<div class="se">'+(i<S.fins?'🏮':'🔒')+'</div><div class="sn">n°'+(i+1)+' — '+n+'</div>';
    row.appendChild(d);
  });
  $('rewards').classList.add('open');
}
$('rewards-close').onclick=()=>$('rewards').classList.remove('open');

/* ============================================================
   INTERACTIONS
   ============================================================ */
let promptTxt=null;
function nearestEnt(){
  let best=null,bd=48;
  ENTS.forEach(e=>{ const d=Math.hypot(e.x-S.hero.x,e.y-S.hero.y); if(d<bd){bd=d;best=e;} });
  return best;
}
function interact(){
  if(uiBusy||!S) return;
  const e=nearestEnt();
  if(!e){ toast('Rien ici. (E près d’un personnage, d’un coffre, d’une fresque…)'); return; }
  if(e.kind==='npc'){
    if(e.id==='fenn'){
      if(!S.flags.fenn){ S.flags.fenn=true;
        say(['Les lanternes s’éteignent, Luce. Une à une. Bientôt, le Creux dormira — et personne ne se réveillera.',
             'Les Docks, au fond à l’est ? Fermés. La porte d’ombre ne s’ouvre que pour une lumière VIVE, et le chantier est bloqué par un mur fissuré.',
             'Il te faut du monde : Brak, le contremaître, au village. Et… je ne sais pas. Quelque chose qui brille.',
             'Et Luce ? Si tu vois des étincelles que les autres ne voient pas… ne les ignore pas. Jamais.'],'Ancien Fenn',()=>{save();});
      } else say(['Les Docks sont à l’est. Porte d’ombre : lumière vive. Mur fissuré : un contremaître. Le reste, c’est ton métier.','… Et si le Gardien bouge, ne regarde pas sa lanterne trop longtemps.'],'Ancien Fenn');
    }
    if(e.id==='brak'){
      if(has('brak')) say(['On va ou on râle ? Les deux ? Les deux.'],'Brak');
      else if(S.opened.hammer){ S.crew.push('brak'); S.flags.brak=true; sfx('light');
        say(['BRAISE-MARTEAU ! … Bien. Bien !','Tu es pas complètement inutile. On y va. Les murs fissurés, c’est MON affaire — appuie E devant, et dégage le passage.'],'Brak',()=>{syncHUD();save();});
      } else say(COMP.brak.lines,'Brak');
    }
    if(e.id==='pix'){
      if(has('pix')) say(['Pouf ! La haut, il y a du ciel. C’est comme un plafond… triste ?'],'Pix');
      else { S.crew.push('pix'); S.flags.pix=true; sfx('light');
        say(COMP.pix.lines,'Pix',()=>{syncHUD();save();}); }
    }
  }
  else if(e.kind==='sign'){ say([e.txt],'Panneau'); }
  else if(e.kind==='mural'){
    if(e.id==='m1') say(['Deux étoiles jumelles, gravées main dans la main. L’une est barrée d’un trait noir profond.','Sous la gravure, une lettre fatiguée : « NE PAS OUBLIER L’AUTRE. »'],'Fresque I');
    if(e.id==='m2') say(['Un bateau rond, avec une lanterne à l’avant, plonge vers des eaux noires.','Sous le bateau : « IL PLONGERA ENCORE. »','… Ce bateau ressemble beaucoup au Plongeon qui dort derrière vous.'],'Fresque II');
    if(e.id==='m3') say(['Une princesse dort au fond de l’eau. Autour d’elle, des poissons tiennent des lanternes… toutes éteintes.','Un murmure, impossible à situer : « Elle dort encore. »'],'Fresque III');
  }
  else if(e.kind==='autel'){ save(); sfx('light'); toast('🔥 La flamme enregistre votre descente. (Sauvegarde)'); }
  else if(e.kind==='chest'){
    e.gone=true; S.opened[e.id]=true; sfx('open');
    if(e.loot==='hammer'){ S.opened.hammer=true; say(['BRAISE-MARTEAU, le marteau de Brak. Il est lourd, tiède, et frappé d’un emblème… de soleil ? Personne ne le commente.'],'Coffre scellé',()=>{save();}); }
    if(e.loot==='pain'){ S.inv.pain++; say(['Un Pain des Profondeurs. Encore chaud. Étrange, il n’y a pas de fournaise ici.'],'Coffre',()=>{save();syncHUD();}); }
    if(e.loot==='pain2'){ S.inv.pain+=2; say(['Deux Pains des Profondeurs, et une note : « Pour ceux qui montent. »'],'Coffre',()=>{save();syncHUD();}); }
  }
  else if(e.kind==='sub'){
    if(!S.flags.boss){ say(['Le Plongeon attend. Sa lanterne est morte — et entre lui et vous, le Gardien Éteint surveille le quai.'],'Le Plongeon'); }
    else if(S.fins>=1){ say(['Le Plongeon est parti. La Partie 2 vous attend, quelque part sous l’eau.'],'Le Plongeon'); }
  }
  else if(e.kind==='boss'){
    if(S.crew.length<2){ say(['Le Gardien Éteint ne bouge pas. Sa lanterne de poitrine est morte.','(Il manque quelque chose à votre équipage : l’Ancien parlait d’un contremaître ET d’une lumière vive.)'],'Le Gardien Éteint'); return; }
    say(['Le Gardien Éteint se tourne vers vous. La pierre craque. Ça commence.'],'Le Gardien Éteint',()=>{ startBattle(['gardien']); });
  }
  // murs fissurés (Brak)
  const tx=Math.floor(S.hero.x/32), ty=Math.floor(S.hero.y/32);
  [[tx+1,ty],[tx-1,ty],[tx,ty+1],[tx,ty-1]].forEach(p=>{
    if(tileAt(p[0],p[1])===6 && !S.walls.includes(p[0]+','+p[1])){
      if(!has('brak')){ toast('Un mur fissuré. Il faudrait un contremaître et un gros marteau.'); }
      else { S.walls.push(p[0]+','+p[1]); sfx('boom'); toast('⛏️ ÉBOULEMENT ! Le mur cède. (E pour continuer)');
        say(['MOVEZ-VOUS. … Voilà. Du travail bien fait, ça fait du bruit.'],'Brak',()=>{save();}); }
    }
  });
}

/* ============================================================
   INPUT / BOUCLE
   ============================================================ */
addEventListener('keydown',e=>{
  const k=e.key.toLowerCase(); keys[k]=true;
  if(['arrowup','arrowdown','arrowleft','arrowright'].includes(k)) e.preventDefault();
  if(k==='e'){ if($('dialog').classList.contains('open')) advanceDlg(); else interact(); }
  if(k==='r'){ if($('rewards').classList.contains('open')) $('rewards').classList.remove('open'); else if(S) openRewards(); }
  if(k==='escape'){ ['rewards','fin'].forEach(id=>$(id).classList.remove('open')); }
});
addEventListener('keyup',e=>{ keys[e.key.toLowerCase()]=false; });
function axis(){ let dx=0,dy=0;
  if(keys['arrowleft']||keys['q']||keys['a'])dx--; if(keys['arrowright']||keys['d'])dx++;
  if(keys['arrowup']||keys['z']||keys['w'])dy--; if(keys['arrowdown']||keys['s'])dy++;
  return {dx,dy}; }
function tryMove(dx,dy){
  const nx=S.hero.x+dx, ny=S.hero.y+dy;
  if(!solid(Math.floor(nx/32),Math.floor(ny/32))){ S.hero.x=nx; S.hero.y=ny; }
}
let last=0;
function loop(ts){
  const dt=Math.min(50,ts-last); last=ts; T+=dt;
  ctx.clearRect(0,0,960,544);
  if(scene==='title'){ ctx.fillStyle='#070a14'; ctx.fillRect(0,0,960,544); }
  else if(scene==='part2'){ drawPart2Teaser(); }
  else if(S){
    if(!uiBusy && !$('dialog').classList.contains('open')){
      const {dx,dy}=axis(); const sp=0.16*dt;
      if(dx)tryMove(dx*sp,0); if(dy)tryMove(0,dy*sp);
      S.hero.x=clamp(S.hero.x,3*32+16,26*32+16); S.hero.y=clamp(S.hero.y,3*32+16,13*32+16);
      // traînée pour les suiveurs
      trailPos.push({x:S.hero.x,y:S.hero.y}); if(trailPos.length>24) trailPos.shift();
      // prompt
      const e=nearestEnt(); promptTxt=e? 'E — '+e.name : null;
      // rencontres
      for(const en of ENTS){
        if(en.kind==='foe' && Math.hypot(en.x-S.hero.x,en.y-S.hero.y)<28){
          en.gone=true; S.flags['foe'+en.idx]=true;
          startBattle([en.key]); break; }
      }
    } else promptTxt=null;
    ENTS=ENTS.filter(e=>!e.gone);
    drawWorld();
  }
  requestAnimationFrame(loop);
}

/* ============================================================
   HUD / TITRE
   ============================================================ */
function syncHUD(){ $('hud-fins').textContent=S?S.fins:0; $('hud-crew').textContent=S?(1+S.crew.length):1; $('hud-items').textContent=S?(S.inv.pain||0):0; }
let toastT=null;
function toast(t){ const el=$('toast'); el.textContent=t; el.style.display='block'; clearTimeout(toastT); toastT=setTimeout(()=>el.style.display='none',2800); }

$('btn-new').onclick=()=>{ S=newState(); S.hero.x=6*32+16; S.hero.y=9*32+56; spawnEntities(); sfx('light');
  $('title').classList.remove('open'); scene='cave';
  say(['… Il fait froid. Les lanternes du Creux s’éteignent, une à une.','Toi, Luce, tu refuses de dormir. Devant toi : le village, puis les Docks, puis — on le dit — la surface.','Première étape : parle à l’Ancien Fenn. Il sait toujours où commence les histoires.'],'Le Creux',()=>{save();syncHUD();});
};
$('btn-continue').onclick=()=>{ if(load()){ sfx('light'); $('title').classList.remove('open');
  if(S.fins>=1 && S.flags.boss && !S.flags.part2seen){ S.flags.part2seen=true; scene='part2'; }
  else { scene='cave'; spawnEntities(); }
  syncHUD(); } };
$('btn-rewards').onclick=()=>{ if(!S) S=newState(); openRewards(); };
if(localStorage.getItem('solstice_save')) $('btn-continue').style.display='block';
syncHUD();
requestAnimationFrame(loop);
