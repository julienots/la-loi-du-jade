// Ennemis : un courage qui s'use, des attaques annoncees, des corps projetes
import * as THREE from 'three';
import {Perso} from './perso.js';
const V=(x=0,y=0,z=0)=>new THREE.Vector3(x,y,z),PI=Math.PI,alea=(a,b)=>a+Math.random()*(b-a),angle=a=>Math.atan2(Math.sin(a),Math.cos(a));
export const TYPES={sbire:{pv:46,dg:9,cour:.62,v:4.1,geste:['e_coup','e_coup2','e_coup3'],cad:[1.6,3]},lame:{pv:62,dg:15,cour:.75,v:4.6,geste:['e_lame'],cad:[1.8,3.4]},tireur:{pv:38,dg:10,cour:.55,v:3.8,tir:1,cad:[1.9,3.1]},colosse:{pv:190,dg:24,cour:1.1,v:3.1,geste:['e_coup2','e_coup'],cad:[2.2,3.8],lourd:1,ech:1.02},chef:{mod:'lame',pv:230,dg:18,cour:1.5,v:4.9,geste:['e_lame','e_coup3'],cad:[1.4,2.6],lourd:1,ech:1.05,nom:1},gao:{mod:'gao',pv:880,dg:16,cour:9,v:5.4,geste:['e_lame','coup4','coup3b','e_coup2'],cad:[.9,1.9],lourd:1,ech:1.04,nom:1,boss:1}};
// Gao ne se laisse pas enchainer : au sixieme coup il rompt et bondit
function lisB(e,f){const t=e.J.t;if(t-(e.tc||0)>1.4)e.nc=0;e.tc=t;e.nc=(e.nc||0)+1+f;if(e.nc>=6){e.nc=0;return e.sol&&e.etat!=='vole'&&e.etat!=='bond'}return false}
const t_=e=>e.t.lourd?.55:1;
const lim0=e=>e.t.tir?5:1.9;
export class Ennemi{
 constructor(J,type,x,y,z,ry,gr,nom){const t=this.t=TYPES[type];Object.assign(this,{J,type,gr,nom,pv:t.pv,pvm:t.pv,cour:t.cour,etat:'garde',te:Math.random(),vy:0,vx:0,vz:0,sol:true,r:.36,h:1.75,anc:V(x,y,z),alerte:0,te2:alea(...t.cad),vivant:true,cote:Math.random()<.5?-1:1,voix:Math.random()*5|0,sang:0});this.p=new Perso(t.mod||type,{ech:t.ech||1});this.o=this.p.o;this.o.position.set(x,y,z);this.o.rotation.y=ry;J.S.add(this.o);this.g_=Math.random()<.5?'e_garde':'e_garde2';this.r_=['e_repos','e_repos2','e_repos3'][Math.random()*3|0];this.p.ancre=1;this.p.joue(this.r_,0,{debut:Math.random()*2});gr?.m.push(this)}
 get pos(){return this.o.position}
 va(e,...a){this.etat=e;this.te=0;return this.p.joue(...a)}
 // peur : la foule craque homme par homme
 effraie(q){if(!this.vivant||this.t.boss)return;const c=this.gr?.chef;if(c&&c.vivant&&c!==this&&c.etat!=='rend')q*=.45;this.cour-=q;if(this.cour<.0&&!['rend','fuite','vole','sol'].includes(this.etat)&&this.etat!=='mort'){if(this.type!=='colosse'&&Math.random()<.55)this.va('fuite',Math.random()<.5?'sprint':'e_fuite',.25);else{this.va('rend','e_rend',.2);this.J.son.voix(this.voix,this.pan(),.5)}this.J.cri(this.etat==='rend'?'rend':'peur',this.pos);this.J.surNeutre(this)}}
 pan(){return this.J.pan(this.pos)}
 // rend vrai si le coup porte
 touche(dg,dir,{fort=0,haut=0,src='poing'}={}){if(!this.vivant||this.etat==='mort')return false;const J=this.J;this.alerte=1;this.gr&&(this.gr.alerte=true);if(src==='anneau')dg*=this.t.boss?.22:this.t.lourd?.65:1;if(this.t.boss&&!(this.inv>0)&&src!=='anneau'&&lisB(this,fort)){this.inv=.95;J.fx.onde(this.pos,2.6,.35,[1,.2,.1]);J.son.parade(this.pan());this.te2=.5;this.b1=null;this.pose_=0;this.va('bond','air',.1,{force:true});return true}if(this.t.boss){if(this.inv>0){J.fx.impact(V(this.pos.x,this.pos.y+1.2,this.pos.z),dir,.3);J.son.ricochet(this.pan());return true}}
  if(this.etat==='rend'||this.etat==='fuite'){dg*=1.5}this.pv-=dg;this.flash=1;this.vu=3;{const y=this.o.rotation.y,S=Math.sin(y),K=Math.cos(y),f=(src==='anneau'?3.4:5.2)+fort*2.2;this.p.choc((dir.x*K-dir.z*S)+(Math.random()-.5)*.8,dir.x*S+dir.z*K,t_(this)*f)}if(this.pv<=0)return this.meurt(dir,Math.max(fort,.6),haut);
  const L=this.t.lourd,armure=L&&!fort&&this.etat==='attaque';this.effraie(L?.03:.07);if(armure)return true;if(this.etat==='rend'||this.etat==='fuite'&&!fort)return true;
  if(fort>=1&&!(this.t.boss&&fort<2)){this.lance(dir,L?3.6*fort:6.2*fort,L?1.6:3.2+haut)}else if(!L||fort||(this.enc=(this.enc||0)+1)%3===0){this.va('touche',Math.random()<.5?'e_touche1':'e_touche2',.05,{force:true});this.vx=dir.x*2.6;this.vz=dir.z*2.6}return true}
 lance(dir,f,h){this.va('vole','e_vole',.06,{force:true});this.vx=dir.x*f;this.vz=dir.z*f;this.vy=h;this.sol=false;this.o.rotation.y=Math.atan2(-dir.x,-dir.z);this.choc=0}
 meurt(dir,f=1,h=0){const J=this.J;this.pv=0;this.p.eteint=1;this.vivant=false;J.son.voix(this.voix,this.pan(),.8);if(f>=1||!this.sol)this.lance(dir,5.5+f*2.4,2.8+h);else{this.va('mort',Math.random()<.5?'e_mort':'e_mort2',.14,{force:true});this.vx=dir.x*2.4;this.vz=dir.z*2.4}this.p.tourne(Math.atan2(-dir.x,-dir.z),.09);this.tmort=0;J.surNeutre(this);J.surMort(this);return true}
 maj(dt){const J=this.J,H=J.H,P=this.pos,p=this.p,t=this.t;this.te+=dt;this.flash=Math.max(0,(this.flash||0)-dt*5);this.vu=Math.max(0,(this.vu||0)-dt);this.inv=Math.max(0,(this.inv||0)-dt);
  const dx=H.pos.x-P.x,dz=H.pos.z-P.z,d=Math.hypot(dx,dz),dy=H.pos.y-P.y,cap=Math.atan2(dx,dz);let vx=0,vz=0,tourne=0,court=0,ge=null;const jo=(n,f)=>{ge=[n,f]};
  if(this.tmort!==undefined){this.tmort+=dt;if(this.tmort>9){this.o.position.y-=dt*.25;if(this.tmort>12)this.fini=true;p.maj(dt);return}}
  switch(this.etat){
   case'garde':{p.joue(this.r_,.3);if(J.libre&&!J.cine&&(this.gr?.alerte||d<(this.gr?.vue??11)&&Math.abs(dy)<4&&(d<4||Math.abs(angle(cap-this.o.rotation.y))<1.5)&&J.voit(P,H.pos))){this.gr&&(this.gr.alerte=true);this.va('approche','e_garde',.2);J.son.voix(this.voix,this.pan(),.35);J.cri('alerte',P)}break}
   case'approche':{tourne=7;const lib=J.libre&&!J.cine;if(!lib){jo(this.g_,.25);break}
     // l'approche lente du heros use les nerfs
     if(d<9&&H.vit>.4&&H.vit<2.6)this.effraie(dt*.035);
     const crain=!t.boss&&this.cour<.32;if(crain&&this.te>.5&&d<6){jo('e_recule',.25);vx=-dx/d*1.5;vz=-dz/d*1.5;this.te2-=dt*.4;this.tremble=1;if(this.te2<0&&Math.random()<.5){this.va('peur','e_peur',.25);this.te2=alea(...t.cad)}}
     else if(t.tir){this.te2-=dt;const v=J.voit(P,H.pos);if(d>15||!v){court=1;vx=dx/d*t.v;vz=dz/d*t.v}else if(d<5&&!crain){jo('e_recule',.25);vx=-dx/d*1.5;vz=-dz/d*1.5}else jo('e_vise',.2);if(this.te2<0&&v&&J.jetonTir(this))this.va('vise','e_vise',.12)}
     else{this.te2-=dt;const lim=J.jeton(this)?1.55:3.2+(this.cote+1)*.5,ct=this.cote;
      if(d>lim+3){court=1;vx=dx/d*t.v;vz=dz/d*t.v}else if(d>lim+.25){jo('e_avance',.25);vx=dx/d*1.7;vz=dz/d*1.7}
      else if(d<lim-1){jo('e_recule',.25);vx=-dx/d*1.4;vz=-dz/d*1.4}else if(this.te2>.45||t.boss){if((this.tc_=(this.tc_??alea(.5,2))-dt)<0){this.tc_=alea(.8,2.6);this.im_=!this.im_;if(Math.random()<.4)this.cote*=-1}if(this.im_)jo(this.g_,.25);else{jo(ct>0?'e_cote_d':'e_cote_g',.25);vx=dz/d*ct*.95;vz=-dx/d*ct*.95}}else jo(this.g_,.25)
      if(d<2.1&&Math.abs(dy)<1.2&&this.te2<0&&J.jeton(this)){this.porte=false;this.va('attaque',t.geste[Math.random()*t.geste.length|0],.14,{force:true,vit:t.boss?1.25:1});this.J.son.geste(.7,this.pan())}}
     if(t.boss&&(this.tb=(this.tb??5)-dt)<0&&d>3&&lib){this.tb=alea(5,8)*J.rage();J.son.voix(2,this.pan(),1);this.va('bond','air',.1,{force:true})}
     // obstacle entre lui et le heros : il le contourne
     {const v=Math.hypot(vx,vz),a=this.pb||(this.pb=P.clone()),m=Math.hypot(P.x-a.x,P.z-a.z);a.copy(P);if(this.det>0){this.det-=dt;const c=this.sd||1,s=Math.max(t.v*.8,1.6);vx=vx*.25-dz/d*c*s;vz=vz*.25+dx/d*c*s}else if(v>1&&d>lim0(this)&&m<v*dt*.35){if((this.blq=(this.blq||0)+dt)>.3){this.blq=0;this.det=alea(.5,1.1);this.sd=-(this.sd||1)}}else this.blq=0}
     // separation
     for(const e of J.E)if(e!==this&&e.vivant){const X=P.x-e.pos.x,Z=P.z-e.pos.z,l=X*X+Z*Z;if(l<1.3&&l>1e-4){const k=(1.14-Math.sqrt(l))*2/Math.sqrt(l);vx+=X*k;vz+=Z*k}}break}
   case'attaque':{const c=p.piste.c,im=c.impact/p.piste.vit;if(this.te<im*.72)tourne=9;this.alarme=this.te<im?this.te/im:0;if(this.te<im&&d>1.25&&this.te>im*.35){const s=t.boss?5:2.6;vx=dx/d*s;vz=dz/d*s}else{const v=p.rm,Y=this.o.rotation.y,S=Math.sin(Y),K=Math.cos(Y);vx=v[1]*S+v[0]*K;vz=v[1]*K-v[0]*S}if(!this.porte&&this.te>=im){this.porte=true;this.alarme=0;if(d<c.portee+.35&&Math.abs(dy)<1.3&&Math.abs(angle(cap-this.o.rotation.y))<1)J.blesse(t.dg,V(dx/d,0,dz/d),this)}if(p.fini()){this.va('approche','e_garde',.2);this.te2=alea(...t.cad)*(t.boss?J.rage():1);this.cote*=-1}break}
   case'bond':{const T=.95,u=Math.min(1,this.te/T);if(!this.pose_){this.pose_=1;this.b0=P.clone();this.b1=V(H.pos.x+H.vx*.5,H.pos.y,H.pos.z+H.vz*.5);J.C.pousse(this.b1,.5,1.6);J.cercle(this.b1,3.3,T)}P.lerpVectors(this.b0,this.b1,u);P.y=this.b0.y+(this.b1.y-this.b0.y)*u+Math.sin(u*PI)*3.2;tourne=6;if(u>=1){this.pose_=0;J.fx.onde(P,3.6,.5,[1,.2,.1]);J.pu.seisme(P,3.6,.7);J.souffle(P,4,7);J.son.onde();J.secoue(.35);if(d<3.3&&H.pos.y-P.y<.9)J.blesse(14,V(dx/(d||1),0,dz/(d||1)),null);this.va('approche','e_garde',.15);this.te2=.7}p.maj(dt);return}
   case'vise':{tourne=8;p.joue('e_vise',.1);this.alarme=Math.min(1,this.te/.85);if(this.te>.9){this.alarme=0;this.te=0;p.joue('e_tir',.03,{force:true});const m=p.os('finger2-1.R',V()),c=V(H.pos.x,H.pos.y+1.1,H.pos.z);c.x+=H.vx*.12;c.z+=H.vz*.12;const q=.035+.02*(this.cour<.3);const D=c.sub(m).normalize();D.x+=alea(-q,q);D.y+=alea(-q,q)*.6;D.z+=alea(-q,q);J.fx.balle(m,D,34,{src:this,dg:t.dg});J.fx.gerbe(m,8,D,3);J.son.tir(this.pan(),.8);this.etat='tir';this.salve=(this.salve||0)+1}break}
   case'tir':{tourne=5;if(this.te>.22){if(this.salve<2+(this.cour>.4)&&Math.random()<.75){this.etat='vise';this.te=.62}else{this.salve=0;this.va('approche','e_garde',.2);this.te2=alea(...t.cad)}}break}
   case'touche':{vx=this.vx;vz=this.vz;const k=Math.exp(-dt*7);this.vx*=k;this.vz*=k;if(p.fini())this.va('approche','e_garde',.15);break}
   case'vole':{this.vy-=14*dt;P.y+=this.vy*dt;P.x+=this.vx*dt;P.z+=this.vz*dt;const av=Math.hypot(this.vx,this.vz);if(J.C.pousse(P,this.r,.9)&&av>3&&!this.choc){this.choc=1;J.son.coup(1.2,this.pan());J.fx.poussiere(V(P.x,P.y+.9,P.z),10,.4);J.secoue(.12);this.vx*=-.18;this.vz*=-.18;if(this.vivant){this.pv-=14;if(this.pv<=0){this.pv=1;this.vivant=true}}}
     // les corps renversent les autres
     if(av>3.5)for(const e of J.E)if(e!==this&&e.vivant&&!['vole','sol'].includes(e.etat)&&e.pos.distanceToSquared(P)<.8){e.touche(10,V(this.vx/av,0,this.vz/av),{fort:.9})}
     const s=J.C.sol(P.x,P.z,P.y,.4);if(P.y<=s&&this.vy<0){P.y=s;this.vy=0;this.sol=true;const k=Math.exp(-dt*5);this.vx*=k;this.vz*=k;if(!this.at){this.at=1;J.son.coup(.7,this.pan());J.fx.eau(P,6);J.fx.poussiere(P,5,.3)}}if(p.fini()&&this.sol){this.at=0;if(!this.vivant){this.etat='mort'}else{this.etat='sol';this.te=0}}break}
   case'sol':if(this.te>.5+(this.cour<.3?.8:0))this.va('releve','e_releve',.12);break;
   case'releve':if(p.fini())this.va('approche','e_garde',.15);break;
   case'peur':tourne=3;this.tremble=1;if(this.te>1.8)this.va('approche','e_garde',.25);break;
   case'fuite':{const l=d||1;let a=Math.atan2(-dx,-dz)+this.cote*.35;this.o.rotation.y+=angle(a-this.o.rotation.y)*Math.min(1,dt*8);{const v=this.vf??=4.6+Math.random()*1.3;court=1;vx=Math.sin(this.o.rotation.y)*v;vz=Math.cos(this.o.rotation.y)*v}if(this.te>6||d>38)this.fini=true;if(this.te>1&&this.bute){this.cote*=-1;this.te+=.4;if((this.nb=(this.nb||0)+1)>40&&!J.ville)this.va('rend','e_rend',.2)}break}
   case'mort':{const k=Math.exp(-dt*6);this.vx*=k;this.vz*=k;P.x+=this.vx*dt;P.z+=this.vz*dt;J.C.pousse(P,.3,.6);break}
   case'libre':break}
  if(['rend','fuite'].includes(this.etat)&&p.mesh.arme?.visible){p.mesh.arme.visible=false;J.son.disque(3,this.pan());J.fx.poussiere(P,3,.2)}
  if(this.etat!=='attaque'&&this.etat!=='vise')this.alarme=0;
  if(!['vole','mort','libre'].includes(this.etat)){const x0=P.x,z0=P.z;
   // sa masse : il prend et perd sa vitesse, et sa course vient des captures comme celle du heros
   {const w=this.w??=[0,0],V_=Math.hypot(vx,vz),W=Math.hypot(w[0],w[1]);if(['approche','fuite'].includes(this.etat)&&(court&&V_>2.1||p.piste.mm&&W>1.5)){ge=null;const a=p.enAllure(),Y=this.o.rotation.y,S=Math.sin(Y),K=Math.cos(Y),lo=(x,z)=>[x*K-z*S,x*S+z*K],dv=V_>.5&&court?angle(Math.atan2(vx,vz)-Y):0;a.per=.15;a.maj(dt,lo(w[0],w[1]),lo(vx*.95,vz*.95),dv,.18,.16);const A=Math.hypot(a.va[0],a.va[1]);a.k+=((A>.6&&V_>.6?Math.max(.85,Math.min(1.2,V_/A)):1)-a.k)*Math.min(1,dt*8);const e=p.k*p.ech*a.k,ax=(a.va[0]*K+a.va[1]*S)*e,az=(a.va[1]*K-a.va[0]*S)*e,q=1-Math.exp(-dt*14);let gx=((vx+ax)*.5-w[0])*q,gz=((vz+az)*.5-w[1])*q;const g=Math.hypot(gx,gz),l=17*dt;if(g>l){gx*=l/g;gz*=l/g}w[0]+=gx;w[1]+=gz;if(court)tourne=0;this.o.rotation.y+=dv*Math.min(1,dt*6);a.c.nom=V_<5.9?'course':'sprint'}
    else if(['touche','attaque','libre'].includes(this.etat)){w[0]=vx;w[1]=vz}else{const gx=vx-w[0],gz=vz-w[1],g=Math.hypot(gx,gz),l=Math.min(1,11*dt/(g||1));w[0]+=gx*l;w[1]+=gz*l}
    vx=w[0];vz=w[1]}if(ge&&this.etat==='approche')p.joue(...ge);
   P.x+=vx*dt;P.z+=vz*dt;this.bute=J.C.pousse(P,this.r,1.6);J.C.pente(P,x0,z0);const s=J.C.sol(P.x,P.z,P.y,.6);if(P.y>s+.02){this.vy-=18*dt;P.y=Math.max(s,P.y+this.vy*dt);if(P.y===s)this.vy=0}else{P.y=s;this.vy=0}}
  if(tourne)this.o.rotation.y+=angle(cap-this.o.rotation.y)*Math.min(1,dt*tourne);
  if(p.piste.c.v&&!p.piste.mm){const v=Math.hypot(vx,vz)/Math.abs(p.piste.c.v);p.piste.vit=v>.05?Math.max(.5,Math.min(1.7,v)):1}p.ancre=['vole','mort','sol','releve','bond'].includes(this.etat)?2:1;
  p.regard[0]=['approche','vise','peur'].includes(this.etat)?Math.max(-.7,Math.min(.7,angle(cap-this.o.rotation.y))):0;p.maj(dt)}
 retire(){this.p.retire()}
}
