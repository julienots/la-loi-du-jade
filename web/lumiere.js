// Eclairage des reverberes calcule dans les shaders : toute la ville et tous les personnages, sans aucune lampe three.js
import * as THREE from 'three';
export const U={uHv:{value:new THREE.Vector4()},uVille:{value:1},uT:{value:0},uMouille:{value:1},uRef:{value:null},uRefM:{value:new THREE.Matrix4()},uRefOn:{value:0},uPx:{value:new THREE.Vector2(1,1)},uL:{value:[...Array(10)].map(()=>new THREE.Vector4(0,0,0,0))},uLc:{value:[...Array(10)].map(()=>new THREE.Vector3())},uB:{value:[...Array(14)].map(()=>new THREE.Vector4())},uBc:{value:[...Array(14)].map(()=>new THREE.Vector3())},uFxP:{value:[...Array(3)].map(()=>new THREE.Vector4())},uFxC:{value:[...Array(3)].map(()=>new THREE.Vector3())}};
export const BRUIT=`float h21(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h21(i),h21(i+vec2(1,0)),f.x),mix(h21(i+vec2(0,1)),h21(i+vec2(1,1)),f.x),f.y);}
float fb2(vec2 p){return n2(p)*.5+n2(p*2.1+7.)*.27+n2(p*4.3+3.)*.15+n2(p*9.+1.)*.08;}`;
// le meme bruit, calcule une fois pour toutes et lu dans une texture : une lecture au lieu de quatre hachages
{let n=256,D=new Float32Array(n*n),g=12345;for(let i=0;i<D.length;i++){g=(g*16807)%2147483647;D[i]=g/2147483647}const M=[],h=D=>Uint16Array.from(D,THREE.DataUtils.toHalfFloat);for(;;){M.push({data:h(D),width:n,height:n});if(n===1)break;const m=n>>1,E=new Float32Array(m*m);for(let j=0;j<m;j++)for(let i=0;i<m;i++)E[j*m+i]=(D[2*j*n+2*i]+D[2*j*n+2*i+1]+D[(2*j+1)*n+2*i]+D[(2*j+1)*n+2*i+1])/4;D=E;n=m}const t=new THREE.DataTexture(M[0].data,256,256,THREE.RedFormat,THREE.HalfFloatType);t.mipmaps=M;t.wrapS=t.wrapT=THREE.RepeatWrapping;t.magFilter=THREE.LinearFilter;t.minFilter=THREE.LinearMipmapLinearFilter;t.generateMipmaps=false;t.needsUpdate=true;U.uBr={value:t};U.uNL={value:0}}
export const BRUITT=`float n2(vec2 p){vec2 i=floor(p),f=p-i;f=f*f*(3.-2.*f);return texture2D(uBr,(i+f+.5)*.00390625).r;}
float fb2(vec2 p){return n2(p)*.5+n2(p*2.1+7.)*.27+n2(p*4.6+3.)*.23;}`;
// nombre de lampes allumees : les boucles s'arretent la
export function compteLampes(){let n=0;U.uL.value.forEach((v,i)=>{if(v.w>=.01)n=i+1});U.uNL.value=n;let k=0;U.uFxP.value.forEach((v,i)=>{if(v.w>=.02)k=i+1});U.uNF.value=k}
U.uNF={value:0};
export const LAMPES=`uniform float uVille;uniform int uNL,uNF;uniform vec4 uL[10];uniform vec3 uLc[10];uniform vec4 uFxP[3];uniform vec3 uFxC[3];
vec3 lV,lF,lS;float lR;
void eclat(vec3 N,vec3 L,vec3 E){float nl=max(dot(N,L),0.);if(nl<=0.)return;vec3 H=normalize(L+lV);float nv=max(dot(N,lV),.02),nh=max(dot(N,H),0.),a=max(lR*lR,.012),a2=a*a,d=nh*nh*(a2-1.)+1.,D=a2/(3.1416*d*d),k=a*.5,G=.25/((nl*(1.-k)+k)*(nv*(1.-k)+k));lS+=min(E*nl*D*G*(lF+(1.-lF)*pow(1.-max(dot(lV,H),0.),5.)),vec3(9.));}
vec3 lampes0(vec3 P,vec3 N){vec3 s=uVille<.5?mix(vec3(.055,.045,.040),vec3(.085,.08,.09),.5+.5*N.y):vec3(0.);for(int i=0;i<10;i++){if(i>=uNL)break;if(uL[i].w<.01)continue;vec3 L=uL[i].xyz-P;float d2=dot(L,L);L*=inversesqrt(d2);vec3 E=uLc[i]*uL[i].w/(d2+1.2)*mix(.42,1.25,smoothstep(-.15,.75,L.y));s+=E*(max(dot(N,L),0.)*.9+.1*(.5+.5*dot(N,L)));eclat(N,L,E);}return s;}
vec3 lampes(vec3 P,vec3 N){vec3 s=lampes0(P,N);for(int i=0;i<3;i++){if(i>=uNF)break;if(uFxP[i].w<.02)continue;vec3 L=uFxP[i].xyz-P;float d2=dot(L,L);L*=inversesqrt(d2+1e-4);vec3 E=uFxC[i]*uFxP[i].w/(d2+1.7)*exp(-d2*.006);E/=1.+.20*max(E.r,max(E.g,E.b));s+=E*(max(dot(N,L),0.)*.92+.08);eclat(N,L,E*.30);}return s;}`;
// ---------- plein air : ombre lointaine de toute la vallee, ombre des nuages, air entre l'oeil et les montagnes
Object.assign(U,{uOmL:{value:null},uOmM:{value:new THREE.Matrix4()},uOmC:{value:new THREE.Vector4()},uDS:{value:new THREE.Vector3(0,1,0)},uCS:{value:new THREE.Vector3(1,1,1)},uCA:{value:new THREE.Vector3(.5,.6,.7)},uAir:{value:new THREE.Vector4(.0022,.020,0,1)},uNuit:{value:0},uNu:{value:.4},uReflet:{value:0},uSS:{value:1}});
export const AIR=`uniform sampler2D uOmL,uBr;uniform mat4 uOmM;uniform vec4 uOmC,uAir;uniform vec3 uDS,uCS,uCA;uniform vec3 uSuivi;uniform float uNu,uTa,uReflet;
float nA(vec2 p){vec2 i=floor(p),f=p-i;f=f*f*(3.-2.*f);return texture2D(uBr,(i+f+.5)*.00390625).r;}
float nuage(vec2 p){vec2 q=p*.0062+vec2(uTa*.006,uTa*.0021);float n=nA(q)*.6+nA(q*2.3+3.)*.28+nA(q*5.1+8.)*.12;return 1.-uNu*smoothstep(.46,.68,n);}
float ombreLoin(vec3 P){if(uAir.w<.5)return 1.;float nu=nuage(P.xz);vec3 q=(uOmM*vec4(P,1.)).xyz;if(abs(q.x-.5)>.497||abs(q.y-.5)>.497)return nu;vec2 t=q.xy*uOmC.w-.5,f=fract(t);vec2 b=(floor(t)+.5)/uOmC.w;float e=1./uOmC.w,z=q.z-uOmC.z;vec4 s=step(vec4(z),vec4(texture2D(uOmL,b).r,texture2D(uOmL,b+vec2(e,0.)).r,texture2D(uOmL,b+vec2(0.,e)).r,texture2D(uOmL,b+vec2(e,e)).r));float o=mix(mix(s.x,s.y,f.x),mix(s.z,s.w,f.x),f.y);return nu*o;}
vec3 air(vec3 c,vec3 P){if(uAir.w<.5)return c;vec3 D=P-cameraPosition;float l=length(D);D/=l;float h0=cameraPosition.y,dy=D.y*l,b=uAir.y;float o=uAir.x*exp(-b*max(h0,0.))*l*(abs(dy*b)>1e-3?(1.-exp(-dy*b))/(dy*b):1.);o+=uAir.z*(1.-exp(-l*.02))*exp(-max(min(P.y,h0),0.)*.16)*3.;float T=exp(-min(o,8.));float s=max(dot(D,uDS),0.);vec3 a=uCA+uCS*(pow(s,6.)*.10+pow(s,48.)*.22);return c*T+a*(1.-T);}`;
export function uniAir(u){for(const k of['uOmL','uOmM','uOmC','uDS','uCS','uCA','uAir','uNu','uReflet','uSuivi','uBr'])u[k]=U[k];u.uTa=U.uT}
U.uSuivi={value:new THREE.Vector3()};
// ombre douce : si le centre et les quatre coins du filtre sont d'accord, inutile de lire les onze autres points
{const k='shadowmap_pars_fragment',c=THREE.ShaderChunk[k],a='vec2 uv = shadowCoord.xy;\n\t\t\tvec2 f = fract( uv * shadowMapSize + 0.5 );\n\t\t\tuv -= f * texelSize;',i=c.indexOf(a);if(i<0)console.error('lumiere : le filtre des ombres a change');else{const j=c.indexOf('shadow = (',i),e=c.indexOf(';',j)+1;THREE.ShaderChunk[k]=c.slice(0,j)+'float c0=texture2DCompare(shadowMap,uv+vec2(-dx,-dy),shadowCoord.z),c1=texture2DCompare(shadowMap,uv+vec2(2.*dx,-dy),shadowCoord.z),c2=texture2DCompare(shadowMap,uv+vec2(-dx,2.*dy),shadowCoord.z),c3=texture2DCompare(shadowMap,uv+vec2(2.*dx,2.*dy),shadowCoord.z),c4=texture2DCompare(shadowMap,uv+f*texelSize,shadowCoord.z);float cs=c0+c1+c2+c3+c4;if(cs<.5)shadow=0.;else if(cs>4.5)shadow=1.;else '+c.slice(j,e)+c.slice(e)}}
// le soleil passe d'abord par l'ombre proche, puis par celle de la vallee entiere
const SOLEIL=THREE.ShaderChunk.lights_fragment_begin.replace(/directLight\.color \*= \( directLight\.visible && receiveShadow \) \? getShadow\( directionalShadowMap[^;]+;/,m=>m+' directLight.color*=ombreLoin(vPM);');if(!SOLEIL.includes('ombreLoin'))console.error('lumiere : le bloc du soleil a change');
export{SOLEIL};
export function avecLampes(m,f=1){const o=m.onBeforeCompile;m.onBeforeCompile=(s,r)=>{o?.call(m,s,r);s.uniforms.uVille=U.uVille;s.uniforms.uL=U.uL;s.uniforms.uLc=U.uLc;s.uniforms.uFxP=U.uFxP;s.uniforms.uFxC=U.uFxC;s.uniforms.uNL=U.uNL;s.uniforms.uNF=U.uNF;uniAir(s.uniforms);s.vertexShader='varying vec3 vPM;\n'+s.vertexShader.replace('#include <project_vertex>',`#include <project_vertex>
{vec4 wp=vec4(transformed,1.);
#ifdef USE_INSTANCING
wp=instanceMatrix*wp;
#endif
vPM=(modelMatrix*wp).xyz;}`);s.fragmentShader='varying vec3 vPM;\n'+LAMPES+'\n'+AIR+'\n'+s.fragmentShader.replace('#include <lights_fragment_begin>',SOLEIL).replace('#include <fog_fragment>','{float q_=dot(gl_FragColor.rgb,vec3(1.));if(!(q_<48.)||q_<0.)gl_FragColor.rgb=diffuseColor.rgb*.04;}\n if(uAir.w>.5)gl_FragColor.rgb=air(gl_FragColor.rgb,vPM);\n else{\n#include <fog_fragment>\n}').replace('#include <lights_fragment_end>',`#include <lights_fragment_end>
 {lV=normalize(cameraPosition-vPM);lF=material.specularColor;lR=material.roughness;lS=vec3(0.);
 reflectedLight.directDiffuse+=diffuseColor.rgb*(1.-metalnessFactor)*lampes(vPM,inverseTransformDirection(normal,viewMatrix))*.318*${f.toFixed(2)};reflectedLight.directSpecular+=lS*${f.toFixed(2)};}`)};const k=m.customProgramCacheKey?.bind(m);m.customProgramCacheKey=()=>'L'+m.name+(m.map?1:0);return m}

// les lampes les plus proches de la camera, pour la brume lumineuse (poids continu : aucune lampe n'apparait d'un coup)
export let VI=[];export const lampesVallee=L=>{VI=L};
export function brume(P,L){const D=(L||VI).map(l=>[(l[0]-P.x)**2+(l[1]-P.y)**2+(l[2]-P.z)**2,l]).sort((a,b)=>a[0]-b[0]),R=D[11]?Math.sqrt(D[11][0]):1e3;for(let i=0;i<3;i++){const p=U.uFxP.value[i];U.uB.value[11+i].set(p.x,p.y,p.z,i?p.w*.010:0);U.uBc.value[11+i].copy(U.uFxC.value[i])}for(let i=0;i<11;i++){const q=D[i],v=U.uB.value[i];if(!q){v.set(0,0,0,0);continue}const d=Math.sqrt(q[0]),k=Math.min(1,Math.max(0,(R-d)/(R*.3)));v.set(q[1][0],q[1][1],q[1][2],(q[1][5]??q[1][4])*k*(L?1:U.uNuit.value));U.uBc.value[i].set(...q[1][3])}}

// ce qui passe entre la camera et le heros s'efface en grain fin (feuillage, objets, ennemis, dragon)
// Duan lui-meme s'efface quand un mur pousse la camera contre son dos
export function proche(m){const f=m.onBeforeCompile;m.onBeforeCompile=(s,R)=>{f?.call(m,s,R);s.uniforms.uHv=U.uHv;s.fragmentShader='uniform vec4 uHv;\n'+s.fragmentShader.replace('#include <clipping_planes_fragment>',`#include <clipping_planes_fragment>
 if(uHv.w>.5){float k=mix(.10,1.,smoothstep(.70,1.35,length(uHv.xyz)));if(k<.996&&k<fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))))+.004)discard;}`)};const k=m.customProgramCacheKey?.bind(m);m.customProgramCacheKey=()=>'P'+(k?k():'');return m}
export function voile(m,r=.62){const f=m.onBeforeCompile;m.onBeforeCompile=(s,R)=>{f?.call(m,s,R);s.uniforms.uHv=U.uHv;s.fragmentShader='uniform vec4 uHv;\n'+s.fragmentShader.replace('#include <clipping_planes_fragment>',`#include <clipping_planes_fragment>
 if(uHv.w>.5){vec3 q=-vViewPosition;float t=dot(q,uHv.xyz)/dot(uHv.xyz,uHv.xyz);float k=smoothstep(.45,1.15,length(q));if(t>0.&&t<.86)k=min(k,max(smoothstep(${(r*.45).toFixed(2)},${r.toFixed(2)},length(q-uHv.xyz*t)),smoothstep(.76,.86,t)));if(k<.996&&k<fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))))+.004)discard;}`)};const k=m.customProgramCacheKey?.bind(m);m.customProgramCacheKey=()=>'V'+r+(k?k():'');return m}
