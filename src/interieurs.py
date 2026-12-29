# Les pieces : atelier, auberge du Relais, grande salle de Gao. Memes briques que les maisons, vues du dedans. Sol a y=0
import sys,os,json,struct,gzip,math,numpy as np
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import maisons as ms
from maisons import *
def bandes(L,o,pas):
    # decoupe un mur en travees, l'ouverture garde la sienne
    if not o:k=max(1,round(L/pas));return [(-L/2+L*i/k,-L/2+L*(i+1)/k,0) for i in range(k)]
    p,w=o;a,b=p-w/2-.10,p+w/2+.10;R=[]
    for u,v in((-L/2,a),(b,L/2)):
        if v-u>.3:k=max(1,round((v-u)/pas));R+=[(u+(v-u)*i/k,u+(v-u)*(i+1)/k,0) for i in range(k)]
    return sorted(R+[(a,b,1)])
def piece(g,x,z,w,d,h,o={},murs={},c=BOIS,ce=ENDUIT,pas=2.5,r=.13,toit=1.7,sol=(.20,.125,.072),s=1,appui=.95,noeud=1,axe=None,pc=None):
    a,b=w/2,d/2;g.pousse(x,0,z)
    # plancher : lames de longueurs inegales, joints decales
    nl=round((d+.3)/.205);la=(d+.3)/nl;cc=np.array(sol)
    for j in range(nl):
        z0=-b-.15+(j+.5)*la;x0=-a-.15-g.r.uniform(0,2.4)
        while x0<a+.15:
            L=g.r.uniform(2.1,4.2);u,v=max(x0,-a-.15),min(x0+L,a+.15);x0+=L
            if v-u>.05:g.poutre((u+.0025,-.02+g.r.normal(0,.0012),z0),(v-.0025,-.02+g.r.normal(0,.0012),z0),la-.007,.034,cc*(.86+.28*g.r.random()),k=.03)
    # murs : parcourus pour que la face regarde vers l'interieur
    COT={'n':(lambda u:(u,-b),-1),'s':(lambda u:(u,b),1),'o':(lambda u:(-a,u),1),'e':(lambda u:(a,u),-1)}
    PT=set()
    for k,(f,sg) in COT.items():
        L=w if k in 'ns' else d;B=bandes(L,o.get(k),pas);t=murs.get(k,['m']);nm=0
        for i,(u,v,ou) in enumerate(B):
            A,Q=f(u),f(v);PT|={(round(A[0],3),round(A[1],3)),(round(Q[0],3),round(Q[1],3))};D=np.array(Q)-A;D=D/np.linalg.norm(D)*r*.8;A=np.array(A)+D;Q=np.array(Q)-D
            if sg<0:A,Q=Q,A
            n=np.array([Q[1]-A[1],A[0]-Q[0]]);n=n/np.linalg.norm(n)
            # la face doit regarder le centre de la piece
            if np.dot(n,(A+Q)/2)>0:A,Q=Q,A;n=-n
            if ou:
                y=2.72;g.poutre((A[0],y,A[1]),(Q[0],y,Q[1]),.22,.20,c);baie(g,A,Q,y+.08,h-.30,'m',c,ce,.4,s)
                for q in(A,Q):g.poutre((q[0],0,q[1]),(q[0],y,q[1]),.20,.24,c,haut=(n[0],0,n[1]))
                continue
            ty=t[nm%len(t)];nm+=1;baie(g,A,Q,.10,h-.30,ty,c,ce,appui,s);g.poutre((A[0]+n[0]*.02,.09,A[1]+n[1]*.02),(Q[0]+n[0]*.02,.09,Q[1]+n[1]*.02),.13,.18,c)
            if h>4.1:g.poutre((A[0]+n[0]*.015,h-.95,A[1]+n[1]*.015),(Q[0]+n[0]*.015,h-.95,Q[1]+n[1]*.015),.11,.13,c)
    for X,Z in PT:poteau(g,X,Z,0,h+.02,r,pc or c)
    for z0 in(-b,b):g.poutre((-a-.2,h-.12,z0),(a+.2,h-.12,z0),.22,.28,c,tors=.012)
    for x0 in(-a,a):g.poutre((x0,h-.10,-b-.2),(x0,h-.10,b+.2),.22,.28,c,tors=.012)
    ch=np.array(c)*.72
    if toit:
        # comble ouvert : entraits cintres, poincons, pannes, chevrons ronds, voliges
        ax=axe or('x' if w>=d else 'z');LL,PP=(w,d) if ax=='x' else(d,w);T=PP/2;P=(lambda u,y,v:(u,y,v)) if ax=='x' else(lambda u,y,v:(v,y,u));dv=(lambda u,y,v:(u,y,v)) if ax=='x' else(lambda u,y,v:(v,y,u));H=toit;ye=lambda v:h+.10+H*(1-abs(v)/T)**1.12
        n=max(2,round(LL/3.3))
        for i in range(n+1):
            u=-LL/2+LL*i/n
            if 0<i<n or 1:
                t=np.linspace(-1,1,9);yc=h+.02+.16*(1-t**2);R_=.15
                for j in range(8):g.rondin(P(u,yc[j],t[j]*T),P(u,yc[j+1],t[j+1]*T),R_*(1+.10*(1-t[j]**2)),R_*(1+.10*(1-t[j+1]**2)),c,n=10,bouts=False,k=.0)
                g.rondin(P(u,h+.15,0),P(u,ye(0)-.12,0),.10,.085,c,n=9)
                for q in(-.5,.5):
                    v=q*T;g.rondin(P(u,h+.12,v),P(u,ye(v)-.14,v),.085,.075,c,n=8)
                y2=ye(.5*T)-.20;g.rondin(P(u,y2,-.5*T-.25),P(u,y2,.5*T+.25),.095,.095,c,n=9)
                for v in(0,-.5*T,.5*T):g.poutre(P(u,ye(v)-.21,v-.34),P(u,ye(v)-.21,v+.34),.12,.10,(.09,.20,.17) if noeud==2 else c)
        for v in(0,-.5*T,.5*T,-.97*T,.97*T):g.rondin(P(-LL/2-.2,ye(v)-.10,v),P(LL/2+.2,ye(v)-.10,v),.085,.085,c,n=9,seg=4,flou=.03)
        V=np.linspace(0,1,7)
        for sg in(-1,1):
            nb=int(LL/.42)
            for i in range(nb+1):
                u=-LL/2+LL*i/nb
                for j in range(3):v0,v1=sg*T*(1-j/3),sg*T*(1-(j+1)/3);g.rondin(P(u,ye(v0)+.01,v0),P(u,ye(v1)+.01,v1),.040,.040,ch,n=6,bouts=False,k=.1)
            for j in range(6):
                v0,v1=sg*T*(1-V[j]),sg*T*(1-V[j+1]);p0,p1=np.array(P(-LL/2-.2,ye(v0)+.065,v0)),np.array(P(-LL/2-.2,ye(v1)+.065,v1));m=p1-p0;lg=np.linalg.norm(m);m/=lg;U=np.array(dv(1,0,0),float);N=np.cross(U,m);N=N if N[1]<0 else -N;g.planches(p0,U,m,N,LL+.4,lg,.30,.02,ch*.9,rel=.002)
        # pignons
        for sg in(-1,1):
            v=np.linspace(-T,T,11);yt=np.array([ye(q) for q in v])+.05;P0=np.stack([P(sg*LL/2,h,q) for q in v]);P1=np.stack([P(sg*LL/2,y,q) for y,q in zip(yt,v)]);N=np.array(dv(-sg,0,0),float);Q=np.stack([P0,(P0+P1)/2,P1]);nn=np.cross(Q[1,5]-Q[0,5],Q[0,6]-Q[0,5]);U=np.stack([np.c_[v,np.full(11,h)],np.c_[v,(yt+h)/2],np.c_[v,yt]]);i=np.arange(33).reshape(3,11);A_,B_,C_,D_=i[:-1,:-1].ravel(),i[1:,:-1].ravel(),i[1:,1:].ravel(),i[:-1,1:].ravel();g.met(Q.reshape(-1,3),np.tile(N,(33,1)),U.reshape(-1,2),8,np.array(ce)*.8,np.concatenate([np.c_[A_,B_,C_],np.c_[A_,C_,D_]]))
    else:
        n=max(2,round(d/1.3));g.planches((-a-.1,h+.05,-b-.1),(1,0,0),(0,0,1),(0,-1,0),w+.2,d+.2,.26,.03,ch,rel=.003)
        for i in range(n+1):z0=-b+d*i/n;g.poutre((-a,h-.07,z0),(a,h-.07,z0),.17,.21,c,tors=.012)
    g.tire()
def rouleau(g,x,y,z,ry,w=.72,h=1.55,genre=0):
    # rouleau peint : montagnes d'encre, ou un grand signe a nous
    g.pousse(x,0,z,ry);u,t=np.meshgrid(np.linspace(-w/2,w/2,5),np.linspace(0,1,9),indexing='ij');gal=.012*np.sin(t*3.1);g.nappe(np.stack([u,y-h*t,.012+gal],-1),np.dstack([u,h*t]),18,(.30,.25,.17));g.nappe(np.stack([u*.80,y-.16-(h-.38)*t,.016+gal],-1),np.dstack([u,h*t]),18,(.64,.57,.44))
    for q,r in((y,.018),(y-h,.026)):g.rondin((-w/2-.05,q,.02),(w/2+.05,q,.02),r,r,(.12,.06,.035),17,n=8)
    g.rondin((-w*.3,y,.02),(0,y+.16,.0),.004,.004,(.10,.05,.03),n=4);g.rondin((w*.3,y,.02),(0,y+.16,.0),.004,.004,(.10,.05,.03),n=4)
    W,yb,H=w*.76,y-.16-(h-.38),h-.38
    def trait(P,e,c=(.035,.033,.035),zf=.030):
        P=np.array(P,float)
        for i in range(len(P)-1):g.poutre((P[i,0],P[i,1],zf),(P[i+1,0],P[i+1,1],zf),e[i] if hasattr(e,'__len__') else e,.003,c,17,haut=(0,0,1),bi=0,k=0)
    if genre==0:
        for k,(b0,am,c) in enumerate(((.62,.16,(.30,.29,.27)),(.44,.20,(.18,.175,.17)),(.24,.14,(.07,.07,.07)))):
            n=15;xs=np.linspace(-W/2,W/2,n);ys=yb+H*(b0+am*(np.abs(np.sin(xs*7/w+k*2.1+ry))**1.6)-.05*g.r.random(n));
            for i in range(n-1):g.met([(xs[i],ys[i],.022+k*.002),(xs[i+1],ys[i+1],.022+k*.002),(xs[i+1],max(yb,ys[i+1]-H*.10),.022+k*.002),(xs[i],max(yb,ys[i]-H*.10),.022+k*.002)],[(0,0,1)]*4,[[0,0]]*4,18,np.array(c)*1.3,[(0,2,1),(0,3,2)]);trait([(xs[i],ys[i]),(xs[i+1],ys[i+1])],.012+.01*g.r.random(),c)
        a=np.linspace(0,TAU,17);cx,cy=W*.2,yb+H*.86;g.met([(cx,cy,.024)]+[(cx+math.cos(q)*.045,cy+math.sin(q)*.045,.024) for q in a],[(0,0,1)]*18,[[0,0]]*18,18,(.50,.05,.03),[(0,i,i+1) for i in range(1,17)])
        x0=-W*.38
        for i in range(4):trait([(x0+.03*i,yb+.02),(x0+.03*i+.02*math.sin(i),yb+H*.22),(x0+.05*i+.03,yb+H*(.30+.05*i))],.007,(.04,.045,.035));[trait([(x0+.04*i,yb+H*(.15+.05*j)),(x0+.04*i+.06*(-1)**j,yb+H*(.12+.05*j))],.010,(.04,.045,.035)) for j in range(4)]
    else:
        m=yb+H*.52;s=W*.42;q={1:[((-.9,.5),(.0,.62),(.9,.58)),((.05,1.0),(.0,.1),(-.75,-.95)),((.05,.1),(.5,-.45),(.95,-.85)),((-.6,-.05),(.55,-.02))],2:[((-.8,.8),(.8,.86)),((0,.86),(-.02,-.8)),((-.7,.1),(-.05,.2)),((.05,.2),(.75,.05)),((-.95,-.85),(.95,-.8))]}[genre]
        for L in q:
            P=np.array(L)*s+[0,m];n=9;t_=np.linspace(0,1,n);Q=np.stack([np.interp(t_,np.linspace(0,1,len(P)),P[:,k]) for k in(0,1)],-1);trait(Q,s*.17*(1-.45*t_[:-1])*(1+.2*np.sin(t_[:-1]*9)))
        g.met([(W*.30,yb+.03,.03),(W*.42,yb+.03,.03),(W*.42,yb+.11,.03),(W*.30,yb+.11,.03)],[(0,0,1)]*4,[[0,0]]*4,18,(.50,.05,.03),[(0,1,2),(0,2,3)])
    g.tire()
def tresse(g,x,y,z,c,n=9,r=.03):
    # piments, ail, oignons seches pendus a une ficelle
    g.rondin((x,y+.25,z),(x,y-n*.055,z),.005,.005,(.35,.28,.16),n=4)
    for i in range(n):
        for k in range(3):a=i*1.3+k*TAU/3;g.pierre(x+math.cos(a)*r*1.1,y-i*.055,z+math.sin(a)*r*1.1,r*1.5,r*1.7,r*1.5,a,c,m=17,cab=.12,k=0,dessous=True,fin=4)
def panier(g,x,y,z,R=.24,h=.22,plein=None):
    for i in range(6):t=i/5;q=np.linspace(0,TAU,15);rr=R*(.72+.28*t**.6);P=np.stack([x+np.cos(q)*rr,np.full(15,y+.02+h*t),z+np.sin(q)*rr],-1);[g.rondin(P[k],P[k+1],.016,.016,(.42,.31,.16),14,n=5,bouts=False) for k in range(14)]
    q=np.linspace(0,TAU,13);t=np.linspace(0,1,5);rr=R*(.72+.28*t**.6)-.006;g.nappe(np.stack([x+np.cos(q)*rr[:,None],np.broadcast_to(y+.01+h*t[:,None],(5,13)),z+np.sin(q)*rr[:,None]],-1),np.dstack([np.broadcast_to(q*.3,(5,13)),np.broadcast_to(t[:,None]*.2,(5,13))]),14,(.30,.21,.11),ferme=True)
    if plein:
        for i in range(13):a=g.r.random()*TAU;d=R*.72*math.sqrt(g.r.random());g.pierre(x+math.cos(a)*d,y+h*.92+g.r.random()*.04,z+math.sin(a)*d,.10,.09,.10,a,plein,m=17,cab=.06,k=0,dessous=True,fin=5)
def tonneau(g,x,z,a=0,h=.92,r=.33):
    # douves cintrees, trois cercles de fer, couvercle
    n=14;t=np.linspace(0,1,6);R=r*(.80+.20*np.sin(np.pi*t))
    for i in range(n):
        u0,u1=a+i/n*TAU+.012,a+(i+1)/n*TAU-.012;an=np.linspace(u0,u1,3);c=np.array((.20,.115,.06))*(.8+.4*g.r.random());g.nappe(np.stack([x+np.cos(an)*R[:,None],np.broadcast_to((h*t)[:,None],(6,3)),z+np.sin(an)*R[:,None]],-1),np.dstack([np.broadcast_to(an*r,(6,3)),np.broadcast_to((h*t)[:,None],(6,3))]),6,c,inv=True)
    for y in(.10,.34,.60,.83):q=r*(.80+.20*math.sin(math.pi*y/h))+.006;g.rondin((x,y-.022,z),(x,y+.022,z),q,q,(.07,.065,.06),17,n=18,bouts=False)
    g.rondin((x,h-.05,z),(x,h-.03,z),r*.79,r*.79,(.22,.13,.07),6,n=14)
def lampion(g):
    # corps galbe tendu de papier rouge, cerces, coiffes de bois, gland de soie
    n=22;t=np.linspace(0,1,11);an=np.linspace(0,TAU,n+1);R=.075+.145*np.sin(np.pi*np.clip(t*.92+.04,0,1))**.62;rr=R[:,None]*(1+.018*np.cos(an*11));Y=-.17+.36*t;g.nappe(np.stack([np.cos(an)*rr,np.broadcast_to(Y[:,None],rr.shape),np.sin(an)*rr],-1),np.dstack([np.broadcast_to(an*.3,rr.shape),np.broadcast_to(t[:,None],rr.shape)]),18,(.62,.085,.035),ferme=True,inv=True)
    for y,r in((-.185,.095),(.20,.095)):g.rondin((0,y-.02,0),(0,y+.02,0),r,r,(.10,.045,.03),17,n=16)
    for y,r in((-.20,.07),(.215,.05)):g.rondin((0,y-.02,0),(0,y+.02,0),r,r,(.42,.28,.08),17,n=14)
    g.rondin((0,.22,0),(0,2.2,0),.006,.006,(.05,.03,.02),17,n=5,bouts=False);g.rondin((0,-.21,0),(0,-.27,0),.008,.008,(.5,.10,.05),17,n=5);g.rondin((0,-.26,0),(0,-.30,0),.022,.026,(.42,.28,.08),17,n=9)
    for i in range(14):a=i/14*TAU;g.rondin((math.cos(a)*.016,-.29,math.sin(a)*.016),(math.cos(a)*.026,-.46,math.sin(a)*.026),.0045,.003,(.45,.05,.035),17,n=4,bouts=False)
def atelier(g):
    piece(g,0,0,16,11,3.6,dict(s=(2,2.2)),dict(n=['mb','fr','f','f','f','mb'],s=['mb','m','m'],o=['mb','f','m','mb'],e=['m','mb','f','m']),c=BOIS,ce=(.58,.50,.39),toit=1.9,s=1)
    garni_atelier(g)
    # etagere murale, cordes et outils pendus
    for y in(1.55,2.05):g.poutre((3.6,y,-5.18),(7.4,y,-5.18),.30,.045,(.24,.16,.09),haut=(0,1,0))
    for i in range(9):x=3.8+i*.42;L=g.r.uniform(.25,.5);g.rondin((x,1.50,-5.12),(x+g.r.normal(0,.01),1.50-L,-5.10),.014,.016,(.33,.22,.12),n=6);g.poutre((x-.06,1.50-L-.03,-5.10),(x+.06,1.50-L-.03,-5.10),.04,.06,(.14,.14,.15),17)
    for i in range(7):g.pierre(3.9+i*.5,2.05+.12,-5.17,.22+.1*g.r.random(),.18,.16,g.r.random(),(.33,.33,.31),cab=.12)
def garni_atelier(g):
    rouleau(g,-7.83,2.75,1.3,math.pi/2,.8,1.7,0);rouleau(g,7.83,2.7,2.7,-math.pi/2,.62,1.5,2);rouleau(g,4.6,2.75,5.33,math.pi,.7,1.6,0);rouleau(g,-6.9,2.7,5.33,math.pi,.6,1.5,1)
    for i,(x,c) in enumerate(((-1.6,(.42,.03,.015)),(-1.35,(.42,.03,.015)),(-1.0,(.62,.56,.44)),(-.7,(.46,.24,.08)))):tresse(g,x,3.05,-5.2,c,8+i)
    panier(g,-1.9,0,-4.9,.27,.26,(.50,.30,.08));panier(g,-1.25,0,-5.0,.22,.20,(.20,.28,.07));g.jarre(-.65,0,-5.0,.55,.24,(.17,.10,.06));g.jarre(-.1,0,-5.05,.42,.19,(.11,.13,.12));g.buches(6.9,0,4.7,1.5,.7,.35) if hasattr(g,'buches') else None
def garni_auberge(g):
    for x,z,ry,k in((-8.33,-1.2,math.pi/2,0),(8.33,3.4,-math.pi/2,0),(-8.33,3.7,math.pi/2,1),(4.6,5.83,math.pi,2),(-2.62,-14.2,math.pi/2,0),(2.62,-10.6,-math.pi/2,1),(-2.62,-25.6,math.pi/2,2),(2.62,-20.4,-math.pi/2,0),(4.0,-49.65,0,0),(-7.6,-49.65,0,1),(-11.83,-35.6,math.pi/2,0),(-11.83,-44.4,math.pi/2,2),(-4.4,-30.35,math.pi,0),(6.6,-30.35,math.pi,1)):rouleau(g,x,2.75 if z>-30 or z<-30 and abs(x)<3 else 3.1,z,ry,.74,1.65,k)
    for i in range(9):tresse(g,-7.0+i*.55,3.35,-5.55,[(.42,.03,.015),(.60,.54,.42),(.46,.24,.08)][i%3],7+i%4)
    for i in range(7):tresse(g,11.35,3.7,-46+i*1.35,[(.42,.03,.015),(.60,.54,.42),(.46,.24,.08)][(i*2)%3],8+i%3)
    for x,z,c in((7.7,-5.3,(.50,.30,.08)),(7.0,-5.4,(.20,.28,.07)),(-11.3,-38.9,(.48,.10,.04)),(-11.2,-39.6,None),(2.3,-7.1,(.50,.42,.25)),(-2.3,-17.6,None)):panier(g,x,0,z,.27,.25,c)
    for x,z in((-7.9,-3.6),(-7.7,-4.2),(11.3,-31.9),(10.8,-32.1),(-11.3,-49.0),(2.35,-24.4)):g.jarre(x,0,z,g.r.uniform(.45,.72),g.r.uniform(.2,.29),[(.17,.10,.06),(.10,.13,.12),(.27,.20,.13)][int(g.r.integers(3))])
def auberge(g):
    garni_auberge(g)
    for x,z,a in((3.4,-5.2,0),(4.1,-5.3,1),(-10.4,-48.9,2),(10.8,-48.7,1)):tonneau(g,x,z,a)
    for k in range(5):tonneau(g,-11.2+(k%2)*.1,-47.8+k*.78,k)
    R=(.115,.062,.036);LQ=(.17,.040,.028)
    piece(g,0,0,17,12,4.0,dict(s=(0,2.4),n=(0,2.4)),dict(s=['mb','f','f'],n=['mb','m','m'],o=['f','mb','f','mb','m'],e=['mb','f','mb','f','m']),c=R,ce=(.46,.385,.28),toit=1.9,pc=LQ,s=2,noeud=2)
    piece(g,0,-18,5.6,23.65,3.3,dict(s=(0,2.4),n=(0,2.4)),dict(o=['mb','t','mb','mb','t','mb','t','mb','mb'],e=['t','mb','mb','t','mb','t','mb','mb','t'],s=['m'],n=['m']),c=(.095,.052,.032),ce=(.42,.34,.24),toit=0,pc=LQ,s=1)
    piece(g,0,-40,24,19.65,4.8,dict(s=(0,2.4),n=(8,2.2)),dict(s=['mb','f','mb','f'],n=['f','mb','f','mb'],o=['f','mb','f','f','mb','f','m','m'],e=['mb','mb','mb','mb']),c=R,ce=(.36,.29,.205),toit=2.5,pc=LQ,s=2,noeud=2,r=.16)
    for x in(-6.6,6.6):
        for z in(-36.6,-43.4):poteau(g,x,z,0,5.6,.19,LQ)
    # comptoir de la salle et comptoir du hall, etageres a jarres
    for x,z,L,ry in((10.9,-42,9,math.pi/2),(-4.9,-2.2,4.2,0)):
        g.pousse(x,0,z,ry);g.planches((-L/2,.05,.38),(1,0,0),(0,1,0),(0,0,1),L,.98,.20,.035,(.24,.10,.055));g.planches((-L/2,.05,-.38),(1,0,0),(0,1,0),(0,0,-1),L,.98,.20,.035,(.24,.10,.055))
        for s in(-1,1):g.planches((s*L/2,.05,-.38),(0,0,1),(0,1,0),(s,0,0),.76,.98,.2,.035,(.24,.10,.055))
        g.poutre((-L/2-.1,1.09,0),(L/2+.1,1.09,0),.95,.09,(.16,.085,.05));g.poutre((-L/2-.03,.10,0),(L/2+.03,.10,0),.88,.14,(.13,.06,.04));g.tire()
    for y in(1.5,2.1,2.7):
        g.poutre((11.72,y,-46.4),(11.72,y,-37.6),.34,.05,(.20,.11,.06))
        for i in range(11):
            if g.r.random()<.86:h=g.r.uniform(.24,.42);g.jarre(11.70,y+.025,-46+i*.8+g.r.normal(0,.05),h,g.r.uniform(.10,.15),[(.18,.10,.06),(.10,.13,.12),(.30,.23,.15)][int(g.r.integers(3))])
    for y in(1.4,2.0):
        g.poutre((-7.2,y,-5.72),(-2.4,y,-5.72),.32,.05,(.20,.11,.06))
        for i in range(7):h=g.r.uniform(.22,.38);g.jarre(-6.9+i*.7,y+.025,-5.72,h,g.r.uniform(.09,.14),[(.18,.10,.06),(.10,.13,.12),(.30,.23,.15)][int(g.r.integers(3))])
    # escalier de bois du hall, contre le mur est
    for i in range(11):g.poutre((7.75,.13+i*.21,2.6-i*.30),(6.35,.13+i*.21,2.6-i*.30),.34,.06,(.24,.14,.08));g.poutre((7.75,.03+i*.21,2.46-i*.30),(6.35,.03+i*.21,2.46-i*.30),.03,.20,(.18,.10,.06))
    for x in(6.33,7.77):g.poutre((x,0,2.75),(x,2.4,-.68),.07,.26,R)
    for i in range(6):g.rondin((6.33,.2+i*.42,2.55-i*.6),(6.33,1.05+i*.42,2.55-i*.6),.03,.03,R,n=7)
    g.rondin((6.33,1.05,2.6),(6.33,3.2,-.48),.04,.04,R,n=8)
def salle(g):
    N=(.075,.028,.022);O=(.52,.34,.10)
    piece(g,0,.5,25,30,6.0,dict(s=(0,3.2)),dict(s=['t','mb','mb','t'],n=['mb'],o=['mb','f','f','f','mb'],e=['mb','f','f','f','mb']),c=(.085,.040,.028),ce=(.24,.185,.135),pc=(.16,.032,.024),pas=2.9,r=.18,toit=3.2,s=2,noeud=2,sol=(.13,.075,.05),appui=1.25,axe='z')
    for z,k in((-8,0),(8.4,1),(12.8,0)):rouleau(g,-12.33,4.4,z,math.pi/2,1.0,2.5,k);rouleau(g,12.33,4.4,z,-math.pi/2,1.0,2.5,(k+1)%3)
    # colonnes laquees, cerclees, un dragon de bronze enroule sur les quatre du fond
    for x in(-6.6,6.6):
        for q,z in enumerate((-8.6,-2.8,3.0,8.8)):
            g.rondin((x,-.02,z),(x,.18,z),.62,.56,(.30,.29,.28),10,n=18,galbe=.03);g.rondin((x,.18,z),(x,.42,z),.46,.40,(.30,.29,.28),10,n=18,galbe=.05);g.rondin((x,.40,z),(x,6.6,z),.34,.32,(.27,.030,.022),17,n=20,seg=6,galbe=.01,k=.04)
            for y in(.62,.74,5.2,5.32):g.rondin((x,y-.03,z),(x,y+.03,z),.365,.365,O,17,n=20)
            if q<2:
                t=np.linspace(0,1,64);an=t*TAU*2.6+(0 if x<0 else math.pi);rr=.40+.02*np.sin(t*40);P=np.stack([x+np.cos(an)*rr,1.0+t*3.6,z+np.sin(an)*rr],-1);e=.085*np.sin(np.clip(t*1.08,0,1)*math.pi)**.45*(1-.45*t)+.012
                for i in range(63):g.rondin(P[i],P[i+1],e[i],e[i+1],O,17,n=8,bouts=False,k=.02)
                for i in range(2,60,2):# crete
                    c0=P[i];u=np.array([math.cos(an[i]),0,math.sin(an[i])]);dd=nrm(P[i+1]-P[i]);g.met([c0+u*e[i]*.8-dd*.05,c0+u*e[i]*.8+dd*.05,c0+u*(e[i]+.09)-dd*.03],[np.cross(u,dd)]*3,[[0,0],[.1,0],[0,.1]],17,O,[(0,1,2)])
                h0=P[-1];u=np.array([math.cos(an[-1]),0,math.sin(an[-1])]);tg=nrm(P[-1]-P[-4]);g.pierre(*(h0+tg*.10+u*.03),.17,.17,.26,-an[-1],O,m=17,cab=.05,k=0,dessous=True,fin=7)
                for s in(-1,1):b=nrm(np.cross(tg,u));p=h0+tg*.12+b*s*.06+v3(0,.06,0);g.rondin(p,p-tg*.22+v3(0,.16,0)+b*s*.05,.018,.006,O,17,n=6);p=h0+tg*.24+b*s*.05;g.rondin(p,p+u*.18+b*s*.10-v3(0,.08,0),.008,.003,O,17,n=5)
    # estrade, marches, paravent ajoure, trone
    g.murpierre((-5.2,-9.4),(5.2,-9.4),0,.34,.3,.17,.6,(.26,.25,.24));g.murpierre((-5.2,-14.3),(-5.2,-9.4),0,.34,.3,.17,.6,(.26,.25,.24));g.murpierre((5.2,-9.4),(5.2,-14.3),0,.34,.3,.17,.6,(.26,.25,.24));g.planches((-5.3,.32,-14.35),(1,0,0),(0,0,1),(0,1,0),10.6,5.05,.24,.03,(.16,.07,.045))
    g.pierre(0,.08,-9.0,3.4,.18,.5,0,(.31,.30,.29),k=.05,cab=.03,fin=6)
    for x in(-3.6,-1.2,1.2,3.6):
        g.treillis((x-1.14,-14.0),(x+1.14,-14.0),.50,3.4,(.22,.05,.03),motif=1 if abs(x)<2 else 2,pas=.21,papier=(.34,.215,.07));g.poutre((x-1.12,1.95,-14.0),(x+1.12,1.95,-14.0),2.80,.02,(.40,.25,.08),17,haut=(0,1,0),bi=0,k=0);g.poutre((x-1.2,.35,-14.0),(x-1.2,3.7,-14.0),.11,.11,N);
    g.poutre((4.8,.35,-14.0),(4.8,3.7,-14.0),.11,.11,N);g.poutre((-5.1,3.62,-14.0),(5.1,3.62,-14.0),.16,.22,N);g.poutre((-5.3,3.80,-14.0),(5.3,3.80,-14.0),.30,.07,O,17)
    g.pousse(0,.35,-12.6);g.poutre((-.62,.46,0),(.62,.46,0),.72,.10,N);
    for s in(-1,1):
        for zz in(-.30,.30):g.poutre((s*.55,0,zz),(s*.55,.46,zz),.10,.10,N)
        g.poutre((s*.58,.78,-.32),(s*.58,.74,.38),.09,.07,N);g.poutre((s*.58,.46,.30),(s*.58,.76,.30),.07,.07,N);g.rondin((s*.58,.74,.36),(s*.58,.74,.46),.06,.05,O,17,n=10)
    g.planches((-.55,.52,-.33),(1,0,0),(0,1,0),(0,0,1),1.1,1.05,.22,.05,(.20,.035,.026),m=17);g.poutre((-.70,1.62,-.33),(.70,1.62,-.33),.12,.14,N);g.rondin((-.70,1.62,-.33),(-.86,1.74,-.33),.05,.03,O,17,n=8);g.rondin((.70,1.62,-.33),(.86,1.74,-.33),.05,.03,O,17,n=8);g.pierre(0,1.15,-.27,.36,.36,.05,0,O,m=17,cab=.05,k=0,fin=7);g.tire()
    # tentures qui tombent des poutres
    for x,z,ry in((-9.6,-2.8,math.pi/2),(9.6,-2.8,-math.pi/2),(-9.6,3.0,math.pi/2),(9.6,3.0,-math.pi/2),(-3.4,-13.2,0),(3.4,-13.2,0)):
        g.pousse(x,0,z,ry);u,t=np.meshgrid(np.linspace(-.55,.55,13),np.linspace(0,1,10),indexing='ij');P=np.stack([u*(1-.06*t),5.4-3.5*t-.12*np.abs(u)*t*-1,.05*np.sin(u*9+t*2)*t+.03*np.sin(t*7)],-1)
        for inv in(False,True):g.nappe(P,np.dstack([u,t*3.5]),8,(.135,.046,.036),inv=inv)
        g.rondin((-.64,5.42,0),(.64,5.42,0),.03,.03,N,n=8);
        for i in range(5):a0=i/5*TAU;a1=a0+.9;[g.rondin((math.cos(p)*.30,3.9+math.sin(p)*.30,.09),(math.cos(p+.23)*.30,3.9+math.sin(p+.23)*.30,.09),.016,.016,O,17,n=5,bouts=False) for p in np.linspace(a0,a1-.23,4)]
        g.tire()
    # vasques de feu
    for x in(-3.9,3.9):
        for z in(-7.0,9.6):
            for k in range(3):a=k*TAU/3+.5;g.rondin((x+math.cos(a)*.36,0,z+math.sin(a)*.36),(x+math.cos(a)*.13,.82,z+math.sin(a)*.13),.028,.022,(.10,.09,.08),17,n=7)
            t=np.linspace(0,1,7);an=np.linspace(0,TAU,19);R=np.array([.10,.24,.34,.40,.42,.40,.36]);Y=np.array([.78,.80,.86,.95,1.05,1.05,.99]);g.nappe(np.stack([x+np.cos(an)*R[:,None],np.broadcast_to(Y[:,None],(7,19)),z+np.sin(an)*R[:,None]],-1),np.dstack([np.broadcast_to(an*.3,(7,19)),np.broadcast_to(t[:,None],(7,19))]),17,(.11,.09,.075),ferme=True,inv=True)
            for i in range(9):g.pierre(x+g.r.normal(0,.13),1.0+g.r.random()*.05,z+g.r.normal(0,.13),.14,.10,.12,g.r.random()*6,(.05,.035,.03),cab=.15)
def vantail(g):
    # battant de 1,20 m : planches, traverses, pentures de fer, clous, anneau
    c=(.21,.085,.05)
    for n in(1,-1):g.planches((-.59,.02,.012*n),(1,0,0),(0,1,0),(0,0,n),1.18,2.64,.17,.030,c)
    for n in(1,-1):
        for y in(.30,1.34,2.36):
            g.poutre((-.56,y,.055*n),(.56,y,.055*n),.10,.035,(.07,.065,.06),17,haut=(0,0,1))
            for i in range(6):g.rondin((-.48+i*.19,y,.07*n),(-.48+i*.19,y,.088*n),.018,.010,(.10,.09,.08),17,n=7)
        t=np.linspace(0,TAU,13);[g.rondin((.44+math.cos(q)*.075,1.02+math.sin(q)*.075-.06,.085*n),(.44+math.cos(q+.524)*.075,1.02+math.sin(q+.524)*.075-.06,.085*n),.010,.010,(.30,.21,.09),17,n=6,bouts=False) for q in t[:-1]];g.rondin((.44,1.04,.05*n),(.44,1.04,.10*n),.045,.03,(.30,.21,.09),17,n=12)
M=dict(atelier=atelier,auberge=auberge,salle=salle,vantail=vantail,lampion=lampion)
ms.MOD.update({'int_'+k:v for k,v in M.items()})
if __name__=='__main__':
    from concurrent.futures import ProcessPoolExecutor
    O_=sys.argv[1];noms=[('int_'+k,q) for k in M for q in(0,1)];buf=bytearray();H={}
    def met(a):
        while len(buf)%4:buf.extend(b'\0')
        o=len(buf);buf.extend(a.tobytes());return o
    with ProcessPoolExecutor(3) as p:R=list(p.map(ms.compacte,*zip(*noms),chunksize=1))
    for(n,q),(g,P,N_,U,Mt,C,ao,I)in zip(noms,R):
        e=H.setdefault(n[4:],dict(l=[]));s=float(np.abs(P).max());U=np.clip(U*200,-32767,32767);nn=len(P);e['l'].append(dict(n=nn,ni=len(I)*3,s=s,p=met(np.c_[np.round(P/s*32767),Mt].astype(np.int16)),no=met(np.c_[np.round(N_*127),np.round(ao*127)].astype(np.int8)),u=met(np.round(U).astype(np.int16)),c=met(np.c_[np.clip(np.sqrt(np.clip(C,0,1))*255,0,255),np.zeros(nn)].astype(np.uint8)),i=met(I.astype(np.uint16 if nn<65536 else np.uint32).ravel()),i4=int(nn>=65536)))
    j=json.dumps(H,separators=(',',':')).encode();j+=b' '*(-len(j)%4);open(O_+'/salles.bin','wb').write(gzip.compress(struct.pack('<I',len(j))+j+buf,9));print({n:[l['ni']//3 for l in e['l']] for n,e in H.items()},os.path.getsize(O_+'/salles.bin')//1024,'Ko')
