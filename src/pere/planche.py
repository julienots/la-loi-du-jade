"""Planche de controle des mouvements : mannequin gris, 6 instants par geste."""
from habillage import *
import numba as nb
from PIL import Image,ImageDraw
D=pickle.load(open(TMP+'gestes.pkl','rb'));v=morpho();H,Q=articulations(v);P0=vers(v);F=BASE['f'][BASE['nf']==0];k=np.unique(F);inv=np.zeros(len(P0),int);inv[k]=np.arange(len(k));F=inv[F];T=np.concatenate([F[:,[0,1,2]],F[:,[0,2,3]]]);K_,W_=poids4(poids())
W,HH,EC=150,170,72.
@nb.njit(cache=True)
def ras(X,T,N,im,z):
    for a,b,c in T:
        x0,y0,x1,y1,x2,y2=X[a,0],X[a,1],X[b,0],X[b,1],X[c,0],X[c,1];d=(x1-x0)*(y2-y0)-(x2-x0)*(y1-y0)
        if abs(d)<1e-9: continue
        for j in range(max(0,int(min(y0,y1,y2))),min(im.shape[0]-1,int(max(y0,y1,y2))+1)+1):
            for i in range(max(0,int(min(x0,x1,x2))),min(im.shape[1]-1,int(max(x0,x1,x2))+1)+1):
                u=((i-x0)*(y2-y0)-(x2-x0)*(j-y0))/d;w=((x1-x0)*(j-y0)-(i-x0)*(y1-y0))/d
                if u<0 or w<0 or u+w>1: continue
                q=X[a,2]*(1-u-w)+X[b,2]*u+X[c,2]*w
                if q<z[j,i]: z[j,i]=q;im[j,i]=N[a]*(1-u-w)+N[b]*u+N[c]*w
a=np.radians(38);ca=np.array([[np.cos(a),np.sin(a),0],[-np.sin(a),np.cos(a),0],[0,0,1]]);L=np.array([-.45,-.7,.55]);L/=np.linalg.norm(L);noms=list(D['clips']);R=-(-len(noms)//2);S_=[]
for m,n in enumerate(noms):
    c=D['clips'][n];q=Pose(H,Q);li=[]
    for f in np.linspace(0,len(c['R'])-1,6).round().astype(int):
        q.R,q.depl=c['R'][f],c['d'][f];X=peau(P0[k],K_[k],W_[k],q.glob())@ca.T;t=np.cross(X[T[:,1]]-X[T[:,0]],X[T[:,2]]-X[T[:,0]]);N=np.zeros_like(X)
        for j in range(3): np.add.at(N,T[:,j],t)
        N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-12;sh=.22+.68*np.clip(N@L,0,1);im=np.full((HH,W),.10);y=HH-18-(X[:,2]-D['bas'])*EC;gy=int(HH-18);im[gy:]=.17;z=np.full((HH,W),1e9);ras(np.stack([W/2+X[:,0]*EC,y,X[:,1]],1),T,sh,im,z);li.append(im)
    S_.append(np.hstack(li))
for p in(0,1):
    s=S_[p*20:(p+1)*20];nn=noms[p*20:(p+1)*20]
    if len(s)%2: s.append(np.zeros_like(s[0]));nn.append('')
    I=Image.fromarray((np.vstack([np.hstack(s[i:i+2]) for i in range(0,len(s),2)])*255).clip(0,255).astype('u1'));d=ImageDraw.Draw(I)
    for i,x in enumerate(nn): d.text((6+(i%2)*W*6,4+(i//2)*HH),x,fill=255)
    I.save(f'/tmp/claude-0/s/444875041843/scratchpad/pl{p}.png')
