# Arbres, bambous, buissons, rochers : charpente calculee branche par branche, rameaux photographies poses au bout. M>=32 : feuillage (case M-32 de la planche)
import numpy as np,math,json,struct,sys,os,gzip
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)));from batir import *
from maisons import occlusion
def rot(v,ax,a):ax=ax/np.linalg.norm(ax);return v*math.cos(a)+np.cross(ax,v)*math.sin(a)+ax*(ax@v)*(1-math.cos(a))
def tube(g,P,R,m,c,n=8):
    P=np.asarray(P);R=np.asarray(R);d=nrm(np.gradient(P,axis=0));x=nrm(np.cross(d,[.31,.02,.95]));y=np.cross(d,x);an=np.linspace(0,TAU,n+1);L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))];Q=P[:,None]+R[:,None,None]*(np.cos(an)[None,:,None]*x[:,None]+np.sin(an)[None,:,None]*y[:,None]);U=np.dstack([np.broadcast_to(an/TAU*max(1,round(R[0]*TAU*1.2))*.8,(len(P),n+1)),np.broadcast_to(L[:,None],(len(P),n+1))]);a=g.n;g.nappe(Q,U,m,c if np.ndim(c)==1 or isinstance(c,tuple) else c[0],ferme=True)
    if np.ndim(c)==2:g.anneaux.append((a,g.n,np.asarray(c),n+1))
def branche(g,p,d,L,r,k=6,cour=.18,grav=0,tors=1):
    P=[p];D=[d];R=[r]
    for i in range(k):d=nrm(d+g.r.normal(0,cour*tors,3)+np.array([0,grav,0]));p=p+d*L/k;P.append(p);D.append(d);R.append(r*(1-.62*(i+1)/k))
    return P,D,R
def carte(g,p,d,t,s,c,centre,plat=0,l=1.,pli=.25,mou=1.):
    # rameau : deux moities pliees, normales tournees vers l'exterieur de la couronne
    d=nrm(np.asarray(d));o=nrm(p-centre+np.array([0,.25,0]));x=np.cross(d,o);x=nrm(x) if np.linalg.norm(x)>.05 else nrm(np.cross(d,[1,.1,0]));x=nrm(rot(x,d,g.r.normal(0,.55)*(1-plat)));z=np.cross(x,d);s*=g.r.uniform(.8,1.2);w=s*.5*l;u0,v0=(t%4)/4,(t//4)/2;e=.004
    V=[p-x*w-z*pli*w,p,p+x*w-z*pli*w,p-x*w+d*s-z*pli*w,p+d*s+z*0,p+x*w+d*s-z*pli*w];U=[(u0+e,v0+.5-e),(u0+.125,v0+.5-e),(u0+.25-e,v0+.5-e),(u0+e,v0+e),(u0+.125,v0+e),(u0+.25-e,v0+e)];N=[nrm(o*.75+nrm(v-centre)*.6+np.array([0,.2,0])) for v in V];c=g.var(c,.16);g.met(V,N,U,32+t,c,[(0,1,4),(0,4,3),(1,2,5),(1,5,4)]);g.vent.append((g.n-6,g.n,mou))
def ramure(g,p,d,L,r,niv,m,ce,feu,ouv=.75,ec=None,k=6,grav=.02,cour=.14):
    P,D,R=branche(g,p,d,L,r,k=k if g.q==0 else 3,cour=cour,grav=grav)
    if g.q<2 and (niv>0 or g.q==0):tube(g,P,R,m,ce,(9 if niv>2 else 6 if niv>1 else 5) if g.q==0 else 5)
    if niv==0:feu(P,D);return
    n=ec[niv] if ec else 3;a0=g.r.random()*TAU
    for i in range(n):
        t=.45+.55*(i+1)/n if niv<3 else .62+.38*(i+1)/n;q=t*(len(P)-1);j=min(len(P)-2,int(q));u=q-j;p0=P[j]*(1-u)+P[j+1]*u;d0=D[j+1];ax=nrm(np.cross(d0,[math.cos(a0+i*2.4),.1,math.sin(a0+i*2.4)]));ramure(g,p0,nrm(rot(d0,ax,ouv*g.r.uniform(.7,1.2)*(1 if i<n-1 or niv<2 else .3))),L*g.r.uniform(.62,.80),R[j]*.66,niv-1,m,ce,feu,ouv,ec,k,grav,cour)
def feuillu(g,t,h,ce,cf,m=13,ouv=.72,taille=1.15,larg=1.,tr=.30,ec=None):
    c=np.array([0,h*.66,0]);F=[]
    def feu(P,D):
        for j in((1,3,5) if g.q==0 else (1,3)):
            if j<len(P):F.append((P[j],D[j]))
        F.append((P[-1],D[-1]))
    ramure(g,np.array([0,-.3,0.]),nrm(np.array([.06,1,.04])),h*tr,h*.026+.05,4,m,ce,feu,ouv,ec or {4:4,3:3,2:3,1:2},cour=.13)
    k=len(F) if g.q==0 else int(len(F)*.55) if g.q==1 else 40;f=(len(F)/k)**.5*.92 if g.q else 1
    for i in g.r.permutation(len(F))[:k]:p,d=F[i];d=nrm(d+g.r.normal(0,.35,3)+np.array([0,-.15,0]));carte(g,p-d*.25*taille,d,t,taille*f,cf,c,l=larg)
def erable(g):feuillu(g,1,7.2,(.27,.22,.18),(.95,.55,.45),ouv=.80,taille=1.25,tr=.26)
def vert(g):feuillu(g,0,7.6,(.26,.21,.17),(.62,.72,.50),ouv=.72,taille=1.3,tr=.28)
def chene(g):feuillu(g,4,9.0,(.24,.20,.16),(.70,.80,.55),m=12,ouv=.66,taille=1.35,tr=.30)
def saule(g):
    c=np.array([0,5.2,0]);F=[];feu=lambda P,D:[F.append((P[j],D[j])) for j in range(1,len(P),2)]+[F.append((P[-1],D[-1]))]
    ramure(g,np.array([0,-.3,0.]),nrm(np.array([.10,1,-.05])),2.4,.26,4,12,(.25,.21,.16),feu,.62,{4:4,3:3,2:3,1:2},grav=-.015)
    k=len(F) if g.q==0 else int(len(F)*.5) if g.q==1 else 40;f=1 if g.q==0 else 1.35
    for i in g.r.permutation(len(F))[:k]:
        p,d=F[i];o=nrm(p*[1,0,1]+g.r.normal(0,.3,3)*[1,0,1]);L=g.r.uniform(1.5,2.6);carte(g,p,nrm(o*.28+np.array([0,-1,0])),7,L*f,(.72,.80,.50),c-[0,1.5,0],l=.55,mou=2.2)
        if g.q==0:carte(g,p,nrm(o*.55+np.array([0,-1,0])+g.r.normal(0,.2,3)),7,L*.8,(.80,.88,.55),c-[0,1.5,0],l=.55,mou=2.2)
def pin(g):
    # pin tourmente : tronc sinueux, plateaux d'aiguilles
    h=8.5;P=[np.array([0,-.3,0.])];d=nrm(np.array([.12,1,.05]));a=g.r.random()*6
    for i in range(12):d=nrm(d*[.9,1,.9]+np.array([math.sin(i*.9+a)*.30,.35,math.cos(i*.7+a)*.24]));P.append(P[-1]+d*h/12)
    R=[.27*(1-.80*i/12) for i in range(13)];R[0]=.36;(g.q<2) and tube(g,P if g.q==0 else P[::2],R if g.q==0 else R[::2],12,(.215,.165,.13),10 if g.q==0 else 6)
    n=17 if g.q==0 else 12
    for i in range(n):
        t=.34+.64*i/(n-1);q=t*12;j=min(11,int(q));p=P[j]*(1-q+j)+P[j+1]*(q-j);an=i*2.4+a;L=2.9*(1-t)**.7*g.r.uniform(.8,1.15)+.55;D=nrm(np.array([math.cos(an),.18+.5*t,math.sin(an)]));B,DB,RB=branche(g,p,D,L,R[j]*.42,k=5 if g.q==0 else 3,cour=.20,grav=.03);(g.q<2) and tube(g,B,RB,12,(.20,.155,.125),5)
        k=int((7+L*6)*(1 if g.q==0 else .5 if g.q==1 else .3))
        for w in range(k):
            u=.30+.75*g.r.random();q=min(u,.999)*(len(B)-1);j2=int(q);b=B[j2]*(1-q+j2)+B[min(j2+1,len(B)-1)]*(q-j2);r=L*.30*g.r.uniform(.1,1);an2=g.r.random()*TAU;o=np.array([math.cos(an2)*r,g.r.uniform(-.04,.16),math.sin(an2)*r]);dd=nrm(o*[1,0,1]*1.2+D*.6+np.array([0,.55,0]));carte(g,b+o*.7,dd,3,g.r.uniform(.75,1.15)*(1 if g.q==0 else 1.4 if g.q==1 else 1.7),(.60,.72,.50),b-[0,.55,0]+D*0,plat=.4,pli=.35,mou=.5)
def bambou(g):
    n=7 if g.q==0 else 5 if g.q==1 else 4
    for i in range(n):
        a=i*2.4+g.r.random();r0=.55*math.sqrt(i/n)*1.6;x,z=math.cos(a)*r0,math.sin(a)*r0;h=g.r.uniform(8.5,13);r=g.r.uniform(.045,.07);k=int(h/.42) if g.q==0 else 5;az=g.r.random()*TAU;co=np.array([.30,.40,.12])*g.r.uniform(.75,1.25);co=co*(1-.5*(i%3==2))+np.array([.42,.36,.12])*.5*(i%3==2);be=g.r.uniform(.06,.16)*h
        f=lambda t:np.array([x+math.cos(az)*be*t**2.4,-.2+h*t*(1-.04*t),z+math.sin(az)*be*t**2.4])
        T=np.linspace(0,1,k+1);P=[];R=[];K_=[]
        for j,t in enumerate(T):
            rr=r*(1-.72*t**1.5)
            if g.q==0 and 0<j<k:P+=[f(t-.006),f(t-.0016),f(t),f(t+.0016),f(t+.010)];R+=[rr*.95,rr*.96,rr*1.13,rr*.97,rr*.95];K_+=[co*1.05+.03,co*1.2+.10,co*.35,co*.5,co*.92]
            else:P.append(f(t));R.append(rr);K_.append(co)
        tube(g,P,R,17,np.array(K_)*(.62+.38*np.clip(np.linspace(0,3,len(K_)),0,1))[:,None],7 if g.q==0 else 4)
        m=int(20*(1 if g.q==0 else .55 if g.q==1 else .4))
        for w in range(m):t=.38+.62*((w+g.r.random())/m)**.85;p=f(t);b=g.r.random()*TAU;d=nrm(np.array([math.cos(b),g.r.uniform(-.1,.5),math.sin(b)]));carte(g,p,d,2,g.r.uniform(1.0,1.6)*(1.12-.35*t)*(1 if g.q==0 else 1.35),(.62,.72,.42),np.array([x,h*.6,z]),mou=1.6,pli=.15)
def buisson(g):
    for i in range(26 if g.q==0 else 12 if g.q==1 else 6):a=i*2.4;t=(i%7)/6;e=.95-.75*t;d=nrm(np.array([math.cos(a)*e,.35+t,math.sin(a)*e]));carte(g,np.array([math.cos(a)*.15*e,.02,math.sin(a)*.15*e]),d,[4,5][i%3==0],g.r.uniform(.75,1.05)*(1 if g.q==0 else 1.2),(.62,.72,.48),np.array([0,-.1,0]),mou=.7)
def fougere(g):
    for i in range(13 if g.q==0 else 8 if g.q==1 else 5):a=i*2.4+g.r.random()*.4;d=nrm(np.array([math.cos(a),.55+.5*(i%3==0),math.sin(a)]));carte(g,np.array([0,.0,0]),d,2 if i%4==0 else 5,g.r.uniform(.5,.75),(.50,.66,.36),np.array([0,-.3,0]),mou=.6,l=.75)
def rocher(g):
    import itertools
    n={0:9,1:5,2:3}[g.q];t=np.linspace(-1,1,n);r=np.random.default_rng(7);k=r.normal(0,1,(9,3));k=nrm(k);w=r.uniform(.62,1.02,9);J,K=np.meshgrid(t,t);W=[]
    for ax,sg in itertools.product((0,1,2),(1,-1)):
        p=[None]*3;p[ax]=np.full((n,n),sg*1.);p[(ax+1)%3]=J*sg;p[(ax+2)%3]=K;p=nrm(np.dstack(p));e=np.min([np.where((p@k[i])>1e-3,w[i]/np.maximum(p@k[i],1e-3),9) for i in range(9)],0);e=np.minimum(e,1.05);e=e+.045*np.sin(p[...,0]*9+p[...,1]*7)*np.sin(p[...,2]*8-p[...,1]*5);P=p*e[...,None]*[.62,.48,.55]+[0,.18,0];U=np.dstack([P[...,(ax+1)%3],P[...,(ax+2)%3]]);g.nappe(P,U*1.,3,(.27,.27,.25),inv=False)
MOD=dict(vert=vert,erable=erable,bambou=bambou,saule=saule,pin=pin,chene=chene,buisson=buisson,fougere=fougere,rocher=rocher)
def fait(a):
    n,q=a;g=G(q,sum(map(ord,n)));g.vent=[];g.anneaux=[];MOD[n](g);P,N,U,M,C,I=g.arrays()
    for a,b,c,w in g.anneaux:C=np.array(C);C[a:b]=np.repeat(c,w,0)[:b-a]
    v=np.zeros(len(P))
    for a,b,m in g.vent:v[a:b]=[.25*m,.15*m,.25*m,m,m,m]
    b=M<32;h=max(1,P[:,1].max());v[b]=0;t=P[I];cr=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);f=((cr*N[I].sum(1)).sum(1)<0)&(M[I[:,0]]<32);I[f]=I[f][:,[0,2,1]]
    if n=='rocher':ao=occlusion(P,N,I,32,R=1.5)
    else: # ombre interieure de la couronne
        Q=P[M>=32];c=Q.mean(0);e=Q.std(0)*1.9;r=np.linalg.norm((P-c)/e,axis=1);ao=np.clip(.30+.62*r+.12*(P[:,1]-c[1])/e[1],.22,1);ao=np.where(M<32,np.clip(ao+.15,.35,.9),ao)
    return P,N,U,M,C,ao,v,I
if __name__=='__main__':
    from concurrent.futures import ProcessPoolExecutor
    O=sys.argv[1];L=[(n,q) for n in MOD for q in(0,1,2)];buf=bytearray();H={}
    def met(a):
        global buf
        while len(buf)%4:buf+=b'\0'
        o=len(buf);buf+=a.tobytes();return o
    with ProcessPoolExecutor(4) as p:R=list(p.map(fait,L))
    for (n,q),(P,N,U,M,C,ao,v,I) in zip(L,R):
        e=H.setdefault(n,dict(l=[],K=[]));s=float(np.abs(P).max());nn=len(P);U=np.where(M[:,None]>=32,U*8000,np.clip(U*200,-32000,32000));e['l'].append(dict(n=nn,ni=len(I)*3,s=s,p=met(np.c_[np.round(P/s*32767),M].astype(np.int16)),no=met(np.c_[np.round(N*127),np.round(ao*127)].astype(np.int8)),u=met(np.round(U).astype(np.int16)),c=met(np.c_[np.clip(np.sqrt(np.clip(C,0,1))*255,0,255),np.clip(v*100,0,255)].astype(np.uint8)),i=met(I.astype(np.uint16 if nn<65536 else np.uint32).ravel()),i4=int(nn>=65536)))
        if q==0:e['min']=np.round(P.min(0),2).tolist();e['max']=np.round(P.max(0),2).tolist()
    j=json.dumps(H,separators=(',',':')).encode();j+=b' '*(-len(j)%4);open(O+'/arbres.bin','wb').write(gzip.compress(struct.pack('<I',len(j))+j+buf,9))
    for n,e in H.items():print(n,[l['ni']//3 for l in e['l']],e['min'],e['max'])
    print(len(buf)//1024,'Ko',os.path.getsize(O+'/arbres.bin')//1024)
