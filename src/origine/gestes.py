"""Bibliotheque de mouvements partagee (heros + ennemis). Repere : f=avant, x=sa gauche, z=haut ; metres."""
from habillage import *
from scipy.spatial.transform import Rotation as Ro
FPS=30;v_=morpho();H,Q=articulations(v_);Z0=H[IB['foot.L']][2];HAN=H[IB['upperleg01.L']][2]-Z0
DG=[i for i,o in enumerate(OS) if o.startswith(('finger','metacarpal'))]
def _mains():
    r={}
    for k in('poing','plat','griffe','index'):
        p=Pose(H,Q)
        for c in'LR':
            if k in('poing','index'):
                poing(p,c)
                if k=='index':
                    for j in(1,2,3): p.R[IB[f'finger2-{j}.{c}']]=rot((1,0,0),0)
            else: doigts(p,c,**(OUVERT if k=='griffe' else PLAT))
        r[k]=p.R[DG].copy()
    return r
MAINS=_mains();cotes={c:[j for j,i in enumerate(DG) if OS[i].endswith('.'+c)] for c in'LR'}
E3=lambda a:Ro.from_euler('YXZ',[a[1],a[0],a[2]],degrees=True).as_matrix()       # tangage avant, roulis, lacet
def pose(corps=(0,0,0),dep=(0,0,0),buste_=(0,0,0),tete=(0,0,0),pieds=None,jambes_=None,L=None,R=None,ml='poing',mr='poing',epaules=(0,0)):
    """pieds {c:(x,f,z,lacet,tangage[,ecart genou])} en IK, ou jambes_ {c:(cuisse,genou,ecart,cheville)} en direct ; L/R : (x,f,z) relatif a l'epaule, + pole, + direction main, + paume"""
    p=Pose(H,Q);p.depl=np.array([dep[0],-dep[1],dep[2]],float);buste(p,buste_,tete,(0,0,0));p.R[0]=E3(corps)
    for c,s in(('L',1),('R',-1)): p.tourne('clavicle.'+c,(0,1,0),-s*epaules[0]);p.tourne('clavicle.'+c,(0,0,1),-s*epaules[1])
    if pieds:
        for c,q in pieds.items():
            x,f,z,la,ta=q[:5];s=1 if c=='L' else -1;y=np.radians(la);d=np.array([np.sin(y),-np.cos(y),0]);ik(p,'upperleg01.'+c,'lowerleg01.'+c,'foot.'+c,np.array([x,-f,Z0+z]),d+[s*(q[5] if len(q)>5 else .12),0,.1])
            i=IB['foot.'+c];d0=Q[i]-H[i];d0=n_([d0[0],d0[1],0]);a=np.degrees(np.arctan2(np.cross(d0,d)[2],d0@d));p.oriente('foot.'+c,rot(np.cross([0,0,1.],d),ta)@rot((0,0,1),a))
    if jambes_:
        for c,(cu,ge,ec,ch) in jambes_.items(): s=1 if c=='L' else -1;p.R[IB['upperleg01.'+c]]=rot((0,1,0),-s*ec)@rot((1,0,0),-cu);p.R[IB['lowerleg01.'+c]]=rot((1,0,0),ge);p.R[IB['foot.'+c]]=rot((1,0,0),ch)
    for c,a,m in(('L',L,ml),('R',R,mr)):
        j=[DG[k] for k in cotes[c]];p.R[j]=MAINS[m][cotes[c]]
        if a is None: a=((.10 if c=='L' else -.10,.02,-.52),)
        s=1 if c=='L' else -1;o=np.array([a[0][0],-a[0][1],a[0][2]],float);po=np.array(a[1],float) if len(a)>1 and a[1] is not None else np.array([s*.6,-.8,-.5]);po=po*[1,-1,1];ep=(p.glob()[IB['upperarm01.'+c]]@np.r_[H[IB['upperarm01.'+c]],1])[:3]
        if corps!=(0,0,0): W=E3(corps);o,po=W@o,W@po
        ik(p,'upperarm01.'+c,'lowerarm01.'+c,'wrist.'+c,ep+o,po)
        if len(a)>3: main(p,c,np.array(a[2],float)*[1,-1,1],np.array(a[3],float)*[1,-1,1])
    return p
ez=lambda x:(lambda t:t*t*(3-2*t))(np.clip(x,0,1))
def bake(K,duree,boucle=False,retard=1.):
    """K : liste (t,pose,'d'oux|'v'if). Interpolation locale, retard le long des chaines."""
    N=int(round(duree*FPS));T=np.arange(N+1)/FPS;qs=[Ro.from_matrix(p.R) for _,p,_ in K];RET_=np.array([{'upperarm01':.018,'lowerarm01':.034,'wrist':.044,'head':-.012,'spine01':.01,'spine02':.008}.get(o.split('.')[0],0) for o in OS])*retard;RR=np.zeros((N+1,len(OS),3,3));D=np.zeros((N+1,3))
    for f,t in enumerate(T):
        def ou(tt):
            if tt<=K[0][0]: return 0,0.
            for k in range(len(K)-1):
                a,b=K[k][0],K[k+1][0]
                if tt<b: x=(tt-a)/(b-a);return k,(1-(1-x)**2.6 if K[k+1][2]=='v' else x**2 if K[k+1][2]=='a' else ez(x))
            return len(K)-2,1.
        k,x=ou(t);D[f]=K[k][1].depl*(1-x)+K[k+1][1].depl*x;I=[ou(t-r) for r in RET_]
        for g in set(i[0] for i in I):
            m=[j for j,i in enumerate(I) if i[0]==g];e=np.array([I[j][1] for j in m]);a=qs[g][m];b=qs[g+1][m];RR[f,m]=(a*Ro.from_rotvec((a.inv()*b).as_rotvec()*e[:,None])).as_matrix()
    if boucle: RR[-1],D[-1]=RR[0],D[0]
    return RR,D
def cycle(fn,duree):
    N=int(round(duree*FPS));P=[fn(k/N) for k in range(N)];P.append(P[0]);return np.array([p.R for p in P]),np.array([p.depl for p in P])
def pas(u,v,T,appui,leve,talon=18,pointe=35,av=None):
    """pied : u phase, v vitesse, T duree du cycle, appui = part au sol. Renvoie f,z,tangage. Au sol, il recule exactement a la vitesse du corps."""
    u%=1;A=v*T*appui;av=A/2 if av is None else av
    if u<appui: x=u/appui;return av-A*x,(.0 if x<.7 else .055*((x-.7)/.3)**2),(-talon*(1-x/.18) if x<.18 else 0 if x<.6 else pointe*((x-.6)/.4)**1.5)
    x=(u-appui)/(1-appui);e=x*x*(3-2*x);return av-A+A*e,.055*(1-x)**2+leve*np.sin(np.pi*x**.85),pointe*(1-x)**1.3-talon*x**2.5
def marche(v=1.55,T=1.06,fier=1.,voute=0.):
    def f(u):
        P={};c2=np.cos(2*np.pi*u);
        for c,o,s in(('L',0,1),('R',.5,-1)): a,z,t=pas(u+o,v,T,.62,.075);P[c]=(s*.085,a,z,s*9,t)
        y=np.cos(2*np.pi*(u-.06));L=((.17,-.22*y+.05,-.485+.03*abs(y)),(.75,-.6,-.1));R_=((-.17,.22*y+.05,-.485+.03*abs(y)),(-.75,-.6,-.1));return pose(corps=(3,1.6*np.sin(2*np.pi*u),7*y),dep=(.018*np.sin(2*np.pi*u),0,-.030-.016*np.cos(4*np.pi*u-.6)),buste_=(1-2*fier+13*voute,(-1.5-3*voute)*np.sin(2*np.pi*u),-13*y),tete=(2-9*voute,0,6*y),pieds=P,L=L,R=R_,ml='griffe' if fier<.5 else 'poing',epaules=(2*fier,-2*fier))
    return cycle(f,T)
def course(v=5.4,T=.68,panique=0.,recul=0):
    def f(u):
        P={}
        for c,o,s in(('L',0,1),('R',.5,-1)): a,z,t=pas(u+o,v,T,.36,.20 if v<7 else .27,8,48,av=v*T*.36*.42);P[c]=(s*.065,a,z,s*4,t)
        y=np.cos(2*np.pi*(u-.03));am=.23 if v<7 else .28
        if panique: L=((.20,.22-.10*y,.02+.10*np.sin(4*np.pi*u)),(.9,-.2,-.6));R_=((-.20,.22+.10*y,.02-.10*np.sin(4*np.pi*u)),(-.9,-.2,-.6))
        else: L=((.10+.03*y,.10-am*y,-.27+.11*(-y)),(.55,-1,-.3));R_=((-.10+.03*y,.10+am*y,-.27+.11*y),(-.55,-1,-.3))
        return pose(corps=(9 if v<7 else 14,1.5*np.sin(2*np.pi*u),11*y),dep=(0,.02,-.075+.032*np.cos(4*np.pi*(u-.18)+np.pi)),buste_=(7+4*(v>7)-6*panique,0,-21*y),tete=(-10,0,10*y+14*panique*np.sin(2*np.pi*u)),pieds=P,L=L,R=R_,ml='griffe' if panique else 'poing',mr='griffe' if panique else 'poing')
    return cycle(f,T)
# ---------- poses cles ----------
PG={'L':(.13,.26,0,10,0),'R':(-.17,-.30,0,-48,0)}
gd=lambda **k:pose(**{**dict(corps=(4,0,-28),dep=(0,-.02,-.10),buste_=(6,0,16),tete=(-3,0,14),pieds=PG,L=((-.03,.40,-.03),(.6,-.3,-1),(-.1,.55,.83),(-.18,.95,-.35)),R=((.09,.24,-.12),(-.8,-.2,-.8)),ml='griffe'),**k})
GARDE=gd();res=lambda a,t:np.array([.0])
def fier(s): return pose(corps=(0,0,0),dep=(0,0,-.012-.004*s),buste_=(-3-1.0*s,0,0),tete=(4+.6*s,0,0),pieds={'L':(.14,.02,0,14,0),'R':(-.14,-.02,0,-14,0)},L=((.21,.05,-.475+.004*s),(.9,-.5,0)),R=((-.21,.05,-.475+.004*s),(-.9,-.5,0)),epaules=(3+1.2*s,-3))
def gars(s,peur=0): return pose(dep=(.02,0,-.02-.05*peur),corps=(2,2,8),buste_=(6+10*peur,0,-4),tete=(3-6*peur,0,-4+3*s),pieds={'L':(.13,.05,0,16,0),'R':(-.13,-.05,0,-20,0)},L=((.13,.08,-.49+.005*s),(.8,-.6,0)),R=((-.13,.10,-.485+.005*s),(-.8,-.6,0)),ml='griffe',mr='griffe',epaules=(1*s,2))
eg=lambda **k:pose(**{**dict(corps=(5,0,-24),dep=(0,0,-.085),buste_=(9,0,12),tete=(-6,0,12),pieds={'L':(.13,.20,0,8,0),'R':(-.15,-.22,0,-40,0)},L=((.02,.34,-.02),(.5,-.2,-1)),R=((.06,.24,-.05),(-.6,-.2,-1))),**k})
EG=eg();CLIPS={}
def add(n,rd,**m): CLIPS[n]=dict(R=rd[0],d=rd[1],**m)
def boucle(fn,T,n=3): return cycle(lambda u:fn(np.sin(2*np.pi*u*n/3 if n!=3 else 2*np.pi*u)),T)
if __name__=='__main__':
    add('repos',boucle(fier,3.6));add('garde',cycle(lambda u:gd(dep=(.006*np.sin(2*np.pi*u),-.02,-.10-.008*np.cos(4*np.pi*u)),buste_=(6+.8*np.sin(4*np.pi*u),0,16)),2.4))
    add('marche',marche(),v=1.55);add('course',course(),v=5.4);add('sprint',course(8.6,.60),v=8.6);add('recul',(lambda a:(a[0][::-1],a[1][::-1]))(marche(1.3,1.0,.3)),v=-1.3)
    # --- enchainement
    dD=pose(corps=(7,0,22),dep=(-.01,.10,-.15),buste_=(4,0,26),tete=(-6,0,-44),pieds={'L':(.13,.40,0,4,0),'R':(-.17,-.32,0,-30,28)},R=((.10,.55,.03),(-.8,-.1,-.6)),L=((.05,.10,-.27),(.5,-1,0)))
    aD=gd(corps=(4,0,-44),buste_=(4,0,2),dep=(-.02,-.07,-.13),R=((.0,.04,-.10),(-1,-.6,-.4)));add('coup1',bake([(0,GARDE,'d'),(.09,aD,'d'),(.18,dD,'v'),(.27,dD,'d'),(.52,GARDE,'d')],.52),impact=.17,portee=1.5)
    aC=pose(corps=(5,0,34),dep=(.02,.08,-.16),buste_=(6,-4,20),tete=(-4,0,-46),pieds={'L':(.14,.38,0,14,0),'R':(-.16,-.28,0,-30,20)},L=((.26,-.02,-.08),(1,-.3,.2)),R=((.10,.22,-.05),(-.6,-.2,-1)));dC=pose(corps=(5,0,-40),dep=(-.03,.12,-.14),buste_=(3,4,-30),tete=(-4,0,58),pieds={'L':(.14,.38,0,-30,24),'R':(-.16,-.24,0,-46,0)},L=((-.20,.40,.05),(1,.2,.35)),R=((.10,.20,-.06),(-.6,-.2,-1)));add('coup2',bake([(0,dD,'d'),(.10,aC,'d'),(.20,dC,'v'),(.29,dC,'d'),(.56,GARDE,'d')],.56),impact=.18,portee=1.4)
    aU=pose(corps=(12,0,-44),dep=(-.02,.06,-.27),buste_=(12,-6,-14),tete=(-20,0,44),pieds={'L':(.15,.34,0,6,0),'R':(-.17,-.22,0,-40,0)},L=((-.02,.30,.0),(.6,-.2,-1)),R=((-.08,.02,-.42),(-.5,-1,-.2)));dU=pose(corps=(-6,0,26),dep=(.0,.16,-.02),buste_=(-10,0,22),tete=(4,0,-42),pieds={'L':(.13,.38,0,8,0),'R':(-.13,-.10,.01,-20,38)},R=((.09,.34,.30),(-.4,.2,-1)),L=((.10,.05,-.22),(.6,-1,0)));add('coup3',bake([(0,dC,'d'),(.13,aU,'d'),(.23,dU,'v'),(.34,dU,'d'),(.62,GARDE,'d')],.62),impact=.21,portee=1.35)
    # coup de pied retourne : le corps fait un tour complet
    def kick(t):
        a=-28-360*ez((t-.06)/.46);w=ez((t-.10)/.12)*(1-ez((t-.36)/.16));y=np.radians(a+28);ro=lambda x,f:(x*np.cos(y)+f*np.sin(y)*1,-x*np.sin(y)*1+f*np.cos(y))
        q=ez((t-.04)/.12)*(1-ez((t-.50)/.16));lx,lf=.13*(1-q)+.02*q,.26*(1-q)+.06*q
        d=np.array([-np.sin(np.radians(a)),np.cos(np.radians(a))]);ang=np.radians(-(a+28)-150);kx,kf=.92*w*np.sin(-ang),.92*w*np.cos(ang);x0,f0=ro(-.17,-.30);z=1.02*w;px=x0*(1-w)+kx;pf=f0*(1-w)+kf
        return pose(corps=(4-16*w,-14*w,a),dep=(0,.02*q,-.10+.05*w),buste_=(6+6*w,8*w,16-20*w),tete=(-3,0,14+30*np.sin(np.pi*np.clip((t-.06)/.46,0,1))*-1),pieds={'L':(lx,lf,.012*w,10+ (a+28)*-1*0+ (-(a+28))*0,14*w),'R':(px,pf,z,-48+(a+28),-20*w)},L=((.12,.22,-.10),(.8,-.3,-.7)),R=((-.10,.20,-.14),(-.8,-.3,-.7)))
    N=int(.70*FPS);P=[kick(k/FPS) for k in range(N+1)];add('coup4',(np.array([p.R for p in P]),np.array([p.depl for p in P])),impact=.30,portee=1.9)
    cL=pose(corps=(6,0,-10),dep=(0,-.10,-.24),buste_=(10,0,0),tete=(-14,0,6),pieds={'L':(.14,.24,0,8,0),'R':(-.17,-.30,0,-34,0)},L=((.10,.06,-.24),(.9,-.8,0),(0,.4,.9),(0,1,-.2)),R=((-.10,.06,-.24),(-.9,-.8,0),(0,.4,.9),(0,1,-.2)),ml='griffe',mr='griffe');dL=pose(corps=(9,0,0),dep=(0,.24,-.20),buste_=(4,0,0),tete=(-8,0,0),pieds={'L':(.13,.52,0,4,0),'R':(-.15,-.34,0,-24,34)},L=((-.03,.52,.0),(.8,-.2,-.6),(0,.25,.97),(0,1,-.25)),R=((.03,.52,.0),(-.8,-.2,-.6),(0,.25,.97),(0,1,-.25)),ml='griffe',mr='griffe')
    add('lourd',bake([(0,GARDE,'d'),(.24,cL,'d'),(.34,cL,'d'),(.42,dL,'v'),(.60,dL,'d'),(.92,GARDE,'d')],.92),impact=.41,portee=2.2)
    ld=pose(corps=(3,0,30),dep=(0,.05,-.12),buste_=(2,0,28),tete=(-3,0,-52),pieds={'L':(.13,.30,0,8,0),'R':(-.17,-.30,0,-30,24)},R=((-.04,.55,.08),(-.8,-.1,-.6),(0,1,.1),(0,0,-1)),L=((.14,.02,-.30),(.6,-1,0)),mr='griffe');la=gd(corps=(2,0,-54),buste_=(0,0,-8),R=((-.16,-.12,.18),(-1,-.3,.1)));add('lancer',bake([(0,GARDE,'d'),(.11,la,'d'),(.21,ld,'v'),(.36,ld,'d'),(.58,GARDE,'d')],.58),impact=.18)
    oh=pose(dep=(0,0,-.02),corps=(-6,0,0),buste_=(-10,0,0),tete=(6,0,0),pieds={'L':(.15,.08,0,12,0),'R':(-.15,-.08,0,-18,0)},L=((.10,.08,.50),(.9,-.4,0)),R=((-.10,.08,.50),(-.9,-.4,0)));ob=pose(dep=(0,.06,-.50),corps=(24,0,0),buste_=(22,0,0),tete=(-26,0,0),pieds={'L':(.17,.34,0,12,0),'R':(-.17,-.34,.05,-14,48)},L=((.0,.30,-.40),(.8,-.4,.2)),R=((.0,.32,-.44),(-.8,-.4,.2)));add('onde',bake([(0,GARDE,'d'),(.26,oh,'d'),(.42,ob,'a'),(.74,ob,'d'),(1.12,GARDE,'d')],1.12),impact=.42)
    es=pose(corps=(22,0,-8),dep=(0,.10,-.30),buste_=(16,0,0),tete=(-22,0,0),pieds={'L':(.12,.44,0,4,0),'R':(-.13,-.42,.05,-8,50)},L=((.05,.26,-.12),(.6,-.4,-1)),R=((-.05,.22,-.14),(-.6,-.4,-1)));add('esquive',bake([(0,GARDE,'d'),(.10,es,'v'),(.26,es,'d'),(.42,GARDE,'d')],.42))
    bo=pose(corps=(4,0,-6),dep=(0,-.02,-.12),buste_=(8,0,0),tete=(-6,0,4),pieds=PG,L=((-.16,.30,.05),(.9,.1,-.4)),R=((.16,.33,.02),(-.9,.1,-.4)));add('bouclier',bake([(0,GARDE,'d'),(.10,bo,'v'),(.5,bo,'d')],.5))
    sa=pose(corps=(12,0,0),dep=(0,0,-.32),buste_=(14,0,0),tete=(-18,0,0),pieds={'L':(.12,.05,0,8,10),'R':(-.12,-.05,0,-8,10)},L=((.18,-.30,-.38),(.6,-1,.2)),R=((-.18,-.30,-.38),(-.6,-1,.2)));air=lambda s:pose(corps=(4,0,0),buste_=(-4,0,0),tete=(-2,0,0),jambes_={'L':(58+3*s,82,6,16),'R':(8-3*s,46,8,30)},L=((.34,.12,-.02+.03*s),(.5,-.8,-.4)),R=((-.34,.02,.02-.03*s),(-.5,-.8,-.4)));add('impulsion',bake([(0,sa,'d'),(.16,air(0),'v')],.2));add('air',boucle(air,1.0));add('reception',bake([(0,air(0),'d'),(.07,ob if 0 else sa,'v'),(.16,sa,'d'),(.38,GARDE,'d')],.38))
    pl=lambda s:pose(corps=(58,0,0),buste_=(-10,0,0),tete=(-40,0,0),jambes_={'L':(-4+3*s,14,7,40),'R':(-4-3*s,22,7,40)},L=((.30,-.32,-.22),(.7,-.4,.3)),R=((-.30,-.32,-.22),(-.7,-.4,.3)));add('plane',boucle(pl,1.6))
    ge=pose(dep=(0,.0,-.44),corps=(10,0,0),buste_=(20,0,0),tete=(16,0,0),pieds={'L':(.13,.26,0,6,0),'R':(-.11,-.30,.055,-4,62)},L=((-.02,.30,-.34),(.6,-.5,-.6)),R=((.02,.20,-.42),(-.6,-.8,-.2)),ml='griffe',mr='griffe');add('genou',boucle(lambda s:pose(dep=(0,.0,-.44-.004*s),corps=(10,0,0),buste_=(20+1.5*s,0,0),tete=(16+1*s,0,0),pieds={'L':(.13,.26,0,6,0),'R':(-.11,-.30,.055,-4,62)},L=((-.02,.30,-.34),(.6,-.5,-.6)),R=((.02,.20,-.42),(-.6,-.8,-.2)),ml='griffe',mr='griffe'),3.4))
    # --- disques guides : l'index droit commande, le gauche equilibre ; puis rappel paume ouverte
    vd=lambda s=0:pose(corps=(3,0,26),dep=(0,.02,-.07),buste_=(1,0,16),tete=(-1,0,-40),pieds={'L':(.13,.22,0,6,0),'R':(-.16,-.24,0,-40,0)},R=((.02,.60,.045+.004*s),(-.9,-.1,-.6),(0,1,.02),(0,0,-1)),L=((.15,.05,-.33+.004*s),(.8,-.8,0)),mr='index');add('doigt',boucle(vd,2.4));add('doigt_lance',bake([(0,GARDE,'d'),(.10,la,'d'),(.21,vd(),'v'),(.34,vd(),'d')],.34),impact=.17)
    r1=pose(corps=(-2,0,14),dep=(0,-.04,-.08),buste_=(-4,0,8),tete=(2,0,-20),pieds={'L':(.13,.20,0,6,0),'R':(-.16,-.26,0,-40,0)},R=((-.10,.42,.24),(-.9,-.2,-.6),(-.1,.45,.9),(0,1,-.35)),L=((.12,.40,.16),(.9,-.2,-.6),(.1,.45,.9),(0,1,-.35)),ml='griffe',mr='griffe');r2=pose(corps=(1,0,-6),dep=(0,-.06,-.10),buste_=(2,0,0),tete=(0,0,4),pieds={'L':(.13,.20,0,6,0),'R':(-.16,-.26,0,-40,0)},R=((-.07,.17,-.23),(-.7,-.8,-.2)),L=((.07,.17,-.23),(.7,-.8,-.2)));add('rappel',bake([(0,vd(),'d'),(.16,r1,'d'),(.34,r1,'d'),(.46,r2,'v'),(.62,r2,'d'),(.86,GARDE,'d')],.86),impact=.44)
    # --- ennemis
    add('e_repos',boucle(gars,3.2));add('e_garde',cycle(lambda u:eg(dep=(.015*np.sin(2*np.pi*u),0,-.085+.014*np.cos(4*np.pi*u))),1.2));add('e_marche',marche(1.4,1.0,.0,1.),v=1.4);add('e_course',course(4.4,.70),v=4.4);add('e_fuite',course(5.6,.62,1.),v=5.6)
    ea=eg(corps=(2,0,-52),buste_=(2,0,-10),R=((-.20,-.10,.10),(-1,-.3,.2)));ed=pose(corps=(12,0,26),dep=(0,.14,-.14),buste_=(12,0,26),tete=(-8,0,-46),pieds={'L':(.13,.36,0,4,0),'R':(-.15,-.24,0,-20,30)},R=((.16,.46,.03),(-1,.1,.2)),L=((.04,.14,-.16),(.6,-.6,-.8)));add('e_coup',bake([(0,EG,'d'),(.42,ea,'d'),(.56,ed,'v'),(.76,ed,'d'),(1.1,EG,'d')],1.1),impact=.54,portee=1.5)
    lh=eg(corps=(0,0,-46),buste_=(-4,0,-8),R=((-.12,.02,.34),(-1,-.2,.4)));lb_=pose(corps=(16,0,24),dep=(0,.16,-.20),buste_=(18,0,24),tete=(-14,0,-40),pieds={'L':(.13,.40,0,4,0),'R':(-.15,-.24,0,-20,30)},R=((.22,.36,-.28),(-1,-.2,.3)),L=((.10,.04,-.26),(.6,-1,0)));add('e_lame',bake([(0,EG,'d'),(.45,lh,'d'),(.60,lb_,'v'),(.80,lb_,'d'),(1.15,EG,'d')],1.15),impact=.57,portee=1.7)
    vi=lambda s=0,r=0:pose(corps=(2,0,-12),dep=(0,0,-.05),buste_=(4-r*4,0,12),tete=(0,0,0),pieds={'L':(.15,.14,0,8,0),'R':(-.15,-.16,0,-30,0)},R=((.135,.50-.06*r,.02+.05*r+.004*s),(-.5,-.2,-1),(0,1,.02+.35*r),(1,0,0)),L=((-.17,.46-.05*r,-.005+.05*r+.004*s),(.5,-.2,-1),(-.3,1,0),(-1,0,0)));add('e_vise',boucle(vi,2.));add('e_tir',bake([(0,vi(),'d'),(.05,vi(0,1),'v'),(.26,vi(),'d')],.28),impact=.02)
    t1=eg(corps=(-14,0,20),dep=(0,-.10,-.08),buste_=(-16,8,20),tete=(-20,10,26),L=((.24,.20,-.10),(.7,-.5,-.6)),R=((-.24,.16,-.14),(-.7,-.5,-.6)),ml='griffe',mr='griffe');t2=eg(corps=(14,0,-20),dep=(0,-.12,-.18),buste_=(34,-6,-14),tete=(16,0,-10),L=((-.04,.20,-.34),(.6,-.6,-.6)),R=((.04,.20,-.34),(-.6,-.6,-.6)));add('e_touche1',bake([(0,EG,'d'),(.07,t1,'v'),(.16,t1,'d'),(.46,EG,'d')],.46));add('e_touche2',bake([(0,EG,'d'),(.07,t2,'v'),(.22,t2,'d'),(.56,EG,'d')],.56))
    SOL_=-(HAN+H[0][2]-H[IB['upperleg01.L']][2])*1. ;dos_z=Z0-H[0][2]+.105+.0
    vo=pose(corps=(-46,0,8),dep=(0,-.30,.06),buste_=(18,0,6),tete=(26,0,0),jambes_={'L':(52,26,8,10),'R':(34,44,10,10)},L=((.30,.42,.10),(.6,-.3,-.6)),R=((-.28,.44,.02),(-.6,-.3,-.6)),ml='griffe',mr='griffe');so=pose(corps=(-88,0,10),dep=(0,-.55,dos_z),buste_=(4,0,4),tete=(-6,0,18),jambes_={'L':(14,26,14,30),'R':(2,8,16,34)},L=((.42,-.02,-.18),(.3,-1,-.3)),R=((-.44,-.02,.12),(-.3,-1,-.3)),ml='griffe',mr='griffe');re=pose(corps=(-76,0,8),dep=(0,-.58,dos_z+.05),buste_=(14,0,0),tete=(16,0,0),jambes_={'L':(34,30,12,20),'R':(20,26,14,20)},L=((.40,.12,-.10),(.3,-1,-.3)),R=((-.42,.10,.05),(-.3,-1,-.3)),ml='griffe',mr='griffe')
    add('e_vole',bake([(0,EG,'d'),(.12,vo,'v'),(.38,so,'a'),(.50,re,'v'),(.66,so,'a'),(.8,so,'d')],.8));ac=pose(dep=(0,.10,-.46),corps=(12,0,10),buste_=(26,8,0),tete=(26,10,0),pieds={'L':(.14,.02,.05,6,58),'R':(-.14,-.10,.05,-10,62)},L=((.08,.06,-.46),(.8,-.6,0)),R=((-.08,.06,-.46),(-.8,-.6,0)),ml='griffe',mr='griffe');ven=pose(corps=(90,0,14),dep=(0,.50,dos_z+.015),buste_=(0,0,-6),tete=(-4,0,-52),jambes_={'L':(3,4,14,52),'R':(16,30,20,50)},L=((.34,.10,.36),(.8,-.5,.2)),R=((-.36,.06,-.16),(-.5,-.4,-.2)),ml='griffe',mr='griffe');add('e_mort',bake([(0,t2,'d'),(.34,ac,'a'),(.62,ac,'d'),(1.0,ven,'a'),(1.15,ven,'d')],1.15))
    a4=pose(dep=(0,-.28,-.42),corps=(20,0,20),buste_=(18,0,0),tete=(-16,0,0),pieds={'L':(.13,.10,0,8,0),'R':(-.13,-.44,.05,-10,60)},L=((.06,.26,-.34),(.6,-.4,-.6)),R=((-.10,.16,-.46),(-.6,-.8,0)),ml='griffe',mr='griffe');add('e_releve',bake([(0,so,'d'),(.45,re,'d'),(.95,a4,'d'),(1.5,EG,'d')],1.5))
    def peur(u): t=2*np.pi*u;j=.006*np.sin(t*9)+.004*np.sin(t*13);return pose(corps=(-7,0,-6),dep=(j,-.05,-.13+.006*np.sin(t*2)),buste_=(12+1.5*np.sin(t*7),0,5),tete=(-8+2*np.sin(t*11),0,3*np.sin(t*5)),pieds={'L':(.11,.12,0,4,0),'R':(-.13,-.20,0,-26,0)},L=((.03+j,.40,.0+.01*np.sin(t*8)),(.7,-.2,-.8),(.1,.3,.95),(.1,1,0)),R=((-.03+j,.36,.03+.01*np.sin(t*10)),(-.7,-.2,-.8),(-.1,.3,.95),(-.1,1,0)),ml='griffe',mr='griffe',epaules=(9,0))
    add('e_peur',cycle(peur,2.));add('e_recule',(lambda a:(a[0][::-1],a[1][::-1]))(marche(1.5,.86,.0,.7)),v=-1.5)
    def rend(u): t=2*np.pi*u;return pose(dep=(.003*np.sin(t*9),.02,-.475),corps=(4,0,0),buste_=(12+1.2*np.sin(t*6),0,0),tete=(20+2*np.sin(t*7),0,0),pieds={'L':(.13,-.36,.055,2,68),'R':(-.13,-.36,.055,-2,68)},L=((.09,.04,.30),(1,.1,.2)),R=((-.09,.04,.30),(-1,.1,.2)),ml='griffe',mr='griffe',epaules=(8,0))
    add('e_rend',cycle(rend,2.4))
    K_,W_=poids4(poids());P0=vers(v_);k=np.unique(BASE['f'][BASE['nf']==0]);bas=P0[k][:,2].min();pi=[IB['foot.L'],IB['foot.R']];ok=True
    for n,c in CLIPS.items():
        q=Pose(H,Q);mn=[];gl_=[]
        for f in range(len(c['R'])):
            q.R,q.depl=c['R'][f],c['d'][f];G=q.glob();X=peau(P0[k[::3]],K_[k[::3]],W_[k[::3]],G);z=X[:,2].min()-bas;mn.append(z);
        mn=np.array(mn);
        if n not in('air','plane','impulsion'):                                             # rien ne passe sous le sol
            c['d'][:,2]-=np.minimum(mn,0) if n not in('marche','course','sprint') else mn.min()
        dr=np.degrees(np.linalg.norm(Ro.from_matrix((np.swapaxes(c['R'][:-1],-1,-2)@c['R'][1:]).reshape(-1,3,3)).as_rotvec(),axis=1)).max();print(f"{n:10s} {len(c['R'])/FPS:.2f}s sous le sol {mn.min()*1000:6.0f} mm  haut min {mn.max()*1000:5.0f}  saut {dr:4.0f} deg/img")
    pickle.dump(dict(clips=CLIPS,OS=OS,PAR=PAR,H=H,han=HAN,bas=bas),open(TMP+'gestes.pkl','wb'))
