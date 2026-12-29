# La vallee : relief erode, riviere, lac, terrasses, chemins, emprises des batiments, forets. Tout est calcule une fois ; le jeu ne fait que lire.
import numpy as np,json,struct,sys,os,math
from scipy import ndimage as nd
from numba import njit
N=641;D=320;R=np.random.default_rng(11)
X,Z=np.meshgrid(np.arange(N)-D,np.arange(N)-D);X=X.astype(np.float64);Z=Z.astype(np.float64)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def bruit(e,g):
    n=int(np.ceil(2*D/e))+5;r=np.random.default_rng(g).standard_normal((n,n));c=(X+D)/e+2;d=(Z+D)/e+2;return nd.map_coordinates(r,[d,c],order=3)*.75
def fbm(e,g,o=5,p=.5):
    s=0;a=1
    for i in range(o):s=s+a*bruit(e/2**i,g+i);a*=p
    return s
# lignes d'eau et chemins
def courbe(P,pas=1.):
    P=np.array(P,float);Q=np.vstack([2*P[0]-P[1],P,2*P[-1]-P[-2]]);L=[]
    for i in range(1,len(Q)-2):
        a,b,c,d=Q[i-1:i+3];n=max(2,int(np.linalg.norm(c-b)/pas))
        for t in np.linspace(0,1,n,endpoint=False):L.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    L.append(Q[-2]);return np.array(L)
def dist(P):
    m=np.ones((N,N),bool);i=np.clip(np.round(P[:,1]+D).astype(int),0,N-1);j=np.clip(np.round(P[:,0]+D).astype(int),0,N-1);m[i,j]=0;d,k=nd.distance_transform_edt(m,return_indices=True);return d,k
RIV=courbe([(-72,-266),(-66,-225),(-38,-172),(-14,-122),(0,-76),(15,-34),(9,8),(16,44),(42,84)]);SOR=courbe([(98,146),(150,190),(185,240),(228,330)])
CH={'pont_o':[(-3,10),(-26,15),(-55,22),(-84,16),(-106,2),(-120,-14)],'maison':[(-84,16),(-104,32),(-121,46)],'lan':[(-55,22),(-63,60),(-70,100),(-62,138),(-47,157)],'est':[(21,7),(45,4),(88,-2),(128,-6),(160,8),(200,-2),(240,12),(300,8)],
 'nord':[(45,4),(54,-34),(40,-72),(52,-112),(78,-142),(60,-168),(74,-186),(98,-194),(90,-210),(78,-216)],'moulin':[(40,-72),(22,-84)],'carriere':[(78,-142),(120,-138),(158,-150),(186,-158)],'sud':[(45,4),(84,40),(118,72),(124,100)],'pavillon':[(118,72),(136,86),(143,104)],'rives':[(-26,15),(-20,52),(-12,92),(-24,128),(-47,157)],'riz':[(-104,32),(-140,84),(-176,118)],'auberge':[(88,-2),(100,-22)]}
CC={k:courbe(v) for k,v in CH.items()}
# batiments : modele, x, z, cap (la facade regarde vers (sin,cos)), emprise l x p
B=[('duan',-128,56,2.55,13,9),('ferme',-38,-2,.15,9,6.5),('maison',-57,38,3.0,10,7),('maison',-30,32,3.25,10,7),('ferme',-74,1,.2,9,6.5),('grange',-99,-14,.75,8,6.5),('ferme',-93,46,2.2,9,6.5),('maison',-14,-14,.1,10,7),('ferme',-78,56,1.6,9,6.5),('maison',-52,72,1.75,10,7),('ferme',-40,58,3.4,9,6.5),('grange',-86,84,1.45,8,6.5),
 ('dojo',-158,-74,.72,22,15),('portique',-129,-38,.82,7,2.5),('maison',50,24,3.0,10,7),('ferme',72,-20,.1,9,6.5),('echoppe',34,16,2.9,4,3),('echoppe',42,-8,.25,4,3),('echoppe',58,-9,-.1,4,3),('echoppe',62,13,3.3,4,3),('auberge',104,-40,.18,18,12),('moulin',12,-92,-1.35,10,7),
 ('grange',108,84,1.2,8,6.5),('pavillon',146,118,-2.2,11,11),('ferme',150,62,2.6,9,6.5),('ferme',-168,92,2.1,9,6.5),('salle',78,-262,0,24,15),('porte',78,-224,0,14,6),('tour',52,-228,0,6,6),('tour',104,-228,0,6,6),('grange',170,-176,.9,8,6.5),('grange',208,-146,-1.2,8,6.5)]
def relief():
    dr,_=dist(RIV);ds,_=dist(SOR);lac=np.hypot((X-56)/60,(Z-118)/41)+.07*bruit(24,3);dl=(lac-1)*46
    rive=np.minimum(np.minimum(dr-6.2-1.2*bruit(20,5),ds-7.5),dl)
    v=np.maximum(rive,0);h=.55*np.minimum(v,3)*.5+11*(1-np.exp(-v/75))+2.6*fbm(70,20,4)*ss(4,60,v)+7*fbm(150,40,3)*ss(25,120,v)
    r=np.hypot(X/1.0,Z/1.0)+26*fbm(110,60,3)
    cr=1-np.abs(fbm(95,80,5,.52))/1.1;m=ss(185,318,r);h=h+m*(62+66*np.clip(cr,0,1)**1.6)+ss(150,240,r)*12
    # couloirs : la passe a l'est, la gorge au sud-est
    pa=np.exp(-((Z-8)/38)**2)*ss(60,200,X);h=h*(1-pa*.88)+pa*.88*(13+3*fbm(60,90,3));go=np.exp(-(ds/46)**2);h=h*(1-go*.9)+go*.9*2.2
    g=lambda x,z,s:np.exp(-(((X-x)**2+(Z-z)**2)/s**2)**1.35)
    h=h+13*g(-157,-72,44)+16*g(-45,164,40)+4*g(-128,56,30)
    k=ss(64,34,np.hypot((X-78)/1.05,Z+246)+5*bruit(18,7));h=h*(1-k)+k*41           # eperon de la forteresse
    k=np.exp(-(((X+72)/26)**2+((Z+292)/30)**2)**2);h=h*(1-k)+k*46                     # falaise de la cascade
    return h,rive
@njit(cache=True)
def erode(h,n,g):
    np.random.seed(g);S=h.shape[0]
    for q in range(n):
        x=np.random.random()*(S-3)+1;y=np.random.random()*(S-3)+1;dx=0.;dy=0.;v=1.;w=1.;s=0.
        for t in range(64):
            i=int(y);j=int(x);a=x-j;b=y-i;h0=h[i,j];h1=h[i,j+1];h2=h[i+1,j];h3=h[i+1,j+1]
            gx=(h1-h0)*(1-b)+(h3-h2)*b;gy=(h2-h0)*(1-a)+(h3-h1)*a;H=h0*(1-a)*(1-b)+h1*a*(1-b)+h2*(1-a)*b+h3*a*b
            dx=dx*.08-gx*.92;dy=dy*.08-gy*.92;l=math.sqrt(dx*dx+dy*dy)
            if l<1e-6:break
            dx/=l;dy/=l;nx=x+dx;ny=y+dy
            if nx<1 or ny<1 or nx>=S-2 or ny>=S-2:break
            i2=int(ny);j2=int(nx);a2=nx-j2;b2=ny-i2;H2=h[i2,j2]*(1-a2)*(1-b2)+h[i2,j2+1]*a2*(1-b2)+h[i2+1,j2]*(1-a2)*b2+h[i2+1,j2+1]*a2*b2
            d=H2-H;c=max(-d,.02)*v*w*5
            if d>0 or s>c:
                e=min(d,s) if d>0 else (s-c)*.3
                s-=e;h[i,j]+=e*(1-a)*(1-b);h[i,j+1]+=e*a*(1-b);h[i+1,j]+=e*(1-a)*b;h[i+1,j+1]+=e*a*b
            else:
                e=min((c-s)*.3,-d);s+=e
                for u in range(-2,4):
                    for z in range(-2,4):
                        p=i+u;o=j+z
                        if 0<=p<S and 0<=o<S:
                            k=max(0.,2.6-math.sqrt((u-b)**2+(z-a)**2));h[p,o]-=e*k/17.
            v=math.sqrt(max(0.,v*v-d*4));v=min(v,6.);w*=.975;x=nx;y=ny
    return h
def rect(b,m=0):
    _,x,z,r,l,p=b;c,s=math.cos(r),math.sin(r);u=(X-x)*c-(Z-z)*s;v=(X-x)*s+(Z-z)*c;a=np.abs(u)-l/2-m;b_=np.abs(v)-p/2-m;return np.hypot(np.maximum(a,0),np.maximum(b_,0))+np.minimum(np.maximum(a,b_),0)
def fait():
    h,rive=relief();h0=h.copy();h=erode(h,170000,3);h=h0*.35+h*.65*1+0;h=np.where(rive<12,h0*(1-ss(4,12,rive))+h*ss(4,12,rive),h)
    # carriere : gradins tailles a meme la montagne
    q=np.hypot((X-204)/1.25,Z+172)+3*bruit(16,8);c=ss(46,38,q);g=np.round((np.maximum(h,16)-16)/7.5)*7.5+16+.35*bruit(5,9);fond=ss(30,26,np.hypot((X-196)/1.35,Z+166)+2*bruit(9,12));h=h*(1-c)+c*g;h=h*(1-fond)+fond*(15.5+.25*bruit(8,13))
    # terrasses de riz
    z=ss(8,-8,np.hypot((X+186)/1.0,(Z-132)/1.15)-42-5*bruit(30,14));hs=nd.gaussian_filter(h,7);st=1.25;f=hs/st;k=np.floor(f);t=f-k;tm=k*st+ss(.86,1.,t)*st;dig=np.exp(-((t-.80)/.05)**2)*.16;h=h*(1-z)+z*(tm+dig);riz=z*(t<.74)*(z>.6)
    # chemins : profil adouci en long et en travers
    chem=np.zeros((N,N))
    for n,P in CC.items():
        w=2.2 if n in('est','pont_o','nord') else 1.55
        d,k=dist(P);i=np.clip(np.round(P[:,1]+D).astype(int),0,N-1);j=np.clip(np.round(P[:,0]+D).astype(int),0,N-1);pr=nd.gaussian_filter1d(nd.gaussian_filter(h,2)[i,j],15,mode='nearest');G=np.zeros((N,N));G[i,j]=pr;hp=G[k[0],k[1]];hp=nd.gaussian_filter(hp,1.5);a=ss(w+7,w+.3,d);h=h*(1-a)+a*(hp-.10*ss(w+.6,w-.8,d));chem=np.maximum(chem,ss(w+.9,w-.5,d+.55*bruit(3.2,15)+.3*bruit(9,16)))
    place=ss(17,11,np.hypot((X-46)/1.5,(Z-4)/1.)+2.2*bruit(9,17));hp=h[4+D,46+D];h=h*(1-place*.9)+place*.9*(hp+.12*bruit(12,18));chem=np.maximum(chem,place)
    # lit de la riviere et du lac
    f=np.where(rive<0,-2.7*ss(0,-7,rive)-.10,0);h=np.where(rive<0,f+.12*bruit(4,19),np.minimum(h,.12+rive*.55+.35*ss(0,2,rive)*bruit(5,21)*.3+np.maximum(0,rive-6)*4)) ;h=np.where(rive>=0,np.maximum(h,.06+.10*np.minimum(rive,4)),h)
    # emprises
    L=[];emp=np.full((N,N),99.)
    for b in B:
        d=rect(b);m=d<0;y=np.percentile(h[m],55) if b[0] not in('moulin',) else max(1.3,np.percentile(h[m],60));y=max(y,1.1)
        if b[0] in('salle','porte','tour'):y=41.
        ma=9 if b[0] in('dojo','duan','auberge','salle') else 5.5;a=ss(ma,1.4,d);h=h*(1-a)+a*y;emp=np.minimum(emp,d);L.append([b[0],b[1],b[2],b[3],round(float(y),3),b[4],b[5]])
    cour=rect(('',-147,-61,.72,24,17));a=ss(5,0,cour);yd=[l for l in L if l[0]=='dojo'][0][4];h=h*(1-a)+a*yd
    esc=courbe([(-120,-14),(-129,-38)]) # escalier du dojo : pente reguliere
    P=courbe([(-112,-4),(-121,-20),(-129,-38),(-137,-49)]);d,k=dist(P);i=np.round(P[:,1]+D).astype(int);j=np.round(P[:,0]+D).astype(int);n=len(P);y0=h[i[0],j[0]];pr=y0+(yd-y0)*np.clip((np.arange(n)-4)/(n-12),0,1);G=np.zeros((N,N));G[i,j]=pr;hp=nd.gaussian_filter(G[k[0],k[1]],1.);a=ss(7,2.4,d);h=h*(1-a)+a*hp;dal=ss(2.6,2.0,d);chem=np.maximum(chem,dal)
    gy,gx=np.gradient(nd.gaussian_filter(h,.8));pente=np.hypot(gx,gy)
    # reste adouci d'un poil : pas de marche d'escalier d'un metre
    h=h+.05*bruit(2.3,23)*ss(.5,3,emp)*(1-chem)*ss(0,3,rive)
    return h,rive,chem,riz,emp,pente,L,cour,dal,place
def remblai(h):
    # le dojo tient a la vallee par un talus herbeux, pas par une falaise de part et d'autre du chemin
    cour=np.minimum(rect(('',-147,-61,.72,24,17)),rect(('',-158,-74,.72,22,15)));yd=np.median(h[cour<-1]);P=courbe([(-112,-4),(-121,-20),(-129,-38),(-137,-49)]);d,k=dist(P);i=np.round(P[:,1]+D).astype(int);j=np.round(P[:,0]+D).astype(int);G=np.zeros((N,N));G[i,j]=nd.gaussian_filter1d(h[i,j],2,mode='nearest');hp=nd.gaussian_filter(G[k[0],k[1]],1.5)
    n=fbm(9,61,3);a=yd-.15-.50*np.maximum(cour-2.6,0)-.012*np.maximum(cour-2.6,0)**2+.5*n*ss(3,9,cour);b=hp-.20-.52*np.maximum(d-3.0,0)-.02*np.maximum(d-3.,0)**2+.4*n*ss(3,8,d)
    f=np.logaddexp(a*2.2,b*2.2)/2.2;pr=np.minimum(cour,d);lib=ss(2.5,3.6,d)*ss(.6,2.6,cour)*ss(34,24,pr);r=np.maximum(h,f);r=h+(nd.gaussian_filter(r,.9)-h)*lib;rb=np.clip((r-h-.25)/.5,0,1)*ss(34,24,pr);return r,rb,(rb>.2)&(pr<5)
def stele(h):
    # replat de terre devant la stele de Lan, assez grand pour s'y recueillir debout (apres les arbres : leur tirage ne bouge pas)
    d=np.hypot((X+41.4)/1.12,Z-161.4)+.5*bruit(4,51);k=ss(9.5,3.4,d);m=np.hypot(X+41.4,Z-161.4)<3.4;return h*(1-k)+k*(np.median(h[m])+.03*(Z-161.4))
if __name__=='__main__':
    O=sys.argv[1];h,rive,chem,riz,emp,pente,L,cour,dal,place=fait();roc=ss(.85,1.35,pente+.22*bruit(7,31));haut=ss(70,120,h+10*bruit(20,32));forge=ss(44,30,np.hypot((X-78),Z+246));car=ss(48,38,np.hypot((X-204)/1.25,Z+172))
    pierre=np.maximum(ss(.8,-.3,cour),dal);galet=ss(4.2,.6,rive+.9*bruit(5,33))
    bam=ss(0,14,-(np.hypot((X-205)/52,(Z-4)/60)-1)*50+6*bruit(22,34))
    pin=np.clip(ss(.0,.7,fbm(60,50,3)+ss(150,230,np.hypot(X,Z))*1.5-.35),0,1)*(1-bam)
    herbe=(1-roc)*(1-np.clip(chem*1.25,0,1))*(1-galet)*ss(.3,1.6,emp)*(1-pierre)*(1-forge*.75)*(1-car*.85)*(1-bam*.72)*(1-.45*pin*ss(120,200,np.hypot(X,Z)))*(rive>0)
    haute=np.clip(.52+.30*fbm(26,60,3)+.35*ss(26,8,np.hypot(X+45,Z-150)-14)+.2*ss(10,40,emp),.18,1);herbe=np.where(riz>.5,.62,herbe*haute)
    # forets : disques de Poisson, une essence par terrain
    T=[];occ={}
    libre=lambda x,z,m:emp[int(z+D),int(x+D)]>m and chem[int(z+D),int(x+D)]<.1 and rive[int(z+D),int(x+D)]>2.5
    def pose(t,x,z,s,r):
        if abs(x)>312 or abs(z)>312:return False
        for a in range(int(x//8)-1,int(x//8)+2):
            for b in range(int(z//8)-1,int(z//8)+2):
                for q in occ.get((a,b),()):
                    if (q[0]-x)**2+(q[1]-z)**2<max(r,q[2])**2:return False
        occ.setdefault((int(x//8),int(z//8)),[]).append((x,z,r));T.append([t,round(x,2),round(z,2),round(s,3),round(R.uniform(0,6.283),2)]);return True
    pose(1,-45,166,1.75,9);pose(1,-137,-70,1.05,6);pose(1,-164,-52,.9,5);pose(1,-116,66,.95,5);pose(3,-118,40,.8,5);pose(0,-20,24,1.1,6);pose(3,12,30,1.0,6);pose(3,22,-20,.95,6);pose(1,38,-30,1.0,6)
    for x,z in[(4,58),(24,64),(-8,82),(-6,108),(8,146),(30,166),(70,166),(100,96),(112,132),(-2,-52),(26,-50)]:
        for k in range(8):
            u,v=x+R.normal(0,6),z+R.normal(0,6)
            if rive[int(v+D),int(u+D)]>1.6 and pose(3,u,v,R.uniform(.8,1.25),6):break
    V=lambda x,z:(int(z+D),int(x+D))
    for q in range(60000):
        x,z=R.uniform(-312,312,2);i=V(x,z);p=pente[i];d0=math.hypot(x,z)
        if not libre(x,z,4.5) or car[i]>.3 or forge[i]>.35 or riz[i]>.1 or cour[i]<3 or place[i]>.05:continue
        if bam[i]>.35 and p<.9:
            if R.random()<bam[i]*.8:pose(2,x,z,R.uniform(.8,1.25),2.7)
        elif p>1.25:continue
        elif R.random()<pin[i]*(.75 if d0>170 else .22):pose(4,x,z,R.uniform(.65,1.35),4.6 if d0>170 else 7)
        elif d0<230 and R.random()<.012:pose(int(R.choice([0,0,1,5,5])),x,z,R.uniform(.7,1.2),9)
        elif d0>150 and R.random()<.10:pose(int(R.choice([0,5,5])),x,z,R.uniform(.8,1.3),6.5)
    # buissons, rochers, fougeres
    Q=[]
    for q in range(26000):
        x,z=R.uniform(-270,270,2);i=V(x,z)
        if not libre(x,z,1.6) or riz[i]>0 or pierre[i]>.05:continue
        e=R.random();rk=roc[i]*(pente[i]<1.) # rien ne tient sur une paroi
        if rk>.25 and e<.30:Q.append([0,x,z,R.uniform(.6,2.4)])
        elif galet[i]>.15 and e<.35:Q.append([0,x,z,R.uniform(.25,.9)])
        elif car[i]>.4 and e<.18:Q.append([0,x,z,R.uniform(.4,1.6)])
        elif e<.030:Q.append([0,x,z,R.uniform(.3,1.3)])
        elif e<.085 and pente[i]<.9:Q.append([1,x,z,R.uniform(.7,1.5)])
        elif e<.13+.25*pin[i] and pente[i]<1 and (pin[i]>.2 or bam[i]>.3):Q.append([2,x,z,R.uniform(.6,1.2)])
    Q=[[a,round(b,2),round(c,2),round(d,2),round(R.uniform(0,6.28),2)] for a,b,c,d in Q]
    # ombre douce des arbres et des toits, cuite dans le sol
    om=np.zeros((N,N))
    for t,x,z,s,r in T:
        i,j=int(z+D),int(x+D);k=[4.2,4,2.2,4.6,2.6,4][t]*s;a=int(k*2);y0,y1,x0,x1=max(0,i-a),min(N,i+a+1),max(0,j-a),min(N,j+a+1);d=np.hypot(X[y0:y1,x0:x1]-x,Z[y0:y1,x0:x1]-z);om[y0:y1,x0:x1]=1-(1-om[y0:y1,x0:x1])*(1-.55*np.exp(-(d/k)**2))
    om=1-(1-om)*(1-.6*ss(2.6,-.2,emp));lap=nd.gaussian_filter(h,6)-h;om=1-(1-om)*(1-.35*ss(.3,4,lap))
    h,rb,net=remblai(h);Q=[a for a in Q if not net[V(a[1],a[2])]];herbe=np.maximum(herbe,rb*np.clip(.55+.3*fbm(12,62,3),.2,.9));om=om*(1-.7*rb)
    q=lambda a:(np.clip(a,0,1)*255+.5).astype(np.uint8)
    from PIL import Image
    Image.fromarray(np.dstack([q(herbe),q(chem),q(om)])).save(O+'/val_a.png',optimize=True);Image.fromarray(np.dstack([q(np.maximum(riz,0)),q(np.maximum(galet*(1-chem),pierre*0)),q(np.maximum(pierre,np.maximum(np.clip(bam+pin*.8,0,1)*.45*(pierre<.05),0)))])).save(O+'/val_b.png',optimize=True)
    h=stele(h)
    H=np.clip((h+8)/220*65535,0,65535).astype('<u2');J=dict(n=N,d=D,mi=-8,ec=220,B=L,T=T,Q=Q,C={k:[[round(float(a),1),round(float(b),1)] for a,b in v[::6]] for k,v in CC.items()},riv=[[round(float(a),1),round(float(b),1)] for a,b in RIV[::4]])
    j=json.dumps(J,separators=(',',':')).encode();j+=b' '*(-len(j)%4);open(O+'/vallee.bin','wb').write(struct.pack('<I',len(j))+j+H.tobytes())
    print('h',h.min(),h.max(),'arbres',np.bincount([t[0] for t in T]),'petits',np.bincount([a[0] for a in Q]),'json',len(j)//1024)
    for l in L:print(l)
    for n,P in CC.items():
        i=np.clip(np.round(P[:,1]+D).astype(int),0,N-1);j=np.clip(np.round(P[:,0]+D).astype(int),0,N-1);y=h[i,j];g=np.abs(np.diff(nd.uniform_filter1d(y,5)))/np.maximum(.2,np.hypot(*np.diff(P,axis=0).T));print(n,'y',np.round(y.min(),1),np.round(y.max(),1),'pente max',round(float(np.percentile(g,98)),2),end=' | ')
    # vue de controle
    if len(sys.argv)>2:
        gy,gx=np.gradient(h);l=np.clip((.55-gx*.6-gy*.35)/np.sqrt(1+gx**2+gy**2)+.1,0,1.2)[...,None];c=np.zeros((N,N,3))+[.42,.36,.26];c=c*(1-herbe[...,None])+np.array([.25,.42,.12])*herbe[...,None];c=np.where(roc[...,None]>.5,[.45,.45,.43],c);c=np.where(chem[...,None]>.4,[.62,.50,.36],c);c=np.where(pierre[...,None]>.4,[.6,.6,.6],c);c=np.where(rive[...,None]<0,[.10,.25,.33],c);c=np.where(riz[...,None]>.4,[.35,.55,.45],c);c=np.where(emp[...,None]<0,[.55,.12,.08],c);I=c*l*(1-.4*om[...,None]);
        for t,x,z,s,r in T:I[int(z+D)-1:int(z+D)+1,int(x+D)-1:int(x+D)+1]=[[.05,.25,.05],[.7,.2,.05],[.35,.6,.1],[.5,.7,.2],[.02,.16,.08],[.12,.32,.1]][t]
        Image.fromarray(q(I)).resize((1282,1282)).save(sys.argv[2])
