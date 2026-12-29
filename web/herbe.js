// Herbe : chaque brin est un vrai brin, plie par le vent et par ce qui le traverse. Une seule loi de densite pour toutes les distances : rien n'apparait d'un coup
import * as THREE from 'three';
import {U,BRUIT,BRUITT,AIR,uniAir} from './lumiere.js';
import {X,HERBE,HAUTEUR} from './vallee.js';
const T=4;
const alea=g=>()=>(g=(g*48271)%2147483647)/2147483647;
// traces : une image de 28 m qui suit le heros ; rouge et vert = sens ou l'herbe est couchee, bleu = combien
class Traces{constructor(R,leger){this.R=R;const n=this.n=leger?192:320,o={type:THREE.HalfFloatType,depthBuffer:false,magFilter:THREE.LinearFilter,minFilter:THREE.LinearFilter};this.a=new THREE.WebGLRenderTarget(n,n,o);this.b=new THREE.WebGLRenderTarget(n,n,o);this.N=24;this.S=[...Array(24)].map(()=>new THREE.Vector4());this.D=[...Array(24)].map(()=>new THREE.Vector4());this.k=0;
  this.m=new THREE.ShaderMaterial({depthTest:false,depthWrite:false,uniforms:{t:{value:null},uC:U.uTrC,uO:{value:new THREE.Vector2()},uDt:{value:0},uS:{value:this.S},uD:{value:this.D}},vertexShader:'varying vec2 v;void main(){v=uv;gl_Position=vec4(position.xy,0.,1.);}',fragmentShader:`varying vec2 v;uniform sampler2D t;uniform vec4 uC;uniform vec2 uO;uniform float uDt;uniform vec4 uS[24],uD[24];void main(){vec2 u=v+uO;vec4 q=(u.x<0.||u.y<0.||u.x>1.||u.y>1.)?vec4(0.):texture2D(t,u);float k=mix(.26,1.5,smoothstep(.55,.0,q.b));q*=exp(-uDt*k);vec2 p=(v-.5)*uC.z+uC.xy;for(int i=0;i<24;i++){if(uS[i].w<=0.)continue;vec2 d=p-uS[i].xy;float l=length(d),r=uS[i].z,a=uS[i].w*(uD[i].z>.5?smoothstep(uD[i].w,0.,abs(l-r)):smoothstep(r,r*.30,l));if(a<=q.b*.92)continue;vec2 w=d/max(l,.02)*(uD[i].z>.5?1.:.55+.45*smoothstep(0.,r*.6,l))+uD[i].xy;q=vec4(normalize(w+1e-4)*a,a,1.);}gl_FragColor=q;}`});this.q=new THREE.Mesh(new THREE.PlaneGeometry(2,2),this.m);this.q.frustumCulled=false;this.s=new THREE.Scene();this.s.add(this.q);this.c=new THREE.Camera();U.uTrC.value.set(0,0,28,0);U.uTr.value=this.a.texture;this.ondes=[]}
 // un appui : position, rayon, force, sens
 appuie(x,z,r,f=1,vx=0,vz=0){if(this.k>=this.N)return;this.S[this.k].set(x,z,r,f);this.D[this.k++].set(vx,vz,0,0)}
 onde(x,z,R,d=.6){this.ondes.push({x,z,R,d,t:0});if(this.ondes.length>4)this.ondes.shift()}
 maj(dt,P){const c=U.uTrC.value,p=c.z/this.n,x=Math.round(P.x/p)*p,z=Math.round(P.z/p)*p;this.m.uniforms.uO.value.set((x-c.x)/c.z,(z-c.y)/c.z);c.x=x;c.y=z;for(let i=this.ondes.length-1;i>=0;i--){const o=this.ondes[i];o.t+=dt;const u=Math.min(1,o.t/o.d);if(this.k<this.N){this.S[this.k].set(o.x,o.z,o.R*Math.pow(u,.5),1.25*(1-u*.4));this.D[this.k++].set(0,0,1,1.3)}if(u>=1)this.ondes.splice(i,1)}for(let i=this.k;i<this.N;i++)this.S[i].w=0;this.k=0;
  const R=this.R,vi=R.getRenderTarget();this.m.uniforms.t.value=this.a.texture;this.m.uniforms.uDt.value=dt;R.setRenderTarget(this.b);R.render(this.s,this.c);R.setRenderTarget(vi);[this.a,this.b]=[this.b,this.a];U.uTr.value=this.a.texture}}
// densite voulue selon la distance (la meme en JS et dans le shader)
const dens=(d,e)=>d<6*e?1:1/(1+Math.pow((d-6*e)/(7*e),1.6));
const COMMUN=`
uniform float uTv,uEch,uPeR;uniform vec4 uVent;uniform sampler2D tA,tB,tTr;uniform vec4 uTrC;attribute vec2 io;varying vec3 vP;varying vec3 vN;varying vec4 vK;varying vec3 vC,vL;
#include <common>
#include <shadowmap_pars_vertex>
uniform vec4 uL[10];uniform vec3 uLc[10];uniform vec4 uFxP[3];uniform vec3 uFxC[3];uniform int uNL,uNF;
vec2 plie(vec2 p,float r,float souple){vec2 w=uVent.xy;float a=n2(p*.045-w*uTv*.42),b=n2(p*.16-w*uTv*1.05+7.),c=sin(uTv*(3.1+r*2.6)+r*40.+p.x*1.3+p.y*.9);float f=uVent.z*(.10+1.05*a*a+.42*b*b*a);return(w*f+vec2(-w.y,w.x)*c*.075*uVent.z*(.4+a))*souple;}
vec3 lum(vec3 P){vec3 s=vec3(0.);for(int i=0;i<10;i++){if(i>=uNL)break;if(uL[i].w<.01)continue;vec3 L=uL[i].xyz-P;float d=dot(L,L);s+=uLc[i]*uL[i].w/(d+1.2)*(.35+.65*max(L.y*inversesqrt(d),0.));}for(int i=0;i<3;i++){if(i>=uNF)break;if(uFxP[i].w<.02)continue;vec3 L=uFxP[i].xyz-P;float d=dot(L,L);vec3 E=uFxC[i]*uFxP[i].w/(d+1.7)*exp(-d*.006);s+=E/(1.+.20*max(E.r,max(E.g,E.b)))*.7;}return s;}
// l'herbe est tenue courte devant la stele de Lan
float ras(vec2 p){return mix(.20,1.,smoothstep(1.2,2.9,distance(p,vec2(-41.7,162.1))+.35*n2(p*3.)));}
float densite(float d){float q=max(d-6.*uEch,0.)/(7.*uEch);return 1./(1.+pow(q,1.6));}
`;
const OMB=`
#if defined(USE_SHADOWMAP) && NUM_DIR_LIGHT_SHADOWS > 0
 vDirectionalShadowCoord[0]=directionalShadowMatrix[0]*vec4(P+vec3(0.,.05,0.),1.);
#endif
`;
const VS='uniform sampler2D uBr;\n'+BRUITT+HERBE+HAUTEUR+COMMUN+`attribute vec4 b;void main(){vec2 p=io+b.xy;float d=distance(vec2(cameraPosition.x,cameraPosition.z),p),D=densite(d);vec2 u=(p+320.5)/641.;vec4 va=texture2D(tA,u);float riz=texture2D(tB,u).r;float r=b.z,q=b.w;
 if(riz>.5){vec2 g=vec2(.30,.26);p=(floor(p/g)+.5)*g+(vec2(fract(q*17.),fract(q*31.))-.5)*.085;}
 float v=max(va.r,riz*.62),vis=smoothstep(r,r+.06,D+.001)*step(.05+.20*fract(q*7.7),v)*smoothstep(uPeR,uPeR*.78,d);float t=position.y;if(vis<=0.){gl_Position=vec4(2.,2.,2.,1.);return;}
 float to=n2(p*.55),gd=n2(p*.12+3.);float H=(.10+.62*v*v*(.55+.9*gd)+.12*v)*(.55+.75*q)*(.75+.5*to)*vis;H*=ras(p);if(riz>.5)H=.42*(.7+.5*q)*vis;H*=1.+smoothstep(12.,45.,d)*.25;
 float ph=q*6.2832*7.;vec2 fa=vec2(cos(ph),sin(ph));vec3 vd=vec3(cameraPosition.x-p.x,0.,cameraPosition.z-p.y);vec2 sd=normalize(vec2(-vd.z,vd.x));vec2 si=vec2(-fa.y,fa.x);si=normalize(mix(si,sd*sign(dot(si,sd)+1e-4),.55+.35*smoothstep(8.,30.,d)));
 vec4 tr=vec4(0.);{vec2 e=(p-uTrC.xy)/uTrC.z;if(max(abs(e.x),abs(e.y))<.49)tr=texture2D(tTr,e+.5);}
 vec2 B=fa*(.16+.55*fract(q*13.))*(.6+.6*v)+plie(p,q,.55+.75*H)*(1.-tr.b*.7)+tr.rg*(1.25+.5*fract(q*5.));float th=length(B);vec2 bd=B/max(th,1e-3);th=min(th,1.50);H*=1.-.22*min(tr.b,1.);
 float a=th*t,c=cos(a*.9),s=sin(a);float y0=haut(p)-.035;float L=H*t;vec3 P=vec3(p.x+bd.x*s*L,y0+c*L,p.y+bd.y*s*L);float la=(.0043+.0027*fract(q*3.3))*(riz>.5?1.25:1.)*min(inversesqrt(max(D,.02)),6.)*uPeR/62.*(1.-t*.55-.45*t*t*t);if(t>.995)la=0.;P.xz+=si*position.x*la;
 vP=P;vec3 up=vec3(bd.x*c,-s*.8,bd.y*c);vec3 sN=vec3(si.x,0.,si.y);vec3 n=normalize(cross(sN,normalize(vec3(bd.x*s,c,bd.y*s))));if(n.y<0.)n=-n;vN=normalize(n+sN*position.x*.55+vec3(0.,.65,0.));
 vK=vec4(t,D,q,smoothstep(.10,.55,H)*(1.-.80*smoothstep(12.,46.,d)));vC=teinteHerbe(p)*(riz>.5?vec3(1.05,1.35,.75):vec3(1.));vC=mix(vC,vC*vec3(1.75,1.25,.75),step(.86,fract(q*23.))*.75);vC*=(.80+.42*fract(q*9.))*(1.+.42*smoothstep(12.,46.,d));vL=lum(P);
 `+OMB+`
 gl_Position=projectionMatrix*viewMatrix*vec4(P,1.);}`;
const FS=AIR+`
#include <common>
#include <packing>
#include <lights_pars_begin>
#include <shadowmap_pars_fragment>
uniform vec3 uCH,uCSo;uniform float uMouille;varying vec3 vP,vN,vC,vL;varying vec4 vK;
float ombre(){float o=1.;
#if defined(USE_SHADOWMAP) && NUM_DIR_LIGHT_SHADOWS > 0
 DirectionalLightShadow L=directionalLightShadows[0];o=getShadow(directionalShadowMap[0],L.shadowMapSize,L.shadowIntensity,L.shadowBias,L.shadowRadius,vDirectionalShadowCoord[0]);
#endif
 return o;}
vec3 eclaire(vec3 c,vec3 n,float t,float pr,float tl){vec3 E=normalize(cameraPosition-vP);float so=ombre()*ombreLoin(vP);float ao=mix(1.,mix(.20,1.,smoothstep(0.,.85,t)),pr);float nl=dot(n,uDS),d=max(nl,0.)*.80+.20*max(uDS.y,0.);float dos=pow(max(dot(-E,uDS),0.),3.);vec3 k=c*uCS*(d+tl*(dos*1.15+.12)*t*vec3(1.15,1.05,.55))*so*mix(.55,1.,ao);vec3 h=normalize(E+uDS);float sp=pow(max(dot(n,h),0.),mix(22.,60.,uMouille))*(.05+.22*uMouille)*t;k+=uCS*sp*so;k+=c*mix(uCSo,uCH,.5+.5*n.y)*ao*.95;k+=c*vL*ao*3.;return air(k*.3183,vP);}
`;
export class Herbe{constructor(G,R,leger){this.leger=leger;this.e=leger?.62:1;this.Rm=leger?40:64;this.N=leger?2300:5600;const rnd=alea(77);const N=this.N,B=new Float32Array(N*4);
  // brins groupes en touffes : jamais une grille
  const tf=Math.round(N/9),C=[...Array(tf)].map(()=>[rnd()*T,rnd()*T]);for(let i=0;i<N;i++){const c=C[Math.floor(rnd()*tf)],a=rnd()*6.283,r=.13*Math.sqrt(rnd()),l=rnd()<.62;let x=l?c[0]+Math.cos(a)*r:rnd()*T,z=l?c[1]+Math.sin(a)*r:rnd()*T;x=(x+T)%T;z=(z+T)%T;B.set([x,z,i/N,rnd()],i*4)}
  const u=THREE.UniformsUtils.merge([THREE.UniformsLib.lights]);Object.assign(u,{tH:X.H,tA:X.A,tB:X.B,tTr:U.uTr,uTrC:U.uTrC,uTv:U.uT,uVent:U.uVent,uEch:{value:this.e},uPeR:{value:this.Rm},uCH:U.uCH,uCSo:U.uCSo,uMouille:U.uMouille,uL:U.uL,uLc:U.uLc,uNL:U.uNL,uNF:U.uNF,uFxP:U.uFxP,uFxC:U.uFxC});uniAir(u);
  const m=this.m=new THREE.ShaderMaterial({name:'herbe',side:2,lights:true,uniforms:u,vertexShader:VS,fragmentShader:FS+`void main(){vec3 n=normalize(vN);vec3 c=vC*mix(vec3(.42,.50,.38),vec3(1.22,1.16,1.02),smoothstep(0.,1.,vK.x));gl_FragColor=vec4(eclaire(c*mix(1.,.80,uMouille),n,vK.x,vK.w,1.),1.);}`});
  const brins=(n,se)=>{const nv=se*2+1,P=new Float32Array(n*nv*3),Q=new Float32Array(n*nv*4),I=n*nv>65535?new Uint32Array(n*(se*2-1)*3):new Uint16Array(n*(se*2-1)*3);let q=0;for(let i=0;i<n;i++){for(let k=0;k<nv;k++){const j=i*nv+k,l=k>>1;P[j*3]=k===nv-1?0:k&1?1:-1;P[j*3+1]=k===nv-1?1:Math.pow(l/se,.85);Q.set(B.subarray(i*4,i*4+4),j*4)}for(let l=0;l<se;l++){const a=i*nv+l*2;I[q++]=a;I[q++]=a+1;I[q++]=a+2;if(l<se-1){I[q++]=a+1;I[q++]=a+3;I[q++]=a+2}}}const g=new THREE.InstancedBufferGeometry();g.setAttribute('position',new THREE.BufferAttribute(P,3));g.setAttribute('b',new THREE.BufferAttribute(Q,4));g.setIndex(new THREE.BufferAttribute(I,1));return g};
  this.L=[[1,3,24],[.60,2,40],[.28,2,70],[.10,1,150]].map(([f,s,c])=>{const g=brins(Math.round(N*f),s),a=new THREE.InstancedBufferAttribute(new Float32Array(c*2),2).setUsage(THREE.DynamicDrawUsage);g.setAttribute('io',a);g.instanceCount=0;const o=new THREE.Mesh(g,m);o.frustumCulled=false;o.receiveShadow=true;o.layers.set(2);o.name='herbe';G.add(o);let d=0;while(f<1&&dens(d,this.e)>f)d+=.25;return{o,a,c,d}});
  // epis et fleurs des champs, plies par la meme main
  {const n=leger?26:46,g=new THREE.InstancedBufferGeometry(),P=[],Q=[],K=[],I=[];const sm=(x,y,z,b,k)=>{P.push(x,y,z);Q.push(...b);K.push(...k);return P.length/3-1};for(let i=0;i<n;i++){const b=[rnd()*T,rnd()*T,i/n,rnd()],ep=i%5<2;if(ep){const s=[sm(-1,0,0,b,[0,0,1,0]),sm(1,0,0,b,[1,0,1,0]),sm(-1,.5,0,b,[0,.5,1,0]),sm(1,.5,0,b,[1,.5,1,0]),sm(-1,1,0,b,[0,1,1,0]),sm(1,1,0,b,[1,1,1,0])];I.push(s[0],s[1],s[2],s[1],s[3],s[2],s[2],s[3],s[4],s[3],s[5],s[4])}else{const a=sm(-1,0,0,b,[0,0,0,0]),c=sm(1,0,0,b,[0,0,0,0]),e=sm(0,1,0,b,[0,0,0,0]);I.push(a,c,e);const np=5+i%3,o=sm(0,1,0,b,[0,0,2,0]);for(let k=0;k<np;k++){const w=k/np*6.283,h=.42;const p=sm(Math.cos(w-h)*.62,1,Math.sin(w-h)*.62,b,[1,0,2,0]),q=sm(Math.cos(w)*1.05,1,Math.sin(w)*1.05,b,[1,1,2,0]),r=sm(Math.cos(w+h)*.62,1,Math.sin(w+h)*.62,b,[1,0,2,0]);I.push(o,p,q,o,q,r)}}}
   g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setAttribute('b',new THREE.Float32BufferAttribute(Q,4));g.setAttribute('k',new THREE.Float32BufferAttribute(K,4));g.setIndex(I);const c=60,a=new THREE.InstancedBufferAttribute(new Float32Array(c*2),2).setUsage(THREE.DynamicDrawUsage);g.setAttribute('io',a);g.instanceCount=0;const uf={...u,tFe:X.fe};const mf=new THREE.ShaderMaterial({name:'fleurs',side:2,lights:true,uniforms:uf,vertexShader:'uniform sampler2D uBr;\n'+BRUITT+HERBE+HAUTEUR+COMMUN+`attribute vec4 b,k;varying vec3 vF;void main(){vec2 p=io+b.xy;float q=b.w,d=distance(cameraPosition.xz,p);vec2 u=(p+320.5)/641.;float v=texture2D(tA,u).r,riz=texture2D(tB,u).r,zo=n2(p*.05+31.),zk=n2(p*.021+77.);bool ep=k.z==1.;float vis=smoothstep(uPeR*.55,uPeR*.40,d)*step(.22,v)*step(riz,.5)*(ep?step(q,smoothstep(.42,.80,v)*.62):step(q,smoothstep(.55,.85,zo)*.5));if(vis<=0.){gl_Position=vec4(2.,2.,2.,1.);return;}
    float H=(ep?.62+.45*q:.26+.34*fract(q*11.)*v+.18*v)*vis*ras(p)*mix(.25,1.,smoothstep(.9,2.1,d));vec4 tr=vec4(0.);{vec2 e=(p-uTrC.xy)/uTrC.z;if(max(abs(e.x),abs(e.y))<.49)tr=texture2D(tTr,e+.5);}float w=q*44.;vec2 B=vec2(cos(w),sin(w))*.14+plie(p,q,.9)*(1.-tr.b*.7)+tr.rg*1.5;float th=min(length(B),1.5),t=position.y;vec2 bd=B/max(length(B),1e-3);float s=sin(th*t),c=cos(th*t*.9);vec3 P=vec3(p.x+bd.x*s*H*t,haut(p)-.03+c*H*t,p.y+bd.y*s*H*t);vec2 sd=normalize(vec2(-(cameraPosition.z-p.y),cameraPosition.x-p.x));vN=normalize(vec3(bd.x*s*.5,1.,bd.y*s*.5));vF=vec3(k.xy,k.z);float tp=t;
    if(ep){P.xz+=sd*position.x*H*.30;vF.xy=vec2((2.+.03+.94*k.x)/4.,mix(.985,.505,k.y));vC=vec3(.74,.70,.52);}else if(k.z==2.){float r=.009+.009*fract(q*5.);vec3 x=normalize(vec3(1.,-vN.x/max(vN.y,.2),0.)),z=cross(x,vN);P+=(x*position.x+z*position.z)*r+vN*r*.30*length(position.xz)*(fract(q*3.)-.2);float e=floor(fract(zk*3.+q*.35)*4.);vC=e<1.?vec3(.62,.61,.56):e<2.?vec3(.80,.52,.05):e<3.?vec3(.44,.22,.80):vec3(.85,.06,.035);if(k.x<.5)vC=e<3.&&e>=1.?vC*.55:vec3(.75,.48,.05);}else{P.xz+=sd*position.x*.0028;vC=teinteHerbe(p)*1.1;}
    vP=P;vK=vec4(ep?.35+.65*t:t,1.,q,.8);vL=lum(P);`+OMB+`
    gl_Position=projectionMatrix*viewMatrix*vec4(P,1.);}`,fragmentShader:FS+`uniform sampler2D tFe;varying vec3 vF;void main(){vec3 c=vC;if(vF.z>.5&&vF.z<1.5){vec4 q=texture2D(tFe,vF.xy);if(q.a<.38)discard;c*=q.rgb*1.5;}gl_FragColor=vec4(eclaire(c*mix(1.,.8,uMouille),normalize(vN),vK.x,vK.w,.8),1.);}`});const o=new THREE.Mesh(g,mf);o.frustumCulled=false;o.layers.set(2);o.name='fleurs';o.receiveShadow=true;G.add(o);this.F={o,a,c}}
  this.tr=new Traces(R,leger);this.P=new THREE.Vector3(1e9);this.D=new THREE.Vector3();this.f=new THREE.Frustum();this.b=new THREE.Box3();this.mm=new THREE.Matrix4()}
 // parcelles visibles, rangees par finesse
 maj(C,terrain,herbe){const P=C.position;C.updateMatrixWorld();this.f.setFromProjectionMatrix(this.mm.multiplyMatrices(C.projectionMatrix,C.matrixWorldInverse));const R=this.Rm,i0=Math.floor((P.x-R)/T),i1=Math.floor((P.x+R)/T),j0=Math.floor((P.z-R)/T),j1=Math.floor((P.z+R)/T),L=this.L,n=[0,0,0,0];let nf=0;this.ca??=new Map();for(let i=i0;i<=i1;i++)for(let j=j0;j<=j1;j++){const x=i*T,z=j*T,dx=Math.max(x-P.x,0,P.x-x-T),dz=Math.max(z-P.z,0,P.z-z-T),d=Math.hypot(dx,dz);if(d>R)continue;const k=i*1024+j;let e=this.ca.get(k);if(e===undefined){let mx=0,a=1e9,b=-1e9;for(let u=0;u<=4;u+=1)for(let v=0;v<=4;v+=1){mx=Math.max(mx,herbe(x+u,z+v));const h=terrain.h(x+u,z+v);a=Math.min(a,h);b=Math.max(b,h)}e=mx>.05?[a-.1,b+1]:null;this.ca.set(k,e)}if(!e)continue;this.b.min.set(x-.6,e[0],z-.6);this.b.max.set(x+T+.6,e[1],z+T+.6);if(!this.f.intersectsBox(this.b))continue;let q=3;while(q>0&&d<L[q].d)q--;while(q<3&&n[q]>=L[q].c)q++;if(n[q]>=L[q].c)continue;L[q].a.setXY(n[q]++,x,z);if(d<R*.55&&nf<this.F.c)this.F.a.setXY(nf++,x,z)}
  L.forEach((l,q)=>{l.o.geometry.instanceCount=n[q];l.o.visible=n[q]>0;l.a.needsUpdate=true});this.F.o.geometry.instanceCount=nf;this.F.o.visible=nf>0;this.F.a.needsUpdate=true;this.n=n}}
