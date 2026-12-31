"""Choix des prises et des coupes. usage : mouvements.py [nom ...] (tout sinon)"""
from capture import *
import pickle,os
from concurrent.futures import ProcessPoolExecutor
PO=('poing','poing');OU=('ouverte','ouverte');SO=('souple','souple');CA='/tmp/claude-0/s/444875041843/scratchpad/mv/clips.pkl';HAUT=[i for i,o in enumerate(OS) if not(o=='root' or o.startswith(('pelvis','upperleg','lowerleg','foot')))]
def orient(nom,f,bout):
    """lacet qui met devant : la main ou le pied qui frappe (bout), ou les pieds d'un corps allonge (couche)"""
    c=prise(nom,4);P=c['P'][f];N=c['N'];d=P[N['Hips']]-P[N['Head']] if bout=='couche' else P[N[bout]]-P[N['Hips']];return np.arctan2(d[0],d[2])
def frappe(nom,a,b,imp,bout,avant=None,fin=1.,**k):
    """coup : la cible est la ou le membre arrive ; avant = temps voulu avant l'impact (l'elan ralentit, la frappe reste a vraie vitesse)"""
    c=coupe(nom,a,b,lacet=orient(nom,imp,bout),**k);F=c['fps'];Xi=(imp-a)/30;n=len(c['L']);T=(n-1)/F;Ti=avant or Xi;p=max(.6,Ti/Xi);N=int(round((Ti+(T-Xi)/fin)*F))+1;t=np.arange(N)/F
    x=np.where(t<Ti,Xi*np.clip(t/Ti,0,1)**p,Xi+(t-Ti)*fin)*F;x=np.minimum(x,n-1.001);i=x.astype(int);f=x-i;L=c['L'];lin=lambda A:A[i]*(1-f)[:,None]+A[i+1]*f[:,None]
    r=dict(L=mel(L[i].reshape(-1,3,3),L[i+1].reshape(-1,3,3),np.repeat(f,NO)).reshape(N,NO,3,3),d=lin(c['d']),K=c['K'][np.round(x).astype(int)],m=lin(c['m']),fps=F,impact=Ti)
    W,P=chaine(r['L'],r['d']);j=IB[dict(LeftHand='wrist.L',RightHand='wrist.R',LeftToeBase='foot.L',RightToeBase='foot.R')[bout]];k_=int(Ti*F);r['portee']=float(P[k_,j,2]+.50);r['touche']=OS[j];return r
def tenue(nom,f0,f1,duree,**k):
    """pose vivante : va-et-vient lent dans quelques images de la prise"""
    L,d=transfert(nom,f0,f1,**k);L,d,K=pieds(L,d,30);n=len(L);N=int(duree*30);x=(n-1)*(.5-.5*np.cos(2*np.pi*np.arange(N+1)/N))*.999;i=x.astype(int);f=x-i;d=d-d.mean(0)*[1,0,1]
    return dict(L=mel(L[i].reshape(-1,3,3),L[i+1].reshape(-1,3,3),np.repeat(f,NO)).reshape(N+1,NO,3,3),d=d[i]*(1-f)[:,None]+d[i+1]*f[:,None],K=K[i],fps=30)
def corps(nom,a,b,vit=1.,sens=1,fps=30,**k):
    """chute, releve : le bassin reste sur l'origine, le jeu deplace le corps"""
    c=coupe(nom,a,b,vit=vit,fps=fps,**k);d=c['d'];c.pop('m')
    if sens<0: c['L']=c['L'][::-1];c['K']=c['K'][::-1];d=d[::-1].copy()
    c['d']=d;return c
def saut(nom,a,b,traj=True,**k):
    """saut : de l'appel a la reception. La hauteur est rendue au jeu (la pesanteur la calcule), il ne reste que la pose"""
    if traj: c=prise(nom,4)['P'];q=c[b,0]-c[a,0];k['lacet']=float(np.arctan2(q[0],q[2]))
    else: k['lacet']=float(cap(prise(nom,4))[a])
    c=coupe(nom,a,b,fps=30,sol=False,**k);c.pop('m');d=c['d'];n=len(d);W,P=chaine(c['L'],d);print(nom,'appel',[round(float(P[0,IB['foot.'+z],1]),2) for z in'LR'],'reception',[round(float(P[-1,IB['foot.'+z],1]),2) for z in'LR'],'haut',d[:,1].round(2).tolist()[::4]);d[:,1]=np.linspace(min(d[0,1],0),min(d[-1,1],0),n);return c
def vrille(nom,a,b,i0,i1,trop,vit=1.,**k):
    """saut vrille : le tour en trop est retire pendant le vol seulement, il retombe face a la cible"""
    c=coupe(nom,a,b,**k);F=c['fps'];n=len(c['L']);t=np.arange(n)/F*30+a;u=np.clip((t-i0)/(i1-i0),0,1);w=u*u*(3-2*u);W,P=chaine(c['L'],c['d']);h=(H[IB['upperleg01.L']]+H[IB['upperleg01.R']])/2-H[0];m=np.asarray(c['m']).copy();L=c['L'].copy();d=np.asarray(c['d']).copy();dm=np.gradient(m,axis=0)
    for i in range(n):
        R=Ro.from_euler('y',-trop*w[i],degrees=True).as_matrix();x=d[i]+H[0]+L[i,0]@h;L[i,0]=R@L[i,0];d[i]=R@x-H[0]-L[i,0]@h;dm[i]=(R@np.array([dm[i,0],0,dm[i,1]]))[[0,2]]
    c.update(L=L,d=d,m=np.cumsum(dm,0)-dm[0]);return c
def haut(bas,g,part=1.):
    """jambes d'une prise, haut du corps d'une autre"""
    A=fait(('',bas))[1];G=fait(('',g))[1];n=len(A['L']);ng=len(G['L'])-1;L=A['L'].copy();r=max(1,round((n-1)/ng))*ng/(n-1);Wa,_=chaine(A['L'],A['d']);Wg,_=chaine(G['L'],G['d'])
    for t in range(n):
        s=int(t*r)%ng
        for i in HAUT: L[t,i]=G['L'][s,i]
        s5=IB['spine05'];L[t,s5]=mel((Wa[t,0].T@Wg[s,s5])[None],A['L'][t,s5][None],.35)[0]
    A['L']=L;return A
def releve_tete(c,deg):
    R=Ro.from_euler('x',-deg,degrees=True).as_matrix()
    for o in('neck02','head'): c['L'][:,IB[o]]=R@c['L'][:,IB[o]]
    return c
def geste(nom):
    """gestes d'attente de Duan, poses sur la meme base que repos (memes pieds, memes mains) : ils en partent et y reviennent"""
    R=fait(('',LISTE['repos']))[1];k=dict(LISTE['repos'][2]['debout'],vie=.3);T_=dict(nuque=5.2,anneaux=6.4,cri=4.6,recoit=2.4,garde=(len(R['L'])-1)/30)[nom];n=int(T_*30)+1;t=np.arange(n)/30
    def cle(*p): # trajet lisse entre des cles (temps,valeur)
        x,y=np.array(p,float).T;i=np.clip(np.searchsorted(x,t,'right')-1,0,len(x)-2);u=np.clip((t-x[i])/(x[i+1]-x[i]),0,1);return gau(y[i]+(y[i+1]-y[i])*u*u*u*(10-15*u+6*u*u),1.5,mode='nearest')
    b=boucle(*LISTE['repos'][1],**{a:v for a,v in LISTE['repos'][2].items() if a!='debout'});j=np.arange(n)%(len(b['L'])-1);b=dict(L=b['L'][j],d=np.asarray(b['d'])[j],fps=30)
    if nom=='nuque': # il fait rouler la nuque puis les epaules
        z=cle((0,0),(.9,-17),(1.5,-19),(2.5,16),(3.1,18),(4.2,0),(5.2,0));y=cle((0,0),(.9,-14),(1.5,-16),(2.5,12),(3.1,15),(4.2,0),(5.2,0));x=cle((0,0),(1,4),(2,9),(3,4),(4.2,0),(5.2,0));e=cle((0,0),(3.2,0),(3.8,1),(4.4,0),(5.2,0))
        p=dict(k,tete_=(x,y,z),dos=k.get('dos',0)+4*e,bras={'*':dict(ext=9+7*e,av=-4-7*e)})
    elif nom=='cri': # il se ramasse sur sa douleur, puis elle sort : buste ouvert, tete en arriere, poings tremblants ; il retombe
        a=cle((0,0),(1.05,1),(1.32,0),(4.6,0));b_=cle((0,0),(1.08,0),(1.38,1),(2.95,1),(3.9,0),(4.6,0));f_=cle((0,0),(3.0,0),(4.1,1),(4.6,1));w=b_*np.random.default_rng(3).normal(size=n);tr_=gau(w,1.1)*2.1;t2=gau(b_*np.random.default_rng(5).normal(size=n),1.4)*2.4
        p=dict(k,main=PO,appui=.12,larg=.34,tete_=(24*a-31*b_+23*f_+t2*.6,3*f_,tr_*.5),dos=k.get('dos',0)*(1-a-f_)-11*a+10*b_-6*f_+tr_*.25,bras={'*':dict(ext=9+4*a+27*b_+2*f_+tr_,av=-4+18*a-22*b_+6*f_,ext2=6-26*a+26*b_+tr_*1.3,av2=13+62*a-4*b_-2*f_,tor2=-34*b_)})
    elif nom=='garde': # debout, de trois quarts, pied gauche devant, poids partage : il attend, il n'a pas peur
        o=2*np.pi*np.arange(n)/(n-1);s_=np.sin(o*2);c_=np.sin(o*3+.8)
        p=dict(k,main=(OU[0],PO[0]),vie=.55,appui=.10,larg=.30,avance=.36,ouv=(6,42),prof=-24.,jambe=.968,souffle=1.5,tete_=(5,0,0),dos=1.,bras=dict(L=dict(ext=13+s_,av=30+2*s_,ext2=-6+1.5*c_,av2=82+3*c_,tor2=-14),R=dict(ext=17+s_,av=-12+1.5*c_,ext2=-9,av2=66+2.5*s_,tor2=-10)))
    elif nom=='recoit': # il tend les deux poings : les anneaux arrivent
        tr_=gau(np.random.default_rng(7).normal(size=n*3),1.6)[n:2*n]*.9;g_=np.minimum(1,np.minimum(t,t[-1]-t)/.4)
        p=dict(k,main=PO,appui=.12,larg=.32,tete_=(9,0,0),dos=1.,bras={'*':dict(ext=27+tr_*g_,av=27,ext2=17+tr_*g_*1.5,av2=94,tor2=-20)})
    else: # il leve l'avant-bras gauche, regarde ses anneaux et fait tourner le poignet
        e=cle((0,0),(1.3,1),(4.6,1),(6.0,0),(6.4,0));w=cle((0,0),(1.2,0),(2.1,1),(3.0,-.25),(3.9,.8),(4.8,0),(6.4,0));h=cle((0,0),(.5,0),(1.5,1),(4.3,1),(5.4,0),(6.4,0))
        p=dict(k,tete_=(17*h,19*h,-3*h),bras={'L':dict(ext=9+9*e,av=-4+16*e,ext2=6-34*e,av2=13+84*e,tor2=-20*e-42*w)})
    r=debout(b,**p);q=mel
    r0=R;N=len(r0['L'])-1
    for m,s in({'cri':((0,1),),'recoit':(),'garde':()}.get(nom,((0,1),(n-1,-1)))): # raccord exact avec repos
        for u in range(12): i=m+s*u;g=1-u/12;g=g*g*(3-2*g);r['L'][i]=mel(r['L'][i],r0['L'][(i if s>0 else (N-u))%N],g);r['d'][i]=r['d'][i]*(1-g)+r0['d'][(i if s>0 else (N-u))%N]*g
    return r
FN=dict(r=vrille,s=saut,g=geste,b=boucle,c=coupe,f=frappe,t=tenue,o=corps,h=haut)
B=lambda *a,**k:('b',a,k);C=lambda *a,**k:('c',a,k);F=lambda *a,**k:('f',a,k);T=lambda *a,**k:('t',a,k);O=lambda *a,**k:('o',a,k);M=lambda *a,**k:('h',a,k)
G=lambda *a,**k:('g',a,k);X_=lambda *a,**k:('s',a,k);EG=B('14_01',285,345,18,46,fond=6,main=PO)
LISTE=dict(
 # --- Duan
 marche=B('08_01',0,69,28,40,vit='av',main=PO,tete=3,serre=(9.,9.,6.),ballant=(.68,.62),releve=(.6,)),course=B('16_45',0,33,16,24,vit='av',main=PO,fond=5,serre=(9.,4.)),sprint=B('143_01',0,24,17,20,vit='av',main=PO,fond=3,serre=(9.,4.)),recul=B('143_39',30,150,28,44,vit='ar',main=PO,serre=(8.,7.),releve=(.6,)),
 cote_g=B('143_40',20,130,20,60,vit='g',main=PO,serre=(9.,9.),releve=(.5,)),cote_d=B('143_40',140,240,20,60,vit='d',main=PO,serre=(9.,9.),releve=(.5,)),
 repos=B('77_02',0,233,120,210,fond=20,main=SO,debout=dict(appui=.35,dos=3.)), attend1=G('nuque'),attend2=G('anneaux'),cri=G('cri'),recoit=G('recoit'), garde=G('garde'),
 coup1=F('13_17',84,95,92,'LeftHand',main=PO,avant=.17),coup2=F('13_17',94,110,98,'RightHand',main=PO,avant=.16),coup3=F('135_04',194,222,204,'RightToeBase',main=PO,avant=.27),coup4=F('135_07',272,304,282,'LeftToeBase',main=PO,avant=.29),
 coup1b=F('14_01',236,250,241,'RightHand',main=PO,avant=.17),coup2b=F('14_01',247,258,252,'LeftHand',main=PO,avant=.16),coup3b=F('135_04',136,164,144,'LeftToeBase',main=PO,avant=.26),coup4b=F('135_07',20,54,31,'RightToeBase',main=PO,avant=.30),
 coup5=F('14_02',440,461,449,'RightHand',main=PO,avant=.19),coup6=F('14_02',1229,1250,1238,'RightHand',main=PO,avant=.18),coup7=F('14_02',1010,1031,1019,'RightHand',main=PO,avant=.18),coup8=F('143_23',47,68,56,'LeftHand',main=PO,avant=.17),
 coup9=F('135_11',142,176,152,'RightToeBase',main=PO,avant=.28),coup10=F('135_11',316,350,326,'LeftToeBase',main=PO,avant=.28),coup11=F('135_01',928,965,939,'RightToeBase',main=PO,avant=.29),coup12=F('143_24',63,96,74,'LeftToeBase',main=PO,avant=.27),coup13=F('144_09',412,445,423,'LeftToeBase',main=PO,avant=.29),
 lourd=F('90_05',56,98,79,'LeftToeBase',main=PO,avant=.56),plonge=('v','lourd'),onde=F('118_01',88,140,118,'LeftToeBase',main=PO,avant=.62),
 esquive=C('127_23',9,60,vit=2.,main=PO,lacet='traj'),esquive_ar=C('17_10',170,196,vit=1.7,main=PO),bouclier=C('144_26',34,46,vit=1.5,main=PO),
 saut=X_('127_26',17,35,main=PO,serre=(6.,4.)),saut2=X_('49_05',12,28,main=PO,serre=(6.,4.)),saut3=X_('127_21',18,33,main=PO,serre=(6.,4.)),saut0=X_('16_03',45,64,traj=False,main=PO,serre=(8.,6.)),recep=C('16_03',62,92,vit=1.25,main=SO,lacet='f0'),
 impulsion=C('13_11',50,60,main=PO,vit=1.3),air=T('13_11',62,67,1.6,main=PO),reception=C('13_11',74,96,vit=1.35,main=PO),genou=M(T('23_03',62,112,5.,main=SO),('v','genou')),pleure=M(T('23_03',62,112,5.,main=SO),B('79_72',84,212,48,118,fond=10,main=SO),mains=dict(L=dict(ext=10.,av=38.,ext2=-6.,av2=88.),R=dict(ext=4.,av=58.,ext2=-27.,av2=166.,tor2=30.))),exec=F('02_05',284,322,303,'RightHand',main=PO,avant=.42),parapluie=('v','e_garde'),
 # --- pouvoirs et franchissements (3.1)
 fouet=F('02_08',36,100,56,'RightHand',main=(SO[0],OU[1]),avant=.42,fin=1.3),rafale=F('14_03',1236,1277,1245,'LeftHand',main=PO,avant=.24),
 appel=C('86_06',2134,2182,vit=1.2,main=OU,lacet='f0'),abat=C('02_06',406,470,vit=1.35,main=PO,lacet='f0'),leve=C('02_06',444,486,vit=1.1,main=OU,lacet='f0'),tient=T('02_06',484,492,1.8,main=OU,lacet='f0'),
 tornade=('r',('87_01',38,102,50,76,140),dict(main=PO,lacet='f0')),pousse=C('13_27',380,404,main=OU,lacet='f0'),rayon=T('13_27',399,403,1.2,main=OU,lacet='f0'),
 franchit=X_('127_25',12,40,main=OU,serre=(12.,10.)),hisse=X_('01_12',482,548,traj=False,main=PO),
 # --- Crocs Noirs
 e_repos=B('139_02',5,232,90,200,fond=18,main=SO,debout=dict(appui=-.4,dos=-1.,larg=.29,avance=.04,ouv=(16,9),bras={'*':dict(ext=11.,ext2=5.,av2=16.)})),e_repos2=T('40_10',374,408,6.,main=SO),e_repos3=B('111_28',290,470,70,160,fond=16,main=SO),
 e_garde=EG,e_garde2=B('17_10',225,300,18,60,fond=6,main=PO),
 e_marche=B('132_42',20,172,28,50,vit='av',main=SO,serre=(7.,8.),releve=(.6,)),e_course=B('35_20',0,40,18,26,vit='av',main=PO,fond=5),e_fuite=B('16_55',0,45,16,24,vit='av',main=OU,fond=5,serre=(6.,4.)),
 e_avance=M(B('35_01',0,88,28,42,vit='av',main=PO),EG),e_recule=M(B('143_39',30,150,28,44,vit='ar',main=PO),EG),e_cote_g=M(B('143_40',20,130,20,60,vit='g',main=PO),EG),e_cote_d=M(B('143_40',140,240,20,60,vit='d',main=PO),EG),
 e_coup=F('13_17',53,76,62,'RightHand',main=PO,avant=.52),e_coup2=F('13_17',262,288,273,'RightHand',main=PO,avant=.54),e_coup3=F('143_24',146,172,157,'RightToeBase',main=PO,avant=.56),e_lame=F('02_07',84,124,106,'RightHand',main=PO,avant=.60),
 e_vise=T('80_03',72,104,3.4,miroir=True,main=SO,vers=(88,'LeftHand')),e_tir=C('80_03',62,71,miroir=True,main=SO,vers=(88,'LeftHand')),
 e_touche1=C('17_10',20,42,vit=1.6,main=PO),e_touche2=C('17_10',146,168,vit=1.6,main=PO),
 e_vole=O('90_18',17,48,lacet='f',main=SO),e_mort=O('140_01',30,132,vit=2.6,sens=-1,main=SO),e_mort2=O('139_18',32,146,vit=2.8,sens=-1,main=SO),e_releve=O('140_08',42,166,vit=2.3,couche=(20,),main=SO),
 e_peur=T('77_09',166,204,1.8,main=OU),
 # --- la ville
 p_marche=B('35_01',0,88,28,42,vit='av',main=SO,serre=(5.,6.),releve=(.6,)),p_marche2=B('02_01',0,85,26,42,vit='av',main=SO,serre=(5.,6.),releve=(.6,)),p_marche3=B('07_01',0,78,26,42,vit='av',main=SO,serre=(6.,6.),releve=(.6,)),
 calme=T('18_08',408,420,5.4,main=OU,debout=dict(appui=-.4,dos=1.,larg=.17,avance=.05,ouv=(12,5),bras={'*':dict(ext=9.,ext2=3.,av2=15.)})),
 parle=B('18_08',280,420,60,130,fond=14,main=SO,droit=8.5))
def fait(x):
    n,(t,a,k)=x if len(x[1])==3 else (x[0],(*x[1],{}));k=dict(k);te=k.pop('tete',0)
    if t=='v': q,d=vieux(a);o=V0['clips'][a];return n,dict(L=Ro.from_quat(q.reshape(-1,4)).as_matrix().reshape(len(q),NO,3,3),d=d,K=np.zeros((len(q),2),bool),fps=30,**{z:o[z] for z in('impact','portee') if z in o})
    if k.get('lacet')=='f': k['lacet']=float(cap(prise(a[0],4))[a[1]])
    if k.get('lacet')=='f0': k['lacet']=float(cap(prise(a[0],4))[a[1]+6])
    if k.get('lacet')=='traj': c=prise(a[0],4)['P'];q=c[a[2],0]-c[a[1],0];k['lacet']=float(np.arctan2(q[0],q[2]))
    if 'vers' in k: k['lacet']=orient(a[0],*k.pop('vers'))
    if 'couche' in k: k['lacet']=orient(a[0],k.pop('couche')[0],'couche')
    se=k.pop('serre',None);de=k.pop('debout',None);rl=k.pop('releve',None);bl=k.pop('ballant',None);dr=k.pop('droit',0);mn=k.pop('mains',None);r=FN[t](*a,**k)
    if dr: r['L'],r['d']=redresse(r['L'],np.asarray(r['d']),dr)
    for s,b in (mn or {}).items(): r['L']=bras_(r['L'],s,**b)
    if se is not None: r['L']=serre(r['L'],*se)
    if bl: r['L']=ballant(r['L'],*bl)
    if rl: r=releve(r,*rl)
    if de is not None: r=debout(r,**de)
    return n,releve_tete(r,te) if te else r
if __name__=='__main__':
    D=pickle.load(open(CA,'rb')) if os.path.exists(CA) else {};V=sys.argv[1:] or list(LISTE)
    with ProcessPoolExecutor(4) as X:
        for n,r in X.map(fait,[(n,LISTE[n]) for n in V]): D[n]=r;print(f"{n:11s} {(len(r['L'])-1)/r['fps']:.2f}s v {r.get('v') and round(r['v'],2)} imp {r.get('impact')} portee {r.get('portee') and round(r['portee'],2)} haut {r['d'][:,1].min():.2f} m {r['m'][-1].round(2) if 'm' in r else ''}")
    D={k:v for k,v in D.items() if k in LISTE};pickle.dump(D,open(CA,'wb'));ecrit(D)
