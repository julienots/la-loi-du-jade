"""Solveur de tissu XPBD (numba) : pantalon puis veste, du repos vers chaque pose. usage: tissu.py <pose>"""
import sys,time;from poses import *
import numba as nb
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation as Ro
TMP='/tmp/claude-0/s/444875041843/scratchpad/perso/'
@nb.njit(cache=True,fastmath=True)
def pas(x,p,v,w,cible,C,L0,A,S,Sv,Sn,near,ep,paires,rself,dt,n,g,mu,am):
    N=len(x)
    for s in range(n):
        a=(s+1)/n
        for i in range(N):
            if w[i]==0:
                for k in range(3): p[i,k]=x[i,k]+(cible[i,k]-x[i,k])/(n-s)
            else:
                v[i,2]-=g*dt
                for k in range(3): v[i,k]*=am;p[i,k]=x[i,k]+v[i,k]*dt
        for c in range(len(C)):
            i,j=C[c,0],C[c,1];W=w[i]+w[j]
            if W==0: continue
            dx=p[i,0]-p[j,0];dy=p[i,1]-p[j,1];dz=p[i,2]-p[j,2];l=(dx*dx+dy*dy+dz*dz)**.5+1e-12
            la=-(l-L0[c])/(W+A[c]/(dt*dt))/l
            p[i,0]+=w[i]*la*dx;p[i,1]+=w[i]*la*dy;p[i,2]+=w[i]*la*dz;p[j,0]-=w[j]*la*dx;p[j,1]-=w[j]*la*dy;p[j,2]-=w[j]*la*dz
        for c in range(len(paires)):
            i,j=paires[c,0],paires[c,1];W=w[i]+w[j]
            if W==0: continue
            dx=p[i,0]-p[j,0];dy=p[i,1]-p[j,1];dz=p[i,2]-p[j,2];l=(dx*dx+dy*dy+dz*dz)**.5+1e-12
            if l<rself:
                la=.5*(rself-l)/W/l;p[i,0]+=w[i]*la*dx;p[i,1]+=w[i]*la*dy;p[i,2]+=w[i]*la*dz;p[j,0]-=w[j]*la*dx;p[j,1]-=w[j]*la*dy;p[j,2]-=w[j]*la*dz
        for i in range(N):
            if w[i]==0: continue
            for q in range(near.shape[1]):
                m=near[i,q]
                if m<0: continue
                nx,ny,nz=Sn[m,0],Sn[m,1],Sn[m,2];sx=S[m,0]+Sv[m,0]*a;sy=S[m,1]+Sv[m,1]*a;sz=S[m,2]+Sv[m,2]*a
                d=(p[i,0]-sx)*nx+(p[i,1]-sy)*ny+(p[i,2]-sz)*nz-ep[m]
                if d<0 and d>-.06:
                    p[i,0]-=d*nx;p[i,1]-=d*ny;p[i,2]-=d*nz
                    tx=p[i,0]-x[i,0]-Sv[m,0]/n;ty=p[i,1]-x[i,1]-Sv[m,1]/n;tz=p[i,2]-x[i,2]-Sv[m,2]/n;t=tx*nx+ty*ny+tz*nz
                    p[i,0]-=mu*(tx-t*nx);p[i,1]-=mu*(ty-t*ny);p[i,2]-=mu*(tz-t*nz)
        for i in range(N):
            for k in range(3): v[i,k]=(p[i,k]-x[i,k])/dt;x[i,k]=p[i,k]
def contraintes(V,F,sel=1.,souple=1.):
    e=np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,3]],F[:,[3,0]]];fid=np.tile(np.arange(len(F)),4);co=np.repeat(np.arange(4),len(F));s=np.sort(e,1);o=np.lexsort((s[:,1],s[:,0]));s,fid,co,e=s[o],fid[o],co[o],e[o]
    u=np.r_[True,(s[1:]!=s[:-1]).any(1)];E=s[u]
    P=[];k=np.where((~u[1:])&u[:-1])[0]
    for a,b in((k,k+1),):
        fa,ca,fb,cb=F[fid[a]],co[a],F[fid[b]],co[b];r=np.arange(len(a))
        a0,a1=fa[r,ca],fa[r,(ca+1)%4];pa0,pa1=fa[r,(ca+3)%4],fa[r,(ca+2)%4];b0,b1=fb[r,cb],fb[r,(cb+1)%4];pb0,pb1=fb[r,(cb+3)%4],fb[r,(cb+2)%4];m=b0==a0
        P+=[np.c_[pa0,np.where(m,pb0,pb1)],np.c_[pa1,np.where(m,pb1,pb0)]]
    D=np.r_[F[:,[0,2]],F[:,[1,3]]];B=np.vstack(P);l=lambda c:np.linalg.norm(V[c[:,0]]-V[c[:,1]],axis=1)
    C=np.vstack([B,D,E]);L=np.r_[l(B),l(D),l(E)];A=np.r_[np.full(len(B),3e-6*souple),np.full(len(D),2.5e-7),np.full(len(E),1e-9)];ok=C[:,0]!=C[:,1]
    rng=np.random.default_rng(0);n1=len(B)+len(D);i=np.r_[rng.permutation(n1),n1+rng.permutation(len(E))];i=i[ok[i]];return C[i].astype(np.int64),L[i],A[i]
def normales(V,F):
    n=np.cross(V[F[:,2]]-V[F[:,0]],V[F[:,3]]-V[F[:,1]]);N=np.zeros_like(V)
    for k in range(4): np.add.at(N,F[:,k],n)
    return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12)
class Corps:
    def __init__(s,v,K,W):
        F=BASE['f'][BASE['nf']==0];k=np.unique(F);r=np.full(F.max()+1,0);r[k]=np.arange(len(k));s.F=r[F];s.v,s.K,s.W=vers(v)[k],K[k],W[k]
        e=np.unique(np.sort(np.r_[s.F[:,[0,1]],s.F[:,[1,2]],s.F[:,[2,3]],s.F[:,[3,0]]],1),axis=0);s.E=e
    def ech(s,G):
        V=peau(s.v,s.K,s.W,G);N=normales(V,s.F);f=s.F;c=V[f].mean(1);nc=np.cross(V[f[:,2]]-V[f[:,0]],V[f[:,3]]-V[f[:,1]]);nc/=np.maximum(np.linalg.norm(nc,axis=1,keepdims=True),1e-12);m=V[s.E].mean(1);nm=N[s.E].sum(1);nm/=np.maximum(np.linalg.norm(nm,axis=1,keepdims=True),1e-12)
        S=np.r_[V,c,m];Nn=np.r_[N,nc,nm]
        return S,Nn
def simule(nom,V,F,W,pin,traj,Gs,ep,souple=1.,jeu=1.0,mu=.25,self_=.0055,sub=16):
    """traj : liste (S,N) par image"""
    C,L,A=contraintes(V,F,souple=souple);L=L*jeu;K,Wk=poids4(W);x=V.copy();p=x.copy();v=np.zeros_like(x);w=np.where(pin>0,0.,1.);dt=1/60/sub;T0=cKDTree(V);out=[x.copy()];vois=T0.query(V,k=2)[0][:,1].mean();r=min(self_,vois*.9)
    for f in range(1,len(Gs)):
        S0,_=traj[f-1];S1,N1=traj[f];t=cKDTree(S1);d,i=t.query(x,k=3,distance_upper_bound=.07);i=np.where(np.isfinite(d),i,-1);g0=N1[np.maximum(i[:,0],0)];acc=np.einsum('ij,ikj->ik',g0,N1[np.maximum(i,0)])>.35;i=np.where(acc,i,-1)
        # ne garder que les voisins de meme orientation que le plus proche (bras contre torse)
        if f>=len(Gs)-50 and f>len(Gs)-50: i=fige
        fige=i
        c=peau(V,K,Wk,Gs[f]);q=cKDTree(x).query_pairs(r*1.6,output_type='ndarray');q=q[np.linalg.norm(V[q[:,0]]-V[q[:,1]],axis=1)>r*2.4] if len(q) else np.zeros((0,2),int)
        dS=S1-S0;dS[np.abs(dS[:,2])>10]=0;S0=np.where(np.abs(S1-S0)[:,2:]>10,S1,S0)
        am=.9985 if f<len(Gs)-60 else (.99 if f<len(Gs)-28 else .94)
        pas(x,p,v,w,c,C,L,A,S0,dS,N1,i.astype(np.int64),ep,q.astype(np.int64),r,dt,sub,9.81,mu,am)
        out.append(x.copy())
    return out
def apaise(out,F,n=14):
    """moyenne des dernieres images, puis lissage local la ou ca tremblait"""
    X=np.array(out[-n:]);m=X.mean(0);s=X.std(0).max(1);e=np.unique(np.sort(np.r_[F[:,[0,1]],F[:,[1,2]],F[:,[2,3]],F[:,[3,0]]],1),axis=0);e=e[e[:,0]!=e[:,1]];dg=np.maximum(np.bincount(e.ravel(),minlength=len(m)),1)
    w=np.clip((s-.0006)/.002,0,1)
    for _ in range(3): a=np.zeros_like(w);np.maximum.at(a,e[:,0],w[e[:,1]]);np.maximum.at(a,e[:,1],w[e[:,0]]);w=np.maximum(w,a*.75)
    for _ in range(12): a=np.zeros_like(m);np.add.at(a,e[:,0],m[e[:,1]]);np.add.at(a,e[:,1],m[e[:,0]]);m=m+(a/dg[:,None]-m)*(.06+.35*w)[:,None]*(_<2 or True)*np.where(w>.02,1,.0 if _>1 else 1)[:,None]
    return m,(s>.002).sum()
def interp(p,t):
    q=Pose(p.H,p.Q);rv=Ro.from_matrix(p.R).as_rotvec();q.R=Ro.from_rotvec(rv*t).as_matrix();q.depl=p.depl*t;return q
if __name__=='__main__':
    nom=sys.argv[1];t0=time.time();v=morpho();H,Q=articulations(v);K,W=poids4(poids());P=np.load(TMP+'patrons.npz');p=fais(nom,H,Q);n1,n2=(115,75) if nom=='frappe' else (75,85) if nom!='repos' else (2,110)
    s=lambda x:x*x*x*(x*(x*6-15)+10);Gs=[interp(p,s(min(1,f/n1))).glob() for f in range(n1+n2)];c=Corps(v,K,W);TR=[c.ech(G) for G in Gs]
    VP,FP=P['pant_v'],P['pant_f'];ep=np.full(len(TR[0][0]),.0045);a=simule('pant',VP,FP,P['pant_W'],P['pant_pin'],TR,Gs,ep,souple=1.0,jeu=1.0,sub=16)
    VV,FV=P['veste_v'],P['veste_f'];T2=[(np.r_[S,x],np.r_[N,normales(x,FP)]) for (S,N),x in zip(TR,a)];ep2=np.r_[np.full(len(ep),.0065),np.full(len(VP),.0045)]
    b=simule('veste',VV,FV,P['veste_W'],P['veste_pin'],T2,Gs,ep2,souple=1.6,jeu=1.0,sub=16)
    (pa,k1),(vb,k2)=apaise(a,FP),apaise(b,FV);print('sommets agites',k1,k2);[print(n,'zone',X[-1][s>.002].mean(0).round(2),X[-1][s>.002].std(0).round(2),'sur',len(s)) for n,o in(('pant',a),('veste',b)) for X in[np.array(o[-14:])] for s in[X.std(0).max(1)] if (s>.002).any()]
    l=lambda x,F,V:np.linalg.norm(x[F[:,0]]-x[F[:,1]],axis=1)/np.maximum(np.linalg.norm(V[F[:,0]]-V[F[:,1]],axis=1),1e-9)
    e=l(a[-1],FP,VP);g=l(b[-1],FV,VV);print(nom,round(time.time()-t0,1),'s etirement pant',np.percentile(e,[1,50,99]).round(2),'veste',np.percentile(g,[1,50,99]).round(2),'mvt final mm',round(np.abs(b[-1]-b[-2]).max()*1000,2),'nan',np.isnan(b[-1]).any())
    np.savez(TMP+f'sim_{nom}.npz',pant=pa,veste=vb,G=Gs[-1],R=p.R,depl=p.depl)
