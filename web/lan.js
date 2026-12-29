// Lan dans la bambouseraie : elle ne bloque rien, elle accompagne. Un duel qui apprend le jeu sans jamais blesser
import * as THREE from 'three';
import {Perso} from './perso.js';
const V=(x=0,y=0,z=0)=>new THREE.Vector3(x,y,z),angle=a=>Math.atan2(Math.sin(a),Math.cos(a));
export class Danseuse{
 constructor(J,x,z,ry){Object.assign(this,{J,type:'lan',t:{nom:1,boss:1,ech:1,cad:[1,2]},pv:1,pvm:1,cour:9,etat:'garde',te:0,vivant:true,vu:0,alarme:0,r:.34,phase:0,n:0,cote:1,te2:1.6,dern:-9,inv:0});this.p=new Perso('lan');this.o=this.p.o;this.o.position.set(x,J.C.sol(x,z,99),z);this.o.rotation.y=ry;this.p.ancre=1;this.p.joue('garde',0);J.S.add(this.o);this.gr={m:[this],alerte:false,vue:0};J.groupes.push(this.gr);J.E.push(this)}
 get pos(){return this.o.position}
 effraie(){}
 // une phase : 1 il frappe dans le vide, 2 elle frappe et il doit accompagner, 3 elle detourne les anneaux
 passe(f,n){this.phase=f;this.n=0;this.but=n;this.gr.alerte=true;this.te2=1.4;const t=this.J.t+55;return this.J.attend(()=>this.n>=n&&this.etat==='garde'||this.J.t>t).then(()=>{this.phase=0})}
 feuilles(k=1){const J=this.J,P=this.pos;J.vie.tourbillon?.(P,k);J.herbe?.tr.onde(P.x,P.z,1.5+k,.35);J.son.geste(.8,J.pan(P));J.son.bruit({f:900,f2:2600,q:.7,v:.10*k,a:.10,d:.35,pan:J.pan(P)})}
 // rend toujours faux : le coup passe a cote d'elle
 touche(dg,dir,{fort=0,src='poing'}={}){const J=this.J,H=J.H,t=J.t;if(t-this.dern<.38||this.etat==='attaque')return false;this.dern=t;this.vu=0;const P=this.pos,a=Math.atan2(P.x-H.pos.x,P.z-H.pos.z);if(Math.random()<.35)this.cote*=-1;const anneau=src==='anneau';if(this.phase===1&&!anneau||this.phase===3&&anneau)this.n++;
  this.gl={a,d:Math.max(1.3,P.distanceTo(H.pos)),da:this.cote*(anneau?.7:1.75),t:0,T:anneau?.55:.44};this.etat='glisse';this.te=0;if(anneau)this.p.joue('onde',.12,{force:true,vit:1.7});else this.p.joue(this.cote>0?'cote_d':'cote_g',.12,{vit:1.7});this.feuilles(anneau?1.4:1);J.pu.lueur(V(P.x,P.y+1.2,P.z),anneau?9:3,.2);
  // tous les trois coups elle le pousse du bout des doigts : il a donne trop de force
  if(!anneau&&(this.tr=(this.tr||0)+1)%3===0)J.apres(.34,()=>{if(!this.vivant)return;const x=H.pos.x-P.x,z=H.pos.z-P.z,l=Math.hypot(x,z)||1;H.va('touche','e_touche1',.08,{force:true,vit:1.1});H.vx=x/l*4;H.vz=z/l*4;H.p.choc(0,-1,2.2);J.son.bruit({f:420,f2:180,v:.22,a:.01,d:.14});this.feuilles(.8)});return false}
 maj(dt){const J=this.J,H=J.H,P=this.pos,p=this.p;this.te+=dt;const dx=H.pos.x-P.x,dz=H.pos.z-P.z,d=Math.hypot(dx,dz)||1,cap=Math.atan2(dx,dz);let vx=0,vz=0,tour=7;H.en=Math.max(H.en,H.enm*.6);H.pv=H.pvm;const x0=P.x,z0=P.z;
  if(this.etat==='glisse'){const g=this.gl;g.t+=dt;const u=Math.min(1,g.t/g.T),e=u*u*(3-2*u),a=g.a+g.da*e,r=g.d+(1.9-g.d)*e;P.x=H.pos.x+Math.sin(a)*r;P.z=H.pos.z+Math.cos(a)*r;this.o.rotation.y=a+Math.PI+(this.phase===3?0:(1-e)*this.cote*Math.PI*2*(u<1?1:0));tour=0;if(u>=1){this.etat='garde';p.joue('garde',.3);this.te=0}}
  else if(this.etat==='attaque'){const c=p.piste.c,im=c.impact/p.piste.vit;this.alarme=this.te<im?this.te/im:0;if(this.te<im){if(d>1.15){vx=dx/d*2.8;vz=dz/d*2.8}}if(!this.porte&&this.te>=im){this.porte=true;this.alarme=0;if(d<2.1){const r=J.blesse(0,V(dx/d,0,dz/d),this);H.sang=0;if(r){this.n++;J.message(r===2?'Juste au bon moment':'Bien');this.feuilles(1.2)}else if(!(H.inv>0))J.message('Accompagne son geste')}}if(p.fini()){this.etat='garde';p.joue('garde',.25);this.te2=1.0+Math.random()*.5}}
  else{this.te2-=dt;const libre=J.libre&&!J.cine&&this.phase;if(!libre)p.joue(J.cine?'calme':'garde',.35);else{const lim=this.phase===3?5.2:2.1;if(d>lim+.6){p.joue('e_avance',.25);vx=dx/d*1.8;vz=dz/d*1.8}else if(d<lim-.7){p.joue('e_recule',.25);vx=-dx/d*1.9;vz=-dz/d*1.9}else{p.joue(this.cote>0?'e_cote_d':'e_cote_g',.3);vx=dz/d*this.cote*.8;vz=-dx/d*this.cote*.8}
     if(this.phase===2&&this.te2<0&&d<2.8){this.etat='attaque';this.te=0;this.porte=false;p.joue(Math.random()<.6?'e_coup':'e_coup3',.16,{force:true});J.son.geste(.9,J.pan(P))}}}
  if(tour)this.o.rotation.y+=angle(cap-this.o.rotation.y)*Math.min(1,dt*tour);P.x+=vx*dt;P.z+=vz*dt;J.C.pousse(P,this.r,1.6);J.C.pente(P,x0,z0);P.y=J.C.sol(P.x,P.z,P.y+.4,1.2);const c=p.piste.c;if(c.v&&this.etat!=='glisse')p.piste.vit=Math.max(.5,Math.min(1.6,Math.hypot(vx,vz)/Math.abs(c.v)));p.regard[0]=Math.max(-.7,Math.min(.7,angle(cap-this.o.rotation.y)));p.maj(dt)}
 retire(){this.vivant=false;this.p.retire()}
}
