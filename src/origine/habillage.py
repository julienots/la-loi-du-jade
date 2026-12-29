"""Pieces du personnage au repos + positions simulees par pose -> perso.pkl
Chaque piece : v (repos), f (quads/tris, -1 si tri), uv (par coin), W (poids complets), mat, et eventuellement pose[nom] (positions monde simulees)."""
import sys,pickle;from poses import *
from scipy.spatial import cKDTree
from tissu import simule,contraintes,normales,interp,Corps,peau,apaise
TMP='/tmp/claude-0/s/444875041843/scratchpad/perso/'
def aretes(F):
    n=F.shape[1];e=np.vstack([F[:,[k,(k+1)%n]] for k in range(n)]);e=e[(e>=0).all(1)];return np.unique(np.sort(e[e[:,0]!=e[:,1]],1),axis=0)
def catmull(v,f,uv,A):
    """une passe de Catmull-Clark sur quads ; A = attributs lineaires (poids)"""
    n=len(v);m=len(f);fc=v[f].mean(1);fa=A[f].mean(1);c=np.arange(4);e=np.stack([f,np.roll(f,-1,1)],-1).reshape(-1,2);s=np.sort(e,1);u,inv=np.unique(s,axis=0,return_inverse=True);inv=inv.ravel();k=len(u);nb=np.bincount(inv,minlength=k);bord=nb==1
    sf=np.zeros((k,3));np.add.at(sf,inv,np.repeat(fc,4,0));mid=v[u].mean(1);ep=np.where(bord[:,None],mid,(v[u].sum(1)+sf)/4);ea=A[u].mean(1)
    val=np.bincount(u.ravel(),minlength=n);F_=np.zeros((n,3));cf=np.bincount(f.ravel(),minlength=n);np.add.at(F_,f.ravel(),np.repeat(fc,4,0));F_/=np.maximum(cf,1)[:,None];R=np.zeros((n,3));np.add.at(R,u[:,0],mid);np.add.at(R,u[:,1],mid);R/=np.maximum(val,1)[:,None]
    V=(F_+2*R+(val-3)[:,None]*v)/np.maximum(val,1)[:,None];b=np.zeros(n,bool);b[u[bord].ravel()]=1;B=np.zeros((n,3));ub=u[bord];np.add.at(B,ub[:,0],mid[bord]);np.add.at(B,ub[:,1],mid[bord]);V[b]=(B[b]/2+v[b])/2 if b.any() else V[b]
    E=n+inv.reshape(m,4);C=n+k+np.arange(m);q=np.stack([np.stack([f[:,j],E[:,j],C,E[:,(j-1)%4]],1) for j in range(4)],1).reshape(-1,4)
    um=(uv+np.roll(uv,-1,1))/2;uc=uv.mean(1);Q=np.stack([np.stack([uv[:,j],um[:,j],uc,um[:,(j-1)%4]],1) for j in range(4)],1).reshape(-1,4,2)
    return np.r_[V,ep,fc],q,Q,np.r_[A,ea,fa]
def tube(P,r,n=8,N=None,plat=1.,ferme=False):
    """tube le long de P ; N = normale de reference ; plat = ecrasement selon N"""
    P=np.asarray(P);m=len(P);T=(np.roll(P,-1,0)-np.roll(P,1,0)) if ferme else np.gradient(P,axis=0);T/=np.linalg.norm(T,axis=1,keepdims=True)+1e-12
    if N is None: N=np.tile([0,0,1.],(m,1))
    N=N-T*(N*T).sum(1,keepdims=True);N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-12;B=np.cross(T,N);a=np.arange(n)/n*2*np.pi;r=np.broadcast_to(r,(m,))
    V=P[:,None]+r[:,None,None]*(np.cos(a)[None,:,None]*B[:,None]+plat*np.sin(a)[None,:,None]*N[:,None]);F=[]
    for i in range(m if ferme else m-1):
        for k in range(n): j=(i+1)%m;F.append([i*n+k,i*n+(k+1)%n,j*n+(k+1)%n,j*n+k])
    V=V.reshape(-1,3);F=np.array(F)
    if not ferme:
        c0,c1=len(V),len(V)+1;V=np.r_[V,P[:1],P[-1:]];F=np.r_[F,[[c0,(k+1)%n,k,-1] for k in range(n)],[[c1,(m-1)*n+k,(m-1)*n+(k+1)%n,-1] for k in range(n)]]
    L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))];return V,F
def sphere(c,r,n=10):
    V=[];F=[]
    for i in range(n+1):
        for k in range(2*n): a,b=np.pi*i/n,np.pi*k/n;V.append(c+r*np.array([np.sin(a)*np.cos(b),np.sin(a)*np.sin(b),np.cos(a)]))
    for i in range(n):
        for k in range(2*n): F.append([i*2*n+k,(i+1)*2*n+k,(i+1)*2*n+(k+1)%(2*n),i*2*n+(k+1)%(2*n)])
    return np.array(V),np.array(F)
def joint(L):
    V=[];F=[];o=0
    for v,f in L: V.append(v);F.append(np.where(f<0,-1,f+o));o+=len(v)
    return np.vstack(V),np.vstack(F)
def uvplan(v,f): return np.where((f>=0)[...,None],v[np.maximum(f,0)][...,[0,2]],0)
class Surf:
    """accroche des points a une surface de tissu : triangle + barycentre + distance le long de la normale"""
    def __init__(s,V,F): s.V=V;s.T=np.r_[F[:,[0,1,2]],F[:,[0,2,3]]];s.c=cKDTree(V[s.T].mean(1))
    def accroche(s,P):
        P=np.asarray(P);_,I=s.c.query(P,k=10);best=None
        a,b,c=s.V[s.T[I]].transpose(2,0,1,3);p=P[:,None];n=np.cross(b-a,c-a);n2=(n*n).sum(-1)+1e-18;w2=(np.cross(b-a,p-a)*n).sum(-1)/n2;w1=(np.cross(p-a,c-a)*n).sum(-1)/n2;W=np.stack([1-w1-w2,w1,w2],-1);W=np.clip(W,0,1);W/=W.sum(-1,keepdims=True);q=(np.stack([a,b,c],2)*W[...,None]).sum(2);d=np.linalg.norm(q-p,axis=-1);k=d.argmin(1);r=np.arange(len(P));n=n[r,k]/np.sqrt(n2[r,k])[:,None]
        s.t=s.T[I[r,k]];s.w=W[r,k];s.h=((P-q[r,k])*n).sum(1);return s
    def place(s,V,h=None):
        a,b,c=V[s.t].transpose(1,0,2);n=np.cross(b-a,c-a);n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-18;return (V[s.t]*s.w[...,None]).sum(1)+n*(s.h if h is None else h)[:,None] if np.ndim(s.h if h is None else h) else (V[s.t]*s.w[...,None]).sum(1)+n*h,n
def cheveux(P,ku,F,H,Q,rng,n,pas_=7):
    """meches : implantation, direction, longueur, regroupement. -> (n,pas,3) au repos"""
    a=accessoire('hair/short01','short01',morpho());hv=vers(a['v']);hf=a['f'];hc=hv[np.where(hf<len(hv),hf,0)];t=rng.random((len(hf),30,2));hs=((1-t[...,:1])*(1-t[...,1:])*hc[:,None,0]+t[...,:1]*(1-t[...,1:])*hc[:,None,1]+t[...,:1]*t[...,1:]*hc[:,None,2]+(1-t[...,:1])*t[...,1:]*hc[:,None,3]).reshape(-1,3)
    fh=F[(P[F][:,:,2].min(1)>H[IB['head']][2]-.03)];Vn=normales(P,F);ar=np.linalg.norm(np.cross(P[fh[:,2]]-P[fh[:,0]],P[fh[:,3]]-P[fh[:,1]]),axis=1)
    yo=(H[IB['eye.L']]+H[IB['eye.R']])/2;top=P[ku][:,2].max();cz=yo[2]+.03;cy=(P[ku][P[ku][:,2]>yo[2]][:,1].min()+P[ku][P[ku][:,2]>yo[2]][:,1].max())/2;cen=np.array([0,cy,cz])
    def seme(n):
        R=[];N=[];m=0
        while m<n:
            i=rng.choice(len(fh),n,p=ar/ar.sum());u=rng.random((n,2));q=lambda X:((1-u[:,:1])*(1-u[:,1:])*X[fh[i,0]]+u[:,:1]*(1-u[:,1:])*X[fh[i,1]]+u[:,:1]*u[:,1:]*X[fh[i,2]]+(1-u[:,:1])*u[:,1:]*X[fh[i,3]])
            p=q(P);no=q(Vn);d=T.query(p)[0];
            # ligne d'implantation : douce, avec golfes
            fr=p[:,1]<cy-.03;lim=.0105-.004*rng.random(n);ok=((d<lim)|(p[:,2]>yo[2]+.055)|((p[:,1]>cy+.02)&(p[:,2]>yo[2]-.03)))&~((np.abs(p[:,0])>.062)&(p[:,2]<yo[2]+.012)&(p[:,1]<cy+.012))
            haut=yo[2]+.066-.35*np.maximum(np.abs(p[:,0])-.03,0)+.0018*np.sin(p[:,0]*170+1);ok&=~((p[:,1]<cy-.045)&(p[:,2]<haut+rng.normal(0,.0030,n)))
            R.append(p[ok]);N.append(no[ok]);m+=ok.sum()
        R,N=np.vstack(R)[:n],np.vstack(N)[:n];return R,N/np.linalg.norm(N,axis=1,keepdims=True)
    T=cKDTree(hs);TB=cKDTree(P[ku]);NB=Vn[ku]
    def pousse(R,N,bruit):
        z=np.clip((R[:,2]-(yo[2]+.022))/.072,0,1);z=z*z*(3-2*z);av=np.clip((cy-.01-R[:,1])/.07,0,1);m=len(R)
        L=.015+.046*z+.030*z*av;L*=rng.uniform(.84,1.12,m)
        cote=np.sign(R[:,0]);q_=np.tanh((R[:,0]+.030)/.045);ar_=np.clip((R[:,1]-cy)/.06,0,1)
        haut=np.stack([.42*q_+.22*(1-ar_),np.full(m,.95),-.10-.9*ar_],1)                         # dessus : balaye vers l'arriere, raie souple a sa droite
        bas=np.stack([0*cote,.55*np.ones(m),-1*np.ones(m)],1)
        D=haut*z[:,None]+bas*(1-z)[:,None];X=[R-N*.0008];d=N*(.62*z+.20)[:,None]+D*.5+rng.normal(0,bruit,(m,3));d/=np.linalg.norm(d,axis=1,keepdims=True);h=L/(pas_-1)
        ep_=rng.uniform(-.003,.004,m)
        for k in range(1,pas_):
            u=k/(pas_-1);d=d+(D*.30+np.array([0,0,-.10-.14*u])[None]+rng.normal(0,bruit*.45,(m,3)));d/=np.linalg.norm(d,axis=1,keepdims=True);x=X[-1]+d*h[:,None]
            g,i=TB.query(x);s=((x-P[ku][i])*NB[i]).sum(1);o=.0016+(.013+.013*av)*z*np.sin(np.pi*min(u*.70+.10,1))**.8+.0025*u*(1-z)*1.+ep_*z*u;o=o*(1-.38*np.clip((np.abs(x[:,0])-.044)/.030,0,1));e_=o-s;x=x+NB[i]*np.where(e_>0,e_*(.6 if k==1 else 1),e_*.72)[:,None];d=x-X[-1];d/=np.linalg.norm(d,axis=1,keepdims=True);X.append(x)
        return np.stack(X,1),z
    Rg,Ng=seme(620);Xg,_=pousse(Rg,Ng,.21);R,N=seme(n);X,z=pousse(R,N,.075);d,g=cKDTree(Rg).query(R);u=np.linspace(0,1,pas_)[None,:,None]
    off=(R-Rg[g])[:,None]*(1-.72*u);C=Xg[g]-Rg[g][:,None]+Rg[g][:,None]+off;k=(rng.uniform(.62,.96,len(R))*(.25+.75*z))[:,None,None]*u**.65
    return X*(1-k)+C*k,z
def ceinture(V,W,ZT):
    """bande drapee autour de la taille + noeud ; suit la veste au repos"""
    c=np.array([0,V[np.abs(V[:,2]-ZT)<.02][:,1].mean()]);n=128;th=np.arange(n)/n*2*np.pi;m=15;hh=np.linspace(-1,1,m);S=.037;R=np.zeros((n,m))
    q=V[(np.abs(V[:,2]-ZT)<.055)&(np.abs(V[:,0])<.26)];a=np.arctan2(q[:,1]-c[1],q[:,0]-c[0]);r=np.hypot(q[:,0]-c[0],q[:,1]-c[1]);
    for i in range(n):
        da=np.abs((a-th[i]+np.pi)%(2*np.pi)-np.pi)<.09
        for j in range(m): s=da&(np.abs(q[:,2]-ZT-hh[j]*S)<.012);R[i,j]=r[s].max() if s.any() else 0
    for _ in range(3): R=(np.roll(R,1,0)+R*2+np.roll(R,-1,0))/4
    pl=.0022*np.sin(hh[None]*7.5+.9*np.sin(th*2+.6)[:,None]+np.sin(th*3)[:,None]*.5)+.0012*np.sin(hh[None]*17+1.4*np.sin(th*1+2)[:,None]);bo=np.where(np.abs(hh)>.93,-.0035,0)
    R=np.maximum(R,R.mean(1,keepdims=True)-.004)+.0055+pl+bo[None];z=ZT+hh[None]*S+.0025*np.sin(th*2+1)[:,None]
    X=np.stack([c[0]+R*np.cos(th)[:,None],c[1]+R*np.sin(th)[:,None],np.broadcast_to(z,R.shape)],-1).reshape(-1,3);f=np.array([[i*m+j,((i+1)%n)*m+j,((i+1)%n)*m+j+1,i*m+j+1] for i in range(n) for j in range(m-1)])
    uv=np.array([[[i*.0075,j*.0055],[(i+1)*.0075,j*.0055],[(i+1)*.0075,(j+1)*.0055],[i*.0075,(j+1)*.0055]] for i in range(n) for j in range(m-1)])
    # noeud, a l'avant de sa hanche gauche
    t=-np.pi/2+.55;i=int(round((t%(2*np.pi))/(2*np.pi)*n))%n;o=np.array([np.cos(t),np.sin(t),0]);e=np.array([-np.sin(t),np.cos(t),0]);up=np.array([0,0,1.]);K=c.tolist();b=np.array([K[0],K[1],ZT])+o*(R[i].max()+.004);k=np.linspace(0,1,40)
    def ruban(p,larg,ep=.28,tw=0): return tube(p,larg,12,N=np.tile(o,(len(p),1))+np.outer(np.sin(np.linspace(0,np.pi,len(p)))*tw,up),plat=ep)
    P1=b+np.outer(np.sin(k*np.pi)*.013,o)+np.outer((k-.5)*.030,e)+np.outer((k-.5)*.066,up)                    # pli principal du noeud
    P2=b+np.outer(np.sin(k*np.pi)*.017+.001,o)+np.outer(-(k-.5)*.036,e)+np.outer((k-.5)*.040+.002,up)
    n1=ruban(P1,.017*np.sin(np.clip(k*.86+.07,0,1)*np.pi)**.45,.42);n2=ruban(P2,.0125*np.sin(np.clip(k*.86+.07,0,1)*np.pi)**.45,.5)
    return (X,f,uv),joint([n1,n2]),(b,o,e)
def col(V,L,P,ku,N,n1):
    """col mao : deux parois, ouverture arrondie devant"""
    B=V[L];s=np.arctan2(B[:,1]-B[:,1].mean(),B[:,0]);o=np.argsort(s);B=B[o]
    for _ in range(6): B=(np.roll(B,1,0)+2*B+np.roll(B,-1,0))/4
    B=np.array([np.interp(np.linspace(0,1,161)[:-1],np.linspace(0,1,len(B)+1),np.r_[B[:,k],B[:1,k]]) for k in range(3)]).T;c=B.mean(0);dv=B-c;dv[:,2]=0;dv/=np.linalg.norm(dv,axis=1,keepdims=True)
    fr=np.abs(B[:,0]-.0)*(B[:,1]<c[1])+(B[:,1]>=c[1])*1.;h=.040*np.sqrt(np.clip((fr-.0035)/.020,0,1));T=cKDTree(P[ku]);R=8;I=[]
    for r in range(R):
        u=r/(R-1);x=B+np.array([0,-.10,1.])[None]*(h*u)[:,None]-dv*(.010*u+.002)
        for _ in range(3): g,i=T.query(x);sd=((x-P[ku][i])*N[ku][i]).sum(1);x=x+dv*np.maximum(.0075-sd,0)[:,None]
        I.append(x)
    I=np.array(I)
    for _ in range(5): I=(np.roll(I,1,1)+2*I+np.roll(I,-1,1))/4
    ex=I+dv[None]*.0032;n=160;A=np.concatenate([ex,I[::-1]]);m=2*R;F=[[j*n+k,j*n+(k+1)%n,((j+1)%m)*n+(k+1)%n,((j+1)%m)*n+k] for j in range(m) for k in range(n)]
    haut=(ex[-1]+I[-1])/2+[0,0,.0008];bas=ex[0]+dv*.0012+[0,0,.0015];return (A.reshape(-1,3),np.array(F)),haut,bas,(h>.003)
def poids_de(X,V,W,k=6):
    d,i=cKDTree(V).query(X,k=k);w=1/(d+.002)**2;w/=w.sum(1,keepdims=True);return np.einsum('nk,nkj->nj',w,W[i])
