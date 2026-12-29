"""Vraies captures de mouvement (CMU) -> squelette du jeu -> web/data/gestes.bin
Les gestes sans equivalent capture (viser du doigt, planer, se rendre) restent ceux de gestes_main.bin."""
import sys,json,struct;sys.path.insert(0,'/home/user/la-loi-du-jade/src');sys.path.insert(1,'/home/user/la-loi-du-jade/src/origine')
from bvh import *
from scipy.ndimage import gaussian_filter1d as gau
import corps as C0
gl=lambda v:np.stack([v[...,0],v[...,2],-v[...,1]],-1)
_b=open('/home/user/la-loi-du-jade/src/gestes_main.bin','rb').read();_l=struct.unpack('<I',_b[:4])[0];V0=json.loads(_b[4:4+_l]);OS=V0['os'];PAR=V0['par'];IB={o:i for i,o in enumerate(OS)};NO=len(OS)
H,Q=[gl(x) for x in C0.articulations(C0.morpho())]
def vieux(n): c=V0['clips'][n];return np.frombuffer(_b,np.int16,c['f']*NO*4,4+_l+c['o']).reshape(c['f'],NO,4)/32767.,np.array(c['d']).reshape(-1,3)
norm=lambda v:v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
def entre(a,b):
    a,b=norm(a),norm(b);v=np.cross(a,b);s=np.linalg.norm(v);return np.eye(3) if s<1e-8 else Ro.from_rotvec(v/s*np.arctan2(s,a@b)).as_matrix()
def mel(A,B,t): # interpole deux suites de rotations (n,3,3)
    a=Ro.from_matrix(A);d=a.inv()*Ro.from_matrix(B);return (a*Ro.from_rotvec(d.as_rotvec()*np.asarray(t).reshape(-1,1) if np.ndim(t) else d.as_rotvec()*t)).as_matrix()
DOI=[i for i,o in enumerate(OS) if o.startswith(('finger','metacarpal'))];_p=Ro.from_quat(vieux('repos')[0][0]);_g=Ro.from_quat(vieux('e_repos')[0][0])
MAIN={'poing':_p,'ouverte':_g,'souple':_p*Ro.from_rotvec((_p.inv()*_g).as_rotvec()*.62)}
SOL=H[IB['foot.L']][1];LJ=np.linalg.norm(H[IB['lowerleg01.L']]-H[IB['upperleg01.L']])+np.linalg.norm(H[IB['foot.L']]-H[IB['lowerleg01.L']])
_c={}
def prise(n,pas):
    if (n,pas) not in _c: _c[n,pas]=lis(n,pas)
    return _c[n,pas]
def transfert(nom,a,b,fps=30,main=('souple','souple'),miroir=False,ref=None,lacet=None):
    """images a..b (comptees a 30/s) ; rend W monde (n,os,3,3) et bassin (n,3) en metres, tourne vers +Z"""
    c=prise(nom,4 if fps==30 else 2);m=fps//30;a,b=a*m,min(b*m,len(c['P'])-1);N=c['N'];D={k:c['W'][a:b+1,N[k]]@c['W0'][N[k]].T for k in N};n=b-a+1;P0=c['P0'];T=lambda u,v:P0[N[v]]-P0[N[u]]
    P=c['P'][a:b+1];y=lacet if lacet is not None else cap(c)[(a if ref is None else ref*m)];R=Ro.from_euler('y',-y).as_matrix()
    A={}
    for c_,s in(('L','Left'),('R','Right')):
        A['b'+c_]=entre(H[IB['lowerarm01.'+c_]]-H[IB['upperarm01.'+c_]],T(s+'Arm',s+'ForeArm'));A['a'+c_]=entre(H[IB['wrist.'+c_]]-H[IB['lowerarm01.'+c_]],T(s+'ForeArm',s+'Hand'))
        A['c'+c_]=entre(H[IB['lowerleg01.'+c_]]-H[IB['upperleg01.'+c_]],T(s+'UpLeg',s+'Leg'));A['t'+c_]=entre(H[IB['foot.'+c_]]-H[IB['lowerleg01.'+c_]],T(s+'Leg',s+'Foot'))
        q=Q[IB['foot.'+c_]]-H[IB['foot.'+c_]];t=T(s+'Foot',s+'ToeBase');A['p'+c_]=entre(q*[1,0,1],t*[1,0,1])
    W=np.tile(np.eye(3),(n,NO,1,1));S=lambda o,M:W.__setitem__((slice(None),IB[o]),M)
    S('root',D['Hips']);S('pelvis.L',D['Hips']);S('pelvis.R',D['Hips']);S('spine05',mel(D['Hips'],D['LowerBack'],.6));S('spine04',mel(D['LowerBack'],D['Spine'],.4));S('spine03',D['Spine']);S('spine02',mel(D['Spine'],D['Spine1'],.6));S('spine01',D['Spine1'])
    S('neck01',D['Neck']);S('neck02',mel(D['Neck'],D['Neck1'],.5));S('neck03',D['Neck1']);S('head',D['Head']);S('eye.L',D['Head']);S('eye.R',D['Head'])
    for c_,s in(('L','Left'),('R','Right')):
        S('clavicle.'+c_,D[s+'Shoulder']);ha=D[s+'Arm']@A['b'+c_];S('shoulder01.'+c_,mel(D[s+'Shoulder'],D[s+'Shoulder'],0));S('upperarm01.'+c_,detord(ha,D[s+'Shoulder'],H[IB['lowerarm01.'+c_]]-H[IB['upperarm01.'+c_]],.5));S('upperarm02.'+c_,ha)
        av=D[s+'ForeArm']@A['a'+c_];ma=D[s+'Hand']@A['a'+c_];S('lowerarm01.'+c_,av);S('lowerarm02.'+c_,detord(ma,av,H[IB['wrist.'+c_]]-H[IB['lowerarm01.'+c_]],.5,av));S('wrist.'+c_,ma)
        cu=D[s+'UpLeg']@A['c'+c_];ti=D[s+'Leg']@A['t'+c_];S('upperleg01.'+c_,cu);S('upperleg02.'+c_,cu);S('lowerleg01.'+c_,ti);S('lowerleg02.'+c_,ti);S('foot.'+c_,D[s+'Foot']@A['p'+c_])
    W=R@W;P=P@R.T
    if miroir:
        X=np.diag([-1.,1,1]);W2=W.copy()
        for i,o in enumerate(OS): j=IB[o[:-1]+{'L':'R','R':'L'}[o[-1]]] if o[-2:] in('.L','.R') else i;W2[:,i]=X@W[:,j]@X
        W=W2;P=P*[-1,1,1]
    L=np.empty_like(W)
    for i,p in enumerate(PAR): L[:,i]=W[:,i] if p<0 else np.swapaxes(W[:,p],-1,-2)@W[:,i]
    for c_,k in(('L',main[0]),('R',main[1])):
        M=MAIN[k].as_matrix()
        for i in DOI:
            if OS[i].endswith('.'+c_): L[:,i]=M[i]
    l=lambda s:np.linalg.norm(P0[N[s+'Leg']]-P0[N[s+'UpLeg']])+np.linalg.norm(P0[N[s+'Foot']]-P0[N[s+'Leg']]);e=2*LJ/(l('Left')+l('Right'));ch=c['P'][:,[N['LeftFoot'],N['RightFoot']],1];y0=np.percentile(ch.min(1),12)
    B=(P[:,N['LeftUpLeg']]+P[:,N['RightUpLeg']])/2*e;B[:,1]+=SOL-y0*e;B[:,[0,2]]-=B[0,[0,2]];mi=(H[IB['upperleg01.L']]+H[IB['upperleg01.R']])/2;dep=B-(np.einsum('nij,j->ni',W[:,0],mi-H[0])+H[0]);return epaules(L),dep
def epaules(L,cl=.13,sh=.36):
    """la capture ne bouge pas la clavicule : une part du geste du bras lui revient (elle descend bras baisse, monte bras leve).
    L'orientation du bras ne change pas, seule l'articulation se place mieux."""
    L=L.copy()
    for c in'LR':
        ic,is_,iu=(IB[o+c] for o in('clavicle.','shoulder01.','upperarm01.'));A=L[:,ic]@L[:,is_]@L[:,iu];r=norm(H[IB['lowerarm01.'+c]]-H[iu]);u=np.einsum('nij,j->ni',A,r)
        S=np.stack([entre(r,v) for v in u]);rv=Ro.from_matrix(S).as_rotvec();an=np.linalg.norm(rv,axis=1);w=np.clip((2.75-an)/1.1,0,1);rv=rv*(w*w*(3-2*w)*np.minimum(1,1.6/np.maximum(an,1e-6)))[:,None];C=Ro.from_rotvec(rv*cl*[.25,.55,1]).as_matrix();E=Ro.from_rotvec(rv*sh*[.6,.8,1]).as_matrix()
        L[:,ic]=C;L[:,is_]=np.swapaxes(C,-1,-2)@E;L[:,iu]=np.swapaxes(E,-1,-2)@A
    return L
def serre(L,bras=6.,avant=4.,bas=None,part=.35):
    """marche et course : l'ecart lateral des bras au-dela de la limite (degres) est reduit, le balancement avant-arriere reste"""
    L=L.copy();n=len(L);W,_=chaine(L,np.zeros((n,3)));T=W[:,IB['spine01']]
    for c,g in(('L',1),('R',-1)):
        for o,f,lim in(('upperarm01.','lowerarm01.',bras),('lowerarm01.','wrist.',avant)):
            W,_=chaine(L,np.zeros((n,3)));i=IB[o+c];r=norm(H[IB[f+c]]-H[i]);v=np.einsum('nij,j->ni',W[:,i],r);k=np.einsum('nji,nj->ni',T,v);a=np.degrees(np.arcsin(np.clip(k[:,0]*g,-1,1)));b=np.where(a>lim,lim+(a-lim)*part,a)
            if bas is not None: b=np.where(b<bas,bas+(b-bas)*part,b)
            b=gau(b,1.,mode='nearest')
            k2=k.copy();s=np.cos(np.radians(b))/np.maximum(np.cos(np.radians(a)),1e-3);k2[:,1:]*=s[:,None];k2[:,0]=np.sin(np.radians(b))*g;v2=np.einsum('nij,nj->ni',T,k2)
            S=np.stack([entre(x,y) for x,y in zip(v,v2)]);p=PAR[i];L[:,i]=np.swapaxes(W[:,p],-1,-2)@S@W[:,i]
    return L
def redresse(L,d,deg):
    """annule une inclinaison laterale constante de l'acteur (pivot entre les pieds, semelles inchangees)"""
    L=L.copy();W,P=chaine(L,d);R=Ro.from_euler('z',deg,degrees=True).as_matrix();pv=((P[:,IB['foot.L']]+P[:,IB['foot.R']])/2).mean(0);L[:,0]=R@L[:,0];d=(P[:,0]-pv)@R.T+pv-H[0]
    for c in'LR':
        i=IB['foot.'+c];p=PAR[i];L[:,i]=np.swapaxes(R@W[:,p],-1,-2)@W[:,i]
    return L,d
def detord(M,ref,axe,t,ref2=None):
    """garde la direction de M, une part t seulement de sa torsion autour de l'os"""
    ax=norm(axe);b=ref if ref2 is None else ref2;d=np.einsum('nij,j->ni',M,ax);e=np.einsum('nij,j->ni',b,ax);sw=np.stack([entre(u,v) for u,v in zip(e,d)])@b;return mel(sw,M,t)
def chaine(L,dep,os=None):
    n=len(L);W=np.empty_like(L);P=np.empty((n,NO,3))
    for i,p in enumerate(PAR):
        if p<0: W[:,i]=L[:,i];P[:,i]=H[i]+dep
        else: W[:,i]=W[:,p]@L[:,i];P[:,i]=P[:,p]+np.einsum('nij,j->ni',W[:,p],H[i]-H[p])
    return W,P
PT={c:dict(b=H[IB['foot.'+c]]+(Q[IB['foot.'+c]]-H[IB['foot.'+c]])*[.62,0,.62]) for c in'LR'}
for c in'LR': y=H[IB['foot.'+c]][1];d=norm((Q[IB['foot.'+c]]-H[IB['foot.'+c]])*[1,0,1]);h=H[IB['foot.'+c]];PT[c].update(b=np.r_[(h+d*.125)[[0]],[y-.075],(h+d*.125)[[2]]],o=np.r_[(h+d*.19)[[0]],[y-.082],(h+d*.19)[[2]]],t=np.r_[(h-d*.045)[[0]],[y-.082],(h-d*.045)[[2]]])
def pieds(L,dep,fps,force=1.,v=None,seuil=.42,sol=True):
    """cale les pieds : le point d'appui ne glisse plus, rien ne passe sous le sol. Rend aussi les contacts."""
    if v is not None: seuil=max(seuil,min(2.2,.40*float(np.hypot(*v))))
    n=len(L);W,P=chaine(L,dep);av=np.zeros((n,3)) if v is None else np.outer(np.arange(n)/fps,[v[0],0,v[1]]);K=np.zeros((n,2),bool);CI={}
    for k,c in enumerate('LR'):
        i=IB['foot.'+c];pt={q:P[:,i]+np.einsum('nij,j->ni',W[:,i],PT[c][q]-H[i])+av for q in'bot'};b=pt['b'];y0=SOL-.080;vb=gau(np.linalg.norm(np.gradient(b,axis=0),axis=1)*fps,fps/30);ha=np.minimum(pt['b'][:,1],pt['o'][:,1])-y0
        ct=(vb<seuil)&(ha<.06);ct=nettoie(ct,int(fps*.07));K[:,k]=ct;of=np.zeros((n,3));an=[]
        for a,e in plages(ct):
            m=b[a:e].mean(0);m[1]=SOL-.075
            for t in range(a,e): of[t]=(m-b[t]);an.append(t)
        if an:
            for x in range(3): of[:,x]=np.interp(np.arange(n),an,of[an,x])
        of=gau(of,fps/30*.8,axis=0)*force;tg=P[:,i]+of
        if sol: # orteils et talon jamais sous le sol
            bas=np.min([pt[q][:,1] for q in'bot'],0)+of[:,1];tg[:,1]+=gau(np.maximum(0,y0-bas),.7)
        CI[c]=tg
    # bassin : descend un peu si une jambe serait trop tendue
    tr=np.zeros(n)
    for c in'LR': j=IB['upperleg01.'+c];d=np.linalg.norm(CI[c]-P[:,j],axis=1);tr=np.maximum(tr,np.maximum(0,d-LJ*.992))
    dep=dep.copy();dep[:,1]-=gau(tr,fps/30*1.5)*1.05;W,P=chaine(L,dep);L=L.copy()
    for c in'LR':
        a,g,f=IB['upperleg01.'+c],IB['lowerleg01.'+c],IB['foot.'+c];l1=np.linalg.norm(H[g]-H[a]);l2=np.linalg.norm(H[f]-H[g])
        for t in range(n):
            A,G,F=P[t,a],P[t,g],P[t,f];T=CI[c][t];d=T-A;D=np.clip(np.linalg.norm(d),.25,(l1+l2)*.999);u=d/np.linalg.norm(d);pl=G-A;pl=pl-u*(pl@u)
            if np.linalg.norm(pl)<.012: pl=pl+W[t,a]@np.array([0,0,.05]);pl=pl-u*(pl@u)
            pl=norm(pl);x=(l1*l1-l2*l2+D*D)/(2*D);h=np.sqrt(max(0,l1*l1-x*x));G2=A+u*x+pl*h;F2=A+u*D;R1=entre(G-A,G2-A);R2=entre(R1@(F-G),F2-G2)@R1
            Wa,Wg,Wf=R1@W[t,a],R2@W[t,g],W[t,f];p=PAR[a];L[t,a]=W[t,p].T@Wa;L[t,g]=(Wa@L[t,IB['upperleg02.'+c]]).T@Wg;L[t,f]=(Wg@L[t,IB['lowerleg02.'+c]]).T@Wf
    return L,dep,K
def jambes(L,dep,CI,genou=None):
    """les chevilles vont sur CI (n,3 par cote), orientation des pieds gardee ; genou : direction voulue des rotules (degres vers l'exterieur)"""
    W,P=chaine(L,dep);L=L.copy()
    for c,g_ in(('L',1),('R',-1)):
        a,g,f=IB['upperleg01.'+c],IB['lowerleg01.'+c],IB['foot.'+c];l1=np.linalg.norm(H[g]-H[a]);l2=np.linalg.norm(H[f]-H[g])
        for t in range(len(L)):
            A,G,F=P[t,a],P[t,g],P[t,f];d=CI[c][t]-A;D=np.clip(np.linalg.norm(d),.25,(l1+l2)*.9995);u=norm(d);pl=G-A
            if genou is not None: pl=np.array([np.sin(np.radians(genou[c]))*g_,0,np.cos(np.radians(genou[c]))])
            pl=pl-u*(pl@u);pl=norm(pl);x=(l1*l1-l2*l2+D*D)/(2*D);h=np.sqrt(max(0,l1*l1-x*x));G2=A+u*x+pl*h;F2=A+u*D
            if genou is None: R1=entre(G-A,G2-A);R2=entre(R1@(F-G),F2-G2)@R1;Wa,Wg=R1@W[t,a],R2@W[t,g]
            else: # repere complet : axe de l'os + avant du genou
                X=Ro.from_euler('y',genou[c]*g_,degrees=True).as_matrix();Wa=entre(X@(H[g]-H[a]),G2-A)@X;Wg=entre(X@(H[f]-H[g]),F2-G2)@X
            p=PAR[a];L[t,a]=W[t,p].T@Wa;L[t,IB['upperleg02.'+c]]=np.eye(3) if genou is not None else L[t,IB['upperleg02.'+c]];L[t,g]=(Wa@L[t,IB['upperleg02.'+c]]).T@Wg
            if genou is not None: L[t,IB['lowerleg02.'+c]]=np.eye(3)
            L[t,f]=(Wg@L[t,IB['lowerleg02.'+c]]).T@W[t,f]
    return L
def releve(c,part=.6,haut_=.993):
    """marche : la jambe d'appui se deplie vraiment (la source plie trop les genoux) ; le bassin remonte d'autant"""
    L,d=c['L'],np.asarray(c['d']).copy();W,P=chaine(L,d);n=len(L)-1;m=np.full(n+1,1.)
    for k,s in enumerate('LR'):
        A=P[:,IB['upperleg01.'+s]];F=P[:,IB['foot.'+s]];hz=np.linalg.norm((A-F)[:,[0,2]],axis=1);y=np.sqrt(np.maximum(0,(LJ*haut_)**2-hz**2))-(A-F)[:,1];m=np.where(c['K'][:,k],np.minimum(m,y),m)
    m=np.where(m>.5,np.nan,m);i=np.arange(n+1);ok=~np.isnan(m);m=np.interp(i,i[ok],m[ok]);m=np.r_[gau(np.maximum(m[:-1],0),2.,mode='wrap'),0];m[-1]=m[0];d[:,1]+=m*part;CI={s:P[:,IB['foot.'+s]] for s in'LR'}
    c['L']=jambes(L,d,CI);c['d']=d;return c
def ballant(L,k=.7,k2=.6,recule=0.):
    """amplitude avant-arriere des bras autour de leur moyenne (k : bras, k2 : avant-bras)"""
    L=L.copy();n=len(L);W,_=chaine(L,np.zeros((n,3)));T=W[:,IB['spine01']]
    for c in'LR':
        for o,f,q in(('upperarm01.','lowerarm01.',k),('lowerarm01.','wrist.',k2)):
            W0,_=chaine(L0:=L,np.zeros((n,3)));i=IB[o+c];r=norm(H[IB[f+c]]-H[i])
            if o=='upperarm01.': Wa=W0
            v=np.einsum('nji,njk,k->ni',T,Wa[:,i],r);a=np.degrees(np.arctan2(v[:,2],-v[:,1]));b=a[:-1].mean()+(a-a[:-1].mean())*q-recule;R=T@Ro.from_euler('x',-(b-a)[:,None],degrees=True).as_matrix()@np.swapaxes(T,-1,-2);L[:,i]=np.swapaxes(W0[:,PAR[i]],-1,-2)@R@Wa[:,i]
    return L
def bras_(L,c,ext,av,ext2,av2,tor=0.,tor2=0.,dev=None):
    """pose un bras dans le repere du torse. Angles en degres (n ou scalaire) : ext vers l'exterieur, av vers l'avant ; tor = rotation autour de l'os"""
    n=len(L);g=1 if c=='L' else -1;W,_=chaine(L,np.zeros((n,3)));T=W[:,IB['spine01']];o=lambda x:np.broadcast_to(np.radians(np.asarray(x,float)),(n,));D=lambda e,a:norm(np.stack([np.tan(e)*g,-np.ones(n),np.tan(a)],1)) if 0 else np.stack([np.sin(e)*g,-np.cos(e)*np.cos(a),np.cos(e)*np.sin(a)],1)
    iu,i2,il,i3,iw=(IB[k+c] for k in('upperarm01.','upperarm02.','lowerarm01.','lowerarm02.','wrist.'));ru=norm(H[il]-H[iu]);rl=norm(H[iw]-H[il]);du,dl=D(o(ext),o(av)),D(o(ext2),o(av2));t1,t2=o(tor),o(tor2)
    U=np.stack([Ro.from_rotvec(du[t]*t1[t]*g).as_matrix()@entre(ru,du[t]) for t in range(n)]);V=np.stack([entre(U[t]@rl,dl[t])@U[t] for t in range(n)]);Z=np.stack([Ro.from_rotvec(dl[t]*t2[t]*g).as_matrix()@V[t] for t in range(n)]);Z2=mel(V,Z,.5)
    if dev is not None: U,V,Z2,Z=U@dev[0],V@dev[1],Z2@dev[1],Z@dev[1]
    X=T@U;Y=T@V;Y2=T@Z2;Zw=T@Z;tr=lambda M:np.swapaxes(M,-1,-2)
    L[:,iu]=tr(W[:,PAR[iu]])@X;L[:,i2]=np.eye(3);L[:,il]=tr(X)@Y;L[:,i3]=tr(Y)@Y2;L[:,iw]=tr(Y2)@Zw;return L
def debout(c,larg=.25,avance=.06,ouv=(10,20),appui=.35,bras=None,vie=1.,dos=0.,tete_=(0,0,0),souffle=1.,han=2.,main=None,prof=0.,jambe=.9965):
    """homme debout : on garde de la capture les petits mouvements vivants, on reconstruit la posture.
    appui : -1 tout sur la jambe gauche .. 1 tout sur la droite ; ouv : pointes de pieds vers l'exterieur (g,d)"""
    L=c['L'].copy();n=len(L);d=np.asarray(c['d']);W,P=chaine(L,d);tr=lambda M:np.swapaxes(M,-1,-2);f=c['fps'];ph=2*np.pi*np.arange(n)/(n-1)*max(1,round((n-1)/f/4.6));E=lambda x,y,z:Ro.from_euler('yxz',np.stack(np.broadcast_arrays(y,x,z,np.zeros(n))[:3],1),degrees=True).as_matrix()
    moy=lambda i:Ro.from_matrix(W[:-1,i]).mean().as_matrix();dv=lambda i,k=1.:mel(np.broadcast_to(np.eye(3),(n,3,3)),W[:,i]@moy(i).T,vie*k);T=W[:,IB['spine01']];da={}
    for s in'LR': da[s]=[mel(np.broadcast_to(np.eye(3),(n,3,3)),tr(Ro.from_matrix(tr(T[:-1])@W[:-1,IB[o+s]]).mean().as_matrix()[None])@tr(T)@W[:,IB[o+s]],vie*.7) for o in('upperarm02.','lowerarm01.')]
    s_=1 if appui>0 else -1;hz=han*s_*abs(appui)/.35;so=np.sin(ph)*souffle
    B={'root':E(0,0,-hz)@dv(IB['root'],.6)};B['spine05']=E(0,0,-hz*.4)@dv(IB['spine05']);B['spine04']=E(-dos*.3,0,0)@dv(IB['spine04']);B['spine03']=E(-dos*.6-so*.3,0,hz*.35)@dv(IB['spine03']);B['spine02']=E(-dos*.9-so*.6,0,hz*.5)@dv(IB['spine02']);B['spine01']=E(-dos-so*.8,0,hz*.5)@dv(IB['spine01'])
    B['neck01']=E(-dos*.4,0,hz*.2)@dv(IB['neck01'],.8);B['neck02']=E(0,tete_[1]*.4,0)@dv(IB['neck02'],.9);B['neck03']=E(tete_[0]*.5,np.asarray(tete_[1])*.7,0)@dv(IB['neck03']);B['head']=E(tete_[0],tete_[1],tete_[2])@dv(IB['head'])
    if prof:
        for o,q in dict(root=.8,spine05=.85,spine04=.9,spine03=.95,spine02=1.,spine01=1.,neck01=.6,neck02=.25).items(): B[o]=E(0,prof*q,0)@B[o]
    N=W.copy();N[:,IB['pelvis.L']]=N[:,IB['pelvis.R']]=B['root']
    for o,M in B.items(): N[:,IB[o]]=M
    for o in('root','pelvis.L','pelvis.R','spine05','spine04','spine03','spine02','spine01','neck01','neck02','neck03','head'): p=PAR[IB[o]];L[:,IB[o]]=N[:,IB[o]] if p<0 else tr(N[:,p])@N[:,IB[o]]
    for s in'LR':
        for o in('clavicle.','shoulder01.'): L[:,IB[o+s]]=np.eye(3)
        b=dict(ext=9.,av=-4.,ext2=6.,av2=13.,tor=0.,tor2=0.);b.update((bras or {}).get('*',{}));b.update((bras or {}).get(s,{}));L=bras_(L,s,dev=da[s],**b)
    L=epaules(L);k=Ro.from_euler('z',1,degrees=True)
    for s,g in(('L',1),('R',-1)): i=IB['clavicle.'+s];L[:,i]=E(0,0,g*so*.7)@L[:,i]
    if main is not None:
        for s,q in zip('LR',main if isinstance(main,tuple) else (main,main)):
            for i in DOI:
                if OS[i].endswith('.'+s): L[:,i]=MAIN[q].as_matrix()[i]
    # pieds a plat, plantes
    F={'L':np.array([larg/2,SOL,avance if appui>0 else 0]),'R':np.array([-larg/2,SOL,0 if appui>0 else avance])};W2,P2=chaine(L,np.zeros((n,3)));CI={}
    mi=lambda Q:(Q[:,IB['upperleg01.L']]+Q[:,IB['upperleg01.R']])/2;ba=(d-d[:-1].mean(0))*vie*.6;cx=-appui*larg/2*.62;hm=mi(P2);dep=np.zeros((n,3));dep[:,0]=cx+ba[:,0]-hm[:,0];dep[:,2]=avance*.3+.034+ba[:,2]-hm[:,2]
    A=P2+dep[:,None];up=[]
    for s in'LR': a=A[:,IB['upperleg01.'+s]];h2=np.linalg.norm((a-F[s])[:,[0,2]],axis=1);up.append(F[s][1]+np.sqrt((LJ*jambe)**2-h2**2)-a[:,1])
    dep[:,1]=gau(np.minimum(*up),2.,mode='nearest');dep[-1]=dep[0]
    O=dict(L=ouv[0],R=ouv[1])
    for s,g in(('L',1),('R',-1)): CI[s]=np.tile(F[s],(n,1));Y=Ro.from_euler('y',g*O[s],degrees=True).as_matrix()
    L=jambes(L,dep,CI,genou={s:O[s]*.75 for s in'LR'});W3,_=chaine(L,dep)
    for s,g in(('L',1),('R',-1)): i=IB['foot.'+s];L[:,i]=tr(W3[:,PAR[i]])@Ro.from_euler('y',g*O[s],degrees=True).as_matrix()
    c=dict(c);c.update(L=L,d=dep,K=np.ones((n,2),bool));return c
def plages(m):
    e=np.flatnonzero(np.diff(np.r_[0,m.astype(int),0]));return list(zip(e[::2],e[1::2]))
def nettoie(m,k):
    m=m.copy()
    for a,e in plages(~m):
        if e-a<k and a>0 and e<len(m): m[a:e]=True
    for a,e in plages(m):
        if e-a<k: m[a:e]=False
    return m
q_=lambda L:Ro.from_matrix(L.reshape(-1,3,3)).as_quat().reshape(L.shape[0],-1,4)
GROS=[i for i,o in enumerate(OS) if i not in DOI and not o.startswith('eye')];POI=np.array([2. if OS[i].startswith(('upperleg','spine','root')) else 1. for i in GROS])
def boucle(nom,a,b,lmin,lmax,fond=8,vit=None,cote=False,**k):
    """cherche dans a..b le meilleur raccord de longueur lmin..lmax, puis fond la fin dans le debut"""
    L,d=transfert(nom,a,b,**k);n=len(L);tr=norm((d[-1]-d[0])*[1,0,1]) if vit else None
    if vit: # tout droit : la direction du trajet devient l'avant (ou le cote, ou l'arriere)
        y=np.arctan2(tr[0],tr[2])-({'av':0,'ar':np.pi,'g':np.pi/2,'d':-np.pi/2}[vit]);R=Ro.from_euler('y',-y).as_matrix();L[:,0]=R@L[:,0];d=((d+H[0])@R.T-H[0]@R.T) if 0 else tourne(d,L,R)
    q=q_(L)[:,GROS];best=(1e9,)
    for i in range(fond+1,n-lmin):
        for j in range(i+lmin,min(i+lmax,n-2)+1):
            e=((1-np.abs((q[i]*q[j]).sum(1)))*POI).sum()+.6*((1-np.abs((q[i+1]*q[j+1]).sum(1)))*POI).sum()+.6*((1-np.abs((q[i-2]*q[j-2]).sum(1)))*POI).sum()+(abs(d[i,1]-d[j,1])+(0 if vit else np.linalg.norm(d[i]-d[j])))*3
            if e<best[0]: best=(e,i,j)
    e,i,j=best;N=j-i;v=(d[j]-d[i])/N*30 if vit else (d[j]-d[i])*0;lin=lambda t:np.outer(t,v/30);D=d-lin(np.arange(n)-i)-d[i]*[1,0,1];r=L[i:j+1].copy();dd=D[i:j+1].copy()
    if not vit: dd-=np.outer(np.arange(N+1)/N,(dd[-1]-dd[0])*[1,0,1])
    f=min(fond,i)
    for t in range(f+1):
        w=t/f;w=w*w*(3-2*w);r[N-f+t]=mel(r[N-f+t],L[i-f+t],w);dd[N-f+t]=dd[N-f+t]*(1-w)+D[i-f+t]*w
    r[N]=r[0];dd[N]=dd[0];M=np.concatenate([r[:-1]]*3+[r[:1]]);Md=np.concatenate([dd[:-1]]*3+[dd[:1]]);V=(v[0],v[2]) if vit else None;Mc,Mdc,K=pieds(M,Md,30,v=V);r=Mc[N:2*N+1];dd=Mdc[N:2*N+1];K=K[N:2*N+1];r[N]=r[0];dd[N]=dd[0]
    if vit: # toutes les foulees commencent a l'appui gauche : on passe de l'une a l'autre sans casser le pas
        k0=K[:-1,0];s0=[t for t in range(N) if k0[t] and not k0[t-1]]
        if s0: s0=s0[0];o=np.r_[np.arange(s0,N),np.arange(s0)];o=np.r_[o,o[0]];r,dd,K=r[o],dd[o],K[o]
    s=float(np.hypot(v[0],v[2]));dd[:,[0,2]]-=dd[:-1,[0,2]].mean(0) if vit else 0;print(f'  {nom} boucle {a+i}-{a+j} ({N/30:.2f}s) raccord {e:.3f} v {s:.2f}');return dict(L=r,d=dd,K=K,fps=30,**({'v':-s if vit=='ar' else s} if vit else {}))
GR={'root':.125,'spine03':.13,'spine01':.14,'head':.12,'lowerleg01.L':.075,'lowerleg01.R':.075,'lowerarm01.L':.05,'lowerarm01.R':.05,'wrist.L':.035,'wrist.R':.035,'upperarm01.L':.075,'upperarm01.R':.075}
def audessus(L,d,fps):
    """corps au sol : rien ne traverse le plancher"""
    W,P=chaine(L,d);y0=SOL-.082;e=np.max([y0+r-P[:,IB[o],1] for o,r in GR.items()],0);d=d.copy();d[:,1]+=gau(np.maximum(0,e),fps/30*1.2);return d
def tourne(d,L,R):
    mi=(H[IB['upperleg01.L']]+H[IB['upperleg01.R']])/2-H[0];A=np.swapaxes(np.broadcast_to(R,L[:,0].shape),-1,-2)@L[:,0];B=d+H[0]+np.einsum('nij,j->ni',A,mi);return B@R.T-H[0]-np.einsum('nij,j->ni',L[:,0],mi)+(H[0]+0)*0
def coupe(nom,a,b,vit=1.,fps=60,sol=True,lisse=3.,garde_y=True,**k):
    """geste joue une fois. Le deplacement du bassin (m) sort a part, le jeu l'applique au personnage."""
    L,d=transfert(nom,a,b,fps=fps,**k);L,d,K=pieds(L,d,fps,sol=sol);n=len(L)
    if vit!=1: # change la duree sans perdre d'images
        N=int(round((n-1)/vit))+1;x=np.linspace(0,n-1,N);i=np.minimum(x.astype(int),n-2);f=x-i;L=mel(L[i].reshape(-1,3,3),L[i+1].reshape(-1,3,3),np.repeat(f,NO)).reshape(N,NO,3,3);d=d[i]*(1-f)[:,None]+d[i+1]*f[:,None];K=K[np.round(x).astype(int)];n=N
    d=audessus(L,d,fps);m=gau(d[:,[0,2]],lisse*fps/30,axis=0,mode='nearest');m-=m[0];d=d.copy();d[:,[0,2]]-=m;return dict(L=L,d=d,K=K,m=m,fps=fps)
def brasbas(n,q):
    # quand le doigt guide, l'autre bras descend le long du corps, coude a peine plie, main prete : pas de main sur la hanche
    if n not in('doigt','doigt_lance'):return q
    L=Ro.from_quat(q.reshape(-1,4)).as_matrix().reshape(len(q),NO,3,3);t=np.arange(len(q))/30;v=np.sin(2*np.pi*np.arange(len(q))/(len(q)-1))*.8;M=bras_(L.copy(),'L',15+v,-17,13+v,14+v,0.,-18.);w=np.clip(t/.2,0,1) if n=='doigt_lance' else np.ones(len(q));w=w*w*(3-2*w)
    return q_(np.stack([mel(L[i],M[i],np.full(NO,w[i])) for i in range(len(q))]))
def ecrit(CL,chemin='/home/user/la-loi-du-jade/web/data/gestes.bin'):
    B=bytearray();J={};nv=0
    for n in list(CL)+[k for k in V0['clips'] if k not in CL]:
        if n in CL:
            c=CL[n];q=q_(c['L']);d=c['d'];nv+=1;x=dict(fps=c['fps'],k=(c['K'][:,0]+2*c['K'][:,1]).astype(int).tolist(),**{k:round(float(c[k]),3) for k in('v','impact','portee') if k in c},**({'m':c['m'].round(4).ravel().tolist()} if 'm' in c else {}),**({z:c[z] for z in('main','touche') if z in c}))
        else: o=V0['clips'][n];q,d=vieux(n);q=brasbas(n,q.copy());x={k:o[k] for k in('v','impact','portee') if k in o}
        q=q.copy()
        for t in range(1,len(q)): s=(q[t]*q[t-1]).sum(1)<0;q[t][s]*=-1
        a=np.round(q*32767).astype('i2');o=len(B);B+=a.tobytes();J[n]=dict(o=o,f=len(q),d=np.round(d,4).ravel().tolist(),**x)
    h=json.dumps(dict(os=OS,par=PAR,han=V0['han'],fps=30,clips=J),separators=(',',':')).encode();h+=b' '*(-len(h)%4);open(chemin,'wb').write(struct.pack('<I',len(h))+h+bytes(B));print('gestes',round((len(B)+len(h))/1e6,2),'Mo ;',nv,'captures,',len(J)-nv,'a la main')
