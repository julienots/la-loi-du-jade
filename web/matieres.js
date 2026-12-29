// Matieres photographiques des interieurs, en tableaux de textures
import * as THREE from 'three';
export const X={mc:{value:null},mn:{value:null}};
import {image} from './images.js';
async function tableau(noms,w,h,srgb,av){const D=new Uint8Array(w*h*4*noms.length),c=document.createElement('canvas');c.width=w;c.height=h;const x=c.getContext('2d',{willReadFrequently:true});const L=noms.map(image);for(let k=0;k<noms.length;k++){const i=await L[k];x.drawImage(i,0,0,w,h);D.set(x.getImageData(0,0,w,h).data,k*w*h*4);av()}
 const t=new THREE.DataArrayTexture(D,w,h,noms.length);t.format=THREE.RGBAFormat;t.colorSpace=srgb?THREE.SRGBColorSpace:THREE.NoColorSpace;t.wrapS=t.wrapT=THREE.RepeatWrapping;t.minFilter=THREE.LinearMipmapLinearFilter;t.magFilter=THREE.LinearFilter;t.generateMipmaps=true;t.anisotropy=8;t.needsUpdate=true;t.onUpdate=()=>{t.image.data=null;t.onUpdate=null};return t}
export async function chargeMatieres(leger,av=()=>{}){const s=leger?512:1024,n=q=>[...Array(12)].map((_,i)=>'m'+i+q);const[d,e]=await Promise.all([tableau(n('_c'),s,s,1,av),tableau(n('_n'),s,s,0,av)]);X.mc.value=d;X.mn.value=e}
// eclairage d'ambiance photographie : panorama de nuit encode en logarithme
export async function ambiance(R,n,k=1,PL=99){const i=await image(n),w=1024,h=512,c=document.createElement('canvas');c.width=w;c.height=h;const x=c.getContext('2d');x.drawImage(i,0,0);const s=x.getImageData(0,0,w,h).data,D=new Float32Array(w*h*4);for(let y=0;y<h;y++)for(let u=0;u<w;u++){const a=(y*w+u)*4,b=((h-1-y)*w+u)*4;for(let q=0;q<3;q++)D[b+q]=(2**(s[a+q]/255*12)-1)/16*k;const mx=Math.max(D[b],D[b+1],D[b+2]);if(mx>PL){const r=(PL+(mx-PL)/(1+(mx-PL)/PL))/mx;D[b]*=r;D[b+1]*=r;D[b+2]*=r}D[b+3]=1}const t=new THREE.DataTexture(D,w,h,THREE.RGBAFormat,THREE.FloatType);t.mapping=THREE.EquirectangularReflectionMapping;t.minFilter=t.magFilter=THREE.LinearFilter;t.needsUpdate=true;const P=new THREE.PMREMGenerator(R),e=P.fromEquirectangular(t).texture;t.dispose();return e}
// fonctions communes aux shaders : relief sans tangentes, pieces en profondeur
export const GLX=`precision highp sampler2DArray;uniform sampler2DArray tMc,tMn;
vec3 relief(vec3 N,vec3 P,vec2 u,vec2 n,float k){vec3 a=dFdx(P),b=dFdy(P);vec2 c=dFdx(u),d=dFdy(u);vec3 p=cross(b,N),q=cross(N,a),T=p*c.x+q*d.x,B=p*c.y+q*d.y;float m=inversesqrt(max(max(dot(T,T),dot(B,B)),1e-20));n=(n*2.-1.)*k;return normalize(N+(T*n.x+B*n.y)*m*(gl_FrontFacing?1.:1.));}
`;
export const lieX=u=>{u.tMc=X.mc;u.tMn=X.mn};
