// Ciel calcule, soleil, lune, nuages et heures du jour : tout l'eclairage de la vallee en decoule
import * as THREE from 'three';
import {U,BRUITT} from './lumiere.js';
const V=(x=0,y=0,z=0)=>new THREE.Vector3(x,y,z),D=Math.PI/180;
// az : direction du soleil (0 = sud, 90 = est, -90 = ouest) ; al : hauteur ; so : lumiere directe ; ze, ho : ciel en haut et a l'horizon ; ai : couleur de l'air ; lu : halo
export const HEURES={
 aube:{az:78,al:14,so:[5.0,2.95,1.55],ze:[.15,.25,.46],ho:[.86,.60,.44],ai:[.50,.47,.47],lu:[1.5,.75,.35],nc:.42,cl:[1.05,.66,.50],om:[.26,.23,.32],air:[.0020,.019,.022],nu:.25,vent:.45,ex:2.5,nuit:.35,mou:0},
 matin:{az:58,al:30,so:[3.5,2.75,1.95],ze:[.11,.24,.52],ho:[.50,.58,.62],ai:[.34,.40,.43],lu:[1.1,.85,.55],nc:.40,cl:[1.15,1.05,.95],om:[.40,.45,.54],air:[.0021,.020,.012],nu:.45,vent:.6,ex:2.1,nuit:0,mou:0},
 jour:{az:22,al:52,so:[4.0,3.6,2.95],ze:[.10,.25,.60],ho:[.46,.60,.74],ai:[.36,.46,.56],lu:[.8,.75,.65],nc:.46,cl:[1.25,1.22,1.18],om:[.46,.52,.60],air:[.0015,.018,.002],nu:.55,vent:.8,ex:2.02,nuit:0,mou:0},
 soir:{az:-72,al:13,so:[4.2,2.25,.98],ze:[.13,.20,.40],ho:[.85,.52,.28],ai:[.52,.37,.27],lu:[2.0,.95,.34],nc:.44,cl:[1.35,.72,.40],om:[.40,.33,.46],air:[.0018,.017,.008],nu:.30,vent:.9,ex:2.3,nuit:.45,mou:0},
 couchant:{az:-80,al:4.5,so:[3.0,1.20,.42],ze:[.075,.10,.24],ho:[.72,.30,.16],ai:[.235,.165,.185],lu:[2.2,.62,.18],nc:.55,cl:[1.10,.34,.20],om:[.13,.11,.21],air:[.0019,.017,.012],nu:.25,vent:1.1,ex:2.5,nuit:.85,mou:0},
 gris:{az:40,al:38,so:[.85,.88,.92],ze:[.24,.28,.33],ho:[.40,.44,.48],ai:[.30,.335,.365],lu:[.15,.15,.15],nc:.90,cl:[.52,.56,.62],om:[.24,.27,.32],air:[.0034,.020,.020],nu:.20,vent:1.5,ex:2.5,nuit:.35,mou:0},
 nuit:{az:-35,al:38,so:[.20,.27,.42],ze:[.0055,.0095,.022],ho:[.018,.024,.040],ai:[.012,.017,.028],lu:[.03,.04,.06],nc:.62,cl:[.060,.075,.110],om:[.010,.013,.022],air:[.0036,.020,.016],nu:.35,vent:1.3,ex:5.2,nuit:1,mou:0,lune:1},
 lune:{az:150,al:33,so:[.30,.40,.60],ze:[.007,.013,.032],ho:[.026,.036,.062],ai:[.017,.025,.042],lu:[.05,.07,.10],nc:.40,cl:[.085,.105,.150],om:[.012,.016,.028],air:[.0026,.020,.022],nu:.35,vent:.9,ex:5.2,nuit:1,mou:0,lune:1}};
const FS=`uniform sampler2D uBr;float h21(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
`+BRUITT+`varying vec3 d;uniform float uT,uE,uDisc,uNc,uLune;uniform vec3 uZ,uHo,uAi,uLu,uDS,uCl,uOm,uCS;
 float fb5(vec2 p){float a=.5,s=0.;for(int i=0;i<5;i++){s+=a*n2(p);p=p*2.03+vec2(17.3,9.1);a*=.5;}return s;}
 float dens(vec2 p){float b=fb5(p);return smoothstep(1.-uNc,1.-uNc+.30,b+.10);}
 void main(){vec3 n=normalize(d);float h=max(n.y,0.),mu=dot(n,uDS),m=max(mu,0.);vec3 c=mix(uHo,uZ,1.-exp(-h*3.4));c=mix(c,uAi+uLu*pow(m,6.)*.15,exp(-h*11.)*.75);c+=uLu*(pow(m,5.)*.10+pow(m,28.)*.22+pow(m,220.)*.55)*(1.-uLune*.6);
 if(uLune>.5){vec2 q=n.xz/(1.+n.y)*160.,i=floor(q),f=fract(q)-.5;float s=h21(i);vec2 o=vec2(h21(i+7.),h21(i+13.))-.5;c+=vec3(.75,.85,1.)*step(.955,s)*smoothstep(.10,.0,length(f-o*.7))*(.05+.35*fract(s*91.))*smoothstep(.02,.25,n.y)*(.7+.3*sin(uT*3.+s*400.));}
 // disque du soleil, lune et ses mers
 if(uDisc>.5){if(uLune<.5)c+=uCS*smoothstep(.99965,.99985,mu)*9.;else{vec3 x=normalize(cross(vec3(0.,1.,0.),uDS)),y=cross(uDS,x);vec2 q=vec2(dot(n,x),dot(n,y))/.030;float r=length(q);float me=fb5(q*1.6+4.);if(mu>0.)c=mix(c,vec3(1.35,1.42,1.5)*(.55+.55*me)*(.8+.2*sqrt(max(0.,1.-r*r))),smoothstep(1.,.96,r));}}
 // nuages : deux nappes, eclairees du cote du soleil
 if(n.y>.004){vec2 p=n.xz/(n.y+.10);float ho=smoothstep(.0,.16,n.y);vec2 q=p*.55+uT*vec2(.0045,.0016),w=vec2(fb5(q*1.7+3.),fb5(q*1.7+11.))*.5;float a=dens(q+w);if(a>.003){vec2 L=normalize(uDS.xz+1e-4)*.16;float b=dens(q+w+L),e=clamp(1.-b*.75-a*.18,0.,1.);vec3 k=mix(uOm,uCl,e);k+=uLu*pow(m,14.)*(1.-a)*1.1;k+=uCS*.05*pow(m,60.)*(1.-a*.7);c=mix(c,k,a*ho*.94);}
  float ci=smoothstep(.45,.85,fb5(p*vec2(.35,1.3)*.8+uT*.002+21.))*.30*(1.-uNc);c=mix(c,uCl*.85+uLu*.1,ci*ho);}
 c+=vec3(.50,.56,.78)*uE*(.18+.9*fb5(n.xz/(h+.2)*1.3+uT*.05))*smoothstep(-.05,.3,n.y);
 if(n.y<0.)c=mix(c,uAi,smoothstep(0.,-.02,n.y));gl_FragColor=vec4(c,1.);}`;
const VS='varying vec3 d;void main(){d=(modelMatrix*vec4(position,0.)).xyz;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}';
export class Ciel{constructor(R,S,loin=2600){this.R=R;const u=this.u={uT:U.uT,uBr:U.uBr,uE:{value:0},uDisc:{value:1},uNc:{value:.4},uLune:{value:0},uZ:{value:V()},uHo:{value:V()},uAi:U.uCA,uLu:{value:V()},uDS:U.uDS,uCl:{value:V()},uOm:{value:V()},uCS:U.uCS};
  const m=this.m=new THREE.Mesh(new THREE.SphereGeometry(loin,48,24),new THREE.ShaderMaterial({side:1,depthWrite:false,fog:false,uniforms:u,vertexShader:VS,fragmentShader:FS}));m.frustumCulled=false;m.renderOrder=9;m.name='ciel';S.add(m);
  // la meme voute, plus un sol, photographiee pour eclairer l'ombre
  this.S2=new THREE.Scene();const d=new THREE.Mesh(new THREE.SphereGeometry(50,48,24),new THREE.ShaderMaterial({side:1,depthWrite:false,uniforms:{...u,uDisc:{value:0},uE:{value:0}},vertexShader:VS,fragmentShader:FS}));this.g=new THREE.Mesh(new THREE.CircleGeometry(49,32).rotateX(-Math.PI/2),new THREE.MeshBasicMaterial());this.g.position.y=-3;this.S2.add(d,this.g);this.P=new THREE.PMREMGenerator(R);this.e={}}
 // passe a une heure du jour ; rend l'eclairage d'ambiance correspondant
 pose(n){const h=HEURES[n],u=this.u;this.n=n;this.h=h;const a=h.az*D,b=h.al*D;U.uDS.value.set(Math.sin(a)*Math.cos(b),Math.sin(b),Math.cos(a)*Math.cos(b));U.uCS.value.set(...h.so);U.uCA.value.set(...h.ai);u.uZ.value.set(...h.ze);u.uHo.value.set(...h.ho);u.uLu.value.set(...h.lu);u.uCl.value.set(...h.cl);u.uOm.value.set(...h.om);u.uNc.value=h.nc;u.uLune.value=h.lune?1:0;U.uAir.value.set(...h.air,1);U.uNu.value=h.nu;U.uNuit.value=h.nuit;U.uMouille.value=h.mou;U.uVent.value.z=h.vent;U.uPluie.value=h.pluie||0;
  // lumiere du ciel et rebond du sol, pour l'herbe et les silhouettes (memes valeurs que l'environnement)
  const c=[0,1,2].map(i=>((h.ze[i]*.55+h.ho[i]*.45)*(1-h.nc*.7)+(h.cl[i]*.5+h.om[i]*.5)*h.nc*.7)*Math.PI),s=Math.sin(b),g=[.085,.105,.045].map((k,i)=>k*(h.so[i]*s+c[i]));U.uCH.value.set(...c.map(v=>v*1.35));U.uCSo.value.set(...g.map(v=>v*2));this.g.material.color.setRGB(...g.map(v=>v/Math.PI*1.2));
  return this.e[n]??=this.P.fromScene(this.S2,.02,.1,100).texture}}
