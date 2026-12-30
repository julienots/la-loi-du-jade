// Deplacements par recherche de mouvement : plusieurs fois par seconde, on cherche dans 150 s de captures (et leur miroir)
// l'image qui colle le mieux a l'intention du joueur et a la pose du moment. Departs, arrets, volte-faces et virages viennent de vrais acteurs.
const TT=[6,12,20],ND=27,BL=16,angle=a=>Math.atan2(Math.sin(a),Math.cos(a));
let B=null;
const PO=[1,1,1,1,1,1, 1.35,1.35,1.35,1.35,1.35,1.35, .8,.8,.8,.8,.8,.8, .9,.9,.9,.9,.9,.9, 1,1,1];
export async function chargeAllure(G,H){const r=await fetch('data/allure.bin');if(!r.ok)throw Error('fichier manquant : allure');const b=await r.arrayBuffer(),l=new DataView(b).getUint32(0,true),h=JSON.parse(new TextDecoder().decode(new Uint8Array(b,4,l))),o=4+l,N=h.n,no=h.os.length;
 const q=new Int16Array(b.slice(o,o+h.r)),rc=new Float32Array(b.slice(o+h.r,o+h.r+N*28)),os=h.os.map(n=>G.ib[n]),mi=h.os.map(n=>{const m=n.replace(/[LR]$/,c=>/\.[LR]$/.test(n)?(c==='L'?'R':'L'):c);return h.os.indexOf(m)}),seg=new Int16Array(N);
 h.seg.forEach(([,a,n],i)=>seg.fill(i,a,a+n));B={N,no,q,rc,os,mi,seg,S:h.seg,ib:h.os};
 // positions des pieds dans le repere du personnage
 const F=new Float32Array(N*2*ND),pi=new Float32Array(N*6),ch=s=>['root','pelvis.'+s,'upperleg01.'+s,'upperleg02.'+s,'lowerleg01.'+s,'lowerleg02.'+s,'foot.'+s].map(n=>[h.os.indexOf(n),G.ib[n]*3]),C=[ch('L'),ch('R')];
 for(let f=0;f<N;f++)for(let s=0;s<2;s++){let x=0,y=0,z=0,w=1,px=0,py=0,pz=0,pb=0;C[s].forEach(([j,g],k)=>{if(!k){px=H[g]+rc[f*7];py=H[g+1]+rc[f*7+1];pz=H[g+2]+rc[f*7+2]}else{const vx=H[g]-H[pb],vy=H[g+1]-H[pb+1],vz=H[g+2]-H[pb+2],tx=2*(y*vz-z*vy),ty=2*(z*vx-x*vz),tz=2*(x*vy-y*vx);px+=vx+w*tx+y*tz-z*ty;py+=vy+w*ty+z*tx-x*tz;pz+=vz+w*tz+x*ty-y*tx}pb=g;const i=(f*no+j)*4,X=q[i]/32767,Y=q[i+1]/32767,Z=q[i+2]/32767,W=q[i+3]/32767,a=w*X+x*W+y*Z-z*Y,b=w*Y-x*Z+y*W+z*X,c=w*Z+x*Y-y*X+z*W;w=w*W-x*X-y*Y-z*Z;x=a;y=b;z=c});pi[f*6+s*3]=px;pi[f*6+s*3+1]=py;pi[f*6+s*3+2]=pz}
 const suiv=B.suiv=(f,n=1)=>{const s=h.seg[seg[f]],e=s[1]+s[2]-1;return s[3]?s[1]+(f-s[1]+n)%s[2]:Math.min(e,f+n)};B.ok=new Uint8Array(N);
 for(let f=0;f<N;f++){const s=h.seg[seg[f]],fin=s[1]+s[2]-1,arr=Math.hypot(rc[fin*7+3],rc[fin*7+4])<.25;B.ok[f]=s[3]||fin-f>13||arr&&fin-f>1?1:0;
  let x=0,z=0,y=0,g=f;const o=f*ND;for(let k=1,c=0;k<=TT[2];k++){const vx=rc[g*7+3],vz=rc[g*7+4],S=Math.sin(y),K=Math.cos(y);x+=(vx*K+vz*S)/30;z+=(vz*K-vx*S)/30;y+=rc[g*7+5]/30;g=suiv(g);if(k===TT[c]){F[o+c*2]=x;F[o+c*2+1]=z;F[o+6+c*2]=Math.sin(y);F[o+7+c*2]=Math.cos(y);c++}}
  const a=Math.max(s[1],f-1),b=Math.min(fin,f+1),d=(b-a)/30;for(let k=0;k<6;k++){F[o+12+k]=pi[f*6+k];F[o+18+k]=(pi[b*6+k]-pi[a*6+k])/d}F[o+24]=rc[f*7+3];F[o+25]=(rc[b*7+1]-rc[a*7+1])/d;F[o+26]=rc[f*7+4]}
 // le miroir double les captures sans rien peser
 for(let f=0;f<N;f++){const a=f*ND,b=(f+N)*ND;for(let k=0;k<12;k+=2){F[b+k]=-F[a+k];F[b+k+1]=F[a+k+1]}for(const u of[12,18])for(let k=0;k<3;k++){const s=k?1:-1;F[b+u+k]=F[a+u+3+k]*s;F[b+u+3+k]=F[a+u+k]*s}F[b+24]=-F[a+24];F[b+25]=F[a+25];F[b+26]=F[a+26]}
 const G_=[[0,6],[6,12],[12,18],[18,24],[24,27]],E=new Float32Array(ND);for(const[a,b]of G_){let t=0;for(let k=a;k<b;k++){let m=0,v=0;for(let f=0;f<2*N;f++)m+=F[f*ND+k];m/=2*N;for(let f=0;f<2*N;f++)v+=(F[f*ND+k]-m)**2;t+=Math.sqrt(v/(2*N))}t/=b-a;for(let k=a;k<b;k++)E[k]=PO[k]/t}
 for(let f=0;f<2*N;f++)for(let k=0;k<ND;k++)F[f*ND+k]*=E[k];B.F=F;B.E=E;
 // boites englobantes : la recherche saute d'un bloc les captures sans rapport
 const nb=B.nb=Math.ceil(N/BL)*2;B.bas=new Float32Array(nb*ND).fill(1e9);B.haut=new Float32Array(nb*ND).fill(-1e9);B.plein=new Uint8Array(nb);for(let g=0;g<2*N;g++){const m=g>=N?1:0,f=g-m*N;if(!B.ok[f])continue;const b=(f/BL|0)+m*nb/2;B.plein[b]=1;for(let k=0;k<ND;k++){const v=F[g*ND+k];if(v<B.bas[b*ND+k])B.bas[b*ND+k]=v;if(v>B.haut[b*ND+k])B.haut[b*ND+k]=v}}
 B.arr=Uint8Array.from(h.seg,s=>{const e=(s[1]+s[2]-1)*7;return!s[3]&&Math.hypot(rc[e+3],rc[e+4])<.3?1:0});B.sty=Uint8Array.from(h.seg,s=>s[4]);B.bou=Uint8Array.from(h.seg,s=>s[3]);return B}
function cout(g,lim){const F=B.F;let o=g*ND,c=0;for(let k=0;k<12;k++){const d=F[o+k]-Q[k];c+=d*d}if(c>=lim)return c;for(let k=12;k<ND;k++){const d=F[o+k]-Q[k];c+=d*d}return c}
const Q=new Float32Array(ND);
export class Allure{
 constructor(p){this.p=p;this.f=0;this.m=0;this.c={nom:'marche',mm:1,v:1,duree:1,fps:30,f:2};this.on=false;this.t=0;this.bits=0;this.va=[0,0];this.w=0;this.vd=[0,0];this.sauts=0;this.k=1;this.vu=[];this.h=0}
 // entree en mouvement : on part de la pose reelle du corps
 entre(){this.on=true;this.neuf=1;this.t=0;this.age=0}
 // vs : vitesse simulee (repere du personnage), vd : vitesse voulue, dy : ecart de cap voulu, h : souplesse de l'intention
 maj(dt,vs,vd,dy,hv=.10,hr=.10){const N=B.N,F=B.F,E=B.E;this.age+=dt;this.t-=dt;this.h+=dt;
  if(!this.neuf){this.f+=dt*30*this.k;const s=B.S[B.seg[Math.min(N-1,this.i0)]],a=s[1],n=s[2];if(s[3])this.f=a+(this.f-a)%n;else if(this.f>a+n-1.02){this.f=a+n-1.02;if(!this.fin){this.fin=1;this.t=0}}this.i0=Math.floor(this.f)}
  const saut=Math.hypot(vd[0]-this.vd[0],vd[1]-this.vd[1])>1.1||Math.abs(angle(dy-(this.dy||0)))>.8;
  if(this.neuf||this.t<=0||saut&&this.age>.05){this.vd[0]=vd[0];this.vd[1]=vd[1];this.t=this.per||.1;this.cherche(vs,vd,dy,hv,hr)}this.dy=dy;
  const i=this.i0,s=B.S[B.seg[i]],j=B.suiv(i),u=this.f-i,r=B.rc,g=this.m?-1:1;this.va[0]=(r[i*7+3]*(1-u)+r[j*7+3]*u)*g;this.va[1]=r[i*7+4]*(1-u)+r[j*7+4]*u;this.w=(r[i*7+5]*(1-u)+r[j*7+5]*u)*g;const b=r[(u<.5?i:j)*7+6]|0;this.bits=this.m?(b&1)<<1|b>>1:b}
 cherche(vs,vd,dy,hv,hr){const N=B.N,F=B.F,E=B.E,ne=this.neuf;
  // trajectoire probable : ressort amorti vers l'intention
  const y=1.386/hv,jx=vs[0]-vd[0],jz=vs[1]-vd[1],ax=this.ax||0,az=this.az||0;TT.forEach((t,c)=>{t/=30;const e=Math.exp(-y*t),i1=(1-e)/y;Q[c*2]=(vd[0]*t+jx*i1)*E[0];Q[c*2+1]=(vd[1]*t+jz*i1)*E[0];const a=dy*(1-Math.exp(-1.386/hr*t)*(1+1.386/hr*t*.5));Q[6+c*2]=Math.sin(a)*E[6];Q[7+c*2]=Math.cos(a)*E[6]});
  if(ne){const P=this.p.P,I=this.p.ibP,k=1/this.p.k;for(let s=0;s<2;s++)for(let q=0;q<3;q++){Q[12+s*3+q]=P[I[s]*3+q]*k*E[12];Q[18+s*3+q]=0}Q[24]=vs[0]*E[24];Q[25]=0;Q[26]=vs[1]*E[24]}else{const o=(this.i0+(this.m?N:0))*ND;for(let k=12;k<ND;k++)Q[k]=F[o+k]}
  // l'image en cours a l'avantage : on ne change que pour nettement mieux
  let best=1e9,bi=-1;const V_=Math.hypot(vd[0],vd[1]),Vs=Math.hypot(vs[0],vs[1]),lent=V_<2.3&&Vs<2.3?14:0,vite=V_>3?1.2:0,stop=V_<.05&&Vs>.35,ps=stop?4+(this.ts=(this.ts||0)+1)*2.5:this.ts=0,part=ne&&Vs<.5&&V_>.3,vu=this.vu;while(vu.length&&this.h-vu[0][2]>.7)vu.shift();if(!ne)vu.push([this.i0,this.m,this.h]);else vu.length=0;
  const ici=ne?-1:this.i0+(this.m?N:0),si=ne?-1:B.seg[this.i0];if(ici>=0&&!this.fin){best=cout(ici,1e9)*.86-.25+(B.sty[si]?lent:vite)+(stop&&!B.arr[si]?ps:0);bi=ici}
  const{bas,haut,plein,seg,ok,sty,bou,arr}=B;for(let b=0;b<B.nb;b++){if(!plein[b])continue;const o=b*ND;let c=0;const lim=best+.35;for(let k=0;k<ND&&c<lim;k++){const q=Q[k],d=q<bas[o+k]?bas[o+k]-q:q>haut[o+k]?q-haut[o+k]:0;c+=d*d}if(c>=lim)continue;
   const m=b>=B.nb/2?1:0,f0=(b-(m?B.nb/2:0))*BL,f1=Math.min(N,f0+BL);for(let f=f0;f<f1;f++){if(!ok[f])continue;const g=f+m*N,z=seg[f],l=(bou[z]?.35:0)-(sty[z]?lent:vite)-(stop&&!arr[z]?ps:0)-(part&&bou[z]?5:0),v=cout(g,best+l)-l;if(v>=best)continue;
    // jamais vers des images qu'on vient de jouer
    if(bou[z]){if(z===si&&m===this.m){const d=Math.abs(f-this.i0);if(Math.min(d,B.S[z][2]-d)<5)continue}}else{let non=false;for(let i=0;i<vu.length;i++)if(vu[i][1]===m&&Math.abs(vu[i][0]-f)<6){non=true;break}if(non)continue}
    best=v;bi=g}}
  this.cout=best;if(bi!==ici&&bi>=0){this.m=bi>=N?1:0;this.i0=this.f=bi%N;this.fin=0;this.sauts++;this.p.inertie(ne?.11:.095)}this.neuf=0}
 // ecrit la pose dans A (quaternions locaux du squelette complet)
 ech(A,d){const i=this.i0,j=B.suiv(i),u=this.f-i,q=B.q,no=B.no,os=B.os,mi=B.mi,g=this.m;for(let k=0;k<no;k++){const s=g?mi[k]:k,a=(i*no+s)*4,b=(j*no+s)*4,o=os[k]*4,e=q[a]*q[b]+q[a+1]*q[b+1]+q[a+2]*q[b+2]+q[a+3]*q[b+3]<0?-u:u,v=1-u;let X=q[a]*v+q[b]*e,Y=q[a+1]*v+q[b+1]*e,Z=q[a+2]*v+q[b+2]*e,W=q[a+3]*v+q[b+3]*e;const l=1/Math.hypot(X,Y,Z,W);if(g){Y=-Y;Z=-Z}A[o]=X*l;A[o+1]=Y*l;A[o+2]=Z*l;A[o+3]=W*l}
  const r=B.rc;for(let k=0;k<3;k++)d[k]=(r[i*7+k]*(1-u)+r[j*7+k]*u)*(k||!g?1:-1)}
 get deb(){return B.S[B.seg[this.i0]][1]}
 get seg(){return B.S[B.seg[this.i0]][0]}
}
