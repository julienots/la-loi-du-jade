"""Assemble toutes les pieces -> perso.pkl"""
from habillage import *
PZ=NOMS
def uv_metrique(V,F,W,bras,jambes_=None):
    """depliage en metres : cylindre autour du torse, des manches ou des jambes"""
    B=W[:,bras].sum(1);Fb=B[F].mean(1)>.5;U=np.zeros((len(F),4,2));C=V[F]
    def cyl(P,A,ax,R):
        ax=ax/np.linalg.norm(ax);e=np.cross(ax,[0,1.,0]);e/=np.linalg.norm(e);g=np.cross(ax,e);q=P-A;a=np.arctan2(q@g,q@e);m=a.mean(1,keepdims=True);r=a[:,:1];a=r+(a-r+np.pi)%(2*np.pi)-np.pi;return np.stack([a*R,q@ax],-1)
    return Fb,cyl,U,C
if __name__=='__main__':
    rng=np.random.default_rng(7);v=morpho();Pv=vers(v);H,Q=articulations(v);WB=poids();fb=BASE['nf']==0;F=BASE['f'][fb];ku=np.unique(F);N=normales(Pv,F);J=lambda b:H[IB[b]]
    pt=np.load(TMP+'patrons.npz');SIM={n:np.load(TMP+f'sim_{n}.npz') for n in PZ};G={n:SIM[n]['G'] for n in PZ};ZT=float(pt['ZT']);O={}
    def ajoute(nom,v,f,uv,W,mat,pose=None):
        f=np.asarray(f);uv=np.zeros((len(f),f.shape[1],2)) if uv is None else uv;O[nom]=dict(v=np.asarray(v,float),f=f,uv=np.asarray(uv,float),W=W,mat=mat,pose=pose or {})
    lbs=lambda V,W,n:(lambda K,w:peau(V,K,w,G[n]))(*poids4(W))
    # --- peau visible : tete, cou, avant-bras, mains
    bras=[IB[b] for b in OS if b.split('.')[0] in('lowerarm01','lowerarm02','wrist') or b.startswith(('finger','meta'))];hb=[IB[b+'.'+c] for b in('upperarm01','upperarm02') for c in'LR'];tc=[IB[b] for b in('head','neck01','neck02','neck03','eye.L','eye.R')]
    e=lambda c:J('upperarm01.'+c)+(J('lowerarm01.'+c)-J('upperarm01.'+c))*.62;ok=np.zeros(len(Pv),bool)
    for c,sg in(('L',1),('R',-1)): a=J('lowerarm01.'+c)-J('upperarm01.'+c);ok|=((WB[:,bras+hb].sum(1)>.5)&(Pv[:,0]*sg>0)&((Pv-e(c))@a>0))
    ok|=(WB[:,tc].sum(1)>.35)|((Pv[:,2]>pt['veste_v'][pt['veste_col']][:,2].min()-.035)&(np.abs(Pv[:,0])<.12)&(Pv[:,2]>J('neck01')[2]-.075));m=ok[F].all(1);f=F[m];u=np.unique(f);r=np.full(len(Pv),0);r[u]=np.arange(len(u))
    b=catmull(Pv[u],r[f],BASE['uv'][BASE['fuv'][fb][m]],WB[u]);ajoute('peau',*b[:3],b[3],'peau')
    for d,n,mt in(('eyes/high-poly','high-poly','oeil'),('eyebrows/eyebrow008','eyebrow008','sourcil'),('eyelashes/eyelashes01','eyelashes01','cil')):
        a=accessoire(d,n,v);X=vers(a['v']);W=np.einsum('nk,nkj->nj',np.maximum(a['w'],0),WB[a['idx']]);W/=W.sum(1,keepdims=True);ff=a['f']
        if mt=='oeil':
            W[:]=0;W[X[:,0]>0,IB['eye.L']]=1;W[X[:,0]<=0,IB['eye.R']]=1
        ajoute(mt,X,ff,a['uv'][a['fuv']],W,mt)
    # --- chaussons
    a=accessoire('clothes/shoes03','shoes03',v);X=vers(a['v']);W=poids_de(X,Pv[ku],WB[ku]);
    if a['f'].shape[1]==4 and (a['f'][:,3]!=a['f'][:,0]).all(): b=catmull(X,a['f'],a['uv'][a['fuv']],W);ajoute('chaussons',*b[:3],b[3],'chausson')
    else: ajoute('chaussons',X,a['f'],a['uv'][a['fuv']],W,'chausson')
    # --- veste et pantalon
    VV,FV,WV=pt['veste_v'],pt['veste_f'],pt['veste_W'];VP,FP,WP=pt['pant_v'],pt['pant_f'],pt['pant_W'];tag=pt['veste_tag']
    br=[IB[b+'.'+c] for b in('upperarm01','upperarm02','lowerarm01','lowerarm02') for c in'LR']
    def cylu(P,A,ax,R):
        ax=np.asarray(ax,float);ax=ax/np.linalg.norm(ax);g=np.array([0,1.,0])-ax*ax[1];g/=np.linalg.norm(g);e=np.cross(g,ax);q=P-A;t=np.arctan2(q@e,-(q@g));t0=t[:,:1];t=t0+(t-t0+np.pi)%(2*np.pi)-np.pi;return np.stack([t*R,q@ax],-1)
    C=VV[FV];fbm=WV[:,br].sum(1)[FV].mean(1)>.5;ct=np.array([0,VV[np.abs(VV[:,2]-ZT)<.02][:,1].mean(),0]);uv=cylu(C,ct,(0,0,1),.17)
    for c,sg in(('L',1),('R',-1)): s=fbm&(C[...,0].mean(1)*sg>0);uv[s]=cylu(C[s],J('upperarm01.'+c),-(J('lowerarm01.'+c)-J('upperarm01.'+c)),.075)
    bord=((tag[FV]>=100+15).all(1)&(tag[FV]<150).all(1))|(tag[FV]>=202).all(1)
    ajoute('veste',VV,FV[~bord],uv[~bord],WV,'veste',{n:SIM[n]['veste'] for n in PZ});ajoute('parements',VV,FV[bord],uv[bord],WV,'satin',{n:SIM[n]['veste'] for n in PZ})
    C=VP[FP];uv=np.zeros((len(FP),4,2));
    for c,sg in(('L',1),('R',-1)): s=C[...,0].mean(1)*sg>=0;uv[s]=cylu(C[s],J('upperleg01.'+c),(0,0,1),.10)
    ajoute('pantalon',VP,FP,uv,WP,'pantalon',{n:SIM[n]['pant'] for n in PZ})
    # --- col, liseres
    (cv,cf),haut,bas,ouv=col(VV,pt['veste_col'],Pv,ku,N,J('neck01'));Wc=poids_de(cv,Pv[ku],WB[ku],14)
    Wj=poids_de(cv,VV[pt['veste_col']],WV[pt['veste_col']],4);h=np.clip((cv[:,2]-bas[:,2].min())/.05,0,1)[:,None]*.5;Wc=Wj*(1-h)+Wc*h;ajoute('col',cv,cf,None,Wc,'satin')
    k=np.where(ouv)[0];i0=np.where(np.diff(np.r_[k,k[0]+160])>1)[0];o=np.r_[k[i0[0]+1:],k[:i0[0]+1]] if len(i0) else k
    t1,t2=tube(haut[o],.0019),tube(bas,.0021,ferme=True);lv,lf=joint([t1,t2]);ajoute('lisere_col',lv,lf,None,poids_de(lv,cv,Wc),'or')
    # --- fermeture en biais, boutons-noeuds : accroches au tissu simule
    sf=Surf(VV,FV);av=VV[(VV[:,1]<-.02)];zc=bas[bas[:,1].argmin()];ais=J('upperarm01.R')
    ctl=np.array([[0,zc[2]-.004],[-.030,zc[2]-.030],[-.085,zc[2]-.058],[-.128,zc[2]-.105],[-.146,zc[2]-.175],[-.149,ZT+.13],[-.146,ZT+.042]]);tt=np.linspace(0,1,len(ctl));from scipy.interpolate import CubicSpline;cs=CubicSpline(tt,ctl)(np.linspace(0,1,150))
    ta=cKDTree(av[:,[0,2]]);d,i=ta.query(cs,k=8);y=av[i][:,:,1].min(1)
    for _ in range(8): y[1:-1]=(y[:-2]+2*y[1:-1]+y[2:])/4
    L=np.c_[cs[:,0],y,cs[:,1]];acc=sf.accroche(L);hh=lambda V,h:acc.place(V,h)
    def ligne(V,h=.0016): p,n=acc.place(V,h);q=p.copy();[q.__setitem__(slice(1,-1),(q[:-2]+2*q[1:-1]+q[2:])/4) for _ in range(3)];return tube(q,.0021,8,N=n)
    Wl=np.repeat(poids_de(acc.place(VV,0)[0],VV,WV,4),8,0);Wl=np.r_[Wl,Wl[:1],Wl[-1:]];lv,lf=ligne(VV);ajoute('fermeture',lv,lf,None,Wl,'or',{n:ligne(SIM[n]['veste'])[0] for n in PZ})
    ib=[7,34,66,100,132]
    def boutons(V):
        p,n=acc.place(V,.002);R=[]
        for i in ib:
            T=p[min(i+3,149)]-p[max(i-3,0)];T/=np.linalg.norm(T);nn=n[max(i-4,0):i+5].mean(0);nn/=np.linalg.norm(nn);A=np.cross(nn,T);A/=np.linalg.norm(A);o=p[i]+nn*.0022;R.append(sphere(o+nn*.0022,.0048,7));k=np.linspace(0,1,26)
            for s in(1,-1):
                a=k*2*np.pi*1.0;x=np.outer(.0035+.024*np.sin(np.pi*k),A*s)+np.outer(.0052*np.sin(2*np.pi*k),T);R.append(tube(o+x,.0017,6,N=np.tile(nn,(26,1))))
                a=np.linspace(0,2.6*np.pi,24);rr=np.linspace(.0062,.0018,24);x=np.outer(.0275+0*a,A*s)+np.outer(rr*np.cos(a),A*s)+np.outer(rr*np.sin(a),T);R.append(tube(o+x+nn*.0004,.0016,6,N=np.tile(nn,(24,1))))
        return joint(R)
    bv,bf=boutons(VV);nb=len(bv)//len(ib);Wb=np.zeros((len(bv),len(OS)))
    for j,i in enumerate(ib): Wb[j*nb:(j+1)*nb]=Wl[i*8]
    ajoute('boutons',bv,bf,None,Wb,'or',{n:boutons(SIM[n]['veste'])[0] for n in PZ})
    # lisere entre tunique et parement
    # --- ceinture, noeud, pans simules
    (sv,sfc,su),(nv,nf),(b,o,ee)=ceinture(VV,WV,ZT);Wt=WP;Ws=poids_de(sv,VV,WV,20)
    ajoute('ceinture',sv,sfc,su,Ws,'ceinture');Wn=np.tile(poids_de(b[None]-o*.01,VV,WV,20),(len(nv),1));ajoute('noeud',nv,nf,uvplan(nv,nf),Wn,'ceinture')
    corps=Corps(v,*poids4(WB))
    PV=[];PF=[];PU=[];off=0;lon=.40
    for s,(dx,la,lg) in enumerate(((.012,.044,.40),(-.022,.040,.34))):
        nx,ny=7,int(lg/.0085);a,bq=np.meshgrid(np.linspace(-.5,.5,nx),np.linspace(0,1,ny));f0=np.clip(bq*5,.35,1);q=b+o*(.008+.007*s+.05*bq[...,None])+ee*(dx+a*la*f0)[...,None]+np.array([0,0,-1.])*(bq*lg+.012)[...,None]+o*(.004*np.sin(a*9)*f0)[...,None];ff=np.array([[i*nx+j,i*nx+j+1,(i+1)*nx+j+1,(i+1)*nx+j] for i in range(ny-1) for j in range(nx-1)])
        if np.cross(q[1,0]-q[0,0],q[0,1]-q[0,0])@o>0: ff=ff[:,::-1]
        PV.append(q.reshape(-1,3));PF.append(ff+off);PU.append(np.stack([(a*la).ravel()[ff],(-bq*lg).ravel()[ff]],-1));off+=q.shape[0]*nx
    PV,PF,PU=np.vstack(PV),np.vstack(PF),np.vstack(PU);n0=[0,0];pin=np.zeros(len(PV));o0=0
    for lg in(.40,.34): pin[o0:o0+14]=1;o0+=7*int(lg/.0085)
    Wp=np.tile(Wn[:1],(len(PV),1));sims={}
    from concurrent.futures import ThreadPoolExecutor
    def pans(n):
        p=Pose(H,Q);p.R=SIM[n]['R'].copy();p.depl=SIM[n]['depl'];q=lambda x:x*x*(3-2*x);T=[min(1,i/60) for i in range(150)];Gs=[interp(p,q(t)).glob() for t in T];A=[]
        for g,t in zip(Gs,T):
            S1,N1=corps.ech(g);x=(1-q(t))*VV+q(t)*SIM[n]['veste'] if 0 else lb(VV,WV,g,SIM[n],'veste',q(t));y=lb(VP,WP,g,SIM[n],'pant',q(t));A.append((np.r_[x,y],np.r_[normales(x,FV),normales(y,FP)]))
        ou=simule('pans',PV,PF,Wp,pin,A,Gs,np.full(len(A[0][0]),.0035),souple=4,mu=.3,self_=.004,sub=14);return apaise(ou,PF)[0]
    def lb(V,W,g,S_,k,t):
        K,w=poids4(W);M=S_['G'];co=unlbs(S_[k],K,w,M)-V;return peau(V+co*t,K,w,g)
    def unlbs(X,K,w,M): A=np.einsum('nk,nkij->nij',w,M[K][:,:,:3,:3]);tr=np.einsum('nk,nki->ni',w,M[K][:,:,:3,3]);return np.linalg.solve(A,(X-tr)[...,None])[...,0]
    for n in PZ: sims[n]=pans(n)
    ajoute('pans',PV,PF,PU,Wp,'ceinture',sims)
    # --- bandes de cheville
    BV=[];BF=[]
    for c in'LR':
        a0=J('foot.'+c);k0=J('lowerleg01.'+c);ax=(k0-a0)/np.linalg.norm(k0-a0);q=Pv[ku][(Pv[ku][:,0]*(1 if c=='L' else -1)>0)&(Pv[ku][:,2]<a0[2]+.2)];e1=np.cross(ax,[0,1.,0]);e1/=np.linalg.norm(e1);e2=np.cross(ax,e1);n_a,nh=56,26;zz=np.linspace(-.012,.112,nh);R=np.zeros((nh,n_a));d=q-a0;h=d@ax;an=np.arctan2(d@e2,d@e1);ra=np.hypot(d@e2,d@e1)
        vp=VP[(VP[:,0]*(1 if c=='L' else -1)>0)&(VP[:,2]<a0[2]+.2)]-a0;hp=vp@ax;ap=np.arctan2(vp@e2,vp@e1);rp=np.hypot(vp@e2,vp@e1)
        for i,z in enumerate(zz):
            for j in range(n_a):
                t=j/n_a*2*np.pi;s=(np.abs(h-z)<.02)&(np.abs((an-t+np.pi)%(2*np.pi)-np.pi)<.3)&(ra<.075);R[i,j]=ra[s].max() if s.any() else np.nan
                s=(np.abs(hp-z)<.012)&(np.abs((ap-t+np.pi)%(2*np.pi)-np.pi)<.2)&(hp<.10)
                if s.any(): R[i,j]=np.nanmax([R[i,j],np.median(rp[s]) if z<.092 else 0])
        R=np.where(np.isnan(R),np.nanmean(R),R)
        for _ in range(4): R=(np.roll(R,1,1)+2*R+np.roll(R,-1,1))/4;R[1:-1]=(R[:-2]+2*R[1:-1]+R[2:])/4
        th=np.arange(n_a)/n_a*2*np.pi;sp=(zz[:,None]/.021+th[None]/(2*np.pi)*(1 if c=='L' else -1))%1;R=R+.0040+.0028*sp**.7
        X=a0+ax*zz[:,None,None]+R[...,None]*(np.cos(th)[None,:,None]*e1+np.sin(th)[None,:,None]*e2);BF.append(np.array([[i*n_a+j,i*n_a+(j+1)%n_a,(i+1)*n_a+(j+1)%n_a,(i+1)*n_a+j] for i in range(nh-1) for j in range(n_a)])+len(BV)*nh*n_a);BV.append(X.reshape(-1,3))
    BV,BF=np.vstack(BV),np.vstack(BF);ajoute('bandes',BV,BF,uvplan(BV,BF),poids_de(BV,Pv[ku],WB[ku],10),'bande')
    AN=HC=HV=None
    pickle.dump(dict(pieces=O,anneaux=AN,cheveux=HC,cheveux_web=HV,G=G,R={n:SIM[n]['R'] for n in PZ},depl={n:SIM[n]['depl'] for n in PZ},H=H,Q=Q,OS=OS,PAR=PAR,sol=float(X_s) if 0 else None),open(TMP+'perso.pkl','wb'))
    for k,x in O.items(): print(k,len(x['v']),len(x['f']),x['mat'],list(x['pose']))
