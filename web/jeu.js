// La Loi du Jade : moteur. Boucle, camera, groupes d'ennemis, attentes scenarisees, interface
import {E,paysage} from './ecran.js';
import * as THREE from 'three';
import * as PE from './perso.js';
import {Collisions,matVille} from './monde.js';
import {vallee} from './vallee.js';
import {Ciel} from './ciel.js';
import {Herbe} from './herbe.js';
import {eau,cascade,monts} from './eau.js';
import {U,brume,compteLampes} from './lumiere.js';
import {Image3D} from './post.js';
import {Fx} from './fx.js';
import {Son} from './son.js';
import {Commandes} from './commandes.js';
import {Heros} from './heros.js';
import {Ennemi,TYPES} from './combat.js';
import {Vie} from './vie.js';
import {Hud} from './hud.js';
import {Trait} from './trait.js';
import {chargeMatieres,ambiance} from './matieres.js';
import {chargeObjets,majObjets,souffle,majSouffle} from './objets.js';
import {Dragon,chargeDragon} from './dragon.js';
import {Puissance} from './puissance.js';
import * as INT from './interieurs.js';
import {Histoire} from './histoire.js';
import {CRIS} from './vie.js';
const V=(x=0,y=0,z=0)=>new THREE.Vector3(x,y,z),PI=Math.PI,$=i=>document.getElementById(i),angle=a=>Math.atan2(Math.sin(a),Math.cos(a)),CLE='laLoiDuJade.v2';
const J=self.JEU={t:0,E:[],A:[],W_:[],run:0,dif:1,gel:0,rl:0,rf:1,cine:false,enJeu:false,pause:false,libre:false,cam:{y:PI,p:.12,d:4.4,serre:0,sec:0,px:0,q:[0,0,0],qv:[0,0,0],ro:0,rv:0,coup(x,y,z){this.qv[0]+=x*26;this.qv[1]+=y*26;this.qv[2]+=z*26}},cible:V(),verrou:null,marq:[],ville:true,charge_:0,groupes:[],cibles:[],V,THREE};
J.reg={son:.8,mus:.7,voix:1,sens:1,qual:'auto',dif:1};J.sauve_={etape:0,fronts:{},pages:[],echos:0,am:{vie:0,energie:0,guide:0,onde:0,bond:0},fin:null};
try{const s=JSON.parse(localStorage.getItem(CLE)||'null');if(s){J.reg={...J.reg,...s.reg};J.sauve_={...J.sauve_,...s.s};J.existe=!!s.s?.etape}}catch{}
J.sauve=()=>{try{localStorage.setItem(CLE,JSON.stringify({reg:J.reg,s:J.sauve_}))}catch{}};
J.leger=matchMedia('(pointer:coarse)').matches||E.w<720;
// ---------- chargement
const avance=(q,t)=>{$('barre').style.width=Math.round(q*100)+'%';if(t)$('chargeTxt').textContent=t};
// tout ce qui apparaitra plus tard est prepare ici : shaders, textures, maillages. Rien ne se compile plus en pleine partie.
async function chauffe(){const I=J.I,R=I.R,S=J.S,C=J.C3,H=J.H,P=H.pos,souffle_=()=>new Promise(r=>setTimeout(r,0));const x=P.x,z=P.z,y=P.y;J.sons_=J.son.ok;
 J.groupe(['sbire','lame','tireur','colosse','chef','gao'].map((t,i)=>[t,x-2+i*.8,z+4,PI,y]).filter(e=>TYPES[e[0]]));for(const[i,n]of['lan','mei','kai','ancien','passant','passante'].entries())J.acteur(n,x-2+i*.8,y,z+5,PI);
 rendu(.016);const pt=I.rt(96,54),cv=[],et=()=>{cv.length=0;for(const s of[S,I.sd])s?.traverse(o=>{if(o===S||o===s)return;cv.push([o,o.visible,o.frustumCulled,o.count,o.castShadow]);if(o.userData.omb)o.castShadow=true;o.visible=true;if(o.isMesh||o.isPoints)o.frustumCulled=false;if(o.isInstancedMesh&&!o.count)o.count=1})},re=()=>{for(const[o,v,f,c,s]of cv){o.visible=v;o.castShadow=s;o.frustumCulled=f;if(o.isInstancedMesh)o.count=c}};
 const lum=o=>o.isLight;et();for(const e of cv)if(lum(e[0]))e[0].visible=e[1];
 try{avance(.94,'On allume les lanternes');await souffle_();await Promise.race([R.compileAsync(S,C),new Promise(r=>setTimeout(r,25000))]);avance(.97);await souffle_();
  C.layers.enableAll();R.setRenderTarget(pt);R.render(S,C);C.layers.set(0);C.layers.enable(2);if(I.sd)R.render(I.sd,C);R.setRenderTarget(null)}finally{C.layers.set(0);C.layers.enable(2);re();pt.dispose()}
 // une vraie image complete de chaque lieu, avec reflet, flou et ombres
 for(const l of[...Object.keys(J.lieux),null]){J.lieu(l);I.dof=.5;poseOmbres();compteLampes();I.rend(S,C,l?null:J.plans.concat(J.omb,J.fx.pl,J.brumes,H.a.tr));avance(.98);await souffle_()}
 I.dof=0;J.nettoie();rendu(.016);calibre()}
async function charge(){
 const I=J.I=new Image3D($('vue'));if(J.leger){I.leger=true;I.max=Math.min(1.4,devicePixelRatio||1);I.ms=0;I.reflet=true}I.taille();
 const S=J.S=new THREE.Scene(),F=J.F=new THREE.Color(.026,.027,.040);S.fog=new THREE.FogExp2(F,.0040);J.C3=new THREE.PerspectiveCamera(60,E.w/E.h,.12,2900);J.C3.layers.enable(2);
 J.hemi=new THREE.HemisphereLight(0x6a80b0,0x2a2028,.55);S.add(J.hemi);J.cle=new THREE.PointLight(0xffe2c4,0,0,2);S.add(J.cle);const L=J.sol=new THREE.DirectionalLight(0xa9bfff,.75);L.castShadow=true;Object.assign(L.shadow.camera,{left:-15,right:15,top:15,bottom:-15,near:1,far:90});L.shadow.mapSize.set(J.leger?1024:2048,J.leger?1024:2048);L.shadow.normalBias=.025;L.shadow.bias=-.0004;S.add(L,L.target);
 let nm=0;await chargeMatieres(J.leger,()=>avance(.02+.10*++nm/24,'Matières'));J.ambP=await ambiance(I.R,'ciel_piece',.42,1.6)
 avance(.12,'La vallée sort de la brume');await new Promise(r=>setTimeout(r,30));
 J.C=new Collisions();const W=J.W=await vallee(S,I.R,J.C,J.leger,()=>avance(.12+.12*++nm/58));W.mv=matVille();J.ciel=new Ciel(I.R,S);J.herbe=new Herbe(W.G,I.R,J.leger);J.eau=eau(W.G,W.rel,J.leger);J.eau.u.uZe.value=J.ciel.u.uZ.value;J.eau.u.uHoz.value=J.ciel.u.uHo.value;cascade(W.G,W.rel,J.leger);monts(W.G,W.rel);J.plans=[J.eau.m];I.avantReflet=on=>{if(J.ville)W.sol.reflet(on)};J.brumes=W.G.getObjectByName('brumes');
 avance(.26,'Les gestes');await PE.chargeGestes();J.G=PE.G;const L_=['duan','lan','mei','kai','ancien','sbire','lame','tireur','colosse','gao','passant','passante'];let k=0;for(const n of L_){await PE.chargeModele(n);if(n==='duan')await PE.chargeAllure_();avance(.28+.58*++k/L_.length,n==='duan'?'Duan Kuo':k<5?'La famille':'Les Crocs Noirs')}
 J.fx=new Fx(S,J.leger?0:1);J.pu=new Puissance(S,J.I,J.fx,J.leger);{const e=J.fx.eau.bind(J.fx);J.fx.eau=(p,n)=>{const s=J.surface(p);if(s==='eau')e({x:p.x,y:0,z:p.z},n*2+3);else if(J.ville&&U.uMouille.value>.6)e(p,Math.ceil(n*.5))}}J.souffle=souffle;J.son=new Son();J.son.voixV=J.reg.voix??1;J.son.chargeVoix();J.cmd=new Commandes($('vue'),document);J.cmd.sens=J.reg.sens;INT.salles(W.salles);J.lieux={atelier:INT.atelier(S,J.C,W.mv),auberge:INT.auberge(S,J.C,W.mv),salle:INT.salle(S,J.C,W.mv)};
 let no=0;S.add(J.objets=await chargeObjets(J.leger,()=>avance(.87+.06*++no/240,'Le mobilier')));ombres(S);await chargeDragon();J.H=new Heros(J);J.dragon=new Dragon(J);J.H.am=J.sauve_.am;ameliore();J.hud=new Hud(J);J.trait=new Trait(J);J.vie=new Vie(J,W);cerclesSol(S);avance(.92,'On allume les lanternes');
 J.heure('soir');J.lieu(null);J.H.place(-52,J.C.sol(-52,150,99),150,.4);await new Promise(r=>setTimeout(r,300));await chauffe();avance(1);J.hist=new Histoire(J);$('charge').classList.add('fini');titre();requestAnimationFrame(boucle);J.pret=true}
// ombres de contact
function ombres(S){const N=48,m=J.omb=new THREE.InstancedMesh(new THREE.PlaneGeometry(1,1).rotateX(-PI/2),new THREE.ShaderMaterial({transparent:true,depthWrite:false,polygonOffset:true,polygonOffsetFactor:-2,vertexShader:'varying vec2 v;void main(){v=uv*2.-1.;gl_Position=projectionMatrix*modelViewMatrix*instanceMatrix*vec4(position,1.);}',fragmentShader:'varying vec2 v;void main(){float r=length(v);gl_FragColor=vec4(0.,0.,0.,smoothstep(1.,.05,r)*.62);}'}),N);m.frustumCulled=false;m.renderOrder=1;S.add(m)}
function poseOmbres(){let n=0;const M=_m,f=(p,r)=>{if(n>=48)return;const s=J.C.sol(p.x,p.z,p.y+.2,.3),h=p.y-s;const k=r*(1+h*.25);if(h>6)return;M.makeScale(k,1,k).setPosition(p.x,s+.012,p.z);J.omb.setMatrixAt(n++,M)};const pied=(P,r)=>{f(P.os('foot.L',_a),r);f(P.os('foot.R',_a),r)};f(J.H.pos,1.25);pied(J.H.p,.5);for(const e of J.E){const c=e.p.os('spine04',_a);c.y-=.9;c.y=Math.max(c.y,e.pos.y);f(c,1.3)}for(const a of J.A)f(a.o.position,1.2);for(const p of J.vie.pt)f(p.o.position,1.15);J.omb.count=n;J.omb.instanceMatrix.needsUpdate=true}
function cerclesSol(S){J.cer=[0,1,2].map(()=>{const m=new THREE.Mesh(new THREE.PlaneGeometry(2,2).rotateX(-PI/2),new THREE.ShaderMaterial({transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,uniforms:{u:{value:0}},vertexShader:'varying vec2 v;void main(){v=position.xz;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',fragmentShader:'varying vec2 v;uniform float u;void main(){float r=length(v);float a=smoothstep(.05,.0,abs(r-.95))+.35*step(r,u*.95)+smoothstep(.06,.0,abs(r-u*.95))*.6;gl_FragColor=vec4(vec3(1.,.16,.07)*a*step(r,1.),1.);}'}));m.visible=false;S.add(m);return m})}
J.cercle=(p,r,T)=>{const m=J.cer.find(m=>!m.visible)||J.cer[0];m.visible=true;m.position.set(p.x,p.y+.04,p.z);m.scale.setScalar(r);m.T=T;m.t=0};
function ameliore(){const H=J.H,a=H.am;H.pvm=120+a.vie*35;H.enm=100+a.energie*30;H.pv=H.pvm;H.en=H.enm}J.ameliore=ameliore;
// ---------- lieux
J.lieu=n=>{const v=!n;J.ville=v;J.nomLieu=n;U.uVille.value=v?1:0;J.W.G.visible=v;J.ciel.m.visible=v;for(const k in J.lieux)J.lieux[k].allume(k===n,J.H?J.H.pos:V());J.vie?.montre(v);J.son?.interieur(!v);J.S.fog.density=.004;jour()};
// heure du jour : soleil, ciel, air, ombres de toute la vallee, lanternes
J.heure=n=>{const e=J.ciel.pose(n);J.ambV=e;J.H_=n;J.W.ombre();jour()};
function jour(){const v=J.ville,h=J.ciel.h;if(!h)return;U.uAir.value.w=v?1:0;U.uNuit.value=v?h.nuit:.5;U.uMouille.value=v?h.mou:0;U.uPluie.value=v?h.pluie||0:0;J.I.f.uniforms.uEx.value=v?h.ex:2.75;J.fx.pl.visible=v&&!!h.pluie;J.fx.pl.material.uniforms.uI.value=(h.pluie||0)*(h.nuit>.9?.30:.5);J.hemi.intensity=v?0:.16;if(v){J.sol.color.setRGB(...h.so);J.sol.intensity=1}else{J.sol.color.set(0xffc490);J.sol.intensity=.42}const c=J.sol.shadow.camera,q=v?(J.leger?17:23):15;if(c.right!==q){c.left=c.bottom=-q;c.right=c.top=q;c.far=v?170:90;c.updateProjectionMatrix()}J.S.environment=v?J.ambV:J.ambP;J.S.environmentIntensity=v?1.35:.40}
// ---------- outils de combat
J.pan=p=>{const y=J.cam.y,x=p.x-J.H.pos.x,z=p.z-J.H.pos.z;return Math.max(-.9,Math.min(.9,(-x*Math.cos(y)+z*Math.sin(y))/9))};
J.secoue=k=>{J.cam.sec=Math.min(.6,Math.max(J.cam.sec,k))};J.ralenti=(f,d)=>{J.rf=f;J.rl=d};J.vibre=ms=>{try{if(J.cmd.tactile)navigator.vibrate?.(ms)}catch{}};
J.voit=(a,b)=>{const r=J.C.rayon(V(a.x,a.y+1.5,a.z),V(b.x,b.y+1.3,b.z));return!r};
J.proche=(P,r)=>{let b=r,c=null;for(const e of J.E)if(e.vivant&&e.etat!=='rend'&&e.etat!=='fuite'){const d=e.pos.distanceTo(P);if(d<b){b=d;c=e}}return c};
J.viseProche=(dir,P,r)=>{let b=1e9,c=null;for(const e of J.E){if(!e.vivant||e.etat==='fuite'||Math.abs(e.pos.y-P.y)>1.6)continue;const x=e.pos.x-P.x,z=e.pos.z-P.z,d=Math.hypot(x,z);if(d>r)continue;const k=(x*dir.x+z*dir.z)/(d||1);if(k<.1&&d>1.4)continue;const s=d*(1.9-k)+(e.etat==='rend'?6:0)+(['vole','sol'].includes(e.etat)?3:0);if(s<b){b=s;c=e}}return c};
J.frappe=(H,p,f,por,dg,fort,ex)=>{let n=0;const P=H.pos;for(const e of J.E){if(!e.vivant)continue;const x=e.pos.x-P.x,z=e.pos.z-P.z,d=Math.hypot(x,z);if(ex?e!==ex:(d>por||Math.abs(e.pos.y-P.y)>1.3||(x*f.x+z*f.z)/(d||1)<.35))continue;const D=V(x/(d||1),0,z/(d||1)),q=V(e.pos.x-D.x*.25,P.y+1.25,e.pos.z-D.z*.25);if(ex){dg=999;for(const o of J.E)if(o!==e&&o.vivant&&o.pos.distanceTo(P)<13)o.effraie(.42)}if(e.touche(dg,D,{fort,haut:fort>1?1:0})!==false){n++;J.fx.impact(q,D,Math.max(.5,fort));J.pu.choc(q,D,fort>1?1:.25);J.son.coup(.8+fort*.45,J.pan(q));H.en=Math.min(H.enm,H.en+(fort?9:6));H.colere(fort?8:5)}}J.casse(V(P.x+f.x*1.2,P.y,P.z+f.z*1.2),1.6,dg);if(n){J.gel=fort>1?.095:.055;J.secoue(.05+fort*.10);J.cam.coup(f.x*(.05+fort*.05),-.02*fort,f.z*(.05+fort*.05));J.compte(n);J.vibre(18)}else if(fort>1)J.secoue(.06)};
J.compte=n=>{J.serie=(J.serie||0)+n;J.tserie=2.6;if(J.serie>2){const e=$('serie');e.textContent=J.serie+' coups';e.classList.remove('pop');void e.offsetWidth;e.classList.add('on','pop')}};
J.coupeAnneau=(d,p,q)=>{if(!J.H.guide&&d.etat==='vol')return;const tr=d.etat==='trace';for(const e of J.E){if(!e.vivant)continue;const k=d.i+'_'+(e.id??=Math.random());const m=J.H.a.touches,l=m.get(k);if(l!==undefined&&J.t-l<.55||J.t-(e.ta||0)<.07)continue;const P=e.pos,cx=P.x,cz=P.z,ab=V().subVectors(q,p),u=Math.max(0,Math.min(1,((cx-p.x)*ab.x+(cz-p.z)*ab.z)/(ab.x*ab.x+ab.z*ab.z||1))),x=p.x+ab.x*u,y=p.y+ab.y*u,z=p.z+ab.z*u;if(Math.hypot(x-cx,z-cz)<.52&&y>P.y&&y<P.y+1.95){m.set(k,J.t);e.ta=J.t;const D=V(d.v.x,0,d.v.z).normalize();J.H.touches++;if(e.touche((tr?15:9)+J.H.am.guide*3,D,{fort:e.pv<20?1:tr?.55:0,src:'anneau'})!==false){J.fx.impact(V(x,y,z),D,.35);J.pu.lueur(V(x,y,z),12,.14);J.pu.arc(d.x,V(P.x,P.y+1.1,P.z),.14,1);J.son.entaille(J.pan(P));J.H.colere(2.6);J.gel=Math.max(J.gel,.018);J.secoue(.05);J.compte(1)}}}
 for(const c of J.cibles){if(c.mort)continue;const o=c.o.position;if(Math.hypot(q.x-o.x,q.z-o.z)<c.r+.15&&q.y>o.y-.2&&q.y<o.y+c.h+.2&&J.t-(c.tt||-9)>.05){c.tt=J.t;J.abime(c,12+J.H.am.guide*3,q)}}};
J.casse=(P,r,dg)=>{for(const c of J.cibles)if(!c.mort&&Math.hypot(P.x-c.o.position.x,P.z-c.o.position.z)<r+c.r&&Math.abs(P.y-c.o.position.y)<2.5)J.abime(c,dg,V(c.o.position.x,c.o.position.y+c.h*.6,c.o.position.z))};
J.abime=(c,dg,p)=>{c.pv-=dg;J.fx.gerbe(p,8,null,4);J.son.ricochet(J.pan(p));if(c.pv<=0){c.mort=true;c.o.visible=false;if(c.col)c.col.off=true;const o=c.o.position,q=V(o.x,o.y+c.h/2,o.z);J.fx.gerbe(q,60,null,11,[3,1.3,.3]);J.fx.poussiere(q,26,1.6,.10);J.pu.seisme(V(o.x,o.y,o.z),4.6,.8);J.souffle(o,5,8);J.son.onde();J.secoue(.4);for(const e of J.E)if(e.vivant){const d=e.pos.distanceTo(o);if(d<4.5)e.touche(40,V(e.pos.x-o.x,0,e.pos.z-o.z).normalize(),{fort:1.2,haut:1});e.effraie(d<16?.22:0)}c.fin?.()}};
J.blesse=(dg,dir,src)=>J.H.blesse(dg,dir,src);
// deux assaillants a la fois, un seul tireur : la foule attend son tour
J.jeton=e=>{const L=J.E.filter(o=>o.vivant&&!o.t.tir&&['approche','attaque'].includes(o.etat)&&(o.cour>=.32||o.t.boss));const n=L.length>6||J.reg.dif>1.2?3:2;if(e.etat==='attaque')return true;const D=L.sort((a,b)=>a.pos.distanceToSquared(J.H.pos)-b.pos.distanceToSquared(J.H.pos));return D.indexOf(e)<n};
J.jetonTir=e=>J.E.filter(o=>o.vivant&&(o.etat==='vise'||o.etat==='tir')).length<(J.reg.dif>1.2?2:1);J.rage=()=>{const b=J.E.find(e=>e.t.boss);return b?b.pv/b.pvm<.33?.55:b.pv/b.pvm<.66?.78:1:1};
J.surMort=e=>{J.H.pv=Math.min(J.H.pvm,J.H.pv+7);J.ralenti(J.E.some(o=>o!==e&&o.vivant&&!['rend','fuite'].includes(o.etat))?.55:.22,J.E.some(o=>o!==e&&o.vivant&&!['rend','fuite'].includes(o.etat))?.12:.75);for(const o of J.E)if(o!==e&&o.vivant&&o.pos.distanceTo(e.pos)<14)o.effraie(e.t.nom?.7:.17)};
J.surNeutre=e=>{if(e.compte)return;e.compte=1;J.sauve_.echos+=e.t.nom?25:e.t.lourd?10:4};
J.agit=()=>{const e=J.aFinir;if(e){J.H.execute(e);return true}const a=J.act;if(a){a.f();return true}return false};
J.vide=()=>{J.message('Plus d’énergie : frappe pour la recharger')};
// ---------- groupes et acteurs
J.libreLa=(x,z,y=0,r=.5)=>{for(let k=0;k<60;k++){const a=k*2.4,d=.35*Math.sqrt(k)*1.1,p=V(x+Math.cos(a)*d,y,z+Math.sin(a)*d),q=p.clone();const s=J.C.sol(p.x,p.z,y+.6,.5);p.y=s;q.y=s;if(Math.abs(s-y)<.7&&!J.C.pousse(q,r,1.7))return p}return V(x,y,z)};
J.groupe=(L,{vue=11,alerte=false,nom}={})=>{const g={m:[],vue,alerte,nom};for(const[t,x,z,ry=0,y=0,n]of L){const p=J.libreLa(x,z,y);const e=new Ennemi(J,t,p.x,p.y,p.z,ry,g,n);if(t==='chef')g.chef=e;J.E.push(e)}J.groupes.push(g);return g};
J.reste=g=>g.m.filter(e=>e.vivant&&!['rend','fuite'].includes(e.etat)&&!e.fini).length;
J.acteur=(n,x,y,z,ry,g='calme',ech=1)=>{const p=new PE.Perso(n,{ech});p.o.position.set(x,y,z);p.o.rotation.y=ry;p.joue(g,0,{debut:Math.random()});J.S.add(p.o);J.A.push(p);p.nom_=n;return p};
J.renvoie=p=>{const i=J.A.indexOf(p);if(i>=0){J.A.splice(i,1);p.retire()}};
J.cible_=(geo,x,y,z,o={})=>{const c={o:geo,pv:60,r:.8,h:1.6,...o};geo.position.set(x,y,z);J.S.add(geo);J.cibles.push(c);c.col=J.C.ajoute([[x-c.r,z-c.r*.8],[x+c.r,z-c.r*.8],[x+c.r,z+c.r*.8],[x-c.r,z+c.r*.8]],y,y+c.h);return c};
J.nettoie=()=>{for(const e of J.E)e.retire();J.E.length=0;J.groupes.length=0;for(const a of J.A)a.retire();J.A.length=0;for(const c of J.cibles){c.o.removeFromParent();if(c.col)c.col.off=true}J.cibles.length=0;J.fx.balles.length=0;J.marq.length=0;J.act=null;J.boss=null;$('boss').classList.remove('on')};
// ---------- temps scenarise
J.attend=f=>{const r=J.run;return new Promise((ok,ko)=>J.W_.push({f,ok,ko,r}))};
J.dodo=s=>{const t=J.t+s;return J.attend(()=>J.t>=t||J.passe)};
const jalons=()=>{for(let i=J.W_.length-1;i>=0;i--){const w=J.W_[i];if(w.r!==J.run){J.W_.splice(i,1);w.ko('arret');continue}if(w.f()){J.W_.splice(i,1);w.ok()}}};
// ---------- textes
J.message=(t,d=1.8)=>{const e=$('message');e.textContent=t;e.classList.add('on');J.tm=d};
J.aide=(t)=>{const e=$('aide');if(t&&J.cine&&!J.cmd.qte)return;if(!t){e.classList.remove('on');return}const T=J.cmd.tactile;e.innerHTML=t.replace(/\[([^\]|]+)\|?([^\]]*)\]/g,(_,a,b)=>`<b>${T?(b||a):a}</b>`);e.classList.add('on')};
J.objectif=(t,x,y,z,o={})=>{$('objectif').textContent=t||'';$('objectif').classList.toggle('on',!!t);J.marq=J.marq.filter(m=>!m.obj);if(x!==undefined)J.marq.push({x,y,z,obj:1,...o});if(t)J.son.objectif()};
J.marques=()=>J.hist?.marques?J.marq.concat(J.hist.marques()):J.marq;
J.titreLieu=(a,b)=>{const e=$('chapitre');e.innerHTML='';const h=document.createElement('strong'),p=document.createElement('span');h.textContent=a;p.textContent=b||'';e.append(h,p);e.classList.remove('on');void e.offsetWidth;e.classList.add('on')};
// les personnages se regardent, et celui qui parle s'anime
const NOMS={Lan:'lan',Mei:'mei',Gao:'gao',Duan:'duan'};
const HU0={x:[0,0,0],lan:[0,0,.45],mei:[0,0,.6],duan:[0,0,.12]},HU1={duan:[.38,.30,0],mei:[.55,0,0],kai:[.45,.1,0],gao:[0,.45,.18],lan:[.2,0,.2]};
J.regards=()=>{const H=J.H,qui=NOMS[J.voix_],L=[...J.A.map(a=>[a.nom_,a]),['duan',H.p]];for(const[n,p]of L){p.parle=n===qui&&J.son.vs?J.son.bouche():0;p.humeur=J.humeurs?.[n]||(J.hist.etape===0?HU0[n]:HU1[n])||HU0.x;if(n==='duan'&&!J.cine)continue;const c=p.piste.c.nom,ok=/^(calme|parle|e_repos|repos|genou|e_rend)/.test(c);let x=0,y=0;if(ok){let b=null,m=6.5;for(const[k,q]of L){if(q===p)continue;const d=q.o.position.distanceTo(p.o.position)-(k===qui?20:0);if(d<m){m=d;b=q}}if(b){const h=p.os('head',_a),X=h.x,Y=h.y,Z=h.z,g=b.os('head',_a),l=Math.hypot(g.x-X,g.z-Z)||1,w=angle(Math.atan2(g.x-X,g.z-Z)-p.o.rotation.y);if(Math.abs(w)<1.9){x=Math.max(-.95,Math.min(.95,w));y=Math.max(-.95,Math.min(.55,-Math.atan2(g.y-Y,l)-(c==='genou'?.62:0)))}}}p.regard[0]=x;p.regard[1]=y;if(J.cine&&n!=='duan'&&/^(calme|parle)$/.test(c)){if(c!=='calme')p.joue('calme',.5);if(n===qui){p.surMax=n==='gao'?.5:.36;p.tient('parle')}else if(p.sur?.c.nom==='parle')p.tient(null)}}};
J.dit=async(n,t,d,ou)=>{J.voix_=n;const k_=n+'|'+t,dv=J.son.dureeVoix(k_),a_=J.A.find(a=>a.nom_===(NOMS[n]||(n==='Kai'?'kai':'')));if(dv&&!J.passe){const P=ou||a_?.o.position;J.son.parle(k_,{radio:['Kai','Mei'].includes(n)&&!a_?1:0,off:n==='Lan'&&!a_||n==='Cahier de Lan'?1:0,pan:P&&!J.cine?J.pan(P):P?J.panCam(P):0})}const e=$('dial');$('qui').textContent=n;$('dit').textContent=t;e.classList.add('on');J.tsil=null;const D=dv?dv+.42:d??Math.max(1.7,.9+t.length*.052);if(J.passe){await J.dodo(0);return}await J.dodo(D);if(J.passe)J.son.tais();if($('dit').textContent===t){J.tsil=.35;J.voix_=null}};
// cris des hommes de main : un a la fois, jamais deux fois le meme de suite
J.panCam=p=>{_a.set(p.x,p.y+1.4,p.z).applyMatrix4(J.C3.matrixWorldInverse);return Math.max(-.7,Math.min(.7,_a.x/Math.max(1,-_a.z)))};
J.cri=(k,P)=>{if(J.t<(J.tcri||0)||J.cine||J.son.vs)return;const L=CRIS[k],d=P.distanceTo(J.H.pos);if(d>26)return;J.tcri=J.t+2.4+Math.random()*3;J.icri=((J.icri??Math.random()*9|0)+1+(Math.random()*2|0))%97;const c=L[J.icri%L.length];J.son.parle(c.join('|'),{pan:J.pan(P),v:.95-d/32,fil:0,cri:1})};
J.surface=P=>{if(!J.ville)return'bois';const h=J.C.terre(P.x,P.z);if(h<-.04&&P.y<.05)return'eau';const dj=J.W.dojo;if(P.z<-226&&P.y>39||dj&&Math.hypot(P.x-dj.x,P.z-dj.z)<26)return P.y>h+.6?'bois':'pierre';if(P.y>h+.12)return'bois';return J.C.herbe(P.x,P.z)>.35?'herbe':'terre'};
J.radio=async(L)=>{for(const[n,t,d]of L)await J.dit(n,t,d)};
J.fondu=async(v,d=.6)=>{J.nc=v;J.nv=1/d;await J.attend(()=>Math.abs(J.I.f.uniforms.uN.value-v)<.01||J.passe&&(J.I.f.uniforms.uN.value=v,true))};
// cinematique : plans de camera, bandes, passage possible
J.scene=async f=>{J.aide();J.objectif();J.cine=true;J.passe=false;J.H.stop();J.H.a.guide&&J.H.a.rappel();if(J.H.etat!=='mort'&&J.H.sol){J.H.etat='cine';J.H.p.joue('repos',.3)}document.body.classList.add('cine');try{await f()}finally{if(1){J.cine=false;J.passe=false;J.plan_=null;document.body.classList.remove('cine');if(J.H.etat==='cine')J.H.etat='libre';$('dial').classList.remove('on')}}};
J.plan=(a,b,d=4,{a2=a,b2=b,f=42,f2=f}={})=>{J.pk=J.pkc=0;J.plan_={a:V(...a),a2:V(...a2),b:V(...b),b2:V(...b2),d,f,f2,t:0}};
J.choix=(q,A,B)=>new Promise(ok=>{const e=$('choix');$('question').textContent=q;const f=(b,i,t)=>{const k=$(b);k.textContent=t;k.onclick=()=>{e.classList.remove('on');J.pauseChoix=false;J.son.clic();ok(i)}};f('ch1',0,A);f('ch2',1,B);e.classList.add('on');J.pauseChoix=true;document.exitPointerLock?.();$('ch1').focus()});
J.defaite=()=>{J.ralenti(.35,1.4);const r=J.run;setTimeoutJeu(2.4,()=>{if(J.run!==r)return;$('mort').classList.add('on');document.exitPointerLock?.();J.pauseChoix=true;$('reprend').focus()})};
const TJ=[];const setTimeoutJeu=(s,f)=>TJ.push({t:J.t+s,f});J.apres=setTimeoutJeu;
// ---------- camera
const _m=new THREE.Matrix4(),_a=V(),_o=V(),_c=V(),_d=V();
// passage d'un lieu a l'autre sans coupure : la camera se colle au dos du heros, le decor change derriere le tissu, elle recule
J.pk=0;J.pkc=0;J.pkd=.6;J.serre=async(d=.6)=>{J.pkc=1;J.pkd=d;await J.attend(()=>J.pk>=1)};
J.passage=async f=>{const H=J.H;J.libre=false;if(H.etat!=='mort'&&H.sol)H.etat='libre';await J.serre();const y=J.cam.y;await f();J.cam.d=3;J.cam.k=undefined;await J.dodo(.07);J.pkc=0;J.pkd=1.05;J.libre=true};
function camera(dt){camera_(dt);J.pk+=Math.sign(J.pkc-J.pk)*Math.min(Math.abs(J.pkc-J.pk),dt/J.pkd);if(J.pk<=0)return;const k=J.pk*J.pk*(3-2*J.pk),C=J.C3,H=J.H,r=H.o.rotation.y,P=H.pos,S=Math.sin(r),K=Math.cos(r);_q.copy(C.quaternion);_c.set(P.x-S*.43,P.y+1.24,P.z-K*.43);C.position.lerp(_c,k);C.up.set(0,1,0);C.lookAt(C.position.x+S,C.position.y,C.position.z+K);C.quaternion.slerp(_q,1-k);C.fov+=((E.w>E.h?25:44)-C.fov)*k;C.updateProjectionMatrix();H.p.o.visible=true}
const _q=new THREE.Quaternion();
function camera_(dt){const c=J.cam,H=J.H,C=J.C3,P=H.pos;c.sec=Math.max(0,c.sec-dt*1.3*(1+c.sec));const T=J.t*31,s=c.sec*c.sec*.9;
 if(J.plan_){const q=J.plan_;q.t+=dt;const u=Math.min(1,q.t/q.d),e=u*u*(3-2*u)*.6+u*.4;C.position.lerpVectors(q.a,q.a2,e);_o.lerpVectors(q.b,q.b2,e);C.fov=q.f+(q.f2-q.f)*e;C.position.y+=Math.sin(J.t*.9)*.006;C.updateProjectionMatrix();C.lookAt(_o);C.rotateZ(Math.sin(J.t*.7)*.002);C.position.x+=Math.sin(T)*s*.3;C.position.y+=Math.cos(T*1.3)*s*.3;c.raz=1;return}
 if(!J.cine&&!J.pauseChoix){const[a,b]=J.look;c.y=angle(c.y-a);c.p=Math.max(-1.05,Math.min(1.15,c.p+b))}
 const g=H.guide?1:0,ex=q=>1-Math.exp(-dt*q);c.g=(c.g||0)+(g-(c.g||0))*ex(9);const v=Math.min(1,H.vit/8);
 // au doigt et a la manette, la camera revient doucement derriere lui quand on ne la touche plus
 {const l=J.look[0]||J.look[1];c.libre=l||g||J.combat||J.cmd.tr.on?0:(c.libre||0)+dt;if(J.cmd.tactile&&c.libre>.9&&H.vit>1.2&&H.etat==='libre'&&!J.cine){const a=angle(Math.atan2(H.vx,H.vz)-c.y),k=Math.min(1,(c.libre-.9)*1.2)*Math.min(1,H.vit/4.4);if(Math.abs(a)<2.5)c.y=angle(c.y+Math.sin(a)*k*.55*dt);c.p+=((J.ville?.10:.14)-c.p)*k*.5*dt}}
 // ressort : il part un peu avant elle, elle le rattrape
 {const s=c.s??=[P.x,P.z,0,0],w=23;if(c.raz||Math.hypot(P.x-s[0],P.z-s[1])>2.5){s[0]=P.x;s[1]=P.z;s[2]=s[3]=0}for(let n=Math.max(1,Math.ceil(dt/.012)),h=Math.min(dt,.1)/n;n-->0;){s[2]+=(w*w*(P.x-s[0])-2*w*s[2])*h;s[3]+=(w*w*(P.z-s[1])-2*w*s[3])*h;s[0]+=s[2]*h;s[1]+=s[3]*h}}
 // en combat le regard se partage entre lui et ceux qui l'entourent
 {let x=0,z=0,n=0;if(J.combat&&!g)for(const e of J.E)if(e.vivant&&e.gr?.alerte&&e.etat!=='fuite'){const X=e.pos.x-P.x,Z=e.pos.z-P.z,l=Math.hypot(X,Z);if(l<7){const w=1-l/7;x+=X*w;z+=Z*w;n+=w}}if(n){x/=n;z/=n;const l=Math.hypot(x,z),m=Math.min(.5,l*.2)/(l||1);x*=m;z*=m}const a=c.cb??=[0,0];a[0]+=(x-a[0])*ex(2.6);a[1]+=(z-a[1])*ex(2.6)}
 // a-coups (reception, coups, foulees) et roulis dans les virages
 {const q=c.q,u=c.qv;for(let n=Math.max(1,Math.ceil(dt/.012)),h=Math.min(dt,.1)/n;n-->0;){for(let i=0;i<3;i++){u[i]+=(-210*q[i]-15*u[i])*h;q[i]+=u[i]*h}c.rv+=(-150*c.ro-17*c.rv)*h;c.ro+=c.rv*h}const Y=H.o.rotation.y,w=angle(Y-(c.y0??Y))/Math.max(dt,.004);c.y0=Y;const t=H.sol?Math.max(-.026,Math.min(.026,w*H.vit*.0021)):0;c.vi=(c.vi||0)+(t-(c.vi||0))*ex(3.2)}
 const D=(J.ville?2.62:2.40)+(J.combat?(J.ville?.42:.35):0)-c.g*.75-c.serre*.7+(H.etat==='air'?.35:0)+(J.dragon.actif?(J.ville?2.8:1.3):0);c.d+=(D-c.d)*ex(5);const F=54+v*v*11-c.g*5-c.serre*6+(J.combat?4:0)+(H.etat==='esquive'?3:0)+(E.h>E.w?12:0)+(1-(c.k??1))*15;C.fov+=(F-C.fov)*ex(5);C.updateProjectionMatrix();
 const S_=Math.sin(c.y),K=Math.cos(c.y),cp=Math.cos(c.p);_d.set(S_*cp,-Math.sin(c.p),K*cp);c.h??=P.y;c.h+=(P.y-c.h)*(1-Math.exp(-dt*(Math.abs(P.y-c.h)>1.5?14:9)));if(c.raz){c.h=P.y;c.raz=0}const ep=.42+c.g*.16+(c.pr||0)*.30;
 {const y=c.h+1.50-v*.05+c.g*.08+(1-(c.k??1))*.34;_a.set(P.x-K*ep*.4,y,P.z+S_*ep*.4);_o.set(c.s[0]-K*ep*.4+c.cb[0],y,c.s[1]+S_*ep*.4+c.cb[1]);const r=J.C.rayon(_a,_o,.16,true);if(r)_o.lerpVectors(_a,_o,Math.max(0,r.t-.1))}
 _c.copy(_o).addScaledVector(_d,-c.d);_c.x+=-K*ep;_c.z+=S_*ep;let r=J.C.rayon(_o,_c,.16,true),k=1;if(r)k=Math.max(.16,r.t-.03);c.k=c.k===undefined||k<c.k?k:c.k+(k-c.k)*(1-Math.exp(-dt*4));_c.lerpVectors(_o,_c,c.k);_c.y=Math.max(_c.y,J.ville?Math.max(.22,J.C.terre(_c.x,_c.z)+.28):.25);
 // dos au mur : la camera passe par-dessus l'epaule au lieu de se coller au dos
 {const l_=_c.distanceTo(_o),pr=Math.max(0,Math.min(1,(1.75-l_)/1.1)),xt=Math.max(0,Math.min(1,(.95-l_)/.45)),mx=.40+xt*.34;let h=0;if(pr>0){_a.copy(_c);_a.y+=1.25;const q=J.C.rayon(_c,_a,.12,true);h=pr*Math.min(mx,q?Math.max(0,q.t*1.25-.1):mx);}c.pr=(c.pr||0)+(pr-(c.pr||0))*(1-Math.exp(-dt*7));c.mo=(c.mo||0)+(h-(c.mo||0))*(1-Math.exp(-dt*7));_c.y+=c.mo;_d.y-=c.mo*(.40+Math.max(0,c.mo-.40)*1.1);_d.normalize()}C.position.copy(_c);C.position.x+=Math.sin(T)*s*.5;C.position.y+=Math.cos(T*1.27)*s*.5;C.position.x+=c.q[0];C.position.y=Math.max(C.position.y+c.q[1],_c.y-.35);C.position.z+=c.q[2];_a.copy(_c).add(_d);_a.x+=c.q[0]*.4;_a.y+=c.q[1]*.55;_a.z+=c.q[2]*.4;C.lookAt(_a);C.rotateZ(Math.sin(T*.8)*s*.05+c.ro+c.vi);
 H.p.o.visible=_c.distanceTo(_o)>.60}
// point vise par le doigt : decor ou ennemi le plus proche de l'axe
function vise(dt){const H=J.H;if(!H.guide){J.verrou=null;J.cible.copy(H.pos).y+=1.3;J.cible.addScaledVector(_d,5);return}const C=J.C3;_d.set(0,0,-1).applyQuaternion(C.quaternion);const a=C.position.clone().addScaledVector(_d,2.6),b=a.clone().addScaledVector(_d,30),r=J.C.rayon(a,b);let L=r?r.t*30:30,best=null,bs=.105;for(const e of J.E)if(e.vivant&&e.etat!=='fuite'){_a.set(e.pos.x,e.pos.y+1.1,e.pos.z).sub(C.position);const l=_a.length(),an=_a.angleTo(_d);if(l<L+3.5&&an<bs+.35/l){bs=an;best=e}}J.verrou=best;const t=best?V(best.pos.x,best.pos.y+1.15,best.pos.z):a.addScaledVector(_d,Math.max(1.5,L-.3));J.cible.lerp(t,1-Math.exp(-dt*22))}
// ---------- un pas de simulation
J.pas=dt0=>{const H=J.H;J.look=J.cmd.lit();J.trait.maj(dt0);let k=1;if(J.rl>0){J.rl-=dt0;k=J.rf}if(J.gel>0){J.gel-=dt0;k=.04}const dt=dt0*k;J.k=k;J.t+=dt;if(J.passe&&!J.cine)J.passe=false;
 J.tserie=Math.max(0,(J.tserie||0)-dt);if(!J.tserie&&J.serie){J.serie=0;$('serie').classList.remove('on')}if(J.tm>0&&(J.tm-=dt0)<=0)$('message').classList.remove('on');if(J.tsil!=null&&(J.tsil-=dt0)<=0){J.tsil=null;$('dial').classList.remove('on')}
 J.combat=J.E.some(e=>e.vivant&&e.gr?.alerte&&!['rend','fuite'].includes(e.etat)&&e.pos.distanceTo(H.pos)<34);
 J.aFinir=null;if(J.libre&&!J.cine&&H.arme&&['libre','coup'].includes(H.etat))for(const e of J.E)if(e.vivant&&!e.t.boss&&e.etat!=='rend'&&e.etat!=='fuite'&&e.pos.distanceTo(H.pos)<2.6&&(e.etat==='sol'||e.etat==='peur'||e.pv<e.pvm*.3)){J.aFinir=e;break}
 if(J.cine&&!J.cmd.qte&&(J.cmd.presse('Enter')||J.cmd.presse('Space')||J.cmd.presse('KeyF')))J.passe=true;
 if(J.A.length)J.regards();H.maj(dt);for(let i=J.E.length-1;i>=0;i--){const e=J.E[i];if(e.pos.distanceTo(H.pos)<70||e.etat!=='garde')e.maj(dt);if(e.fini){e.retire();J.E.splice(i,1)}}for(const a of J.A){a.bouge?.(dt);a.maj(dt)}if(J.ville)J.vie.maj(dt);
 vise(dt);J.fx.maj(dt,J.C3,J.C,(b,p,q)=>{const t=(P,r,h)=>{const X=q.x-p.x,Z=q.z-p.z,u=Math.max(0,Math.min(1,((P.x-p.x)*X+(P.z-p.z)*Z)/(X*X+Z*Z||1))),y=p.y+(q.y-p.y)*u;return Math.hypot(p.x+X*u-P.x,p.z+Z*u-P.z)<r&&y>P.y&&y<P.y+h};if(b.ami){for(const e of J.E)if(e.vivant&&t(e.pos,.45,1.9)){e.touche(26,V(b.d.x,0,b.d.z).normalize(),{fort:1});J.fx.impact(q,b.d,.6);return true}}else if(H.etat!=='mort'&&t(H.pos,.4,1.8)){const D=V(b.d.x,0,b.d.z).normalize(),r=J.blesse(b.dg,D,b.src);if(H.inv>0&&!r)return false;if(r===2&&b.src){const s=b.src.pos;const o=V(H.pos.x,H.pos.y+1.2,H.pos.z);J.fx.balle(o,V(s.x-o.x,s.y+1.1-o.y,s.z-o.z),46,{ami:1})}J.fx.gerbe(q,6,D,3);return true}return false});
 for(const m of J.cer)if(m.visible){m.t+=dt;m.material.uniforms.u.value=Math.min(1,m.t/m.T);if(m.t>m.T)m.visible=false}for(const n in J.lieux){const L=J.lieux[n];if(L.G.visible){L.maj(dt);if((J.tl_=(J.tl_||0)+1)%20===0)L.trie(H.pos)}}
 for(let i=TJ.length-1;i>=0;i--)if(J.t>=TJ[i].t){const f=TJ[i].f;TJ.splice(i,1);f()}J.hist.maj(dt);jalons();camera(dt0);J.dragon.maj(dt);J.pu.maj(dt,H,J);majSouffle(dt,J.C);
 const f=J.I.f.uniforms;if(J.nc!==undefined){const n=f.uN.value,d=J.nc-n;f.uN.value=Math.abs(d)<dt0*J.nv?J.nc:n+Math.sign(d)*dt0*J.nv}f.uV.value+=((H.sang>0?.9*H.sang:0)+(H.pv<H.pvm*.3&&!J.cine?.35+.15*Math.sin(J.t*5):0)-f.uV.value)*Math.min(1,dt0*10);f.uD.value+=((H.etat==='mort'?.8:J.rl>0?.25:0)-f.uD.value)*Math.min(1,dt0*8);f.uF.value+=((J.cine?0:H.vit>8.6?.30:H.etat==='esquive'?.32:0)-f.uF.value)*Math.min(1,dt0*7);f.uX.value+=((J.rl>0||J.gel>0?1:0)-f.uX.value)*Math.min(1,dt0*12);
 if(J.ville)foule_(dt);
 const b=J.boss;if(b){$('boss').classList.toggle('on',b.vivant);$('bossJ').style.width=Math.max(0,b.pv/b.pvm*100)+'%'}
 J.son.cible=!J.enJeu?0:J.boss?3:J.combat?(J.E.filter(e=>e.vivant).length>5?3:2):J.cine?0:J.calme?0:1;J.cmd.fin()};
// chacun a sa finesse : reflet et ombre seulement pour les personnages proches
function finesse(){const C=J.C3.position,H=J.H,h=U.uHv.value;const f=(p,o)=>{const d=C.distanceToSquared(o.position),n=d>(J.leger?196:700)?2:0;if(p.fi===n)return;p.fi=n;for(const s of p.c.children){s.layers.set(n);if(s.userData.omb===undefined)s.userData.omb=s.castShadow;s.castShadow=s.userData.omb&&!n}};for(const e of J.E)f(e.p,e.o);for(const a of J.A)f(a,a.o);for(const p of J.vie.pt)f(p,p.o);
 H.p.coupe?.(J.leger&&!J.cine&&C.distanceTo(H.pos)>2.4?.62:1);H.a.m.visible=!!H.arme&&(H.p.o.visible||H.a.dehors);if(J.cine||J.plan_||!J.enJeu||!H.p.o.visible)h.w=0;else{_a.set(H.pos.x,H.pos.y+1.1,H.pos.z).applyMatrix4(J.C3.matrixWorldInverse);h.set(_a.x,_a.y,_a.z,1)}}
// ce qui touche l'herbe la couche : jambes, corps, anneaux, balles
function foule_(dt){const T=J.herbe.tr,H=J.H,P=H.pos,C=J.C,k=(p,r,f,x=0,z=0)=>{const h=C.terre(p.x,p.z);if(p.y-h<.75)T.appuie(p.x,p.z,r,f,x,z)};const v=Math.max(1,H.vit);k(P,.42+Math.min(.22,H.vit*.03),1.1,H.vx/v*.6,H.vz/v*.6);for(const o of['foot.L','foot.R'])k(H.p.os(o,_a),.24,1.2);for(const e of J.E)if(e.pos.distanceToSquared(P)<200)k(e.pos,['sol','mort','vole'].includes(e.etat)?.75:.42,1.1);for(const a of J.A)k(a.o.position,.42,1.1);for(const p of J.vie.pt)if(p.o.position.distanceToSquared(P)<200)k(p.o.position,.40,1.05);let n=0;for(const d of H.a.d)if(d.etat!=='bras'&&n<8){const h=d.x.y-C.terre(d.x.x,d.x.z);if(h<1.3){const l=d.v.length()||1;n++;T.appuie(d.x.x,d.x.z,.65,.9*(1.3-h),d.v.x/l*1.5,d.v.z/l*1.5)}}T.maj(dt,P)}
function rendu(dt){U.uT.value+=dt*(J.k??1);const L=J.sol,P=J.plan_?J.plan_.b:J.H.pos,q=30/(L.shadow.mapSize.x),x=Math.round(P.x/q)*q,z=Math.round(P.z/q)*q;L.target.position.set(x,P.y,z);if(J.ville)L.position.copy(L.target.position).addScaledVector(U.uDS.value,85);else L.position.set(x-16,P.y+34,z-24);J.ciel.m.position.copy(J.C3.position);if(J.ville){const e=J.ciel.u.uE;e.value*=Math.exp(-dt*5);if((J.ciel.h.pluie||0)>.5&&(J.tec=(J.tec??16)-dt)<0){J.tec=11+Math.random()*22;e.value=.9;J.son?.ok&&setTimeout(()=>J.son.bruit({f:160,f2:40,ty:'lowpass',v:.5,a:.1,d:3.2}),900)}J.hemi.intensity=e.value*.9}
 {const P=J.plan_?_o:_a.copy(J.H.pos).setY(J.H.pos.y+1.4),C=J.C3.position,d=Math.max(.8,C.distanceTo(P)),K=J.cle;K.position.set(C.x-Math.cos(J.cam.y)*0+(P.z-C.z)*.45,C.y+.5+d*.25,C.z-(P.x-C.x)*.45);const k=J.ville?U.uNuit.value*(J.plan_?.75:.42):J.plan_?1.25:.46;K.intensity=k*Math.min(d*d,40)}
 majObjets(J.C3,dt||.016);if(J.ville){J.W.maj(J.C3,dt||.016,P);J.herbe.maj(J.C3,J.W.rel,J.C.herbe)}brume(J.C3.position,J.nomLieu?J.lieux[J.nomLieu].L:null);{const I=J.I,q=J.plan_;let f=I.foyer,a=0;if(q){f=J.C3.position.distanceTo(_o);a=Math.min(1.2,3.2/f)*(J.C3.fov<46?1:.45)}I.dof=q&&q.t<.05?a:I.dof+(a-I.dof)*Math.min(1,(dt||.016)*4);I.foyer=f}poseOmbres();finesse();compteLampes();J.I.rend(J.S,J.C3,J.ville&&J.reg.qual!=='basse'&&J.eau.vue(J.C3)?J.plans.concat(J.omb,J.fx.pl,J.brumes,J.H.a.tr):null);J.hud.dessine(dt)}J.rendu=rendu;
let der=0;
// Rythme : l'ecran du telephone bat a 120 Hz, on dessine un battement sur deux pour tenir 60 images regulieres.
// Definition : quelques paliers seulement, choisis pendant le chargement ; on ne remonte que dans un moment calme, et de plus en plus rarement si ca ne tient pas.
const PAL=[1,.90,.80,.71,.63];let pal=0,lots=[],calme_=0,pause_=12,essai=0,lourd=0;
const palier=k=>{k=Math.max(0,Math.min(PAL.length-1,k));if(k===pal&&J.I.ratio===PAL[k])return;pal=k;J.I.ratio=PAL[k];J.I.taille();lots.length=0};
function rythme(ms){const I=J.I;if(essai>0)essai-=ms/1000;lots.push(ms);if(lots.length<45)return;const m=lots.sort((a,b)=>a-b)[22],q=lots[36];lots.length=0;J.mesure=m;
 if(m>19||q>26){calme_=0;if(essai>0){pause_=Math.min(240,pause_*2.5);essai=0}if(pal<PAL.length-1)palier(pal+(m>27?2:1));else if(m>34&&++lourd>3&&I.fin)I.fin=false;return}
 lourd=0;calme_+=m*45/1000;if(pal&&calme_>pause_&&(J.cine||!J.E.some(e=>e.vivant&&e.etat!=='garde'))){palier(pal-1);calme_=0;essai=8}}
function calibre(){if(!J.leger||J.reg.qual!=='auto')return;const g=J.I.R.getContext(),px=new Uint8Array(4),une=()=>{const t=performance.now();rendu(.016);J.I.R.setRenderTarget(null);g.readPixels(0,0,1,1,g.RGBA,g.UNSIGNED_BYTE,px);return performance.now()-t};if(une()>350&&une()>350)return;
 for(let k=0;k<3;k++){palier(k);for(let i=0;i<5;i++)une();const L=[une(),une(),une(),une(),une()].sort((a,b)=>a-b);J.calib=L[2];if(L[2]<17.5)break}}
function boucle(t){requestAnimationFrame(boucle);if(J.robot)return;const ms=t-der;if(J.leger&&ms<10.5)return;der=t;if(document.hidden)return;if(!J.pause&&ms<120&&J.reg.qual==='auto')rythme(ms);const dt=Math.min(.05,Math.max(.001,ms/1000));if(!J.pause&&!J.pauseChoix){const n=dt>.026?2:1;for(let i=0;i<n;i++)J.pas(dt/n)}else J.cmd.fin();if(J.pauseChoix&&!J.pause){J.k=.2}
 rendu(J.pause?0:dt);J.son.maj()}
addEventListener('resize',()=>{if(!J.I)return;J.I.taille();J.C3.aspect=E.w/E.h;J.C3.updateProjectionMatrix();J.hud?.taille()});
// ---------- menus
function titre(){J.enJeu=false;J.lieu(null);J.cine=true;J.calme=true;document.body.classList.add('titre');$('continuer').hidden=!J.existe;J.nc=0;J.nv=.8;J.H.armer(true);J.heure('soir');const x=-52,z=150,y=J.C.sol(x,z,99);J.H.place(x,y,z,1.62);J.H.etat='cine';J.H.p.joue('repos',0);const h=E.h>E.w;J.plan([x+2.2,y+1.32,z+2.5],h?[x,y+1.2,z]:[x-.54,y+1.35,z+.6],60,{a2:[x+2.7,y+1.5,z+2.1],f:h?46:42})}
J.titre=titre;
const commence=async n=>{paysage();J.dragon.cache();J.son.demarre();J.son.volume(J.reg.son);J.son.musique(J.reg.mus);J.son.clic();document.body.classList.remove('titre');J.cmd.actif=true;J.enJeu=true;J.calme=false;try{$('vue').requestPointerLock?.()?.catch?.(()=>{})}catch{}
 if(n){const r=J.sauve_.am;J.sauve_={etape:0,fronts:{},pages:[],echos:0,am:{vie:0,energie:0,guide:0,onde:0,bond:0},fin:null};J.H.am=J.sauve_.am;ameliore()}J.sauve();J.hist.lance(J.sauve_.etape)};J.commence=commence;
const pause=on=>{if(!J.enJeu||J.pauseChoix&&on)return;J.pause=on;$('pause').classList.toggle('on',on);document.body.classList.toggle('enpause',on);if(on){document.exitPointerLock?.();majAm();document.querySelectorAll('dd[data-t]').forEach(e=>{e.dataset.c??=e.textContent;e.textContent=J.cmd.tactile?e.dataset.t:e.dataset.c});$('reprendre').focus()}else{J.sauve();if(!J.cmd.tactile)try{$('vue').requestPointerLock?.()?.catch?.(()=>{})}catch{}}};J.metPause=pause;
const AM=[['vie','Cœur de pierre','+35 de vie',4],['energie','Souffle long','+30 d’énergie',4],['guide','Doigt sûr','Les anneaux guidés frappent plus fort et durent plus',4],['onde','Colère sourde','Onde de choc plus large et plus lourde',4],['bond','Pas de géant','Bonds plus hauts, un saut aérien de plus',2]];
function majAm(){const s=J.sauve_;$('echos').textContent=s.echos+' échos';$('ams').replaceChildren(...AM.map(([k,n,d,m])=>{const c=(s.am[k]+1)*30,b=document.createElement('button'),t=document.createElement('strong'),e=document.createElement('span'),i=document.createElement('i');t.textContent=n;e.textContent=d;i.textContent=s.am[k]>=m?'complet':c+' échos';b.append(t,e,i);b.style.setProperty('--n',s.am[k]/m);b.disabled=s.am[k]>=m||s.echos<c;b.onclick=()=>{s.echos-=c;s.am[k]++;ameliore();J.son.objectif();J.sauve();majAm()};return b}));const p=$('pages');p.replaceChildren(...(s.pages.length?s.pages.map(i=>{const l=document.createElement('p');l.textContent=J.hist.PAGES[i][3];return l}):[Object.assign(document.createElement('p'),{textContent:'Aucune page pour l’instant. Elles brillent dans la vallée, les points blancs de la carte.'})]))}
$('nouveau').onclick=()=>commence(true);$('continuer').onclick=()=>commence(false);$('reprendre').onclick=()=>pause(false);$('bPause').onclick=()=>pause(true);$('reprend').onclick=()=>{$('mort').classList.remove('on');J.pauseChoix=false;J.hist.reprend();if(!J.cmd.tactile)try{$('vue').requestPointerLock?.()?.catch?.(()=>{})}catch{}};$('passer').onclick=()=>{J.passe=true};
$('quitter').onclick=()=>{pause(false);J.son.tais();J.sauve();J.run++;J.nettoie();J.existe=J.sauve_.etape>0;J.lieu(null);J.aide();J.objectif();document.exitPointerLock?.();J.cmd.actif=false;titre()};
for(const[i,k,f]of[['rSon','son',v=>J.son.volume(v)],['rMus','mus',v=>J.son.musique(v)],['rVoix','voix',v=>{J.son.voixV=v}],['rSens','sens',v=>J.cmd.sens=v],['rDif','dif',v=>J.dif=v]]){const e=$(i);e.value=J.reg[k];e.oninput=()=>{J.reg[k]=+e.value;f(+e.value);J.sauve()}}J.dif=J.reg.dif;$('rQual').value=J.reg.qual==='basse'?'basse':J.reg.qual;$('rQual').onchange=e=>{J.reg.qual=e.target.value;const I=J.I;if(J.reg.qual==='haute'){I.ratio=1;I.fin=true;I.ms=J.leger?0:4}if(J.reg.qual==='basse'){I.ratio=.6;I.ms=0;I.fin=false}I.taille();J.sauve()};
addEventListener('keydown',e=>{if(e.repeat||!J.enJeu)return;if(['Escape','KeyP','Tab','KeyM'].includes(e.code)){e.preventDefault();pause(!J.pause)}});document.addEventListener('pointerlockchange',()=>{if(document.pointerLockElement)J.verr=true;else if(J.verr&&J.enJeu&&!J.pause&&!J.pauseChoix&&!J.cine&&!J.cmd.tactile&&!J.robot){J.verr=false;pause(true)}});document.addEventListener('visibilitychange',()=>{if(document.hidden&&J.enJeu&&!J.robot)pause(true);if(J.son.ok)document.hidden?J.son.c.suspend():J.son.c.resume()});
charge().catch(e=>{console.error(e);$('chargeTxt').textContent='Chargement impossible : '+(e.message||e)+'. Recharge la page.'});
