"""Textures : brocart, toile, ceinture, medaillon, relief de peau."""
import numpy as np,sys
sys.path.insert(0,'/home/user/dix-anneaux/src')
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter as gf,map_coordinates
from PIL import Image
import textures as T0
O='/home/user/maitre-des-anneaux/textures/';pi=np.pi
def nrm(h,k): gx=(np.roll(h,-1,1)-np.roll(h,1,1))/2*k;gy=(np.roll(h,-1,0)-np.roll(h,1,0))/2*k;n=np.dstack([-gx,gy,np.ones_like(h)]);return n/np.linalg.norm(n,axis=2,keepdims=True)*.5+.5     # lignes vers le bas
def sv(a,f): Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1')).save(O+f)
def bn(rng,n,s): x=gf(rng.standard_normal((n,n)),s,mode='wrap');return x/x.std()
if __name__=='__main__':
    rng=np.random.default_rng(2);n=1536;t=120.                  # carreau de 120 mm
    m=T0.Motif()
    def nuage(x,y,s,e):
        for d in(-1,1): m.spirale(x+d*e*9.6*s,y+1.2*s,8.2*s,1.7,-pi/2,d*e,2.3*s,r0=1.1*s)
        m.bez([(x-9.6*s,y-7*s),(x-4.6*s,y-10.4*s),(x,y-12.6*s),(x+4.6*s,y-10.4*s),(x+9.6*s,y-7*s)],2.3*s)
        m.bez([(x-7.5*s,y+11*s),(x-3.4*s,y+14.2*s),(x,y+10*s),(x+3.4*s,y+14.2*s),(x+7.5*s,y+11*s)],2.0*s,(.25,.25))
        for d in(-1,1): m.bez([(x+d*13*s,y-9*s),(x+d*20*s,y-8*s),(x+d*25*s,y-2.5*s),(x+d*31*s,y-1*s)],1.9*s,(.3,.35));m.point(x+d*21*s,y+6*s,1.5*s)
    for i,j in((0,0),(1,1)): nuage(30+60*i,30+60*j,.88,1);nuage(90-60*i,30+60*j,.42,1)
    p=np.vstack(m.p);w=np.concatenate(m.w);P=np.vstack([p+[a*t,b*t] for a in(-1,0,1) for b in(-1,0,1)]);ww=np.tile(w,9);k=(P>-6).all(1)&(P<t+6).all(1)
    x=(np.arange(n)+.5)/n*t;X,Y=np.meshgrid(x,t-x);d,i=cKDTree(P[k]).query(np.c_[X.ravel(),Y.ravel()],distance_upper_bound=6,workers=4);dd=np.where(np.isfinite(d),d-ww[k][np.minimum(i,k.sum()-1)],6).reshape(n,n)
    mo=1-T0.smooth(-.12,.12,dd);a=np.arange(n)
    tw=np.sin(2*pi*(a[None]*192/n+a[:,None]*192/n));tw2=np.sin(2*pi*(a[None]*192/n-a[:,None]*192/n));h=mo*.9+(tw2*mo+tw*(1-mo))*.10+bn(rng,n,60)*.03
    sv(np.dstack([mo,np.clip(.5+.18*(tw2*mo+tw*(1-mo))+.05*bn(rng,n,1.2)+.05*bn(rng,n,30),0,1),mo*0]),'brocart_m.png');sv(nrm(h,1.5),'brocart_n.png')
    n=1024;a=np.arange(n);fx=np.sin(2*pi*a*64/n);A,B=np.meshgrid(fx,fx);ck=np.sign(np.sin(2*pi*a*32/n))[None]*np.sign(np.sin(2*pi*a*32/n))[:,None];h=np.where(ck>0,np.abs(A)**.5,np.abs(B)**.5)+bn(rng,n,2)*.12+bn(rng,n,(18,2))*.12
    sv(nrm(h,2.2),'toile_n.png');sv(np.clip(.5+.16*(h-h.mean())/h.std()+.06*bn(rng,n,24),0,1),'toile_m.png')
    # medaillon : le dragon de l'anneau 10 enroule autour d'un nuage
    e=np.asarray(Image.open('/home/user/dix-anneaux/textures/10_dragon_energie.png').convert('L')).astype(float)/255;Hh,W=e.shape;n=1400;x=(np.arange(n)+.5)/n*2-1;X,Y=np.meshgrid(x,-x);r=np.hypot(X,Y);an=(np.arctan2(Y,X)/(2*pi)+.30)%1
    PER=T0.PERIM;s=(r-.72)/.135*8.1;row=(.5-s/PER)*Hh;g=map_coordinates(e,[row,an*W],order=1,mode='grid-wrap')*(np.abs(s)<7.6)
    m=T0.Motif();nm=T0.nuages;sc=1.0
    for d_ in(-1,1): m.spirale(d_*13.5,3,11.5,1.75,-pi/2,d_,3.0,r0=1.6)
    m.bez([(-13.5,-8.5),(-7,-14),(0,-18),(7,-14),(13.5,-8.5)],3.0);m.bez([(-11,17),(-5,22),(0,15.5),(5,22),(11,17)],2.7,(.2,.2))
    for d_ in(-1,1): m.bez([(d_*18,-13),(d_*27,-10),(d_*32,-1),(d_*30,8)],2.5,(.25,.4))
    P=np.vstack(m.p);w=np.concatenate(m.w);d,i=cKDTree(P).query(np.c_[X.ravel()*60,Y.ravel()*60],distance_upper_bound=8,workers=4);dd=np.where(np.isfinite(d),d-w[np.minimum(i,len(P)-1)],6).reshape(n,n);g=np.maximum(g,1-T0.smooth(-.5,.3,dd))
    for q,l in((.945,.011),(.905,.004),(.545,.007)): g=np.maximum(g,1-T0.smooth(l*.7,l*1.3,np.abs(r-q)))
    al=T0.smooth(.25,.55,g);fil=np.sin((X*np.cos(.6)+Y*np.sin(.6))*520+3*np.sin(an*40))*.5+.5;c=np.array([.86,.60,.24])*(.62+.38*fil)[...,None];sv(np.dstack([c,al]),'medaillon.png');sv(nrm(gf(al,2)*2.4+fil*.35*al,3),'medaillon_n.png')
    # peau : pores + grain tire de la photo
    q='/tmp/claude-0/s/444875041843/scratchpad/dl/mhd/usr/share/makehuman/data/skins/textures/young_lightskinned_male_diffuse3.png'
    im=np.asarray(Image.open(q).convert('RGB')).astype(float)/255;l=im.mean(2);hp=l-gf(l,3);n=2048;N1=rng.standard_normal((n,n));po=-np.clip(gf(N1,1.1,mode='wrap')*3-.9,0,1);h=np.clip(hp,-.08,.08)*7+po*.55+gf(N1,.7)*.25;sv(nrm(h,.55),'peau_n.png');Image.fromarray((im*255).astype('u1')).save(O+'peau.png')
