"""Anneaux au bras et coiffure : ajoutes a perso.pkl sans refaire les simulations."""
from habillage import *
f_=TMP+'perso.pkl';D_=pickle.load(open(f_,'rb'));v=morpho();Pv=vers(v);H,Q=articulations(v);WB=poids();F=BASE['f'][BASE['nf']==0];ku=np.unique(F);pe=D_['pieces']['peau'];KA=.82
AN=[];D=[84,87,91,95,100]
for c in'LR':
    w,el=H[IB['wrist.'+c]],H[IB['lowerarm01.'+c]];ax=(el-w)/np.linalg.norm(el-w);wf=pe['W'][:,[IB[b+c] for b in('lowerarm01.','lowerarm02.')]].sum(1);P=pe['v'][wf>.5];d=P-w;t=d@ax;ss=.064+np.arange(5)*.0205;C=[]
    for s in ss:
        m=np.abs(t-s)<.008;p=d[m]-np.outer(t[m],ax);cc=p.mean(0)
        for k in range(600): rr=np.linalg.norm(p-cc,axis=1);j=rr.argmax();cc=cc+(p[j]-cc)*.5/(k+2)
        C.append(cc)
    C=np.array(C);A=np.c_[np.ones(5),ss-ss.mean()];co=np.linalg.lstsq(A,C,rcond=None)[0];C=A@co;ax2=ax+co[1];ax2/=np.linalg.norm(ax2)
    for i,s in enumerate(ss): AN.append(dict(cote=c,rang=i,centre=w+ax*s+C[i],axe=ax2))
jeu={}
for n in D_['G']:
    X=peau(pe['v'],*poids4(pe['W']),D_['G'][n]);J=[]
    for a in AN:
        g=D_['G'][n][IB['lowerarm02.'+a['cote']]];c=g[:3,:3]@a['centre']+g[:3,3];x=g[:3,:3]@a['axe'];wf=pe['W'][:,[IB[b+a['cote']] for b in('lowerarm01.','lowerarm02.')]].sum(1)>.4;d=X[wf]-c;t=d@x;m=np.abs(t)<.0055;J.append(D[a['rang']]/2*KA-np.linalg.norm(d[m]-np.outer(t[m],x),axis=1).max()*1000)
    jeu[n]=np.round(J,1).tolist()
print('jeu mm',jeu)
# --- ceinture plaquee par-dessus la veste, pose par pose ; lisere aux ourlets
O=D_['pieces']
# --- replis retournes par la simulation : detection par normale contraire au voisinage, detente locale
def repare(V,F,nom):
    e=aretes(F);n=len(V);dg=np.maximum(np.bincount(e.ravel(),minlength=n),1)[:,None];u,c=np.unique(np.sort(np.vstack([F[:,[k,(k+1)%4]] for k in range(4)]),1),axis=0,return_counts=True);bd=np.zeros(n,bool);bd[u[c==1].ravel()]=1
    moy=lambda X:(lambda a:(np.add.at(a,e[:,0],X[e[:,1]]),np.add.at(a,e[:,1],X[e[:,0]]),a/dg)[2])(np.zeros_like(X));X=V.copy();t0=None
    for it in range(24):
        N=normales(X,F);L=N.copy()
        for _ in range(90 if it<16 else 14): L=moy(L)
        L/=np.linalg.norm(L,axis=1,keepdims=True)+1e-9;nf=np.cross(X[F[:,2]]-X[F[:,0]],X[F[:,3]]-X[F[:,1]]);nf/=np.linalg.norm(nf,axis=1,keepdims=True)+1e-12;m=np.zeros(n);bad=(nf*L[F].mean(1)).sum(1)<(.30 if it<16 else .15);np.maximum.at(m,F[bad].ravel(),1.)
        t0=bad.sum() if t0 is None else t0
        if not bad.any(): break
        for _ in range(5): m=np.maximum(m,moy(m[:,None])[:,0]*1.0)
        m=np.clip(m*1.6,0,1);m[bd]=0
        for _ in range(12): X+=(moy(X)-X)*(.55*m)[:,None]
    print('replis',nom,int(t0),'->',int(bad.sum()),'deplacement max mm',round(np.linalg.norm(X-V,axis=1).max()*1000,1));return X
FV_=np.r_[O['veste']['f'],O['parements']['f']];O['veste'].setdefault('p0',{n:x.copy() for n,x in O['veste']['pose'].items()})
for n in D_['G']: O['veste']['pose'][n]=repare(O['veste']['p0'][n],FV_,'veste '+n);O['parements']['pose'][n]=O['veste']['pose'][n]
for k in('fermeture','boutons'):
    q=O[k];q.setdefault('p0',{n:x.copy() for n,x in q['pose'].items()})
    for n in D_['G']: i=cKDTree(O['veste']['p0'][n]).query(q['p0'][n],k=6)[1];q['pose'][n]=q['p0'][n]+(O['veste']['pose'][n]-O['veste']['p0'][n])[i].mean(1)
O['pantalon'].setdefault('p00',{n:x.copy() for n,x in O['pantalon'].get('p0',O['pantalon']['pose']).items()});O['pantalon']['p0']={n:repare(x,O['pantalon']['f'],'pantalon '+n) for n,x in O['pantalon']['p00'].items()}
ve,ce,no,pr=O['veste'],O['ceinture'],O['noeud'],O['parements'];FV=np.r_[ve['f'],pr['f']];Ec=aretes(ce['f'])
def plaque(V,X,Xn,dmin=.0042):
    N=normales(V,FV);c=V[FV].mean(1);nc=N[FV].mean(1);nc/=np.linalg.norm(nc,axis=1,keepdims=True)+1e-9;S_=np.r_[V,c];Ns=np.r_[N,nc];x=X.copy();Nb=normales(X,ce['f'])
    for k in range(16):
        dd=np.full(len(x),-1.);T=cKDTree(S_);d,i=T.query(x,k=6);sd=np.einsum('nkj,nkj->nk',x[:,None]-S_[i],Ns[i]).min(1);j=i[:,0];x+=Nb*(np.maximum(dmin-sd,0)*1.05)[:,None]
        if k<13:
            e=x-X;a=np.zeros_like(e);g=np.bincount(Ec.ravel(),minlength=len(e))[:,None];np.add.at(a,Ec[:,0],e[Ec[:,1]]);np.add.at(a,Ec[:,1],e[Ec[:,0]]);x=X+.5*e+.5*a/g
    i=cKDTree(X).query(Xn.mean(0),k=60)[1];return x,Xn+(x-X)[i].mean(0)
ce.setdefault('v0',ce['v'].copy());no.setdefault('v0',no['v'].copy());ce['pose']={};no['pose']={}
ce['v'],no['v']=plaque(ve['v'],ce['v0'],no['v0'])
for n,g in D_['G'].items(): ce['pose'][n],no['pose'][n]=plaque(ve['pose'][n],peau(ce['v0'],*poids4(ce['W']),g),peau(no['v0'],*poids4(no['W']),g))
# --- bandes de cheville regulieres, bas du pantalon serre dessous
pa,bd,ch=O['pantalon'],O['bandes'],O['chaussons'];nb,nh=56,26;pa.setdefault('v0',pa['v'].copy());pa.setdefault('p0',{n:x.copy() for n,x in pa['pose'].items()});sk=Pv[ku];BN=[]
for q,c in enumerate('LR'):
    sg=1 if q==0 else -1;a0,k0=H[IB['foot.'+c]],H[IB['lowerleg01.'+c]];ax=(k0-a0)/np.linalg.norm(k0-a0);e1=np.cross(ax,[0,1.,0]);e1/=np.linalg.norm(e1);e2=np.cross(ax,e1);X=np.r_[sk,ch['v']];X=X[(X[:,0]*sg>0)&(X[:,2]<a0[2]+.2)]-a0;h=X@ax;an=np.arctan2(X@e2,X@e1);ra=np.hypot(X@e2,X@e1);zz=np.linspace(-.004,.118,nh);R=np.zeros((nh,nb))
    for i,z in enumerate(zz):
        for j in range(nb): s=(np.abs(h-z)<.016)&(np.abs((an-j/nb*2*np.pi+np.pi)%(2*np.pi)-np.pi)<.3)&(ra<.062);R[i,j]=ra[s].max() if s.any() else np.nan
    R=np.where(np.isnan(R),np.nanmedian(R,1,keepdims=True),R)
    for _ in range(8): R=(np.roll(R,1,1)+2*R+np.roll(R,-1,1))/4;R[1:-1]=(R[:-2]+2*R[1:-1]+R[2:])/4
    th=np.arange(nb)/nb*2*np.pi;sp=(zz[:,None]/.0215+th[None]/(2*np.pi)*sg)%1;R=R+.0085+.0026*sp**.7-.004*np.clip((zz-.110)/.008,0,1)[:,None];BN.append((a0+ax*zz[:,None,None]+R[...,None]*(np.cos(th)[None,:,None]*e1+np.sin(th)[None,:,None]*e2)).reshape(-1,3))
bd['v']=np.vstack(BN);bd['W']=poids_de(bd['v'],Pv[ku],WB[ku],10)
def serre(V,B,G):
    V=V.copy()
    for q,c in enumerate('LR'):
        tr=lambda b:(G[IB[b+c]]@np.r_[H[IB[b+c]],1])[:3];a0,k0=tr('foot.'),tr('lowerleg01.');ax=(k0-a0)/np.linalg.norm(k0-a0);b=B[q*nb*nh:(q+1)*nb*nh];cen=b.reshape(nh,nb,3).mean(1);hc=(cen-a0)@ax;m=np.where((V0[:,0]*(1 if q==0 else -1)>0))[0];h=(V[m]-a0)@ax;k=h<.20;m,h=m[k],h[k];c_=np.stack([np.interp(h,hc,cen[:,j]) for j in range(3)],1)+np.outer(np.maximum(h-hc[-1],0),ax);d=V[m]-c_;d-=np.outer(d@ax,ax);r=np.linalg.norm(d,axis=1);u=d/np.maximum(r,1e-6)[:,None]
        T=cKDTree(b);hq=np.minimum(h,hc[-3]);y=np.stack([np.interp(hq,hc,cen[:,j]) for j in range(3)],1)+u*.045;i=T.query(y,k=4)[1];bc=b[i]-(c_-np.outer(h-hq,ax))[:,None];bc=bc-np.einsum('nkj,j->nk',bc,ax)[...,None]*ax;rb=np.linalg.norm(bc,axis=2).min(1)-.0055;x_=np.maximum(h-hc[-1]+.006,0);lim=rb+1.15*x_+4*x_**2;nr=np.minimum(r,lim);V[m]+=u*(nr-r)[:,None]
    return V
I4=np.tile(np.eye(4),(len(OS),1,1));V0=pa['v0'];pa['v']=serre(V0,bd['v'],I4)
for n,g in D_['G'].items(): pa['pose'][n]=serre(pa['p0'][n],peau(bd['v'],*poids4(bd['W']),g),g)
if 'semelles' in O: ch['f'],ch['uv']=np.r_[ch['f'],O['semelles']['f']],np.r_[ch['uv'],O['semelles']['uv']]      # semelle claire separee
cs=ch['v'][ch['f']].mean(1);z0=ch['v'][:,2].min();yt=ch['v'][:,1].min();s=cs[:,2]<z0+.0195+.010*np.clip(1-(cs[:,1]-yt)/.05,0,1)
O['semelles']=dict(v=ch['v'],W=ch['W'],pose={},f=ch['f'][s],uv=ch['uv'][s],mat='semelle');ch['f'],ch['uv'],ch['mat']=ch['f'][~s],ch['uv'][~s],'chausson_'
A=aretes(ve['f']);B=aretes(pr['f']);nv=len(ve['v']);c=np.intersect1d(A[:,0]*nv+A[:,1],B[:,0]*nv+B[:,1]);adj={}
for a,b in np.c_[c//nv,c%nv]: adj.setdefault(a,[]).append(b);adj.setdefault(b,[]).append(a)
CH=[]
while adj:
    s=next((k for k,x in adj.items() if len(x)==1),next(iter(adj)));L_=[s];p_=None
    while True:
        q=[x for x in adj[L_[-1]] if x!=p_ and x not in L_[1:]]
        if not q or q[0]==s: break
        p_=L_[-1];L_.append(q[0])
    fe=len(L_)>2 and s in adj[L_[-1]];CH.append((L_,fe));[adj.pop(k,None) for k in L_]
    for k in list(adj): adj[k]=[x for x in adj[k] if x in adj];adj.pop(k) if not adj[k] else None
def lis(V):
    N=normales(V,FV);R=[]
    for L_,fe in CH:
        p=V[L_]+N[L_]*.0014
        for _ in range(3): q=(np.roll(p,1,0)+2*p+np.roll(p,-1,0))/4;p=q if fe else np.r_[p[:1],q[1:-1],p[-1:]]
        R.append(tube(p,.0019,8,N=N[L_],ferme=fe))
    return joint(R)
Wl=[];[Wl.append(np.r_[np.repeat(ve['W'][L_],8,0),ve['W'][[] if fe else [L_[0],L_[-1]]]]) for L_,fe in CH];lv,lf=lis(ve['v']);print('liseres',[(len(a),b) for a,b in CH])
O['lisere_ourlet']=dict(v=lv,f=lf,uv=np.zeros((len(lf),4,2)),W=np.vstack(Wl),mat='or',pose={n:lis(ve['pose'][n])[0] for n in D_['G']})
# --- clignement : cible MakeHuman, reportee sur la peau subdivisee et les cils
fb=BASE['nf']==0;Fq=BASE['f'][fb];J=lambda b:H[IB[b]]
bras=[IB[b] for b in OS if b.split('.')[0] in('lowerarm01','lowerarm02','wrist') or b.startswith(('finger','meta'))];hb=[IB[b+'.'+c] for b in('upperarm01','upperarm02') for c in'LR'];tc=[IB[b] for b in('head','neck01','neck02','neck03','eye.L','eye.R')]
pt=np.load(TMP+'patrons.npz');e=lambda c:J('upperarm01.'+c)+(J('lowerarm01.'+c)-J('upperarm01.'+c))*.62;ok=np.zeros(len(Pv),bool)
for c,sg in(('L',1),('R',-1)): a=J('lowerarm01.'+c)-J('upperarm01.'+c);ok|=((WB[:,bras+hb].sum(1)>.5)&(Pv[:,0]*sg>0)&((Pv-e(c))@a>0))
ok|=(WB[:,tc].sum(1)>.35)|((Pv[:,2]>pt['veste_v'][pt['veste_col']][:,2].min()-.035)&(np.abs(Pv[:,0])<.12)&(Pv[:,2]>J('neck01')[2]-.075));m=ok[Fq].all(1);f=Fq[m];u=np.unique(f);r=np.full(len(Pv),0);r[u]=np.arange(len(u))
vc=v+cible('expression/units/asian/eye-left-closure')+cible('expression/units/asian/eye-right-closure');sub=lambda X:catmull(X[u],r[f],BASE['uv'][BASE['fuv'][fb][m]],WB[u][:,:1])[0]
assert np.abs(sub(Pv)-pe['v']).max()<1e-6;pe['clin']=pe['v']+sub(vers(vc))-sub(Pv);O['cil']['clin']=vers(accessoire('eyelashes/eyelashes01','eyelashes01',vc)['v'])
# l'oeil ne doit jamais percer la paupiere fermee
oe=O['oeil']['v']
for sg in(1,-1):
    q=oe[oe[:,0]*sg>0];c=(q.max(0)+q.min(0))/2;R_=np.linalg.norm(q-c,axis=1);rm=np.percentile(R_,99);cl=pe['clin'];d=cl-c;l=np.linalg.norm(d,axis=1);k=(l<rm+.0008)&(np.linalg.norm(cl-pe['v'],axis=1)>.0008)&(d[:,1]<0);cl[k]=c+d[k]/l[k,None]*(rm+.0008);print('paupiere : sommets bouges',int((np.linalg.norm(cl-pe['v'],axis=1)>.0005).sum()),'repousses',int(k.sum()),'course max mm',round(np.linalg.norm(cl-pe['v'],axis=1).max()*1000,1))
D_['anneaux']=AN;D_['cheveux'],_=cheveux(Pv,ku,F,H,Q,np.random.default_rng(7),85000);D_['cheveux_web'],_=cheveux(Pv,ku,F,H,Q,np.random.default_rng(3),9000,6);r_=D_['cheveux'][:,0];d=cKDTree(r_).query(pe['v'],k=12)[0].mean(1);D_['cuir']=np.clip((.0042-d)/.0022,0,1);pickle.dump(D_,open(f_,'wb'))
