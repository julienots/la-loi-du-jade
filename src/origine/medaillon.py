"""Medaillon brode : dragon enroule, corps plein a ecailles. Unites : rayon 60."""
from tissus_tex import *
from scipy.interpolate import CubicSpline
from scipy.ndimage import zoom,binary_fill_holes,binary_closing,distance_transform_edt as edt
n=1600;x=(np.arange(n)+.5)/n*120-60;X,Y=np.meshgrid(x,-x);px=120/n
pol=[(6,-60),(15,-28),(23.5,5),(27.5,50),(28.5,100),(29,150),(29,200),(30,250),(33,300),(38,350),(42,400),(43.5,450),(44,500),(44.5,550),(45.5,590),(48,618)]
P=np.array([[r*np.cos(np.radians(a)),r*np.sin(np.radians(a))-1] for r,a in pol]);P[0]=[4,-5];c=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))];cs=CubicSpline(c,P);s=np.linspace(0,c[-1],5000);C=cs(s);C+=np.gradient(C,axis=0)@np.array([[0,1],[-1,0]])/np.linalg.norm(np.gradient(C,axis=0),axis=1,keepdims=True)*(1.1*np.sin(s*.19)*np.clip(s/40,0,1))[:,None]
Tg=np.gradient(C,axis=0);Tg/=np.linalg.norm(Tg,axis=1,keepdims=True);u=s/s[-1];w=np.interp(u,[0,.08,.3,.6,.85,1],[3.6,4.6,5.6,5.0,2.6,.3])
G=np.c_[X.ravel(),Y.ravel()];d,i=cKDTree(C).query(G,workers=4);dv=G-C[i];t=(dv[:,0]*Tg[i,1]-dv[:,1]*Tg[i,0]).reshape(n,n);i=i.reshape(n,n);si=s[i];wi=w[i];lat=np.sqrt((dv**2).sum(1)).reshape(n,n)*np.sign(t)   # t>0 : exterieur
T=T0.smooth;corps=lat;m_corps=np.abs(lat)<wi
# ecailles : rangees decalees d'arcs, plus grandes au milieu
v=lat/np.maximum(wi,.3);pas_=2.5;nr=4;q=(v*.5+.5)*nr;r0=np.floor(q);lig=np.zeros((n,n))
for dr in(0,1):
    sh=((r0+dr)%2)*.5;a=(si/pas_+sh)%1;yy=(q-r0-dr*1.0+.0)-.0;rr=np.hypot((a-.5)*1.25,(q-(r0+dr))*.95);lig=np.maximum(lig,np.exp(-((rr-.62)/.07)**2)*(np.abs(q-(r0+dr))<.62))
ventre=v<-.42;lig=np.where(ventre,np.exp(-(((si/1.7)%1-.5)/.13)**2),lig);lig=np.maximum(lig,np.exp(-((v+.42)/.05)**2))
saw=(si/3.4)%1;h=wi*.62*(1-saw)**.8;crete=(lat>0)&(lat<wi+h)&(lat>wi+.35)&(saw>.06)&(u[i]<.93)&(u[i]>.05)
al=np.zeros((n,n));lum=np.ones((n,n))
def pose(mk,l=None,halo=.9):
    global al,lum
    dd=edt(~mk)*px;al=np.where(mk,1,al*(T(halo*.6,halo,dd)));lum=np.where(mk,1 if l is None else l,lum)
def motif(f,e=0.):
    m=T0.Motif();f(m);p=np.vstack(m.p);ww=np.concatenate(m.w);d,j=cKDTree(p).query(G,distance_upper_bound=6,workers=4);return (np.where(np.isfinite(d),d-ww[np.minimum(j,len(p)-1)],6).reshape(n,n)<e)
def nuages(m):
    for a,r,sg,k in((248,45.5,1,1.),(262,47.5,-1,.7),(236,42.5,-1,.62),(-62,24.5,1,.0)):
        if k: q=np.radians(a);m.spirale(r*np.cos(q),r*np.sin(q),5.2*k,1.5,-pi/2,sg,1.5*k,r0=.8*k)
    m.bez([(-27,-43),(-20,-50),(-9,-53),(2,-52),(13,-50)],1.7,(.3,.35))
    m.bez([(-31,-39),(-37,-36),(-40,-30),(-41,-25)],1.5,(.3,.35))
pose(motif(nuages))
b=np.clip(np.abs(v),0,1);pose(crete);pose(m_corps,1-.72*np.clip(lig,0,1)*T(0,.25,wi-np.abs(lat)),1.0)
def patte(k,sg,l=1.):
    def f(m):
        j=int(k*4999);o=C[j]+0;N=np.array([Tg[j,1],-Tg[j,0]])*sg;t_=Tg[j];L=7.0*l;g=o+N*(w[j]*.5);k1=o+N*(w[j]+2.2*l)-t_*3.0*l;p=o+N*(w[j]+3.2*l)-t_*(3.0+L*.7)*l;m.bez([tuple(g),tuple((g+k1)/2+N*1.2),tuple(k1),tuple((k1+p)/2),tuple(p)],2.9*l,(.02,.2))
        for a in(-.75,-.2,.35,.95): z=-t_*np.cos(a)+N*np.sin(a);y=N*np.cos(a)+t_*np.sin(a);m.bez([tuple(p),tuple(p+z*2.0*l+y*.5*l),tuple(p+z*3.7*l-y*.2*l)],1.25*l,(.05,.6))
    return f
for k,sg,l in((.30,-1,.95),(.46,-1,.95),(.66,1,.80),(.80,-1,.9)): pose(motif(patte(k,sg,l)),None,.8)
# tete de profil, gueule ouverte
from PIL import ImageDraw
def poly(P,k=3):
    P=np.array(P,float)
    for _ in range(k): Q=np.roll(P,-1,0);P=np.stack([P*.75+Q*.25,P*.25+Q*.75],1).reshape(-1,2)
    im=Image.new('L',(n,n));ImageDraw.Draw(im).polygon([((x_+60)/px,(60-y_)/px) for x_,y_ in P],fill=255);return np.asarray(im)>0
O_=np.array([1.5,-.5])
def B(L,w_,f=(.05,.55)): return motif(lambda m:[m.bez([tuple(np.array(p)+O_) for p in l],w_,f) for l in L])
def D_(P,k=3): return poly(np.array(P)+O_,k)
pose(B([[(1,6),(5,10),(9.5,11.2),(13,14.5)],[(3,5),(8,7.5),(12.5,7.6),(16.5,9.5)]],2.1,(.01,.6)))                      # cornes
pose(B([[(3,2),(8,4.6),(12,3.2),(17.5,4.6)],[(3.5,-1),(9,.8),(13,-1.2),(18,-.6)],[(3,-4),(8,-3),(12,-5),(16.5,-5.4)],[(-2,-8),(2,-11),(3,-14),(7.5,-16)],[(-5,-8),(-3,-11.5),(-3.5,-14.5),(0,-17.5)],[(-9,-7.5),(-8.5,-11),(-10,-13.5),(-7.5,-16.5)]],2.5,(.01,.75)))
pose(B([[(-6,-3.2),(-10,-1.9),(-13.5,-2.6),(-17,-.6)]],1.7,(.02,.5)),None,.5)                                                # langue
bas=D_([(4,1),(4,-8),(-1,-9.6),(-8,-8.6),(-13.4,-7.2),(-14.6,-4.2),(-13,-4.6),(-9,-5.2),(-5,-4.6),(-1.5,-2.2)]);pose(bas,1-.7*np.exp(-((edt(bas)*px-.75)/.17)**2),.7)
for q in(-12.2,-9.6,-7): pose(D_([(q-.8,-5.2),(q+.8,-5.1),(q-.1,-2.6)],1),None,.3)
haut=D_([(6,-4),(6,3),(3.5,7.4),(-.5,8.2),(-3.6,6.6),(-5.2,4.4),(-9,4.0),(-12,5.4),(-14.8,5.9),(-17,3.8),(-16.8,1.4),(-14.5,.4),(-10,.6),(-6,-.2),(-2.5,-1.6),(1,-3.6)])
for q,l_ in((-15.2,3.3),(-12.4,1.9),(-9.8,1.9),(-7.2,1.7)): pose(D_([(q-1,1.2),(q+1,1.2),(q+.1,.6-l_)],1),None,.3)
l=1-.72*np.exp(-((edt(haut)*px-.75)/.17)**2);oe=np.hypot(X-O_[0]+2.2,(Y-O_[1]-3.9)*1.25);l*=1-.95*(1-T(1.35,1.55,oe));l=np.maximum(l,1-T(.55,.75,oe));l*=1-.8*(1-T(.45,.65,np.hypot(X-O_[0]+14.6,Y-O_[1]-3.6)))
l*=1-.75*B([[(-5.4,5.0),(-3,6.7),(.5,6.4)],[(2.5,3.4),(4,.5),(3,-2)],[(-7,2.6),(-9.5,1.8),(-12,2.4)]],.42);pose(haut,l,.8)
pose(B([[(-15,4.8),(-19.5,7),(-19,12),(-13.5,12.5),(-12,16)],[(-13,-6.5),(-17.5,-7),(-18.5,-11.5),(-15,-13)]],1.25,(.05,.5)),None,.6)   # moustaches
R=np.hypot(X,Y)
for q,l in((56.8,1.1),(53.6,.35)): al=np.maximum(al,1-T(l-.12,l+.12,np.abs(R-q)))
al*=(R<59);al=gf(al,.8);an=np.where(m_corps,np.arctan2(Tg[i][...,1],Tg[i][...,0])+.9,.7);fil=np.sin((X*np.cos(an)+Y*np.sin(an))*9)*.5+.5;c=np.array([.84,.58,.22])*((.70+.30*fil)*lum)[...,None]
sv(np.dstack([c,al]),'medaillon.png');sv(nrm(gf(al*(.5+.5*lum),1.5)*3+fil*.35*al,2.2),'medaillon_n.png')
bg=np.array([.35,.035,.03]);sv(np.kron((c*al[...,None]+bg*(1-al[...,None]))[::2,::2],np.ones((1,1,1))),'../../../..'+S_ if 0 else 'apercu_medaillon.png')
