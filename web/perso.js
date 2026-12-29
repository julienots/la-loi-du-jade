// Personnages : chargement, squelette calcule a la main, gestes melanges, pans de manteau simules
import * as THREE from 'three';
import {avecLampes,voile,proche} from './lumiere.js';
// avance la profondeur de quelques mm : le tissu gagne toujours sur ce qu'il recouvre
const devant=(m,d)=>{const f=m.onBeforeCompile;m.onBeforeCompile=(s,r)=>{f?.call(m,s,r);s.vertexShader=s.vertexShader.replace('#include <project_vertex>',`#include <project_vertex>\n{vec4 q=projectionMatrix*vec4(mvPosition.xy,min(mvPosition.z+${d.toFixed(3)},-.06),1.);gl_Position.z=q.z/q.w*gl_Position.w;}`)};m.customProgramCacheKey=()=>'devant'+d+m.name;return m};
// huit os par point pour les tissus (three n'en gere que quatre)
const huit=m=>{const f=m.onBeforeCompile,c=m.customProgramCacheKey.bind(m);m.onBeforeCompile=(s,r)=>{f?.call(m,s,r);s.vertexShader='attribute vec4 ji2,wi2;\n'+s.vertexShader.replace('#include <skinbase_vertex>','mat4 bS=mat4(0.);for(int i=0;i<4;i++){bS+=getBoneMatrix(skinIndex[i])*skinWeight[i];if(wi2[i]>0.)bS+=getBoneMatrix(ji2[i])*wi2[i];}').replace('#include <skinnormal_vertex>','objectNormal=(bS*vec4(objectNormal,0.)).xyz;').replace('#include <skinning_vertex>','transformed=(bS*vec4(transformed,1.)).xyz;')};m.customProgramCacheKey=()=>'8os'+c();return m};
const OMBRE8=huit(new THREE.MeshDepthMaterial({depthPacking:THREE.RGBADepthPacking}));
const TL=new THREE.TextureLoader(),V3=THREE.Vector3;
export const ATTENTE=[];const tex=(n,srgb,rep=true)=>{let fait;ATTENTE.push(new Promise(r=>fait=r));const t=TL.load('data/'+n+'.webp',fait,undefined,fait);t.colorSpace=srgb?THREE.SRGBColorSpace:THREE.NoColorSpace;if(rep)t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=4;return t};
async function bin(n){const r=await fetch('data/'+n+'.bin');if(!r.ok)throw Error('fichier manquant : '+n);const b=await r.arrayBuffer(),l=new DataView(b).getUint32(0,true);return[JSON.parse(new TextDecoder().decode(new Uint8Array(b,4,l))),b,4+l]}
export let G=null;const MODELES={},MATS={};
export async function chargeGestes(){const[h,b,o]=await bin('gestes');G=h;G.n=h.os.length;G.ib={};h.os.forEach((x,i)=>G.ib[x]=i);for(const k in h.clips){const c=h.clips[k];c.q=new Int16Array(b.slice(o+c.o,o+c.o+c.f*G.n*8));c.d=new Float32Array(c.d);c.fps??=h.fps;if(c.m)c.m=new Float32Array(c.m);if(c.k)c.k=new Uint8Array(c.k);c.duree=(c.f-1)/c.fps;c.nom=k}
 const bas=new Set(['root']);h.os.forEach(x=>{if(/^(pelvis|upperleg|lowerleg|foot)/.test(x))bas.add(x)});G.brasD=h.os.map(x=>/\.R$/.test(x)&&/^(clavicle|shoulder|upperarm|lowerarm|wrist|finger|metacarpal)/.test(x)?1:0);G.haut=h.os.map(x=>bas.has(x)?0:x==='spine05'?.35:x==='spine04'?.7:1);return G}
const peauShader=m=>{m.onBeforeCompile=s=>{s.fragmentShader=s.fragmentShader.replace('#include <lights_fragment_end>',`#include <lights_fragment_end>
 {float w=pow(1.-saturate(dot(normal,normalize(vViewPosition))),3.);reflectedLight.indirectDiffuse+=diffuseColor.rgb*vec3(.30,.09,.05)*w*.6;}`)}};
const tissuShader=(m,f=.5)=>{m.onBeforeCompile=s=>{s.fragmentShader=s.fragmentShader.replace('#include <lights_fragment_end>',`#include <lights_fragment_end>
 {float w=pow(1.-saturate(dot(normal,normalize(vViewPosition))),3.5);reflectedLight.indirectDiffuse+=(diffuseColor.rgb+.012)*w*${f.toFixed(2)};}`)}};
const DUAN=new Set(['peau','veste','dragon','toile','bord','ceinture','metal','cheveux','yeux','poils']);
// meches melangees : un tirage partiel de l'index eclaircit la chevelure uniformement (ombre, reflet, loin)
function melange(g){const I=g.index.array,n=g.attributes.position.count,p=new Int32Array(n).map((_,i)=>i),R=a=>{while(p[a]!==a)a=p[a]=p[p[a]];return a};for(let i=0;i<I.length;i+=3){const a=R(I[i]);p[R(I[i+1])]=a;p[R(I[i+2])]=a}const M=new Map();for(let i=0;i<I.length;i+=3){const a=R(I[i]);let l=M.get(a);if(!l)M.set(a,l=[]);l.push(I[i],I[i+1],I[i+2])}const L=[...M.values()];let s=7;for(let i=L.length-1;i>0;i--){s=s*16807%2147483647;const j=s%(i+1);[L[i],L[j]]=[L[j],L[i]]}g.setIndex(new THREE.BufferAttribute(new I.constructor(L.flat()),1));g.meches=L.length}
const TEINTES=[null,[.50,.55,.72],[1,.80,.62],[.42,.42,.46],[.72,.86,.70],[1,.58,.54],[.80,.72,.95]];
function mat(k,h8,te=0){const id=k+(h8?8:'')+(te?'t'+te:'');if(MATS[id])return MATS[id];if(te){const b=mat(k,h8),m=b.clone();m.name=b.name;m.onBeforeCompile=b.onBeforeCompile;m.customProgramCacheKey=b.customProgramCacheKey;m.color.setRGB(...TEINTES[te]);return MATS[id]=m}let m;const M=o=>new THREE.MeshStandardMaterial({vertexColors:true,...o}),n2=x=>new THREE.Vector2(x,x);
 if(k==='peau'){m=M({map:tex('duan_peau',1),normalMap:tex('peau_n'),normalScale:n2(.5),roughness:.52});peauShader(m)}
 else if(k==='veste'){m=M({map:tex('brocart',1),normalMap:tex('brocart_n'),normalScale:n2(.85),roughnessMap:tex('brocart_r'),side:THREE.DoubleSide});tissuShader(m,.8)}
 else if(k==='dragon')m=M({map:tex('dragon',1),roughness:.45,metalness:.45,transparent:true,depthWrite:false});
 else if(k==='toile'||k==='bord'||k==='ceinture'){m=M({map:tex('toile',1),normalMap:tex('toile_n'),normalScale:n2(.6),roughness:.88,side:THREE.DoubleSide});tissuShader(m,.7)}
 else if(k==='arme')m=M({roughness:.34,metalness:.55});
 else if(k==='metal')m=M({roughness:.42,metalness:.45});
 else if(k==='cheveux'){m=M({roughness:.5,side:THREE.DoubleSide,envMapIntensity:.30})}
 else if(k==='yeux')m=M({map:tex('oeil',1),roughness:.1,alphaTest:.5});
 else if(k==='poils')m=M({map:tex('poils',1),roughness:.7,transparent:true,depthWrite:false,side:THREE.DoubleSide});
 else if(k.startsWith('peau_')){m=M({map:tex(k,1),roughness:.55});peauShader(m)}
 else m=M({map:tex(k,1),roughness:.78,alphaTest:.42,side:THREE.DoubleSide});
 m.name=k.startsWith('peau_')?'peau_':k.startsWith('atlas')?'atlas':k;avecLampes(m);if(DUAN.has(k))proche(m);else voile(m,.42);if(k==='veste'||k==='bord')devant(m,k==='bord'?.015:.012);else if(k==='dragon'||k==='metal')devant(m,.02);else if(k==='ceinture')devant(m,.026);if(h8)huit(m);return MATS[id]=m}
export async function chargeModele(n){if(MODELES[n])return MODELES[n];const[h,b,o]=await bin(n),nb=G.n+(h.pans?h.pans.n*h.pans.r:0);h.nb=nb;h.geos=h.mailles.map(m=>{const g=new THREE.BufferGeometry(),A=(T,[p,c])=>new T(b,o+p,c);
  g.setAttribute('position',new THREE.BufferAttribute(A(Float32Array,m.p),3));g.setAttribute('normal',new THREE.BufferAttribute(A(Int8Array,m.no),4,true));g.setAttribute('uv',new THREE.BufferAttribute(A(Float32Array,m.u),2));const c=new THREE.BufferAttribute(A(Uint8Array,m.c),4,true);g.setAttribute('color',c);g.setAttribute('skinIndex',new THREE.BufferAttribute(A(Uint8Array,m.j),4));g.setAttribute('skinWeight',new THREE.BufferAttribute(A(Uint8Array,m.w),4,true));if(m.j2){g.setAttribute('ji2',new THREE.BufferAttribute(A(Uint8Array,m.j2),4));g.setAttribute('wi2',new THREE.BufferAttribute(A(Uint8Array,m.w2),4,true))}g.setIndex(new THREE.BufferAttribute(A(m.i32?Uint32Array:Uint16Array,m.i),1));if(m.mo){g.morphAttributes.position=[new THREE.BufferAttribute(A(Float32Array,m.mo),3)];g.morphTargetsRelative=true}else if(m.vi){const n=m.n*3;g.morphAttributes.position=[0,1,2,3,4].map(k=>new THREE.BufferAttribute(new Int16Array(b,o+m.vi[0]+k*n*2,n),3,true));g.morphTargetsRelative=true;g.userData.vis=1}g.boundingSphere=new THREE.Sphere(new V3(0,0,0),2);return g});h.mailles.forEach(m=>mat(m.mat,!!m.j2));await Promise.all(ATTENTE);return MODELES[n]=h}
const N_=[0,0,0],STATION=/^(repos|attend|garde|calme|parle|e_repos|e_garde)/;
const Id=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],_q=new Float32Array(4);
export class Perso{
 constructor(nom,{ech=1,ombre=true,teinte=0}={}){const h=this.h=MODELES[nom];this.nom=nom;const n=G.n;this.nb=h.nb;this.H=h.H;this.ech=ech;this.Rl=new Float32Array(n*4);this.Rw=new Float32Array(n*4);this.P=new Float32Array(n*3);this.dep=[0,0,0];
  const k=THREE.MathUtils.ceilPowerOfTwo(Math.ceil(Math.sqrt(h.nb*4))/4)*4,cote=Math.max(k,4);this.M=new Float32Array(cote*cote*4);for(let i=0;i<h.nb;i++)this.M.set(Id,i*16);const T=new THREE.DataTexture(this.M,cote,cote,THREE.RGBAFormat,THREE.FloatType);T.needsUpdate=true;this.T=T;
  const sk={bones:[],boneInverses:[],boneMatrices:this.M,boneTexture:T,frame:-1,update(){},computeBoneTexture(){return this},dispose(){T.dispose()}};this.o=new THREE.Group();this.c=new THREE.Group();this.o.add(this.c);this.c.scale.setScalar(ech);this.c.position.y=-h.bas*ech;this.mesh={};
  h.geos.forEach((g,i)=>{const m=h.mailles[i],s=new THREE.SkinnedMesh(g,mat(m.mat,!!m.j2,m.nom==='tenue'?teinte:0));if(m.j2)s.customDepthMaterial=OMBRE8;s.bindMode='detached';s.skeleton=sk;s.bindMatrix.identity();s.bindMatrixInverse.identity();s.frustumCulled=false;s.boundingSphere=new THREE.Sphere(new V3(0,0,0),2);s.castShadow=ombre&&!['yeux','poils'].includes(m.nom);s.receiveShadow=true;s.name=m.nom;this.c.add(s);this.mesh[m.nom]=s;if(m.nom==='cheveux'&&g.index.count>6e4){if(!g.meches)melange(g);const N=g.index.count,t=f=>Math.floor(N*f/3)*3;s.onBeforeShadow=()=>g.setDrawRange(0,t(.3));s.onAfterShadow=()=>g.setDrawRange(0,t(this.touffe));s.layers.set(2);const r=new THREE.SkinnedMesh(g.r??=Object.assign(g.clone(),{boundingSphere:g.boundingSphere}),s.material);g.r.setDrawRange(0,t(.22));for(const k of['bindMode','skeleton','frustumCulled','boundingSphere'])r[k]=s[k];r.bindMatrix.identity();r.bindMatrixInverse.identity();r.layers.set(1);this.c.add(r);this.touffe=1;this.coupe=f=>{this.touffe=f;g.setDrawRange(0,t(f))}}});
  this.drape=0;this.pistes=[];this.sur=null;this.k=h.han/G.han;this.regard=[0,0];this.rl=[0,0];this.rm=[0,0];this.res=[0,0,0,0];this.penche=[0,0];this.pli=[0,0];this.av=[0,0];this.creux=0;this.ancre=0;this.sol=null;this.appui=[0,1].map(()=>({on:0,x:0,z:0,h:0,lx:0,lz:0,p:0,ox:0,oz:0,l:0}));this.courbe=0;this.bras=0;this.mains={L:{x:new V3(),w:0,b:0,v:9},R:{x:new V3(),w:0,b:0,v:9}};this.enc={L:[0,0],R:[0,0]};if(h.pans)this.initPans();this.joue('repos' in G.clips?'repos':Object.keys(G.clips)[0],0);this.maj(0)}
 // pistes : fondu enchaine entre gestes plein corps
 joue(n,fondu=.18,{boucle,vit=1,t=0,force=false,debut=0}={}){const c=G.clips[n],a=this.pistes[this.pistes.length-1];if(a&&a.c===c&&!force){a.vit=vit;return a}const p={c,t:t+debut,vit,boucle:boucle??(c.v!==undefined||/repos|garde\d?$|^air|plane|genou|pleure|recoit|vise|doigt$|peur|rend|parle|parapluie|calme/.test(n)),w:fondu?0:1,f:fondu};if(!fondu)this.pistes.length=0;this.pistes.push(p);if(this.pistes.length>4)this.pistes.shift();return p}
 // couche haute : tirer en marchant, etc.
 couche(n,{vit=1,fin=.18}={}){this._cede();this.sur={c:G.clips[n],t:0,vit,fin};return this.sur}
 // couche haute tenue tant qu'on ne la lache pas (viser en marchant)
 tient(n){if(n){if(!this.sur||this.sur.c!==G.clips[n]){this._cede();this.sur={c:G.clips[n],t:0,vit:1,tenu:true,boucle:true,w:0}}}else if(this.sur?.tenu)this.sur.tenu=false}
 // la couche precedente s'efface au lieu de disparaitre
 _cede(){const s=this.sur;if(s&&(s.e??s.w??0)>.05)this.sous={...s,w:Math.min(1,s.e??s.w)}}
 get piste(){return this.pistes[this.pistes.length-1]}
 fini(){const p=this.piste;return!p.boucle&&p.t>=p.c.duree}
 _ech(p,w,prem,mk){const c=p.c,F=c.fps,n=G.n,sg=p.sg??=new Int8Array(n);let x=p.t*F,m=c.f-1;x=p.boucle?((x%m)+m)%m:Math.min(Math.max(x,0),m);const i=Math.min(x|0,m-1),f=x-i,a=i*n*4,b=a+n*4,q=c.q,R=this.Rl;
  for(let j=0;j<n;j++){const wj=mk?w*mk[j]:w,A=a+j*4,B=b+j*4,o=j*4;if(wj<=0&&!prem)continue;let s=q[A]*q[B]+q[A+1]*q[B+1]+q[A+2]*q[B+2]+q[A+3]*q[B+3]<0?-1:1;let X=q[A]*(1-f)+q[B]*f*s,Y=q[A+1]*(1-f)+q[B+1]*f*s,Z=q[A+2]*(1-f)+q[B+2]*f*s,W=q[A+3]*(1-f)+q[B+3]*f*s,l=1/Math.hypot(X,Y,Z,W);X*=l;Y*=l;Z*=l;W*=l;
   if(prem){R[o]=X;R[o+1]=Y;R[o+2]=Z;R[o+3]=W}else{const e=R[o]*X+R[o+1]*Y+R[o+2]*Z+R[o+3]*W;s=sg[j];if(!s||e>.8||e<-.8)s=sg[j]=e<0?-1:1;const u=1-wj,v=wj*s;X=R[o]*u+X*v;Y=R[o+1]*u+Y*v;Z=R[o+2]*u+Z*v;W=R[o+3]*u+W*v;l=1/Math.hypot(X,Y,Z,W);R[o]=X*l;R[o+1]=Y*l;R[o+2]=Z*l;R[o+3]=W*l}}
  if(!mk){const d=this.dep,D=c.d;for(let k=0;k<3;k++){const y=(D[i*3+k]*(1-f)+D[i*3+3+k]*f)*this.k;d[k]=prem?y:d[k]*(1-w)+y*w}}}
 _plus(j,ax,ay,az,ang){const o=j*4,R=this.Rl,s=Math.sin(ang/2),c=Math.cos(ang/2),x=ax*s,y=ay*s,z=az*s,X=R[o],Y=R[o+1],Z=R[o+2],W=R[o+3];R[o]=c*X+x*W+y*Z-z*Y;R[o+1]=c*Y-x*Z+y*W+z*X;R[o+2]=c*Z+x*Y-y*X+z*W;R[o+3]=c*W-x*X-y*Y-z*Z}
 maj(dt,mondePans=true){const L=this.pistes;for(const p of L){p.t+=dt*p.vit;if(p.w<1)p.w=Math.min(1,p.w+dt/p.f)}let d=0;for(let i=L.length-1;i>0;i--)if(L[i].w>=1){d=i;break}if(d)L.splice(0,d);
  L.forEach((p,i)=>{const w=p.w;this._ech(p,i?w*w*(3-2*w):1,!i)});
  if(this.sous){const s=this.sous;s.w-=dt*4.2;if(s.w<=0)this.sous=null;else{const w=Math.min(1,s.w);this._ech(s,w*w*(3-2*w),false,G.haut)}}
  if(this.sur?.boucle){const s=this.sur;s.t+=dt;s.w+=((s.tenu?this.surMax||1.02:-.05)-s.w)*(1-Math.exp(-dt*14));s.e=s.w;if(s.w<=.01&&!s.tenu)this.sur=null;else this._ech(s,Math.min(1,s.w),false,G.haut)}
  else if(this.sur){const s=this.sur;s.t+=dt*s.vit;const e=Math.min(1,s.t/.06),r=Math.min(1,(s.c.duree-s.t)/s.fin);s.e=e*Math.min(1,r);if(r<=0)this.sur=null;else this._ech(s,s.e,false,G.haut)}
  if(this.brasD){const g=this.garde_??={c:G.clips.parapluie,t:.3,boucle:true};this._ech(g,this.brasD,false,G.brasD)}
  if(this.mesh.arme?.visible&&/rend|pleure|genou/.test(this.piste.c.nom))this.mesh.arme.visible=false;
  if(this.h.poing&&this.mesh.arme?.visible){const R=this.Rl,c=this.piste.c.nom,k=/garde|avance|recule|cote_|repos|course|calme|parle/.test(c)?1:0;this.bg=(this.bg??k)+(k-(this.bg??k))*(1-Math.exp(-dt*(k?7:20)));if(this.bg>.01){const g=this.garde_??={c:G.clips.calme,t:.3+Math.random()*2,boucle:true},e=this.bg*(/course/.test(c)?.55:1),l=/repos|calme|parle/.test(c)?.25:1;this.fl=(this.fl??l)+(l-(this.fl??l))*(1-Math.exp(-dt*7));g.t+=dt;this._ech(g,e,false,G.brasD);this._plus(G.ib['upperarm01.R'],1,0,0,-.38*e*this.fl);this._plus(G.ib['lowerarm01.R'],1,0,0,-1.05*e*this.fl)}for(const[j,x,y,z,w]of this.h.poing){R[j*4]=x;R[j*4+1]=y;R[j*4+2]=z;R[j*4+3]=w}}
  const I=G.ib,a=1-Math.exp(-dt*9);this.rl[0]+=(this.regard[0]-this.rl[0])*a;this.rl[1]+=(this.regard[1]-this.rl[1])*a;const[y,x]=this.rl;if(y||x)for(const[b,k]of[['neck01',.25],['neck02',.25],['head',.5]]){this._plus(I[b],0,1,0,y*k);this._plus(I[b],1,0,0,x*k)}
  if(this.bras){this._plus(I['clavicle.R'],1,0,0,this.bras*.25);this._plus(I['upperarm01.R'],1,0,0,this.bras*.75)}
  {const d=this.nom==='duan'&&/^(repos|attend)/.test(this.piste.c.nom)?1:0;this.dr=(this.dr??d)+(d-(this.dr??d))*(1-Math.exp(-dt*4));if(this.dr>.01){this._plus(I.spine05,1,0,0,.075*this.dr);this._plus(I.spine03,1,0,0,.045*this.dr);this._plus(I.neck01,1,0,0,-.05*this.dr)}}
  if(this.courbe){this._plus(I.spine03,1,0,0,this.courbe*.5);this._plus(I.spine02,1,0,0,this.courbe*.5)}
  for(const s of'LR'){const e=this.enc[s];if(e[0]||e[1]){for(let k=0;k<3;k++){const h=Math.min(dt,.06)/3;e[1]+=(-420*e[0]-24*e[1])*h;e[0]+=e[1]*h}if(Math.abs(e[0])+Math.abs(e[1])<.002)e[0]=e[1]=0;const a=Math.max(-.5,Math.min(.6,e[0]));this._plus(I['clavicle.'+s],1,0,0,-a*.10);this._plus(I['upperarm01.'+s],1,0,0,a*.62);this._plus(I['lowerarm01.'+s],1,0,0,-a*.85);this._plus(I.spine01,0,1,0,(s==='L'?-1:1)*a*.10)}}
  this.elan(dt);
  // chaine : quaternions monde + position de l'articulation
  const n=G.n,R=this.Rl,W=this.Rw,P=this.P,H=this.H,par=G.par,M=this.M;
  for(let j=0;j<n;j++){const o=j*4,p=par[j];let X=R[o],Y=R[o+1],Z=R[o+2],w=R[o+3];
   if(p<0){P[j*3]=H[j*3]+this.dep[0];P[j*3+1]=H[j*3+1]+this.dep[1];P[j*3+2]=H[j*3+2]+this.dep[2]}
   else{const q=p*4,a=W[q],b=W[q+1],c=W[q+2],e=W[q+3];const nx=e*X+a*w+b*Z-c*Y,ny=e*Y-a*Z+b*w+c*X,nz=e*Z+a*Y-b*X+c*w,nw=e*w-a*X-b*Y-c*Z;X=nx;Y=ny;Z=nz;w=nw;const vx=H[j*3]-H[p*3],vy=H[j*3+1]-H[p*3+1],vz=H[j*3+2]-H[p*3+2],tx=2*(b*vz-c*vy),ty=2*(c*vx-a*vz),tz=2*(a*vy-b*vx);P[j*3]=P[p*3]+vx+e*tx+b*tz-c*ty;P[j*3+1]=P[p*3+1]+vy+e*ty+c*tx-a*tz;P[j*3+2]=P[p*3+2]+vz+e*tz+a*ty-b*tx}
   W[o]=X;W[o+1]=Y;W[o+2]=Z;W[o+3]=w;this._mat(j,X,Y,Z,w,P[j*3],P[j*3+1],P[j*3+2],H[j*3],H[j*3+1],H[j*3+2])}
  if(this.ancre)this.cale(dt);
  for(const s of'LR'){const m=this.mains[s];m.b+=(m.w-m.b)*(1-Math.exp(-dt*m.v));if(m.b>.004)this._main(s,m.x,m.b*m.b*(3-2*m.b))}
  {const c=/repos|marche|genou|cote|parle|calme/.test(this.piste.c.nom)?.55:1;this.drape+=(c-this.drape)*(1-Math.exp(-dt*7));for(const k in this.mesh){const f=this.mesh[k].morphTargetInfluences;if(f&&f.length&&!this.mesh[k].geometry.userData.vis)f[0]=this.drape}}
  this.visage(dt);
  if(this.pan)this.majPans(dt);this.T.needsUpdate=true}
 // visage : parole, clignements, humeur (triste, colere, sourire de 0 a 1)
 visage(dt){const v=this.vi??={c:Math.random()*4,b:0,f:[0,0,0,0,0]},c=this.piste.c.nom,h=this.humeur||N_;v.c-=dt;if(v.c<0){v.c=1.8+Math.random()*3.6;v.b=1;if(Math.random()<.16)v.c=.32}v.b=Math.max(0,v.b-dt*5.2);const cri=c==='cri'&&this.piste.t>.9&&this.piste.t<2.6?1:0,pl=c==='pleure'?1:0,ko=this.eteint||0,cl=Math.sin(Math.min(1,v.b)*Math.PI),t=[Math.max(this.parle||0,cri,/^e_(coup|lame|vole)/.test(c)?.35:0)*(1-ko*.7),Math.max(cl,ko,pl*.62,cri*.45),Math.max(h[0],pl,/peur|rend/.test(c)?.9:0),Math.max(h[1],cri*.9,/^(e_garde|e_coup|e_lame|coup|lourd|onde|garde|doigt)/.test(c)?.8:0)*(1-pl),h[2]*(1-pl)*(1-cri)],a=1-Math.exp(-dt*5),p=1-Math.exp(-dt*26);for(let i=0;i<5;i++)v.f[i]+=(t[i]-v.f[i])*(i===1?1-Math.exp(-dt*40):i?a:p);for(const k in this.mesh){const m=this.mesh[k];if(m.geometry.userData.vis)for(let i=0;i<5;i++)m.morphTargetInfluences[i]=v.f[i]<.004?0:v.f[i]}}
 // un coup recu : le buste et la tete partent puis reviennent, comme un ressort amorti (repere du personnage)
 choc(lx,lz,f=1){const r=this.res;r[2]+=lx*f;r[3]+=lz*f}
 // deplacement de la capture (m/s, repere du personnage), inertie du corps, penche dans les virages
 elan(dt){const p=this.piste,c=p.c,m=c.m,v=this.rm;v[0]=v[1]=0;if(m&&!p.boucle&&p.t<c.duree){const i=Math.min(p.t*c.fps|0,c.f-2),q=c.fps*p.vit*this.k*this.ech;v[0]=(m[i*2+2]-m[i*2])*q;v[1]=(m[i*2+3]-m[i*2+1])*q}
  const r=this.res;if(r[0]||r[1]||r[2]||r[3]){for(let n=Math.max(1,Math.ceil(dt/.012)),h=Math.min(dt,.1)/n;n-->0;){r[2]+=(-170*r[0]-15*r[2])*h;r[3]+=(-170*r[1]-15*r[3])*h;r[0]+=r[2]*h;r[1]+=r[3]*h}const I=G.ib,a=Math.max(-.7,Math.min(.7,r[1])),b=Math.max(-.6,Math.min(.6,r[0]));for(const[o,k]of RES){this._plus(I[o],1,0,0,a*k);this._plus(I[o],0,0,1,-b*k)}if(Math.abs(r[0])+Math.abs(r[1])+Math.abs(r[2])+Math.abs(r[3])<.004)r.fill(0)}
  const w=this.pli,[R,T]=this.penche;w[0]+=(R-w[0])*(1-Math.exp(-dt*6));w[1]+=(T-w[1])*(1-Math.exp(-dt*6));if(Math.abs(w[0])+Math.abs(w[1])>.002){const h=.93;this._plus(0,0,0,1,w[0]);this._plus(0,1,0,0,w[1]);this.dep[0]-=Math.sin(w[0])*h;this.dep[2]+=Math.sin(w[1])*h;this.dep[1]+=(Math.cos(w[0])*Math.cos(w[1])-1)*h}
  if(this.ancre)this.dep[1]+=this.creux}
 // ancrage des pieds : au contact, le pied reste ou il s'est pose ; il epouse aussi trottoirs et marches
 cale(dt){const L=this.appui,p=this.piste,c=p.c,O=this.o.position,e=this.ech,y=this.o.rotation.y,S=Math.sin(y),K=Math.cos(y),P=this.P;let bit=0;if(c.k&&this.ancre!==2){let i=Math.round(p.t*c.fps);i=p.boucle?((i%(c.f-1))+c.f-1)%(c.f-1):Math.min(i,c.f-1);bit=c.k[i]}
  if(Math.hypot(O.x-this.av[0],O.z-this.av[1])>1.2)for(const a of L)a.on=a.x=a.z=a.h=a.p=a.l=0;this.av[0]=O.x;this.av[1]=O.z;let bas=0;
  for(let s=0;s<2;s++){const a=L[s],f=JB[s],j=G.ib[f[4]]*3,wx=O.x+(P[j]*K+P[j+2]*S)*e,wz=O.z+(P[j+2]*K-P[j]*S)*e;
   // debout : si le corps a glisse plus loin que ses appuis, il se recale par de vrais petits pas, un pied apres l'autre
   if(STATION.test(c.nom)&&this.ancre!==2){const b=L[1-s];
    if(a.p>0){a.p=Math.max(0,a.p-dt/a.T);const u=1-a.p,k=1-u*u*(3-2*u);a.x=a.ox*k;a.z=a.oz*k;a.l=Math.sin(Math.PI*u)*a.haut;if(!a.p){a.on=1;a.lx=wx;a.lz=wz;a.x=a.z=a.l=0}}
    else{if(!a.on){a.on=1;a.lx=wx+a.x;a.lz=wz+a.z}const X=a.lx-wx,Z=a.lz-wz,d=Math.hypot(X,Z);a.x=X;a.z=Z;if(d>.05&&!(b.p>.35)&&(p.w>.55||d>.2)&&d>=Math.hypot(b.x,b.z)*(b.p?0:.999)||d>.45){const m=Math.min(1,.45/d);a.ox=X*m;a.oz=Z*m;a.x=a.ox;a.z=a.oz;a.p=1;a.on=0;a.T=.20+Math.min(.12,d*.35);a.haut=.018+Math.min(.05,d*.18)}}}
   else if(a.p=a.l=0,bit>>s&1){if(!a.on){a.on=1;a.lx=wx+a.x;a.lz=wz+a.z}const X=a.lx-wx,Z=a.lz-wz;if(Math.hypot(X,Z)>.26)a.on=0;else{a.x=X;a.z=Z}}else a.on=0;if(!a.on){const q=Math.exp(-dt*12);a.x*=q;a.z*=q}
   let h=0;if(this.sol&&this.ancre!==2&&!/vole|mort|releve|esquive$/.test(c.nom)){h=this.sol(wx+a.x,wz+a.z,O.y)-O.y;if(!(h>-.34&&h<.34))h=0}a.h+=(h-a.h)*(1-Math.exp(-dt*(a.on?22:12)));bas=Math.min(bas,a.h)}
  const cr=this.creux;for(let s=0;s<2;s++){const a=L[s];if(Math.abs(a.x)+Math.abs(a.z)>.002||Math.abs(a.h+a.l-cr)>.002)this._jambe(JB[s],(a.x*K-a.z*S)/e,(a.h+a.l)/e-cr,(a.x*S+a.z*K)/e)}
  this.creux+=(bas/e-cr)*(1-Math.exp(-dt*12))}
 // un anneau vient de claquer sur l'avant-bras : le bras encaisse et revient
 encaisse(s,f=1){this.enc[s][1]+=f*7}
 // la main va se poser a un point du monde ; la main et les doigts suivent l'avant-bras
 _main(s,x,w){const I=G.ib,P=this.P,n=I['wrist.'+s],t=_e1.copy(x).applyMatrix4(_M.copy(this.c.matrixWorld).invert()),dx=(t.x-P[n*3])*w,dy=(t.y-P[n*3+1])*w,dz=(t.z-P[n*3+2])*w;this._jambe(BR[s],dx,dy,dz,G['doigts'+s]??=G.par.map((p,j)=>{let a=j;while(a>=0&&a!==n)a=G.par[a];return a===n&&j!==n?j:-1}).filter(j=>j>=0))}
 // deux os : la hanche et le genou tournent pour que la cheville arrive a sa place decalee de (dx,dy,dz)
 _jambe(N,dx,dy,dz,suite){const I=G.ib,P=this.P,v=(n,o)=>o.fromArray(P,I[n]*3),A=v(N[0],_a),g=v(N[2],_b),F=v(N[4],_c1),T=_c2.copy(F);T.x+=dx;T.y+=dy;T.z+=dz;const l1=A.distanceTo(g),l2=g.distanceTo(F),u=_c3.subVectors(T,A),D=Math.min(u.length(),(l1+l2)*.998);u.normalize();const q=_c4.subVectors(g,A);q.addScaledVector(u,-q.dot(u));if(q.lengthSq()<1e-6)return;q.normalize();const x=(l1*l1-l2*l2+D*D)/(2*D),h=Math.sqrt(Math.max(0,l1*l1-x*x));const g2=_c5.copy(A).addScaledVector(u,x).addScaledVector(q,h),f2=_c6.copy(A).addScaledVector(u,D);
  const R1=_Q.setFromUnitVectors(_c7.subVectors(g,A).normalize(),_c8.subVectors(g2,A).normalize());const t=_c7.subVectors(F,g).applyQuaternion(R1).normalize();const R2=_Q2.setFromUnitVectors(t,_c8.subVectors(f2,g2).normalize()).multiply(R1);
  const pose=(n,R,o0,o1)=>{const j=typeof n==='number'?n:I[n],o=j*4,i=j*3,W=this.Rw,H=this.H;_Q3.set(W[o],W[o+1],W[o+2],W[o+3]);if(R)_Q3.premultiply(R);W[o]=_Q3.x;W[o+1]=_Q3.y;W[o+2]=_Q3.z;W[o+3]=_Q3.w;_c9.fromArray(P,i).sub(o0);if(R)_c9.applyQuaternion(R);_c9.add(o1);P[i]=_c9.x;P[i+1]=_c9.y;P[i+2]=_c9.z;this._mat(j,_Q3.x,_Q3.y,_Q3.z,_Q3.w,P[i],P[i+1],P[i+2],H[i],H[i+1],H[i+2])};
  const A0=_d1.copy(A),G0=_d2.copy(g),G2=_d3.copy(g2),F0=_d4.copy(F),F2=_d5.copy(f2);pose(N[0],R1,A0,A0);pose(N[1],R1,A0,A0);pose(N[2],R2,G0,G2);pose(N[3],R2,G0,G2);pose(N[4],suite?R2:null,F0,F2);if(suite)for(const j of suite)pose(j,R2,F0,F2)}
 _mat(j,x,y,z,w,px,py,pz,hx,hy,hz){const M=this.M,o=j*16,xx=2*x*x,yy=2*y*y,zz=2*z*z,xy=2*x*y,xz=2*x*z,yz=2*y*z,wx=2*w*x,wy=2*w*y,wz=2*w*z,a=1-yy-zz,b=xy+wz,c=xz-wy,d=xy-wz,e=1-xx-zz,f=yz+wx,g=xz+wy,h=yz-wx,i=1-xx-yy;M[o]=a;M[o+1]=b;M[o+2]=c;M[o+4]=d;M[o+5]=e;M[o+6]=f;M[o+8]=g;M[o+9]=h;M[o+10]=i;M[o+12]=px-(a*hx+d*hy+g*hz);M[o+13]=py-(b*hx+e*hy+h*hz);M[o+14]=pz-(c*hx+f*hy+i*hz)}
 os(n,out=new V3(),lx=0,ly=0,lz=0){const j=typeof n==='number'?n:G.ib[n],o=j*4,W=this.Rw,P=this.P;out.set(lx,ly,lz);if(lx||ly||lz)out.applyQuaternion(this._qt(j));out.x+=P[j*3];out.y+=P[j*3+1];out.z+=P[j*3+2];return out.applyMatrix4(this.c.matrixWorld)}
 _qt(j,q=_Q){const W=this.Rw,o=j*4;return q.set(W[o],W[o+1],W[o+2],W[o+3])}
 osQuat(n,q=new THREE.Quaternion()){this._qt(G.ib[n],q);return q.premultiply(this.o.quaternion)}
 // ---- manteau : chaines verlet en espace monde, collisions jambes
 initPans(){const p=this.h.pans,N=p.n,K=p.r+1;this.pan={N,K,r:new Float32Array(p.pts),x:new Float64Array(N*K*3),v:new Float64Array(N*K*3),init:false,L:[]};for(let k=1;k<K;k++)this.pan.L.push(Math.hypot(...[0,1,2].map(i=>p.pts[k*3+i]-p.pts[(k-1)*3+i])));this.pan.tr=[];for(let c=0;c<N-1;c++)for(let k=0;k<K;k++){const a=(c*K+k)*3,b=a+K*3;this.pan.tr.push(Math.hypot(p.pts[a]-p.pts[b],p.pts[a+1]-p.pts[b+1],p.pts[a+2]-p.pts[b+2]))}}
 majPans(dt){{const q=this.pan;q.acc=(q.acc||0)+dt;if(q.init&&q.acc<.0075)dt=0;else{dt=q.acc;q.acc=0}}const p=this.pan,{N,K,r,x,v}=p,c=this.c;this.o.updateMatrixWorld(true);const E=c.matrixWorld.elements,Ei=_M.copy(c.matrixWorld).invert().elements,ib=G.ib,M=this.M,H=this.H;const hb=ib.spine05*16,hr=0;
  const w=(m,X,Y,Z,o,i)=>{o[i]=m[0]*X+m[4]*Y+m[8]*Z+m[12];o[i+1]=m[1]*X+m[5]*Y+m[9]*Z+m[13];o[i+2]=m[2]*X+m[6]*Y+m[10]*Z+m[14]},t=_t;
  const jg=ib['upperleg01.L']*16,jd=ib['upperleg01.R']*16;const rac=(i,o,j)=>{const m=M,h=hr;const X=r[i],Y=r[i+1],Z=r[i+2];t[0]=m[h]*X+m[h+4]*Y+m[h+8]*Z+m[h+12];t[1]=m[h+1]*X+m[h+5]*Y+m[h+9]*Z+m[h+13];t[2]=m[h+2]*X+m[h+6]*Y+m[h+10]*Z+m[h+14];const kk=(i/3)%K;if(kk){const l=X>0?jg:jd;let f=Math.min(1,Math.abs(X)/.13)*(Z>0?.92:.62)*(kk===1?.7:1);const u=m[l]*X+m[l+4]*Y+m[l+8]*Z+m[l+12],a=m[l+1]*X+m[l+5]*Y+m[l+9]*Z+m[l+13],b=m[l+2]*X+m[l+6]*Y+m[l+10]*Z+m[l+14];t[0]+=(u-t[0])*f;t[1]+=(a-t[1])*f;t[2]+=(b-t[2])*f}w(E,t[0],t[1],t[2],o,j)};
  if(!p.init||Math.hypot(x[0]-E[12],x[2]-E[14])>3){for(let i=0;i<N*K*3;i+=3){rac(i,x,i);v[i]=v[i+1]=v[i+2]=0}p.init=true}
  const e=E[5],cap=[];for(const s of'LR'){const a=ib['upperleg01.'+s]*3,b=ib['lowerleg01.'+s]*3,f=ib['foot.'+s]*3,P=this.P,A=[0,0,0],B=[0,0,0],C=[0,0,0];w(E,P[a],P[a+1],P[a+2],A,0);w(E,P[b],P[b+1],P[b+2],B,0);w(E,P[f],P[f+1],P[f+2],C,0);cap.push([A,B,.118*e],[B,C,.085*e])}
  const ss=dt>0?Math.min(3,Math.ceil(dt/.0085)):0,h=ss?Math.min(dt,.05)/ss:0,sol=this.o.position.y+.03,ro=_t2;const av=[M[8]*E[0]+M[10]*E[8],0,M[8]*E[2]+M[10]*E[10]];{const l=Math.hypot(av[0],av[2])||1;av[0]/=l;av[2]/=l}
  for(let q=0;q<ss;q++){const am=Math.exp(-h*5.5);for(let c0=0;c0<N;c0++){rac(c0*K*3,x,c0*K*3);
    for(let k=1;k<K;k++){const i=(c0*K+k)*3;_o[0]=x[i];_o[1]=x[i+1];_o[2]=x[i+2];rac(i,ro,0);const rap=(k===1?70:k===2?22:9)*h*h;v[i]*=am;v[i+1]*=am;v[i+2]*=am;v[i+1]-=9.8*h;x[i]+=v[i]*h+(ro[0]-x[i])*rap;x[i+1]+=v[i+1]*h+(ro[1]-x[i+1])*rap;x[i+2]+=v[i+2]*h+(ro[2]-x[i+2])*rap;
     for(const[A,B,R]of cap){const dx=B[0]-A[0],dy=B[1]-A[1],dz=B[2]-A[2];let u=((x[i]-A[0])*dx+(x[i+1]-A[1])*dy+(x[i+2]-A[2])*dz)/(dx*dx+dy*dy+dz*dz);u=u<0?0:u>1?1:u;const X=x[i]-A[0]-dx*u,Y=x[i+1]-A[1]-dy*u,Z=x[i+2]-A[2]-dz*u,l=Math.hypot(X,Y,Z);if(l<R){const b_=X*av[0]+Y*av[1]+Z*av[2],g=Math.min(.05,-b_+Math.sqrt(Math.max(0,b_*b_-l*l+R*R)));x[i]+=av[0]*g;x[i+2]+=av[2]*g;_o[0]+=av[0]*g*.92;_o[2]+=av[2]*g*.92}}
     if(x[i+1]<sol)x[i+1]=sol;
     const j=i-3,X=x[i]-x[j],Y=x[i+1]-x[j+1],Z=x[i+2]-x[j+2],l=Math.hypot(X,Y,Z)||1,g=p.L[k-1]*e/l;x[i]=x[j]+X*g;x[i+1]=x[j+1]+Y*g;x[i+2]=x[j+2]+Z*g;
     v[i]=(x[i]-_o[0])/h;v[i+1]=(x[i+1]-_o[1])/h;v[i+2]=(x[i+2]-_o[2])/h;const vm=Math.hypot(v[i],v[i+1],v[i+2]);if(vm>7){const f=7/vm;v[i]*=f;v[i+1]*=f;v[i+2]*=f}}}
   for(let c0=0;c0<N-1;c0++)for(let k=1;k<K;k++){const i=(c0*K+k)*3,j=i+K*3,L0=p.tr[c0*K+k]*e,X=x[j]-x[i],Y=x[j+1]-x[i+1],Z=x[j+2]-x[i+2],l=Math.hypot(X,Y,Z)||1,mi=L0*.55,ma=L0*1.25;if(l>ma||l<mi){const g=(l-(l>ma?ma:mi))/l*.5;x[i]+=X*g;x[i+1]+=Y*g;x[i+2]+=Z*g;x[j]-=X*g;x[j+1]-=Y*g;x[j+2]-=Z*g}}}
  // os des pans : aligne repos -> simule (espace modele)
  const y=_y;for(let i=0;i<N*K*3;i+=3)w(Ei,x[i],x[i+1],x[i+2],y,i);const W=this.Rw;
  for(let c0=0;c0<N;c0++)for(let k=0;k<K-1;k++){const i=(c0*K+k)*3;_a.set(r[i+3]-r[i],r[i+4]-r[i+1],r[i+5]-r[i+2]).normalize();_Q2.set(W[0],W[1],W[2],W[3]);_a.applyQuaternion(_Q2);_b.set(y[i+3]-y[i],y[i+4]-y[i+1],y[i+5]-y[i+2]).normalize();_Q.setFromUnitVectors(_a,_b).multiply(_Q2);this._mat(G.n+c0*(K-1)+k,_Q.x,_Q.y,_Q.z,_Q.w,y[i],y[i+1],y[i+2],r[i],r[i+1],r[i+2])}}
 retire(){this.o.removeFromParent();this.T.dispose()}
}
const _Q=new THREE.Quaternion(),_Q2=new THREE.Quaternion(),_M=new THREE.Matrix4(),_t=[0,0,0],_t2=[0,0,0],_o=[0,0,0],_y=new Float64Array(300),_a=new V3(),_b=new V3();
const RES=[['spine05',.10],['spine03',.22],['spine01',.26],['neck01',.18],['head',.34]],JB=['L','R'].map(s=>['upperleg01.','upperleg02.','lowerleg01.','lowerleg02.','foot.'].map(n=>n+s));
const BR={L:0,R:0};for(const s of'LR')BR[s]=['upperarm01.','upperarm02.','lowerarm01.','lowerarm02.','wrist.'].map(n=>n+s);const _e1=new V3();
const _Q3=new THREE.Quaternion(),[_c1,_c2,_c3,_c4,_c5,_c6,_c7,_c8,_c9,_d1,_d2,_d3,_d4,_d5]=[...Array(14)].map(()=>new V3());
