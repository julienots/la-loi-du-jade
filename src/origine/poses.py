"""Trois poses de kung-fu, cinematique inverse et doigts."""
from corps import *
n_=lambda a:np.asarray(a,float)/np.linalg.norm(a)
def ik(p,a,b,c,cible,pole):
    """a-b-c : epaule/coude/poignet ou hanche/genou/cheville ; cible monde ; pole = direction du coude ou genou"""
    G=p.glob();ia,ib,ic=IB[a],IB[b],IB[c];A=G[ia]@np.r_[p.H[ia],1];A=A[:3]
    l1=np.linalg.norm(p.H[ib]-p.H[ia]);l2=np.linalg.norm(p.H[ic]-p.H[ib]);d=np.asarray(cible,float)-A;L=min(np.linalg.norm(d),(l1+l2)*.997);d=n_(d)
    x=(l1*l1-l2*l2+L*L)/(2*L);h=np.sqrt(max(l1*l1-x*x,0));q=np.asarray(pole,float);q=n_(q-d*(q@d));B=A+d*x+q*h;C=A+d*L
    n=n_(np.cross(B-A,C-B)) if h>1e-4 else n_(np.cross(d,q))
    def base(u,n): u=n_(u);n=n_(n-u*(n@u));return np.stack([u,n,np.cross(u,n)],1)
    # plan de flexion au repos
    r1=p.H[ib]-p.H[ia];r2=p.H[ic]-p.H[ib];nr=np.cross(r1,r2);nr=n_(nr)
    p.oriente(a,base(B-A,n)@base(r1,nr).T);p.oriente(b,base(C-B,n)@base(r2,nr).T)
def normale_paume(p,c):
    H=p.H;w=H[IB['wrist.'+c]];i=H[IB['finger2-1.'+c]];o=H[IB['finger5-1.'+c]];n=n_(np.cross(i-w,o-w));return n if c=='R' else -n     # sort de la paume
def main(p,c,doigts,paume):
    """oriente la main : direction des doigts et normale de paume (monde), avant-bras vrille a moitie"""
    i=IB['wrist.'+c];w=p.H[i];d0=n_(p.H[IB['finger3-1.'+c]]-w);n0=normale_paume(p,c);n0=n_(n0-d0*(n0@d0))
    d=n_(doigts);n=np.asarray(paume,float);n=n_(n-d*(n@d));B0=np.stack([d0,n0,np.cross(d0,n0)],1);B=np.stack([d,n,np.cross(d,n)],1);Rw=B@B0.T
    # vrille : angle autour de l'avant-bras entre orientation neutre et voulue
    a=n_(p.H[i]-p.H[IB['lowerarm01.'+c]]);P=p.parent('wrist.'+c);D=P.T@Rw;u=D@n0;u=u-a*(u@a);v=n0-a*(n0@a)
    if np.linalg.norm(u)>.2 and np.linalg.norm(v)>.2:
        t=np.degrees(np.arctan2(np.cross(n_(v),n_(u))@a,n_(v)@n_(u)));p.R[IB['lowerarm01.'+c]]=p.R[IB['lowerarm01.'+c]]@rot(a,t*.35);p.R[IB['lowerarm02.'+c]]=rot(a,t*.45)
    p.oriente('wrist.'+c,Rw)
def doigts(p,c,plis,pouce,ecart=0):
    n=normale_paume(p,c);H=p.H
    for f in range(2,6):
        for k in range(1,4):
            b=f'finger{f}-{k}.{c}';i=IB[b];d=n_(p.Q[i]-H[i]);ax=n_(np.cross(d,n));g=plis[f-2][k-1] if np.ndim(plis)>1 else plis[k-1];p.R[i]=rot(ax,g)
            if k==1 and ecart: p.R[i]=p.R[i]@rot(n,(f-3.5)*ecart*(1 if c=='L' else -1))
    i2=n_(H[IB['finger5-1.'+c]]-H[IB['finger2-1.'+c]])
    for k in(1,2,3):
        i=IB[f'finger1-{k}.{c}'];d=n_(p.Q[i]-H[i]);t=n_(n*pouce[3]+i2*pouce[4]);p.R[i]=rot(n_(np.cross(d,t)),pouce[k-1])
def poing(p,c):
    """ferme le poing puis pose la pulpe du pouce sur les deuxiemes phalanges de l'index et du majeur"""
    from scipy.optimize import minimize
    if c=='L':                                    # miroir exact du poing droit
        q=Pose(p.H,p.Q);r=poing(q,'R');M=np.diag([-1.,1,1])
        for b in OS:
            if b.startswith('finger') and b.endswith('.L'): p.R[IB[b]]=M@q.R[IB[b[:-1]+'R']]@M
        return r
    n=normale_paume(p,c);H=p.H;w=IB['wrist.'+c];s0=p.R.copy();p.R[:]=np.eye(3);dep0=np.array(p.depl)*1.;p.depl=dep0*0;k=[IB[f'finger1-{j}.{c}'] for j in(1,2,3)]
    for f in range(2,6):
        for j,g in zip((1,2,3),(84,104,70)):
            i=IB[f'finger{f}-{j}.{c}'];d=n_(p.Q[i]-H[i]);p.R[i]=rot(n_(np.cross(d,n)),g)
    G=p.glob();X=lambda b,e=0:(G[IB[b+'.'+c]]@np.r_[(p.Q if e else H)[IB[b+'.'+c]],1])[:3]
    ph2=(X('finger2-2')+X('finger2-3'))/2;ph3=(X('finger3-2')+X('finger3-3'))/2;ext=n_(n+0*ph2)
    lat=n_(H[IB['finger2-1.'+c]]-H[IB['finger5-1.'+c]]);ext=n_(np.cross(X('finger2-3')-X('finger2-2'),lat));ext=ext if ext@((X('finger2-2')-H[IB['finger2-1.'+c]]))*0+ext@n>0 else -ext
    cib=ph3+ext*.0155;ip=ph2+lat*.013+ext*.0135
    d1=n_(H[k[1]]-H[k[0]]);d2=n_(H[k[2]]-H[k[1]]);d3=n_(p.Q[k[2]]-H[k[2]]);fx=n_(np.cross(d1,n_(lat*-1+n)))
    def pose(x):
        A=np.linalg.norm(x[:3])+1e-9;R1=rot(x[:3],np.degrees(A));R2=rot(fx,x[3]);R3=rot(fx,x[4]);a=H[k[0]];b=a+R1@(H[k[1]]-a);cc=b+R1@R2@(H[k[2]]-H[k[1]]);t=cc+R1@R2@R3@(p.Q[k[2]]-H[k[2]]);return R1,R2,R3,cc,t
    def cout(x): r=pose(x);return 1e4*((r[4]-cib)@(r[4]-cib))+7e3*((r[3]-ip)@(r[3]-ip))+.12*(x[:3]@x[:3])+2e-5*((x[3]-25)**2+(x[4]-30)**2)+.01*max(0,-x[3])**2+.01*max(0,-x[4])**2
    m=min((minimize(cout,x0,method='Powell',options=dict(maxiter=4000)) for x0 in([.1,.1,.1,20,30],[-.4,.3,.2,20,30],[.4,-.3,-.2,20,30])),key=lambda r:r.fun);r=pose(m.x)
    F=p.R.copy();p.R[:]=s0;p.depl=dep0
    for f in range(2,6):
        for j in(1,2,3): i=IB[f'finger{f}-{j}.{c}'];p.R[i]=F[i]
    for j in range(3): p.R[k[j]]=r[j]
    return m.fun,np.linalg.norm(r[4]-cib)*1000
POING=dict(plis=[(80,98,62),(82,98,62),(84,98,62),(86,96,62)],pouce=(26,32,48,.85,.75));OUVERT=dict(plis=[(8,14,8),(6,12,8),(8,14,10),(14,18,12)],pouce=(8,10,14,.5,.6),ecart=3)
PLAT=dict(plis=[(2,4,3),(1,3,3),(2,4,3),(3,6,4)],pouce=(18,16,20,.35,.9),ecart=0)
def buste(p,pench=(0,0,0),tete=(0,0,0),bassin=(0,0,0)):
    """angles (tangage avant, roulis, lacet) repartis le long de la colonne"""
    X,Y,Z=np.eye(3)
    for a,g in zip((X,Y,Z),bassin): p.R[0]=rot(a,g)@p.R[0]
    for b in('spine05','spine04','spine03','spine02','spine01'):
        for a,g in zip((X,Y,Z),pench): p.tourne(b,a,g/5)
    for b in('neck01','neck02','neck03','head'):
        for a,g in zip((X,Y,Z),tete): p.tourne(b,a,g/4)
def jambes(p,P):
    for c,(pos,pole,dirp) in P.items():
        ik(p,'upperleg01.'+c,'lowerleg01.'+c,'foot.'+c,pos,pole)
        i=IB['foot.'+c];d0=p.Q[i]-p.H[i];d0=n_([d0[0],d0[1],0]);d=n_(dirp);a=np.degrees(np.arctan2(np.cross(d0,d)[2],d0@d));p.oriente('foot.'+c,rot((0,0,1),a))
def fais(nom,H,Q):
    p=Pose(H,Q);zc=H[IB['foot.L']][2];h=H[IB['upperleg01.L']][2]
    ep=lambda c:(p.glob()[IB['upperarm01.'+c]]@np.r_[H[IB['upperarm01.'+c]],1])[:3]
    if nom=='repos': return p
    if nom=='garde':
        p.depl=np.array([.0,.03,-.135]);buste(p,(5,0,24),(-2,-2,-13),(2,0,-34))
        jambes(p,{'L':((.13,-.35,zc),(.25,-1,.1),(.18,-1,0)),'R':((-.20,.37,zc),(-.55,-.8,.1),(-.75,-.75,0))})
        p.tourne('clavicle.L',(0,1,0),-3);p.tourne('clavicle.R',(0,1,0),2)
        s=ep('L');ik(p,'upperarm01.L','lowerarm01.L','wrist.L',s+[-.03,-.44,-.075],(.55,.1,-1));main(p,'L',(-.10,-.55,.83),(-.18,-.95,-.35));doigts(p,'L',**OUVERT)
        s=ep('R');ik(p,'upperarm01.R','lowerarm01.R','wrist.R',s+[.10,-.27,-.10],(-.75,.25,-.75));main(p,'R',(.30,-.80,.38),(.55,.05,-.45));poing(p,'R')
    if nom=='frappe':
        p.depl=np.array([-.02,-.01,-.125]);buste(p,(6,0,10),(-4,0,-6),(5,0,16))
        jambes(p,{'L':((.16,-.40,zc),(.22,-1,.1),(.10,-1,0)),'R':((-.18,.41,zc),(-.45,-.9,.0),(-.60,-.8,0))})
        p.tourne('clavicle.R',(0,0,1),14)
        s=ep('R');ik(p,'upperarm01.R','lowerarm01.R','wrist.R',s+[.13,-.52,.015],(-.8,.1,-.6));main(p,'R',(.16,-1,.0),(.05,0,-1));poing(p,'R')
        s=ep('L');ik(p,'upperarm01.L','lowerarm01.L','wrist.L',s+[.085,-.10,-.285],(.5,1,.0));main(p,'L',(-.10,-1,.10),(-.1,.1,1));poing(p,'L')
    if nom=='salut':
        p.depl=np.array([0,0,-.004]);buste(p,(3,0,0),(7,0,0))
        jambes(p,{'L':((.085,.0,zc),(.12,-1,0),(.22,-1,0)),'R':((-.085,.0,zc),(-.12,-1,0),(-.22,-1,0))})
        c=(ep('L')+ep('R'))/2
        ik(p,'upperarm01.R','lowerarm01.R','wrist.R',c+[-.076,-.318,-.070],(-1,.05,-.42));main(p,'R',(.93,-.42,.10),(-.25,.95,-.25) if 0 else (.0,.35,-1));poing(p,'R')
        ik(p,'upperarm01.L','lowerarm01.L','wrist.L',c+[.095,-.335,-.12],(1,.05,-.42));main(p,'L',(-.42,-.25,.86),(-.90,.20,-.38));doigts(p,'L',**PLAT)
    return p
NOMS=['garde','frappe','salut']
