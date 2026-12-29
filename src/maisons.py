# Les batiments de la vallee. Facade vers +z, sol a y=0. Chaque modele existe en trois finesses ; K = volumes pleins pour les collisions
import numpy as np,math,json,struct,sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)));from batir import *
BOIS=(.23,.145,.085);SOMBRE=(.115,.070,.045);ROUGE=(.34,.060,.035);ENDUIT=(.60,.53,.42);BLANC=(.68,.64,.56);PIERRE=(.27,.26,.24)
def K(g,x0,x1,z0,z1,y0,y1,**o):g.K.append(dict(p=[[x0,z0],[x1,z0],[x1,z1],[x0,z1]],y0=y0,y1=y1,**o))
def socle(g,w,d,h,sol='bois',marches=1.6,prof=.9,zm=None,dalle=True):
    a,b=w/2,d/2;e=.32
    for P,Q in(((a,b),(-a,b)),((-a,b),(-a,-b)),((-a,-b),(a,-b)),((a,-b),(a,b))):g.murpierre(P,Q,-prof,h-.10,e,.23,.44,PIERRE)
    # margelle de grandes dalles
    for P,Q,n in(((-a,b),(a,b),(0,1)),((-a,-b),(a,-b),(0,-1)),((-a,-b),(-a,b),(-1,0)),((a,-b),(a,b),(1,0))):
        L=math.dist(P,Q);k=max(1,round(L/1.25)) if g.q<2 else 1
        for i in range(k):
            t0,t1=i/k,(i+1)/k;m=[P[j]+(Q[j]-P[j])*(t0+t1)/2 for j in(0,1)];l=L/k-.012
            if g.q<2:g.pierre(m[0]-n[0]*.12,h-.05,m[1]-n[1]*.12,l if n[0]==0 else .62,.115,.62 if n[0]==0 else l,0,(.33,.32,.30),k=.14,cab=.035)
            else:g.poutre((P[0]-n[0]*.12,h-.05,P[1]-n[1]*.12),(Q[0]-n[0]*.12,h-.05,Q[1]-n[1]*.12),.62,.115,(.33,.32,.30),10)
    if sol=='bois':g.planches((-a+.35,h-.03,-b+.35),(1,0,0),(0,0,1),(0,1,0),w-.7,d-.7,.21,.03,(.26,.17,.10))
    elif sol=='dalle':g.met([(-a+.3,h,-b+.3),(a-.3,h,-b+.3),(a-.3,h,b-.3),(-a+.3,h,b-.3)],[(0,1,0)]*4,[(-a,-b),(a,-b),(a,b),(-a,b)],5,(.30,.28,.25),[(0,2,1),(0,3,2)])
    K(g,-a,a,-b,b,-1.5,h)
    if marches:
        n=max(1,math.ceil(h/.19)-1);zm=b if zm is None else zm
        for i in range(n):
            y=h-(i+1)*h/(n+1);z=zm+.16+.32*i+.16
            for k in range(2 if marches>1.2 and g.q<2 else 1):
                q=2 if marches>1.2 and g.q<2 else 1;g.pierre((k-(q-1)/2)*marches/q,y/2-.1,z,marches/q-.01,y+.2,.36,0,(.33,.32,.30),k=.12,cab=.03) if g.q<2 else g.poutre((-marches/2,y/2,z),(marches/2,y/2,z),.36,y,(.33,.32,.30),10,bi=0)
            K(g,-marches/2,marches/2,zm,z+.18,-1,y)
def baie(g,a,b,y0,y1,t,ct=BOIS,ce=ENDUIT,appui=.95,s=1):
    # une travee entre deux poteaux. a->b dans le sens ou le mur regarde dehors
    a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);d=(b-a)/L;f=lambda u:tuple(a+d*u)
    n=np.array([d[1],-d[0]])
    if t=='m':g.enduit(a-n*.05,b-n*.05,y0,y1,ce)
    elif t=='mb': # enduit et bas de planches
        g.enduit(a-n*.05,b-n*.05,y0+appui,y1,ce);g.planches((a[0]-n[0]*.05,y0,a[1]-n[1]*.05),(d[0],0,d[1]),(0,1,0),(n[0],0,n[1]),L,appui,.17,.03,ct);p=a;q=b;g.poutre((p[0],y0+appui,p[1]),(q[0],y0+appui,q[1]),.10,.09,ct,bouts=False)
    elif t in('f','fr'):
        g.enduit(a-n*.05,b-n*.05,y0,y0+appui,ce) if t=='f' else g.murpierre(f(0)-n*.12,f(L)-n*.12,y0,y0+appui,.24,.2,.34,PIERRE)
        e=min(.35,L*.14)
        if L>1.6:g.enduit(f(0)-n*.05,f(e)-n*.05,y0+appui,y1,ce);g.enduit(f(L-e)-n*.05,f(L)-n*.05,y0+appui,y1,ce)
        else:e=0
        A,B=f(e),f(L-e);g.poutre((A[0]+n[0]*.02,y0+appui+.03,A[1]+n[1]*.02),(B[0]+n[0]*.02,y0+appui+.03,B[1]+n[1]*.02),.16,.07,ct)
        m=y1-.28 if y1-y0>2.4 else y1;k=2 if L-2*e>1.1 else 1
        for i in range(k):g.treillis(f(e+(L-2*e)*i/k),f(e+(L-2*e)*(i+1)/k),y0+appui+.07,m,ct,motif=s)
        if m<y1:g.enduit(f(e)-n*.05,f(L-e)-n*.05,m,y1,ce)
    elif t=='p': # porte de planches a deux vantaux
        w=min(1.7,L*.86);u=(L-w)/2;h=min(2.15,y1-y0-.1);g.enduit(f(0)-n*.05,f(u)-n*.05,y0,y1,ce);g.enduit(f(L-u)-n*.05,f(L)-n*.05,y0,y1,ce);g.enduit(f(u)-n*.05,f(L-u)-n*.05,y0+h+.12,y1,ce)
        for x in(u,L-u):p=f(x);g.poutre((p[0],y0,p[1]),(p[0],y0+h+.1,p[1]),.13,.16,ct,haut=(n[0],0,n[1]))
        A,B=f(u-.12),f(L-u+.12);g.poutre((A[0]+n[0]*.02,y0+h+.08,A[1]+n[1]*.02),(B[0]+n[0]*.02,y0+h+.08,B[1]+n[1]*.02),.18,.14,ct);g.poutre((A[0],y0+.05,A[1]),(B[0],y0+.05,B[1]),.16,.10,ct)
        for i in(0,1):
            o=f(u+.06+i*(w/2-.05));o=(o[0]-n[0]*.05,y0+.10,o[1]-n[1]*.05);g.planches(o,(d[0],0,d[1]),(0,1,0),(n[0],0,n[1]),w/2-.07,h-.10,.15,.035,np.array(ct)*.85)
            if g.q<2:
                for yy in(.45,1.0,1.65):p=np.array(o)+[n[0]*.045,yy,n[1]*.045];g.poutre(p,p+np.array([d[0],0,d[1]])*(w/2-.08),.05,.02,(.05,.045,.04),17,haut=(n[0],0,n[1]))
                q=f(L/2+(-.09 if i==0 else .09));c0=np.array([q[0]+n[0]*.03,y0+1.05,q[1]+n[1]*.03]);t_=np.linspace(0,TAU,9);r=[c0+np.array([d[0]*math.cos(x)*.05,math.sin(x)*.05-.04,d[1]*math.cos(x)*.05]) for x in t_];[g.rondin(r[z],r[z+1],.007,.007,(.20,.14,.06),17,n=5,bouts=False) for z in range(8)]
    elif t=='t': # grandes portes a treillis, bas plein
        k=max(2,round(L/.85))
        for i in range(k):
            A,B=f(L*i/k+.01),f(L*(i+1)/k-.01);g.planches((A[0]-n[0]*.02,y0+.06,A[1]-n[1]*.02),(d[0],0,d[1]),(0,1,0),(n[0],0,n[1]),L/k-.02,.72,.40,.03,ct);g.treillis(A,B,y0+.80,y1-.04,ct,motif=s,pas=.13);p,q=A,B;g.poutre((p[0],y0+.79,p[1]),(q[0],y0+.79,q[1]),.06,.05,ct,haut=(n[0],0,n[1]));g.poutre((p[0],y0+.03,p[1]),(q[0],y0+.03,q[1]),.08,.07,ct,haut=(n[0],0,n[1]))
def poteau(g,x,z,y0,y1,r=.12,c=BOIS,de=True,rond_=True):
    if de and g.q<2:g.rondin((x,y0-.02,z),(x,y0+.13,z),r*1.75,r*1.45,(.33,.32,.30),10,n=12,galbe=.02)
    if rond_:g.rondin((x,y0+(.12 if de else 0),z),(x,y1,z),r,r*.94,c,6,n=12,seg=2 if g.q==0 else 1,galbe=.004,bouts=False)
    else:g.poutre((x,y0,z),(x,y1,z),r*2,r*2,c,haut=(0,0,1))
def ossature(g,X,Z,y0,y1,cotes,c=BOIS,ce=ENDUIT,r=.12,appui=.95,s=1,poteaux=True):
    # X,Z : files de poteaux ; cotes : dict avant/arriere/gauche/droite -> chaine de travees
    x0,x1,z0,z1=X[0],X[-1],Z[0],Z[-1];h=y1-.24
    def ligne(L,t):
        for i,q in enumerate(t):
            A,B=L[i],L[i+1];d=np.array(B)-A;d=d/np.linalg.norm(d)*r*.8
            if q!='o':baie(g,np.array(A)+d,np.array(B)-d,y0,h-.09,q,c,ce,appui,s)
    ligne([(x,z1) for x in X[::-1]],cotes['av'][::-1]);ligne([(x,z0) for x in X],cotes['ar']);ligne([(x0,z) for z in Z[::-1]],cotes['g'][::-1]);ligne([(x1,z) for z in Z],cotes['d'])
    P={(x,z) for x in X for z in(z0,z1)}|{(x,z) for z in Z for x in(x0,x1)}
    if poteaux:
        for x,z in sorted(P):poteau(g,x,z,y0,y1,r,c)
    for z in(z0,z1):g.poutre((x0-.35,h,z),(x1+.35,h,z),.17,.24,c,tors=.01);g.poutre((x0-.25,y1-.03,z),(x1+.25,y1-.03,z),.20,.12,c) 
    for x in X:g.poutre((x,h+.05,z0-.4),(x,h+.05,z1+.4),.16,.26,c,tors=.01)
    if g.q==0:
        for x in X: # corbeaux sculptes sous l'avancee
            for z,sg in((z1,1),(z0,-1)):g.poutre((x,h-.34,z+sg*.10),(x,h-.10,z+sg*.52),.09,.12,c,haut=(0,0,1));g.poutre((x-.32,h-.16,z),(x+.32,h-.16,z),.11,.10,c)
def pignon(g,x,z0,z1,y0,y1,sg,c=BOIS,ce=ENDUIT,cr=.42,av=.8):
    # triangle du pignon : enduit, poincon, entrait, planche de rive courbe
    zm=(z0+z1)/2;T=(z1-z0)/2;n=9 if g.q==0 else 5;z=np.linspace(z0,z1,n);q=1-np.abs(z-zm)/T;yt=y0+(y1-y0)*((1-cr)*q+cr*q*q)-.12;yt=np.maximum(yt,y0+.02);A=np.stack([np.full(n,x),np.full(n,y0),z],-1);B=np.stack([np.full(n,x),yt,z],-1);mid=(A+B)/2+[sg*.015,0,0];g.nappe(np.stack([A,mid,B]),np.stack([np.c_[z,A[:,1]],np.c_[z,mid[:,1]],np.c_[z,yt]]),8,np.array(ce)*.95,inv=sg>0)
    g.poutre((x+sg*.05,y0,zm),(x+sg*.05,y1-.2,zm),.16,.10,c,haut=(1,0,0))
    if g.q<2:
        for s in(-1,1):g.poutre((x+sg*.05,y0+.05,zm+s*T*.55),(x+sg*.05,y0+(y1-y0)*.52,zm+s*.10),.11,.08,c,haut=(1,0,0));g.poutre((x+sg*.05,y0+(y1-y0)*.42,zm),(x+sg*.05,y0+(y1-y0)*.42,zm+s*T*.50),.11,.09,c,haut=(1,0,0))
def deuxpans(g,L,D,y,H,z=0,c=(.115,.12,.125),ch=SOMBRE,lev=.30,chaume=False,mousse=.35,fait_=True,cr=.42):
    # toit a deux versants, longueur L sur x, profondeur D sur z (debords compris)
    a,T=L/2,D/2
    if chaume:g.chaume((-a,z+T),(a,z+T),y,T,H,c=c);g.chaume((a,z-T),(-a,z-T),y,T,H,c=c)
    else:g.tuiles((-a,z+T),(a,z+T),y,T,H,lev=lev,c=c,ch=ch,mousse=mousse);g.tuiles((a,z-T),(-a,z-T),y,T,H,lev=lev,c=c,ch=ch,mousse=mousse)
    if chaume:
        n=9;x=np.linspace(-a-.05,a+.05,n)
        if g.q<2:
            P=np.stack([x,y+H+.34+.05*np.abs(x/a)**3,np.full(n,z)],-1);an=np.linspace(-.35,math.pi+.35,8);Q=P[:,None]+np.stack([0*an,np.sin(an)*.20,np.cos(an)*.42],-1)[None];g.nappe(Q,np.dstack([np.broadcast_to(an*.4,(n,8)),np.broadcast_to(x[:,None],(n,8))]),11,np.array(c)*.8,inv=True)
            for s in(-1,1):g.rondin((-a+.1,y+H+.30,z+s*.42),(a-.1,y+H+.32,z+s*.42),.035,.03,(.40,.33,.16),14,n=7,seg=3)
            for i in range(int(L/.75)+1):
                u=-a+.25+i*.75
                if u<a-.1:g.rondin((u-.12,y+H-.05,z+.78),(u+.06,y+H+.66,z-.10),.028,.024,(.33,.26,.14),14,n=6);g.rondin((u+.12,y+H-.05,z-.78),(u-.06,y+H+.66,z+.10),.028,.024,(.33,.26,.14),14,n=6)
    else:
        n=9 if g.q==0 else 5;x=np.linspace(-a-.02,a+.02,n);g.faite(np.stack([x,y+H+.05+lev*.55*np.abs(x/a)**4,np.full(n,z)],-1))
        if g.q==0: # rives : tuiles et planche courbe
            for sx in(-1,1):
                for sz in(-1,1):
                    q=np.linspace(0,1,8);zz=z+sz*T*(1-q);yy=y+H*((1-cr)*q+cr*q*q)+lev*(1-q)**2;P=np.stack([np.full(8,sx*(a-.02)),yy+.06,zz],-1);g.faite(P,h=.13,l=.13,corne=0)
                    for i in range(7):A,B=P[i]-v3(0,.17,0),P[i+1]-v3(0,.17,0);g.poutre(A,B,.05,.26,ch,haut=(0,1,0),bouts=i==0)
    for sz in(1,-1):g.K.append(dict(toit=1,p=[[-a,z],[a,z],[a,z+sz*T],[-a,z+sz*T]],y=y,H=H,cr=.18 if chaume else cr,z=z,T=T,ep=.36 if chaume else .10,y0=y-.1,y1=y+H+.45))
def jupe(g,x0,x1,z0,z1,y,T,H,lev=.55,c=(.115,.12,.125),ch=SOMBRE):
    # toit de ceinture a quatre versants ; coins releves
    for A,B in(((x0,z1),(x1,z1)),((x1,z1),(x1,z0)),((x1,z0),(x0,z0)),((x0,z0),(x0,z1))):
        g.tuiles(A,B,y,T,H,ar=1,lev=lev,c=c,ch=ch,mousse=.25)
        if g.q<2:f,L,lim,d,n=g.pan(A,B,y,T,H,1,lev);g.arete(f,L,T,1,(.10,.105,.11))
    for A,B,C,D in(((x0,z1),(x1,z1),(x1-T,z1-T),(x0+T,z1-T)),((x1,z1),(x1,z0),(x1-T,z0+T),(x1-T,z1-T)),((x1,z0),(x0,z0),(x0+T,z0+T),(x1-T,z0+T)),((x0,z0),(x0,z1),(x0+T,z1-T),(x0+T,z0+T))):
        n=np.array([B[1]-A[1],-(B[0]-A[0])],float);n/=np.linalg.norm(n);g.K.append(dict(toit=2,p=[list(A),list(B),list(C),list(D)],y=y,H=H,cr=.42,o=list(A),n=n.tolist(),T=T,ep=.10,y0=y-.1,y1=y+H+.5))
# ---------- modeles
def maison(g):
    w,d=10,7;h=.52;socle(g,w,d,h,marches=1.9);X=[-4.4,-1.55,1.55,4.4];Z=[-2.9,-.4,1.75];y1=3.35;ossature(g,X,Z,h,y1,dict(av=['f','t','f'],ar=['m','f','m'],g=['m','mb'],d=['mb','m']),s=1);K(g,-4.5,4.5,-3,1.85,0,y1)
    for x in X:poteau(g,x,3.0,h,y1-.35,.10);g.poutre((x,y1-.45,1.75),(x,y1-.45,3.1),.12,.18,BOIS);K(g,x-.12,x+.12,2.88,3.12,h,y1)
    g.poutre((-4.8,y1-.42,3.0),(4.8,y1-.42,3.0),.15,.22,BOIS)
    if g.q<2: # garde-corps de la galerie
        for A,B in((-4.4,-1.55),(1.55,4.4)):
            for yy,e in((h+.72,.07),(h+.18,.05)):g.poutre((A,yy,3.0),(B,yy,3.0),e,e,BOIS)
            for i in range(1,int((B-A)/.22)):x=A+i*.22;g.poutre((x,h+.18,3.0),(x,h+.70,3.0),.028,.028,BOIS,bi=0,bouts=False)
        for x in(-3,3):g.lanterne(x,y1-1.0,3.0)
        g.jarre(-5.4,0,2.6,.75,.32);g.jarre(-5.9,0,1.9,.55,.25);g.buches(5.55,0,-.6,2.6,1.15,.5,math.pi/2)
    for x,s in((-4.4,-1),(4.4,1)):pignon(g,x+s*.05,-2.9-.9,2.9+.9,y1,y1+2.35,s)
    deuxpans(g,10.7,8.9,y1-.12,2.55,z=.05)
    if g.q<2: # cheminee de pierre
        for i in range(6 if g.q==0 else 3):k=6 if g.q==0 else 3;g.pierre(-2.7,y1+1.0+i*1.6/k+.1,-1.9,.62,1.66/k,.62,0,(.25,.23,.21),dessous=False)
def ferme(g):
    w,d=9,6.5;h=.38;socle(g,w,d,h,marches=1.5);X=[-3.9,-1.2,1.2,3.9];Z=[-2.6,0,2.0];y1=2.85;T=(.42,.31,.19);ossature(g,X,Z,h,y1,dict(av=['fr','p','fr'],ar=['m','m','m'],g=['m','f'],d=['m','mb']),c=(.19,.125,.075),ce=T,r=.10,s=0);K(g,-4,4,-2.7,2.1,0,y1)
    for x in(-3.9,-1.2,1.2,3.9):poteau(g,x,2.95,h,y1-.25,.08,(.19,.125,.075));K(g,x-.1,x+.1,2.85,3.05,h,y1)
    g.poutre((-4.3,y1-.30,2.95),(4.3,y1-.30,2.95),.12,.16,(.19,.125,.075))
    for x,s in((-3.9,-1),(3.9,1)):pignon(g,x+s*.05,-2.6-.75,2.6+.75,y1,y1+2.2,s,(.19,.125,.075),T,cr=.18)
    deuxpans(g,9.6,8.5,y1-.10,2.45,z=0,c=(.40,.30,.17),chaume=True)
    if g.q<2:
        g.buches(-4.95,0,-.4,2.4,1.2,.5,math.pi/2);g.jarre(3.3,h,2.45,.6,.24);g.jarre(4.95,0,2.7,.8,.34)
        for x in(-2.9,-2.6,-2.3,2.4,2.75): # epis et piments qui sechent sous l'avancee
            c=(.62,.40,.07) if x<0 else (.48,.045,.02);g.rondin((x,y1-.35,2.95),(x,y1-.55,2.95),.005,.005,(.2,.15,.08),n=5,bouts=False)
            for k in range(9 if g.q==0 else 4):a=k*2.4;g.rondin((x+math.cos(a)*.03,y1-.50-k*.05,2.95+math.sin(a)*.03),(x+math.cos(a)*.10,y1-.68-k*.05,2.95+math.sin(a)*.10),.024,.012,c,17,n=6)
def grange(g):
    c=(.20,.14,.09);X=[-3.4,0,3.4];Z=[-2.6,2.6];y1=3.0
    for x in X:
        for z in Z:poteau(g,x,z,0,y1,.12,c);K(g,x-.15,x+.15,z-.15,z+.15,0,y1)
    for A,B in(((-3.4,-2.6),(3.4,-2.6)),((-3.4,2.6),(-3.4,-2.6))):
        L=math.dist(A,B);d=((B[0]-A[0])/L,0,(B[1]-A[1])/L);n=(d[2],0,-d[0]);g.planches((A[0],.12,A[1]),d,(0,1,0),n,L,2.45,.24,.035,(.24,.18,.12),jeu=.018,rel=.010)
    K(g,-3.4,3.4,-2.75,-2.5,0,y1);K(g,-3.55,-3.3,-2.6,2.6,0,y1)
    for z in Z:g.poutre((-3.8,y1-.1,z),(3.8,y1-.1,z),.15,.22,c)
    for x in X:g.poutre((x,y1-.02,-3),(x,y1-.02,3),.15,.20,c);g.poutre((x,y1,0),(x,y1+1.7,0),.14,.14,c,haut=(1,0,0))
    if g.q<2:
        for x in X:
            for z in Z:g.poutre((x,y1-.75,z),(x,y1-.1,z-np.sign(z)*.7),.08,.10,c,haut=(1,0,0))
        g.buches(-1.9,0,-2.1,2.6,1.5,.55);g.jarre(-2.8,0,-.9,.8,.34);g.jarre(-2.7,0,0,.6,.27)
        for i in range(5):g.rondin((1.2+i*.25,0,-2.3),(1.4+i*.28,2.3,-2.45),.03,.025,(.42,.33,.15),14,n=6)
    deuxpans(g,8.4,7.2,y1-.02,1.9,c=(.36,.27,.15),chaume=True)
def fruit(g,x,y,z,r,c,plat=.9):
    # un fruit rond, creuse en haut, jamais deux fois la meme taille ni la meme teinte
    n=9 if g.q==0 else 6;t=np.linspace(.14,math.pi-.14,6 if g.q==0 else 4);a=np.linspace(0,TAU,n+1)+g.r.random()*6;r=r*g.r.uniform(.86,1.10);c=g.var(c,.26);d=g.r.uniform(-.22,.22,2);R=np.sin(t)[:,None]*r;h=np.cos(t)[:,None]*r*plat;h[0]-=r*.05
    X=np.cos(a)*R;Z=np.sin(a)*R;Y=h+X*d[0]+Z*d[1];g.nappe(np.stack([x+X,y+Y,z+Z],-1),np.dstack([a*r*np.ones_like(X),Y]),17,c,ferme=True,inv=False)
    if g.q==0:g.rondin((x,y+r*.6,z),(x+d[0]*r,y+r*1.04,z+d[1]*r),r*.13,r*.05,(.15,.17,.06),13,n=5)
def echoppe(g):
    c=(.22,.14,.08);X=[-1.7,1.7];Z=[-1.2,1.2]
    for x in X:
        for z in Z:poteau(g,x,z,0,2.35,.065,c,de=False);K(g,x-.08,x+.08,z-.08,z+.08,0,2.3)
    g.poutre((-1.9,2.3,1.2),(1.9,2.3,1.2),.09,.12,c);g.poutre((-1.9,2.45,-1.2),(1.9,2.45,-1.2),.09,.12,c);g.planches((-1.7,.15,-1.22),(1,0,0),(0,1,0),(0,0,-1),3.4,1.9,.2,.025,(.25,.18,.12))
    g.planches((-1.75,.86,.45),(1,0,0),(0,0,1),(0,1,0),3.5,.95,.3,.04,(.30,.21,.13));K(g,-1.75,1.75,.45,1.4,0,.9)
    for x in(-1.65,0,1.65):g.poutre((x,0,1.32),(x,.86,1.32),.07,.07,c,haut=(0,0,1))
    g.planches((-1.7,.05,1.36),(1,0,0),(0,1,0),(0,0,1),3.4,.78,.17,.02,(.27,.19,.12))
    # toile tendue qui pend
    n=41 if g.q==0 else 11;u=np.linspace(-2.05,2.05,n);t=np.linspace(0,1,7 if g.q==0 else 3);U,V=np.meshgrid(u,t);y=2.62-.55*V-.10*np.sin(V*math.pi)*(1+.4*np.cos(U*4))-.04*np.cos(U*3.1)*V;z=-1.35+3.2*V;ray=np.where((np.floor((U+9)/.41)%2)[...,None]>0,np.array([.50,.07,.04]),np.array([.62,.55,.42]));P=np.stack([U,y,z],-1)
    g.nappe(P,np.dstack([U,V*3]),18,ray,inv=True);g.nappe(P-[0,.01,0],np.dstack([U,V*3]),18,ray*.5,inv=False)
    if g.q<2:
        R=g.r
        for i in range(5): # paniers garnis
            x=-1.35+i*.68;g.rondin((x,.90,.95),(x,1.02,.95),.19,.25,(.42,.30,.15),14,n=12);co=[(.55,.10,.03),(.50,.36,.05),(.16,.28,.05),(.55,.24,.04),(.36,.05,.10)][i]
            for k in range(16 if g.q==0 else 6):a=k*2.4;r=.20*math.sqrt(k/16);fruit(g,x+math.cos(a)*r,1.055+.06*(1-r/.2),.95+math.sin(a)*r,.052,co)
        g.lanterne(-1.4,1.95,1.25,.12,.26);g.lanterne(1.4,1.95,1.25,.12,.26);g.jarre(-2.2,0,.6,.7,.28)
def duan(g):
    # corps principal, aile d'atelier ouverte, cour de pierres taillees
    w,d=9.2,7;g.pousse(-1.7,0,-.6);h=.55;socle(g,w,d,h,marches=1.9);X=[-4.0,-1.4,1.4,4.0];Z=[-2.9,-.4,1.75];y1=3.35;ossature(g,X,Z,h,y1,dict(av=['f','t','f'],ar=['m','f','m'],g=['f','mb'],d=['m','m']),ce=BLANC,s=2);k0=len(g.K);K(g,-4.1,4.1,-3,1.85,0,y1)
    for x in X:poteau(g,x,3.0,h,y1-.35,.10);g.poutre((x,y1-.45,1.75),(x,y1-.45,3.1),.12,.18,BOIS);K(g,x-.12,x+.12,2.88,3.12,h,y1)
    g.poutre((-4.4,y1-.42,3.0),(4.4,y1-.42,3.0),.15,.22,BOIS)
    if g.q<2:
        for A,B in((-4.0,-1.4),(1.4,4.0)):
            for yy,e in((h+.72,.07),(h+.18,.05)):g.poutre((A,yy,3.0),(B,yy,3.0),e,e,BOIS)
            for i in range(1,int((B-A)/.22)):x=A+i*.22;g.poutre((x,h+.18,3.0),(x,h+.70,3.0),.028,.028,BOIS,bi=0,bouts=False)
        g.lanterne(-2.7,y1-1.0,3.0);g.lanterne(2.7,y1-1.0,3.0)
        g.pierre(0,y1-.72,1.90,.16,.22,.05,0,(.10,.34,.20),m=17,cab=.05) # l'eclat de jade au-dessus de la porte
    for x,s in((-4.0,-1),(4.0,1)):pignon(g,x+s*.05,-3.8,3.8,y1,y1+2.35,s,ce=BLANC)
    deuxpans(g,9.9,8.9,y1-.12,2.55,z=.05);g.tire();n1=len(g.K)
    for k in g.K:decale(k,-1.7,-.6)
    c=(.20,.14,.09);x0,x1,z0,z1=3.4,7.0,-3.4,1.6
    for x in(x1,):
        for z in(z0,-.9,z1):poteau(g,x,z,0,2.7,.11,c);K(g,x-.13,x+.13,z-.13,z+.13,0,2.7)
    g.poutre((x1,2.6,z0-.3),(x1,2.6,z1+.4),.14,.2,c)
    for z in(z0,-.9,z1):g.poutre((x0-.9,3.35,z),(x1+.3,2.72,z),.12,.16,c)
    g.tuiles((x1+.5,z1+.5),(x1+.5,z0-.5),2.70,x1+.5-x0+.5,1.05,lev=.12,ch=c);K(g,x0,x1+.4,z0-.3,z1+.4,2.7,3.0)
    if g.q<2:
        for x,z,a,s in((5.2,-2.4,.2,1.),(6.1,-1.6,-.3,.8),(4.6,.9,.1,.7)): # steles en cours
            g.pierre(x,.12,z,.9*s,.26,.5*s,a,(.30,.30,.29),cab=.05);g.pierre(x,.25+.62*s,z,.62*s,1.24*s,.20*s,a,(.34,.35,.34),cab=.02,k=.08);K(g,x-.4*s,x+.4*s,z-.25*s,z+.25*s,0,1.4*s)
        for i in range(26):g.pierre(5.2+g.r.normal(0,.9),.03,-1.2+g.r.normal(0,1.0),g.r.uniform(.05,.16),.07,g.r.uniform(.05,.14),g.r.random()*6,(.34,.34,.33),cab=.2)
        g.poutre((5.9,.75,.2),(4.5,.75,.2),.45,.08,c);[g.poutre((x,0,z),(x,.72,z),.08,.08,c,haut=(0,0,1)) for x in(4.6,5.8) for z in(.05,.35)]
        g.jarre(-6.5,0,2.2,.85,.36);g.jarre(-6.4,0,1.4,.6,.27);g.buches(-6.65,0,-1.4,2.6,1.2,.5,math.pi/2)
def decale(k,x,z):
    k['p']=[[a+x,b+z] for a,b in k['p']]
    if 'z' in k:k['z']+=z
    if 'o' in k:k['o']=[k['o'][0]+x,k['o'][1]+z]
def salleouverte(g,w,d,h,y1,X,Z,cotes,c=ROUGE,ce=BLANC,s=2,marches=4.5,T=2.6,H1=1.55,H2=3.5,y2=None,cotesK=True,enc=1.5,cr=(.105,.11,.115)):
    socle(g,w,d,h,marches=marches);ossature(g,X,Z,h,y1,cotes,c=c,ce=ce,r=.17,s=s)
    for z in Z[1:-1]:
        for x in X[1:-1]:
            if (x,z) not in getattr(g,'vide',()):poteau(g,x,z,h,y1+1.6,.19,c);K(g,x-.2,x+.2,z-.2,z+.2,h,y1+1.6)
    x0,x1,z0,z1=X[0],X[-1],Z[0],Z[-1];N={'av':([(x,z1) for x in X]),'ar':([(x,z0) for x in X]),'g':[(x0,z) for z in Z],'d':[(x1,z) for z in Z]}
    for q,L in N.items():
        for i,t in enumerate(cotes[q]):
            A,B=L[i],L[i+1]
            if t!='o':K(g,min(A[0],B[0])-.10,max(A[0],B[0])+.10,min(A[1],B[1])-.10,max(A[1],B[1])+.10,h,y1)
        for a in L:K(g,a[0]-.2,a[0]+.2,a[1]-.2,a[1]+.2,h,y1)
    jupe(g,x0-enc,x1+enc,z0-enc,z1+enc,y1-.05,T,H1,c=cr);yb=y1-.05+H1;a,b=x1+enc-T,z1+enc-T;zc=(z0+z1)/2;bb=(z1-z0)/2+enc-T
    if g.q<2:
        for s_ in(-1,1): # bandeau entre les deux toits
            z=zc+s_*bb;g.planches((-a,yb-.25,z),(1,0,0),(0,1,0),(0,0,s_),2*a,.75,.3,.04,c)
            if g.q==0:
                for i in range(int(2*a/1.3)+1):x=-a+.3+i*1.3;g.poutre((x,yb+.05,z),(x,yb+.05,z+s_*.45),.13,.12,c);g.poutre((x-.35,yb+.22,z+s_*.30),(x+.35,yb+.22,z+s_*.30),.11,.10,(.10,.26,.22),17);g.poutre((x,yb+.34,z),(x,yb+.34,z+s_*.75),.13,.12,c)
    for s_ in(-1,1):pignon(g,s_*a,zc-bb-.55,zc+bb+.55,yb+.42,yb+.42+H2-.15,s_,c,ce)
    deuxpans(g,2*a+1.3,2*bb+1.9,yb+.38,H2-.15,z=zc,lev=.45,c=cr,ch=SOMBRE)
def dojo(g):
    g.deux=1
    g.vide={(-3.4,1.2),(3.4,1.2),(-3.4,-2.6),(3.4,-2.6)};w,d,h,y1=19,12.4,.85,4.5;X=[-8.4,-3.4,3.4,8.4];Z=[-5.2,-2.6,1.2,4.4];salleouverte(g,w,d,h,y1,X,Z,dict(av=['o','o','o'],ar=['m','m','m'],g=['m','f','o'],d=['m','f','o']))
    if g.q<2:
        for x in(-5.9,5.9):g.lanterne(x,y1-1.15,4.4,.24,.46,(.70,.08,.04))
        g.poutre((-2.4,h+3.0,-5.08),(2.4,h+3.0,-5.08),.10,.05,SOMBRE);g.nappe(np.stack([np.stack([np.linspace(-1.1,1.1,7),np.full(7,h+3.0-1.9*t),np.full(7,-5.05)],-1) for t in np.linspace(0,1,5)]),np.dstack(np.meshgrid(np.linspace(0,2,7),np.linspace(0,2,5))),18,(.62,.56,.44),inv=False)
        # caractere peint : cinq coups de pinceau, a nous
        for A,B,r in(((-.55,.55),(.55,.62),.09),((0,.75),(-.05,-.7),.10),((-.5,.05),(.5,.10),.07),((-.02,.0),(-.6,-.65),.08),((.02,.0),(.62,-.62),.10)):g.poutre((A[0],h+2.0+A[1],-5.035),(B[0],h+2.0+B[1],-5.035),r*2,.008,(.012,.011,.011),17,haut=(0,0,1),bi=.3 if 0 else 0,k=0)
        # ratelier d'armes en bois
        g.poutre((5.0,h+.5,-4.75),(8.0,h+.5,-4.75),.08,.10,BOIS);g.poutre((5.0,h+1.35,-4.75),(8.0,h+1.35,-4.75),.08,.10,BOIS)
        for i in range(8):x=5.2+i*.37;g.rondin((x,h,-4.62),(x+.02,h+1.95,-4.82),.018,.015,(.36,.25,.13),14 if i%2 else 6,n=6)
        # grand tambour
        x,z,y=-6.6,-4.0,h+1.05;an=np.linspace(0,TAU,21 if g.q==0 else 11);t=np.linspace(-1,1,7);R=.62*(1-.16*t**2);g.nappe(np.stack([np.broadcast_to(x+t[:,None]*.48,(7,len(an))),y+np.cos(an)*R[:,None],z+np.sin(an)*R[:,None]],-1),np.dstack([np.broadcast_to(an*.6,(7,len(an))),np.broadcast_to(t[:,None],(7,len(an)))]),17,(.36,.045,.025),ferme=True,inv=True)
        for s in(-1,1):n=len(an)-1;g.met(np.vstack([[x+s*.485,y,z],np.stack([np.full(n,x+s*.48),y+np.cos(an[:-1])*.52,z+np.sin(an[:-1])*.52],-1)]),np.tile([s,0,0],(n+1,1)),np.vstack([[0,0],np.c_[np.cos(an[:-1]),np.sin(an[:-1])]]),8,(.66,.55,.38),[(0,1+(i+(s<0))%n,1+(i+(s>0))%n) for i in range(n)])
        for s in(-1,1):g.poutre((x+s*.2,h,z-.7),(x+s*.2,h+1.0,z-.35),.09,.09,BOIS,haut=(1,0,0));g.poutre((x+s*.2,h,z+.7),(x+s*.2,h+1.0,z+.35),.09,.09,BOIS,haut=(1,0,0))
        K(g,x-.55,x+.55,z-.7,z+.7,h,h+1.7)
        # tapis de paille
        for i in range(4):
            for j in range(2):g.poutre((-3+i*2-.97,h+.025,-1.4+j*1.9),(-3+i*2+.97,h+.025,-1.4+j*1.9),1.84,.05,(.46,.38,.20),11,bi=.1)
def mannequin(g):
    c=(.30,.19,.11);g.rondin((0,0,0),(0,1.75,0),.115,.105,c,6,n=14,seg=3,flou=.01);g.rondin((0,1.75,0),(0,1.82,0),.105,.07,c,6,n=14)
    for y,a in((1.42,.38),(1.42,-.38),(1.05,0)):g.rondin((math.sin(a)*.1,y,math.cos(a)*.1),(math.sin(a)*.62,y+.02,math.cos(a)*.62),.032,.020,c,6,n=9)
    g.rondin((0,.62,.09),(0,.55,.48),.04,.035,c,6,n=9);g.rondin((0,.55,.48),(0,.12,.58),.035,.028,c,6,n=9)
    g.poutre((-.45,.03,0),(.45,.03,0),.12,.09,c);g.poutre((0,.03,-.45),(0,.03,.45),.12,.09,c);K(g,-.16,.16,-.16,.16,0,1.8)
    for y in(.8,1.22):g.rondin((0,y,0),(0,y+.12,0),.122,.122,(.45,.36,.20),11,n=14)
def portique(g):
    c=ROUGE
    for x in(-2.7,2.7):
        poteau(g,x,0,0,4.4,.20,c);K(g,x-.3,x+.3,-.9,.9,0,1.2);g.pierre(x,.30,0,.75,.7,1.5,0,(.33,.32,.30),cab=.05)
        for z in(-.62,.62):g.poutre((x,.6,z),(x,2.1,z*.25),.12,.14,c,haut=(1,0,0))
    g.poutre((-3.5,3.55,0),(3.5,3.55,0),.20,.30,c);g.poutre((-3.9,4.35,0),(3.9,4.35,0),.24,.34,c);g.poutre((-1.0,3.95,0),(1.0,3.95,0),.10,.55,SOMBRE);g.poutre((-.85,3.95,.06),(.85,3.95,.06),.04,.40,(.55,.40,.12),17)
    if g.q<2:
        for i in range(9):x=-3.2+i*.8;g.poutre((x,4.58,-.75),(x,4.58,.75),.13,.14,c);g.poutre((x-.28,4.70,0),(x+.28,4.70,0),.12,.12,(.10,.26,.22),17)
        g.lanterne(-1.7,3.0,0,.2,.4);g.lanterne(1.7,3.0,0,.2,.4)
    deuxpans(g,8.4,2.9,4.72,1.05,lev=.45,c=(.105,.11,.115),mousse=.6)
def etages(g,X,Z,h,ys,cotes,c,ce,s=1,T=1.7,enc=1.3):
    # batiment a etages : chaque niveau en retrait, ceinture de tuiles entre deux
    x0,x1,z0,z1=X[0],X[-1],Z[0],Z[-1]
    for i,(y0,y1) in enumerate(ys):
        ossature(g,X,Z,y0,y1,cotes[i],c=c,ce=ce,r=.15,s=s)
        if i<len(ys)-1:jupe(g,x0-enc,x1+enc,z0-enc,z1+enc,y1-.05,enc+.02,.85,lev=.45)
def auberge(g):
    w,d,h=18,12,.6;socle(g,w,d,h,marches=3.2);X=[-7.8,-3.9,0-1.7,1.7,3.9,7.8];Z=[-4.8,-1.4,1.6,4.4];c=(.26,.065,.04)
    etages(g,X,Z,h,[(h,3.9),(4.75,7.4)],[dict(av=['f','t','p','t','f'],ar=['m','f','m','f','m'],g=['f','m','f'],d=['f','m','f']),dict(av=['t','t','t','t','t'],ar=['f','m','f','m','f'],g=['f','t','f'],d=['f','t','f'])],c,(.50,.42,.31),s=1)
    K(g,-7.9,7.9,-4.9,4.5,0,7.4)
    for x,s in((-7.8,-1),(7.8,1)):pignon(g,x+s*.05,-5.9,5.5,7.4,10.3,s,c)
    deuxpans(g,17.6,12.6,7.25,3.35,z=-.2,lev=.5)
    if g.q<2:
        for x in(-5.8,-2.6,2.6,5.8):g.lanterne(x,3.05,5.35,.22,.44)
        for x in(-6.5,6.5):g.jarre(x,h,5.2,.8,.33)
        g.poutre((-1.6,3.45,4.75),(1.6,3.45,4.75),.06,.62,(.05,.03,.025),17);g.poutre((-1.45,3.45,4.79),(1.45,3.45,4.79),.03,.48,(.42,.30,.09),17)
        g.buches(9.5,0,-1.5,3,1.4,.55,math.pi/2)
        for i in range(3):g.rondin((-9.6,.45,-2+i*1.0),(-9.6,.45,-1.15+i*1.0),.42,.42,(.27,.17,.10),7,n=14,galbe=.06)
def moulin(g):
    g.pousse(1.2,0,0);n0=len(g.K);w,d,h=7.2,6.4,.5;socle(g,w,d,h,marches=1.5,prof=2.4);X=[-3,-1,1,3];Z=[-2.5,0,2.1];ossature(g,X,Z,h,3.3,dict(av=['f','p','f'],ar=['m','f','m'],g=['mb','mb'],d=['m','f']),ce=(.52,.45,.34));K(g,-3.1,3.1,-2.6,2.2,0,3.3)
    for x,s in((-3,-1),(3,1)):pignon(g,x+s*.05,-3.25,2.85,3.3,5.5,s)
    deuxpans(g,7.4,7.6,3.18,2.4,z=-.2);g.tire();[decale(k,1.2,0) for k in g.K[n0:]]
    for z in(-1.4,1.4):g.poutre((-4.7,-2.2,z),(-4.7,1.65,z),.22,.22,SOMBRE,haut=(1,0,0))
    g.poutre((-4.7,1.55,-1.7),(-4.7,1.55,1.7),.2,.2,SOMBRE);g.rondin((-5.2,1.45,0),(-1.6,1.45,0),.11,.11,SOMBRE,6)
def roue(g):
    c=(.17,.12,.08);n=16 if g.q==0 else 10;R=2.05
    for x in(-.42,.42):
        for i in range(n):a,b=i*TAU/n,(i+1)*TAU/n;g.poutre((x,math.cos(a)*R,math.sin(a)*R),(x,math.cos(b)*R,math.sin(b)*R),.09,.20,c,haut=(1,0,0),bouts=False)
        for i in range(8):a=i*TAU/8;g.poutre((x,0,0),(x,math.cos(a)*R,math.sin(a)*R),.08,.10,c,haut=(1,0,0))
    for i in range(n):a=i*TAU/n;g.poutre((-.5,math.cos(a)*(R+.12),math.sin(a)*(R+.12)),(.5,math.cos(a)*(R+.12),math.sin(a)*(R+.12)),.03,.46,c,haut=(0,math.cos(a),math.sin(a)))
def pavillon(g):
    # sur pilotis au bord du lac, plan carre, galerie tout autour, deux toits
    w=10.4;h=.95;c=(.30,.055,.035)
    for x in np.linspace(-4.8,4.8,5):
        for z in np.linspace(-4.8,4.8,5):
            if abs(x)>4 or abs(z)>4:g.rondin((x,-3,z),(x,h-.1,z),.14,.13,SOMBRE,6,n=9)
    g.planches((-w/2,h-.03,-w/2),(1,0,0),(0,0,1),(0,1,0),w,w,.22,.04,(.25,.17,.10));K(g,-w/2,w/2,-w/2,w/2,-2,h)
    for s in(-1,1):g.poutre((-w/2,h-.18,s*w/2),(w/2,h-.18,s*w/2),.12,.26,c);g.poutre((s*w/2,h-.18,-w/2),(s*w/2,h-.18,w/2),.12,.26,c)
    X=[-3.3,-1.2,1.2,3.3];ossature(g,X,X,h,3.9,dict(av=['f','t','f'],ar=['t','t','t'],g=['f','t','f'],d=['f','t','f']),c=c,ce=(.55,.47,.35),r=.13,s=2);K(g,-3.4,3.4,-3.4,3.4,h,3.9)
    for x in np.linspace(-4.9,4.9,5):
        for z in(-4.9,4.9):
            poteau(g,x,z,h,3.6,.10,c,de=False)
            if abs(x)<4.8:poteau(g,z,x,h,3.6,.10,c,de=False)
    if g.q<2:
        for s in(-1,1):
            for A,B in((-4.9,-1.2),(1.2,4.9)):
                for yy,e in((h+.80,.08),(h+.2,.05)):g.poutre((A,yy,s*4.9),(B,yy,s*4.9),e,e,c);g.poutre((s*4.9,yy,A),(s*4.9,yy,B),e,e,c)
                for i in range(1,12):x=A+(B-A)*i/12;g.poutre((x,h+.2,s*4.9),(x,h+.78,s*4.9),.03,.03,c,bi=0,bouts=False);g.poutre((s*4.9,h+.2,x),(s*4.9,h+.78,x),.03,.03,c,bi=0,bouts=False)
        for x in(-2.4,2.4):g.lanterne(x,2.95,4.9,.2,.4);g.lanterne(4.9,2.95,x,.2,.4)
    for i in range(4):y=h-(i+1)*.19;g.poutre((-1.1,y-.1,w/2+.15+i*.32),(1.1,y-.1,w/2+.15+i*.32),.36,.2,(.33,.32,.30),10);K(g,-1.1,1.1,w/2,w/2+.33+i*.32,-1,y)
    jupe(g,-5.8,5.8,-5.8,5.8,3.55,2.6,1.2,lev=.7);g.planches((-3.1,4.6,3.15),(1,0,0),(0,1,0),(0,0,1),6.2,.8,.3,.04,c);g.planches((-3.1,4.6,-3.15),(1,0,0),(0,1,0),(0,0,-1),6.2,.8,.3,.04,c);g.planches((3.15,4.6,-3.1),(0,0,1),(0,1,0),(1,0,0),6.2,.8,.3,.04,c);g.planches((-3.15,4.6,-3.1),(0,0,1),(0,1,0),(-1,0,0),6.2,.8,.3,.04,c)
    jupe(g,-4.2,4.2,-4.2,4.2,5.35,4.15,3.0,lev=.8);g.rondin((0,8.2,0),(0,8.75,0),.24,.30,(.42,.30,.09),17,n=12,galbe=.08);g.rondin((0,8.75,0),(0,9.4,0),.16,.03,(.42,.30,.09),17,n=12,galbe=.05)
def salle(g):
    g.vide=set();w,d,h,y1=23,14.5,1.5,5.6;X=[-9.6,-5.6,-1.9,1.9,5.6,9.6];Z=[-5.8,-1.8,2.2,5.6];salleouverte(g,w,d,h,y1,X,Z,dict(av=['f','t','p','t','f'],ar=['m']*5,g=['m','f','m'],d=['m','f','m']),c=(.17,.045,.035),ce=(.42,.36,.28),marches=6,T=2.9,H1=1.8,H2=4.1,enc=1.7,cr=(.075,.075,.08));K(g,-9.6,9.6,-5.8,5.6,h,y1)
    if g.q<2:
        for x in(-7.6,-3.7,3.7,7.6):g.lanterne(x,y1-1.2,5.9,.28,.55,(.62,.05,.03))
def porte(g):
    # porte fortifiee : massif de pierre, passage, pavillon de guet
    H=5.2
    for s in(-1,1):
        a,b=(1.7*s,6.6*s);x0,x1=min(a,b),max(a,b)
        for P,Q in(((x1,2.6),(x0,2.6)),((x0,-2.6),(x1,-2.6)),((x0,2.6),(x0,-2.6)),((x1,-2.6),(x1,2.6))):g.murpierre(P,Q,-1.2,H,.4,.42,.85,(.25,.245,.235))
        g.met([(x0,H,-2.6),(x1,H,-2.6),(x1,H,2.6),(x0,H,2.6)],[(0,1,0)]*4,[(x0,-2.6),(x1,-2.6),(x1,2.6),(x0,2.6)],5,(.28,.27,.25),[(0,2,1),(0,3,2)]);K(g,x0,x1,-2.6,2.6,-1,H)
    for z in(-2.2,0,2.2):g.poutre((-2.2,H-.35,z),(2.2,H-.35,z),.5,.5,SOMBRE)
    g.planches((-1.9,H-.12,-2.6),(1,0,0),(0,0,1),(0,1,0),3.8,5.2,.25,.12,(.2,.14,.09));K(g,-1.9,1.9,-2.6,2.6,H-.6,H)
    for s in(-1,1): # vantaux ouverts, ferres
        g.planches((s*1.42,.05,.2),(0,0,1),(0,1,0),(-s,0,0),2.2,H-1.0,.3,.10,(.16,.09,.055));K(g,min(s*1.7,s*1.3),max(s*1.7,s*1.3),.2,2.4,0,H-1)
        if g.q<2:
            for y in(.7,2,3.4):g.poutre((s*1.30,y,.25),(s*1.30,y,2.3),.12,.03,(.06,.05,.045),17,haut=(1,0,0))
    X=[-4.6,-1.6,1.6,4.6];Z=[-1.7,1.7];ossature(g,X,Z,H,H+2.7,dict(av=['f','t','f'],ar=['f','t','f'],g=['f'],d=['f']),c=(.17,.045,.035),ce=(.42,.36,.28),r=.13);K(g,-4.7,4.7,-1.8,1.8,H,H+2.7)
    for x,s in((-4.6,-1),(4.6,1)):pignon(g,x+s*.05,-2.6,2.6,H+2.7,H+4.4,s,(.17,.045,.035),(.42,.36,.28))
    deuxpans(g,11.4,5.8,H+2.6,2.0,lev=.55,c=(.075,.075,.08))
    if g.q<2:
        for x in(-3.6,3.6):g.lanterne(x,H-1.0,2.95,.26,.5,(.62,.05,.03))
def tour(g):
    H=6.4;a=2.6
    for P,Q in(((a,a),(-a,a)),((-a,a),(-a,-a)),((-a,-a),(a,-a)),((a,-a),(a,a))):g.murpierre(P,Q,-1.5,H,.4,.42,.85,(.25,.245,.235))
    g.planches((-a-.4,H-.02,-a-.4),(1,0,0),(0,0,1),(0,1,0),2*a+.8,2*a+.8,.25,.10,(.2,.14,.09));K(g,-a,a,-a,a,-1,H+.08);c=(.17,.045,.035)
    for x in(-2.3,2.3):
        for z in(-2.3,2.3):poteau(g,x,z,H,H+2.6,.13,c,de=False)
    for s in(-1,1):
        for y in(.35,.9):g.poutre((-2.3,H+y,s*2.3),(2.3,H+y,s*2.3),.08,.10,c);g.poutre((s*2.3,H+y,-2.3),(s*2.3,H+y,2.3),.08,.10,c)
        g.poutre((-2.6,H+2.55,s*2.3),(2.6,H+2.55,s*2.3),.14,.2,c);g.poutre((s*2.3,H+2.55,-2.6),(s*2.3,H+2.55,2.6),.14,.2,c)
    jupe(g,-3.4,3.4,-3.4,3.4,H+2.6,3.35,2.1,lev=.6,c=(.075,.075,.08));g.lanterne(0,H+1.7,2.3,.24,.46,(.62,.05,.03))
def rempart(g):
    # troncon de 10 m
    g.murpierre((5,.7),(-5,.7),-3.5,3.6,.4,.40,.8,(.25,.245,.235));g.murpierre((-5,-.7),(5,-.7),-3.5,3.6,.4,.40,.8,(.25,.245,.235));g.met([(-5,3.6,-.8),(5,3.6,-.8),(5,3.6,.8),(-5,3.6,.8)],[(0,1,0)]*4,[(-5,-.8),(5,-.8),(5,.8),(-5,.8)],5,(.28,.27,.25),[(0,2,1),(0,3,2)]);K(g,-5,5,-.8,.8,-3,3.6)
    for i in range(5):x=-4+i*2;g.pierre(x,3.95,.62,1.1,.75,.42,0,(.26,.25,.24),cab=.03) if g.q<2 else g.poutre((x-.55,3.95,.62),(x+.55,3.95,.62),.42,.75,(.26,.25,.24),10,bi=0)
def pont(g):
    # pont de bois en dos d'ane, portee 24 m sur x, piles de pierre
    n=48 if g.q==0 else 24 if g.q==1 else 12;L=24.;f=lambda x:2.05*(1-(2*x/L)**2)+.05*0;c=(.30,.065,.04);W=1.75
    for i in range(n):
        x=-L/2+(i+.5)*L/n;y=f(x);dx=L/n;a=math.atan2(f(x+.1)-f(x-.1),.2);j=g.r.normal(0,.012) if g.q==0 else 0;g.poutre((x,y-.04+j,-W),(x,y-.04+j,W),L/n-.012,.08,(.27,.19,.12),7,haut=(-math.sin(a),math.cos(a),0),tors=.004)
        g.K.append(dict(p=[[x-dx/2,-W],[x+dx/2,-W],[x+dx/2,W],[x-dx/2,W]],y0=y-.35,y1=y))
    m=12
    for z in(-W+.15,W-.15):
        for i in range(m):x0,x1=-L/2+i*L/m,-L/2+(i+1)*L/m;g.poutre((x0,f(x0)-.24,z),(x1,f(x1)-.24,z),.22,.32,c,bouts=False)
    for z in(-W,W):
        for i in range(m+1):
            x=-L/2+i*L/m;y=f(x);g.rondin((x,y-.3,z),(x,y+1.02,z),.075,.07,c,6,n=10);g.rondin((x,y+1.02,z),(x,y+1.14,z),.10,.05,c,6,n=10)
            if i<m:x1=x+L/m;[g.poutre((x,y+q,z),(x1,f(x1)+q,z),e,e,c,bouts=False) for q,e in((.86,.09),(.48,.06))];K(g,x,x1,z-.08,z+.08,min(y,f(x1)),max(y,f(x1))+.95)
    for x in(-6.5,6.5):
        for z in(-1.2,1.2):g.rondin((x,-3.4,z),(x*.97,f(x)-.35,z*.9),.17,.15,SOMBRE,6,n=10)
        g.poutre((x*.97,f(x)-.42,-1.7),(x*.97,f(x)-.42,1.7),.24,.26,SOMBRE);g.poutre((x,-1.0,-1.35),(x,-1.0,1.35),.12,.16,SOMBRE)
        if g.q<2:g.poutre((x,-1.6,-1.2),(x*.98,f(x)-.6,1.1),.1,.12,SOMBRE);g.poutre((x,-1.6,1.2),(x*.98,f(x)-.6,-1.1),.1,.12,SOMBRE)
    for x in(-12.3,12.3):
        for z in(-1.9,1.9):g.pierre(x,.35,z,.7,1.5,.7,0,(.33,.32,.30),cab=.05)
    if g.q<2:
        for x in(-8,8):
            for z in(-W,W):y=f(x);g.poutre((x,y+1.0,z),(x,y+2.3,z),.09,.09,c,haut=(1,0,0));g.poutre((x,y+2.2,z),(x,y+2.2,z*1.28),.06,.07,c);g.lanterne(x,y+1.78,z*1.22,.15,.30)
def ponton(g):
    # 14 m vers +z
    g.planches((-1.3,.52,0),(0,0,1),(1,0,0),(0,1,0),14,2.6,.22,.045,(.27,.20,.13),jeu=.014,rel=.008);K(g,-1.3,1.3,0,14,-2,.57)
    for z in np.arange(.8,14.1,2.2):
        for x in(-1.22,1.22):g.rondin((x,-3,z),(x+g.r.normal(0,.03),g.r.uniform(.95,1.35) if int(z)%2 else .5,z),.10,.09,SOMBRE,6,n=9)
        g.poutre((-1.4,.40,z),(1.4,.40,z),.14,.16,SOMBRE)
def barque(g):
    n=15 if g.q==0 else 7;t=np.linspace(-1,1,n);q=np.linspace(-1,1,9);L=2.6;W=.62*(1-np.abs(t)**2.6*.80);yb=.05+.34*np.abs(t)**2.4;yh=.42+.36*np.abs(t)**2.2;s=np.sign(q)*np.abs(q)**.6;P=np.stack([W[:,None]*s,yb[:,None]+(yh-yb)[:,None]*np.abs(q)**2.4,np.broadcast_to((t*L)[:,None],(n,9))],-1);U=np.dstack([np.broadcast_to(q*.7,(n,9)),np.broadcast_to((t*L)[:,None],(n,9))]);g.nappe(P,U,7,(.24,.16,.10),inv=False);g.nappe(P*[.94,1,.98]+[0,.03,0],U,7,(.20,.14,.09),inv=True)
    for k in(0,8):[g.poutre(P[i,k],P[i+1,k],.06,.05,SOMBRE,bouts=False) for i in range(n-1)]
    for z in(-1.3,0,1.3):g.poutre((-.52,.36,z),(.52,.36,z),.24,.04,(.28,.20,.13),7)
    g.rondin((.30,.42,-1.9),(-.10,.50,1.6),.024,.022,(.32,.23,.14),6,n=7)
def muret(g):
    # 3 m de pierres seches
    for i,(y,k) in enumerate(((.15,6),(.42,7),(.66,6))):
        for j in range(k):L=3/k;g.pierre(-1.5+(j+.5)*L+g.r.normal(0,.03),y+g.r.normal(0,.01),g.r.normal(0,.03),L*1.05,.31,.5-.07*i,g.r.normal(0,.12),PIERRE,cab=.13)
    if g.q==2:g.poutre((-1.5,.3,0),(1.5,.3,0),.42,.8,(.26,.25,.23),5,bi=0)
    K(g,-1.5,1.5,-.24,.24,-.5,.8)
def cloture(g):
    c=(.30,.22,.14)
    for x in(-1.5,0):g.rondin((x,-.4,0),(x+g.r.normal(0,.03),1.05,g.r.normal(0,.03)),.05,.04,c,13,n=7)
    for y in(.45,.85):g.rondin((-1.6,y+g.r.normal(0,.03),.05),(1.55,y+g.r.normal(0,.03),.05),.032,.026,c,14,n=6,seg=2)
    if g.q==0:
        for i in range(14):x=-1.45+i*.215;g.rondin((x,-.1,-.03),(x+g.r.normal(0,.03),g.r.uniform(.85,1.1),-.03),.013,.010,(.38,.30,.16),14,n=5)
    K(g,-1.5,1.5,-.08,.08,-.5,.95,bas=1)
def lanterne_pierre(g):
    c=(.34,.335,.32)
    g.pierre(0,.10,0,.62,.24,.62,0,c,cab=.03);g.rondin((0,.2,0),(0,1.0,0),.13,.11,c,10,n=10,galbe=-.015);g.pierre(0,1.08,0,.52,.18,.52,0,c,cab=.03)
    for x in(-.17,.17):
        for z in(-.17,.17):g.poutre((x,1.15,z),(x,1.50,z),.07,.07,c,10,haut=(1,0,0))
    g.pierre(0,1.32,0,.24,.30,.24,0,(1,.62,.22),m=16,cab=0,k=0);a=[(.44,1.50),(.40,1.56),(.20,1.70),(.09,1.82),(.10,1.90),(.02,1.98)];n=6;an=np.linspace(0,TAU,n+1)+.52;P=np.stack([np.cos(an)*np.array([q[0] for q in a])[:,None],np.broadcast_to(np.array([q[1] for q in a])[:,None],(6,n+1))+0*an,np.sin(an)*np.array([q[0] for q in a])[:,None]],-1);g.nappe(P,np.dstack([np.broadcast_to(an*.3,(6,n+1)),P[...,1]]),10,c,ferme=False,plat=True,inv=False);K(g,-.22,.22,-.22,.22,0,1.9)
def poteaulampe(g):
    c=SOMBRE;g.poutre((0,-.4,0),(0,2.9,0),.11,.11,c,haut=(1,0,0));g.poutre((0,2.75,-.1),(0,2.75,.75),.07,.09,c);g.poutre((0,2.25,.04),(0,2.70,.42),.05,.06,c,haut=(1,0,0));g.lanterne(0,2.28,.62,.17,.36);K(g,-.08,.08,-.08,.08,-.4,2.9)
def stele(g):
    # la tombe de Lan : bloc brut dont une face est taillee, socle, eclat de jade
    g.pierre(0,.12,0,1.5,.30,.9,0,(.32,.32,.31),cab=.05,fin=7);g.pierre(0,.95,0,.86,1.55,.26,0,(.36,.37,.36),cab=.045,k=.04,fin=9);g.pierre(0,1.45,.128,.075,.12,.03,.1,(.08,.36,.20),m=17,cab=.12,k=0)
    for i in range(9):g.pierre(-.7+i*.17+g.r.normal(0,.04),.03,.62+g.r.normal(0,.06),.11,.08,.10,g.r.random()*6,(.40,.40,.38),cab=.12)
    K(g,-.6,.6,-.3,.3,0,1.7)
def tour_(g,x,z,prof,c,m=17,n=26,cab=0.):
    # piece de revolution : prof = [(rayon,hauteur)...]
    n=n if g.q==0 else 14 if g.q==1 else 8;a=np.linspace(0,TAU,n+1);r=np.array([p[0] for p in prof])[:,None]*(1+(cab*np.sin(a*5+1)*np.sin(np.arange(len(prof))*1.7)[:,None] if cab else 0));y=np.array([p[1] for p in prof])[:,None];o=np.ones((len(prof),n+1));P=np.stack([x+np.cos(a)*r*o,y*o,z+np.sin(a)*r*o],-1);g.nappe(P,np.dstack([a*.4*o,y*o]),m,c,ferme=True,inv=True)
def caissette(g,L,l,H,ouverte=False):
    # caisse de planches clouees, montants, ferrures, poignees de corde ; une planche peinte en rouge
    c=(.44,.31,.185);a,b=L/2,l/2;ep=.024;n=max(3,round(H/.155));h=H/n
    for i in range(n):
        q=(.86,.085,.05) if i==n//2 else c
        for o,u,nn,W in(((-a,i*h,b),(1,0,0),(0,0,1),L),((a,i*h,-b),(-1,0,0),(0,0,-1),L),((a,i*h,b),(0,0,-1),(1,0,0),l),((-a,i*h,-b),(0,0,1),(-1,0,0),l)):
            j=g.r.normal(0,.004);m=[o[k]+u[k]*W/2 for k in(0,1,2)];g.poutre((m[0]-u[0]*W/2+nn[0]*j,m[1]+h/2,m[2]-u[2]*W/2+nn[2]*j),(m[0]+u[0]*W/2+nn[0]*j,m[1]+h/2+g.r.normal(0,.003),m[2]+u[2]*W/2+nn[2]*j),ep,h-.008,q,7,k=.22)
    for x in(-a*.72,a*.72):
        for s in(-1,1):g.poutre((x,-.01,s*(b+.028)),(x,H+.02,s*(b+.028)),.085,.032,c,7,haut=(1,0,0) if 0 else (0,0,1))
    for s in(-1,1):
        for e in(-1,1):g.poutre((s*(a+.028),-.01,e*(b-.05)),(s*(a+.028),H+.02,e*(b-.05)),.032,.085,c,7,haut=(0,0,1))
        if g.q<2:
            t=np.linspace(-1,1,7)
            for i in range(6):p=lambda u:(s*(a+.05+.055*(1-u*u)),H*.62-.09*(1-u*u),u*.13);g.rondin(p(t[i]),p(t[i+1]),.013,.013,(.42,.34,.20),14,n=6,bouts=False)
            for e in(-1,1): # cornieres de fer
                g.poutre((s*(a+.004),0,e*(b+.006)),(s*(a+.004),H,e*(b+.006)),.07,.010,(.055,.05,.046),17,haut=(0,0,1));g.poutre((s*(a+.006),0,e*(b+.004)),(s*(a+.006),H,e*(b+.004)),.010,.07,(.055,.05,.046),17,haut=(0,0,1))
    def couvercle():
        k=max(3,round(l/.19))
        for i in range(k):g.poutre((-a-.03,0,-b+(i+.5)*l/k),(a+.03,g.r.normal(0,.004),-b+(i+.5)*l/k),l/k-.008,.026,c,7,k=.22)
        for x in(-a*.72,a*.72):g.poutre((x,.028,-b-.02),(x,.028,b+.02),.085,.03,c,7)
    if not ouverte:g.pousse(0,H+.012,0,0);couvercle();g.tire()
    else:
        g.pousse(.10,H+.10,-b*.95,.10,-.34);couvercle();g.tire()
        g.planches((-a+.02,H*.72,-b+.02),(1,0,0),(0,0,1),(0,1,0),L-.04,l-.04,.2,.02,(.30,.24,.11))
        for i in range(90 if g.q==0 else 24): # paille
            x,z=g.r.uniform(-a+.08,a-.08),g.r.uniform(-b+.06,b-.05);t=g.r.uniform(0,6.28);q=g.r.uniform(.06,.16);g.rondin((x,H*.74+g.r.uniform(0,.07),z),(x+math.cos(t)*q,H*.74+g.r.uniform(0,.13),z+math.sin(t)*q),.004,.003,(.52,.42,.19),14,n=4,bouts=False)
        for i in range(4): # canons et crosses
            z=-b+.13+i*.135;y=H*.80+g.r.uniform(0,.03);x=g.r.uniform(-.06,.06);g.rondin((-a*.25+x,y+.015,z),(a*.86+x,y+.03,z+.02),.017,.014,(.07,.068,.07),17,n=8);g.poutre((-a*.86+x,y-.03,z-.02),(-a*.15+x,y,z),.045,.075,(.17,.085,.045),6)
def caisses(g):
    g.pousse(0,.0,.06,.05);caissette(g,1.45,.74,.56,True);g.tire();g.pousse(-.42,0,-.62,-.22);caissette(g,.92,.50,.46);g.tire();g.pousse(-.40,.50,-.60,.30);caissette(g,.70,.42,.34);g.tire();g.jarre(.62,0,-.58,.52,.20);K(g,-.75,.75,-.8,.45,0,1)
def cuve(g):
    # l'alambic du Chimiste : foyer de pierre, chaudron de cuivre, fut cercle, chapiteau et col de cygne
    CU=(.42,.185,.085);FE=(.06,.052,.048)
    for j in range(3):
        k=13 if g.q<2 else 8
        for i in range(k):
            a=(i+.5*(j%2))/k*TAU
            if j<2 and abs((a-1.57+math.pi)%TAU-math.pi)<.36:continue
            g.pierre(math.cos(a)*.80,.13+j*.21,math.sin(a)*.80,.40,.235,.30,-a+1.57,(.25,.235,.215),cab=.12)
    g.pierre(0,.62,.80,.62,.12,.30,0,(.25,.235,.215),cab=.08)
    for i in range(16 if g.q<2 else 5):a,r=g.r.random()*6.28,g.r.random()**.5*.5;g.pierre(math.cos(a)*r,.07,math.sin(a)*r+.12,.17,.12,.13,a,(1.,.20,.04) if i%3 else (.05,.04,.035),m=18 if i%3 else 10,cab=.2)
    for i in range(3):g.rondin((-.2+i*.2,.09,1.15),(-.1+i*.1,.14,.3),.05,.045,(.10,.07,.05),13,n=7)
    tour_(g,0,0,[(.30,.50),(.58,.56),(.70,.72),(.735,.90),(.70,1.06),(.60,1.16),(.60,1.20)],CU,cab=.012)
    n=18 if g.q<2 else 9
    for i in range(n):
        a=i/n*TAU;q=.60;w=TAU*q/n-.004;B=[(math.cos(a)*(q+d),y,math.sin(a)*(q+d)) for d,y in((-.02,1.16),(.045,1.50),(-.03,1.86))]
        for u in(0,1):g.poutre(B[u],B[u+1],.045,w*1.16,(.26,.165,.095),7,haut=(-math.sin(a),0,math.cos(a)),bi=0,k=.20)
    for y,r in((1.25,.645),(1.50,.688),(1.77,.640)):tour_(g,0,0,[(r,y-.03),(r+.012,y-.03),(r+.012,y+.03),(r,y+.03)],FE)
    tour_(g,0,0,[(.60,1.84),(.60,1.88),(.50,1.93),(.36,1.99),(.20,2.12),(.13,2.26),(.10,2.34)],CU,cab=.01)
    P=[(0,2.30),(.05,2.44),(.20,2.52),(.42,2.47),(.70,2.22),(.95,1.80),(1.08,1.30),(1.10,.92)]
    for i in range(len(P)-1):g.rondin((P[i][0],P[i][1],0),(P[i+1][0],P[i+1][1],0),.085-.007*i,.085-.007*(i+1),CU,17,n=10,bouts=False,k=0)
    for i in(2,4,6):g.rondin((P[i][0]-.012,P[i][1]+.012,0),(P[i][0]+.02,P[i][1]-.02,0),.10-.008*i+.015,.10-.008*i+.015,(.30,.14,.07),17,n=10)
    g.jarre(1.10,0,0,.92,.30,(.11,.07,.05));g.jarre(1.02,0,.62,.5,.19);g.jarre(-1.08,0,.35,.62,.23);K(g,-.9,1.3,-.9,.9,0,2.3)
def puits(g):
    # le puits du marche : margelle de pierres usees, treuil, corde, seau, petit toit de tuiles
    BO=(.24,.155,.09)
    for j in range(4):
        k=13 if g.q<2 else 7
        for i in range(k):a=(i+.5*(j%2))/k*TAU;g.pierre(math.cos(a)*.80,.10+j*.20,math.sin(a)*.80,.42,.225,.30,-a+1.57,(.33,.325,.305),cab=.11)
    for i in range(12 if g.q<2 else 6):a=i/12*TAU;g.pierre(math.cos(a)*.80,.86,math.sin(a)*.80,.46,.13,.42,-a+1.57,(.40,.39,.365),cab=.07)
    tour_(g,0,0,[(.02,.30),(.62,.30)],(.012,.018,.020));tour_(g,0,0,[(.63,.30),(.63,.84)],(.06,.06,.055),10)
    for i in range(16 if g.q<2 else 6):a=g.r.random()*TAU;r=1.25+g.r.random()*.5;g.pierre(math.cos(a)*r,.02,math.sin(a)*r,.40,.10,.34,a,(.30,.295,.28),cab=.12)
    for s in(-1,1):g.poutre((s*.98,0,0),(s*.98,2.25,0),.13,.13,BO,haut=(0,0,1));g.poutre((s*.98,1.75,0),(s*.62,2.18,0),.07,.08,BO,haut=(0,0,1));g.poutre((s*.98,2.18,-.62),(s*.98,2.18,.62),.09,.11,BO)
    g.rondin((-1.12,1.42,0),(1.12,1.42,0),.07,.07,(.30,.20,.12),13,n=10);g.poutre((1.12,1.42,0),(1.12,1.10,.10),.04,.05,BO,haut=(1,0,0));g.rondin((1.10,1.10,.10),(1.36,1.10,.10),.022,.022,BO,13,n=6)
    for i in range(7 if g.q==0 else 1):g.rondin((-.14+i*.042,1.42,0),(-.10+i*.042,1.42,0),.092,.092,(.46,.38,.23),14,n=10) if g.q==0 else g.rondin((-.14,1.42,0),(.14,1.42,0),.092,.092,(.46,.38,.23),14,n=8)
    g.rondin((.10,1.40,.08),(.10,1.16,.10),.011,.011,(.46,.38,.23),14,n=6);seau(g,.10,.80,.12)
    deuxpans(g,2.5,1.7,2.20,.62);seau(g,1.55,.02,.75);seau(g,-1.35,.02,.95)
    K(g,-1.0,1.0,-.95,.95,0,1)
def seau(g,x,y,z):
    n=12 if g.q==0 else 7
    for i in range(n):a=i/n*TAU;g.poutre((x+math.cos(a)*.135,y,z+math.sin(a)*.135),(x+math.cos(a)*.165,y+.30,z+math.sin(a)*.165),.016,TAU*.16/n*1.12,(.36,.245,.145),7,haut=(-math.sin(a),0,math.cos(a)),bi=0,k=.18)
    tour_(g,x,z,[(.01,y+.03),(.14,y+.03)],(.10,.07,.045),7);tour_(g,x,z,[(.01,y+.22),(.145,y+.22)],(.03,.05,.055))
    for h,r in((.07,.150),(.23,.166)):tour_(g,x,z,[(r,y+h-.014),(r+.008,y+h-.014),(r+.008,y+h+.014),(r,y+h+.014)],(.07,.062,.055))
    if g.q<2:
        P=[(math.cos(t)*.165,.30+math.sin(t)*.13) for t in np.linspace(0,math.pi,8)]
        for i in range(7):g.rondin((x+P[i][0],y+P[i][1],z),(x+P[i+1][0],y+P[i+1][1],z),.009,.009,(.46,.38,.23),14,n=5,bouts=False)
def sac(g,x,y,z,s,ry,c=(.50,.42,.29)):
    # sac de toile noue, un peu affaisse
    n=18 if g.q==0 else 9;a=np.linspace(0,TAU,n+1);pr=[(.02,0),(.22,.01),(.27,.10),(.275,.22),(.245,.36),(.17,.45),(.075,.50),(.06,.53),(.10,.57),(.12,.61)];r=np.array([p[0] for p in pr])[:,None]*s;h=np.array([p[1] for p in pr])[:,None]*s;pli=1+.05*np.sin(a*5+ry*3)*np.linspace(.3,1.6,len(pr))[:,None]+.05*np.sin(a*2+ry);X=np.cos(a+ry)*r*pli*1.12;Z=np.sin(a+ry)*r*pli*.92
    g.nappe(np.stack([x+X,y+h*np.ones_like(X),z+Z],-1),np.dstack([a*.5*np.ones_like(X),h*np.ones_like(X)]),14,c,ferme=True,inv=True);tour_(g,x,z,[(.065*s,y+.50*s),(.080*s,y+.515*s),(.065*s,y+.53*s)],(.30,.22,.12),14)
def panier(g,x,y,z,r,co=None):
    tour_(g,x,z,[(.02,y+.01),(r*.74,y),(r*.90,y+r*.35),(r,y+r*.80),(r*1.05,y+r*.85),(r*1.05,y+r*.92),(r*.97,y+r*.92),(r*.9,y+r*.6)],(.44,.32,.17),14)
    if co and g.q<2:
        for k in range(20 if g.q==0 else 7):a=k*2.4;q=r*.82*math.sqrt((k+.4)/20);fruit(g,x+math.cos(a)*q,y+r*.88+.07*(1-q/r),z+math.sin(a)*q,r*.215,co)
def charrette(g):
    # charrette a bras : deux grandes roues a rayons, plateau, ridelles, brancards poses au sol, chargement
    BO=(.27,.18,.105);R=.62
    def roue_(x):
        n=22 if g.q==0 else 12;w=.055
        for i in range(n):a,b=i/n*TAU,(i+1)/n*TAU;g.poutre((x,R+math.sin(a)*(R-.05),math.cos(a)*(R-.05)),(x,R+math.sin(b)*(R-.05),math.cos(b)*(R-.05)),.075,w,BO,haut=(1,0,0),bi=0,k=.12)
        for i in range(n):a,b=i/n*TAU,(i+1)/n*TAU;g.poutre((x,R+math.sin(a)*(R-.008),math.cos(a)*(R-.008)),(x,R+math.sin(b)*(R-.008),math.cos(b)*(R-.008)),.014,w+.012,(.06,.052,.048),17,haut=(1,0,0),bi=0)
        for i in range(10):a=i/10*TAU+.2;g.poutre((x,R,0),(x,R+math.sin(a)*(R-.08),math.cos(a)*(R-.08)),.04,.045,BO,haut=(1,0,0),k=.15)
        g.rondin((x-.09,R,0),(x+.09,R,0),.085,.085,(.22,.145,.085),13,n=12)
    for x in(-.70,.70):roue_(x)
    g.pousse(0,.80,0,0,.105);g.rondin((-.74,-.18,0),(.74,-.18,0),.04,.04,BO,13,n=8)
    for s in(-1,1):g.poutre((s*.46,-.03,-1.05),(s*.46,-.03,2.05),.08,.09,BO);g.poutre((s*.52,.36,-1.05),(s*.52,.36,.98),.05,.06,BO)
    g.planches((-.54,.03,-1.05),(0,0,1),(1,0,0),(0,1,0),2.05,1.08,.18,.03,(.33,.225,.135))
    for s in(-1,1):
        for z in(-1.0,-.35,.30,.94):g.poutre((s*.52,.0,z),(s*.52,.42,z),.05,.05,BO,haut=(0,0,1))
        g.poutre((s*.52,.18,-1.05),(s*.52,.18,.98),.11,.022,(.33,.225,.135))
    g.poutre((-.50,-.03,1.98),(.50,-.03,1.98),.05,.05,BO)
    for s in(-1,1):g.poutre((s*.46,-.05,.98),(s*.47,-.735,1.12),.06,.07,BO,haut=(1,0,0)) # bequilles
    sac(g,-.26,.05,-.68,1.05,.4);sac(g,.25,.05,-.70,1.0,1.7,(.44,.36,.25));sac(g,0,.05,-.18,1.1,2.9,(.53,.45,.32));sac(g,-.05,.42,-.62,.95,4.,(.47,.40,.28));panier(g,-.27,.05,.42,.21,(.55,.24,.04));panier(g,.24,.05,.38,.23,(.16,.28,.05));g.tire()
    K(g,-.80,.80,-1.15,1.15,0,1.3)
def denrees(g):
    # le coin des marchands : paniers pleins, sacs ouverts, jarres, caissette retournee, fagot
    sac(g,-.95,0,-.42,1.25,.3);sac(g,-.45,0,-.62,1.15,1.9,(.44,.36,.25));sac(g,-.72,.0,.10,1.1,3.1,(.54,.46,.33))
    panier(g,.05,0,.10,.30,(.55,.10,.03));panier(g,.70,0,.22,.27,(.50,.36,.05));panier(g,.36,0,.66,.24,(.16,.28,.05));panier(g,-.30,0,.72,.22,(.55,.24,.04));panier(g,.38,0,-.50,.33);panier(g,.40,.10,-.48,.29,(.40,.055,.05))
    g.jarre(1.12,0,-.40,.82,.29);g.jarre(1.22,0,.28,.46,.18,(.16,.17,.12))
    for i in range(14 if g.q<2 else 4):a=i*2.4;r=.05*math.sqrt(i);g.rondin((-1.62+math.cos(a)*r,.10+r+math.sin(a)*r,-.55),(-1.62+math.cos(a)*r,.10+r+math.sin(a)*r+g.r.normal(0,.02),.45+g.r.normal(0,.05)),.028,.024,(.23,.155,.095),13,n=6)
    for z in(-.25,.18):tour_(g,0,0,[(.001,.001),(.002,.002)],BOIS) if 0 else g.rondin((-1.84,.20,z),(-1.40,.20,z+.01),.012,.012,(.46,.38,.23),14,n=5)
    K(g,-1.2,1.4,-.8,.8,0,.8)
def marche(g):
    # marche d'escalier de 3,4 m : trois dalles usees
    for i in range(3):g.pierre(-1.13+i*1.13+g.r.normal(0,.01),-.12,0,1.12,.42,.62,0,(.33,.32,.30),cab=.035,k=.12)
    if g.q==2:g.poutre((-1.7,-.1,0),(1.7,-.1,0),.6,.4,(.33,.32,.30),10,bi=0)
MOD=dict(maison=maison,ferme=ferme,grange=grange,echoppe=echoppe,duan=duan,dojo=dojo,portique=portique,auberge=auberge,moulin=moulin,roue=roue,pavillon=pavillon,salle=salle,porte=porte,tour=tour,rempart=rempart,pont=pont,ponton=ponton,barque=barque,muret=muret,cloture=cloture,lanterne=lanterne_pierre,lampe=poteaulampe,stele=stele,mannequin=mannequin,marche=marche,caisses=caisses,cuve=cuve,puits=puits,charrette=charrette,denrees=denrees)
# ---------- cuisson : occlusion par lancer de rayons, puis compactage
def occlusion(P,N,I,n=40,R=2.6,sol=True):
    from embreex import rtcore_scene as rs;from embreex.mesh_construction import TriangleMesh
    s=rs.EmbreeScene();V=P[I].astype(np.float32);TriangleMesh(s,V)
    if sol:e=60;TriangleMesh(s,np.array([[[-e,0,-e],[e,0,e],[e,0,-e]],[[-e,0,-e],[-e,0,e],[e,0,e]]],np.float32))
    k=np.arange(n)+.5;ph=k*2.39996;ct=np.sqrt(1-k/n);st=np.sqrt(k/n);t=np.where(np.abs(N[:,:1])>.8,[[0,1,0]],[[1,0,0]]);u=nrm(np.cross(t,N));w=np.cross(N,u);a=np.zeros(len(P));O=(P+N*.012).astype(np.float32);j=np.random.default_rng(1).random(len(P))*TAU
    for i in range(n):
        d=u*(np.cos(ph[i]+j)*st[i])[:,None]+w*(np.sin(ph[i]+j)*st[i])[:,None]+N*ct[i];h=s.run(O,d.astype(np.float32),dists=np.full(len(P),R,np.float32),query='DISTANCE');h=np.where((h>0)&(h<R),h,R);a+=(h/R)**.6
    return a/n
def compacte(n,q):
    g=G(q,abs(hash(n))%1000 if 0 else sum(map(ord,n)));MOD[n](g);P,N,U,M,C,I=g.arrays();t=P[I];cr=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);ok=np.linalg.norm(cr,axis=1)>1e-9;I=I[ok];cr=cr[ok];f=(cr*N[I].sum(1)).sum(1)<0;I[f]=I[f][:,[0,2,1]]
    ao=occlusion(P,N,I,40 if q==0 else 24,sol=n not in('roue','barque','pont','ponton'))
    us=np.unique(I);mp=np.full(len(P),-1);mp[us]=np.arange(len(us));I=mp[I];P,N,U,M,C,ao=[x[us] for x in(P,N,U,M,C,ao)]
    k=np.concatenate([np.round(P*2000),np.round(N*60),np.round(U*200),M[:,None],np.round(C*200),np.round(ao[:,None]*60)],1).astype(np.int32);_,i0,inv=np.unique(k,axis=0,return_index=True,return_inverse=True);I=inv.reshape(-1)[I];P,N,U,M,C,ao=[x[i0] for x in(P,N,U,M,C,ao)]
    return g,P,N,U,M,C,ao,I
if __name__=='__main__':
    from concurrent.futures import ProcessPoolExecutor
    O=sys.argv[1];noms=[(n,q) for n in MOD for q in(0,1,2)];buf=bytearray();H={};
    def met(a):
        global buf
        while len(buf)%4:buf+=b'\0'
        o=len(buf);buf+=a.tobytes();return o
    with ProcessPoolExecutor(4) as p:R=list(p.map(compacte,*zip(*noms),chunksize=1))
    for (n,q),(g,P,N,U,M,C,ao,I) in zip(noms,R):
        e=H.setdefault(n,dict(l=[],K=[]));s=float(np.abs(P).max())
        if q==0:
            e['K']=json.loads(json.dumps(g.K,default=float));e['min']=np.round(P.min(0),2).tolist();e['max']=np.round(P.max(0),2).tolist()
        # les coordonnees se repetent : on les ramene pres de zero, triangle par triangle elles restent continues
        U=np.clip(U*200,-32767,32767);nn=len(P);e['l'].append(dict(n=nn,ni=len(I)*3,s=s,p=met(np.c_[np.round(P/s*32767),M].astype(np.int16)),no=met(np.c_[np.round(N*127),np.round(ao*127)].astype(np.int8)),u=met(np.round(U).astype(np.int16)),c=met(np.c_[np.clip(np.sqrt(np.clip(C,0,1))*255,0,255),np.zeros(nn)].astype(np.uint8)),i=met(I.astype(np.uint16 if nn<65536 else np.uint32).ravel()),i4=int(nn>=65536)))
    j=json.dumps(H,separators=(',',':')).encode();j+=b' '*(-len(j)%4);import gzip;open(O+'/batis.bin','wb').write(gzip.compress(struct.pack('<I',len(j))+j+buf,9))
    for n,e in H.items():print(n,[l['ni']//3 for l in e['l']],e['min'],e['max'],end=' | ')
    print('\n',len(buf)//1024,'Ko',os.path.getsize(O+'/batis.bin')//1024)
