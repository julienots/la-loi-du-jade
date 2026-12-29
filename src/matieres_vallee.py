# Matieres de la vallee (CC0 Poly Haven et ambientCG) : 16 couches couleur + normale/rugosite, et planche de feuillages composee branche par branche
import sys,os,glob,math
import numpy as np
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
T=sys.argv[1];O=sys.argv[2]
lin=lambda x:np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4);srgb=lambda x:np.where(x<=.0031308,x*12.92,1.055*np.maximum(x,1e-9)**(1/2.4)-.055)
def f(n,*k):
    for p in sorted(glob.glob(f'{T}/{n}/*/*')):
        b=os.path.basename(p).lower()
        if any(q in b for q in k):return p
def lit(p,g=False,s=1024):return np.asarray(Image.open(p).convert('L' if g else 'RGB').resize((s,s),Image.LANCZOS)).astype(np.float32)/255
M=[('Grass005',.9),('Ground015',.85),('Ground020',.8),('Rock011',.55),('large_pebbles',.6),('mossy_cobblestone',.7),('rough_wood',.7),('old_planks_02',.7),('clay_plaster',.5),('grey_roof_01',.5),('Rock020',.5),('thatch_roof_angled',.8),('pine_bark',.7),('sakura_bark',.6),('bamboo_wall',.8),('Rock022',.4)]
def mat(k):
    i,(n,g)=k;c=lin(lit(f(n,'diff','color')));a=f(n,'_ao','ambientocc')
    if a:c=c*(.35+.65*lit(a,1))[...,None]
    l=c.mean(-1,keepdims=True);c=l+(c-l)*g;m=c.mean((0,1));c=c*(.30/m.mean())
    r=f(n,'rough');no=lit(f(n,'nor_gl','normalgl'));r=lit(r,1) if r else np.full(no.shape[:2],.8)
    s=lambda x,q,nom:Image.fromarray((np.clip(x,0,1)*255+.5).astype(np.uint8)).save(f'{O}/{nom}.webp',quality=q,method=5)
    s(srgb(np.clip(c,0,1)),84,f'v{i}_c');s(np.dstack([no[...,0],no[...,1],r]),90,f'v{i}_n');return i,n,np.round(m,3)
# ---------- feuillages : on decoupe les feuilles des planches, on les pose sur des rameaux
from scipy import ndimage as nd
def feuilles(n,mi=400):
    c=np.asarray(Image.open(f(n,'color')).convert('RGB'));o=np.asarray(Image.open(f(n,'opacity')).convert('L'))
    if c.shape[0]!=o.shape[0]:o=np.asarray(Image.fromarray(o).resize(c.shape[1::-1]))
    L,k=nd.label(o>90);R=[]
    for s,i in zip(nd.find_objects(L),range(1,k+1)):
        m=(L[s]==i)
        if m.sum()<mi:continue
        a=np.where(m,o[s],0).astype(np.uint8);q=c[s].copy();d,j=nd.distance_transform_edt(~(a>200),return_indices=True);q=q[j[0],j[1]];R.append(Image.fromarray(np.dstack([q,a])))
    return R
def droit(im,bas=True):
    # aligne la feuille : tige en bas, pointe en haut
    a=np.asarray(im)[...,3]>90;y,x=np.nonzero(a);P=np.c_[x,y].astype(float);m=P.mean(0);w,v=np.linalg.eigh(np.cov((P-m).T));d=v[:,1];t=(P-m)@d;l=np.abs((P-m)@v[:,0]);q=np.ptp(t)
    fin=lambda s:l[(t*s)>np.percentile(t*s,88)].mean()
    if fin(1)<fin(-1):d=-d  # d pointe vers le cote large
    ang=math.degrees(math.atan2(d[0],-d[1]));return im.rotate(ang,expand=True,resample=Image.BICUBIC)
def PCA(im):
    a=np.asarray(im)[...,3]>90;y,x=np.nonzero(a);P=np.c_[x,y].astype(float);w,v=np.linalg.eigh(np.cov((P-P.mean(0)).T));d=v[:,1];d=d if d[1]<0 else -d;return d[0],-d[1]
def pose(I,im,x,y,ang,l,lum=1,ancre=.96):
    h=im.height*l/im.height;w=im.width*l/im.height;q=im.resize((max(2,int(w)),max(2,int(h))),Image.LANCZOS);S=int(2.3*max(q.size))+4;C=Image.new('RGBA',(S,S));C.paste(q,(S//2-q.width//2,S//2-int(q.height*ancre)));C=C.rotate(-ang,resample=Image.BICUBIC,center=(S/2,S/2));a=np.asarray(C).astype(np.float32);a[...,:3]*=lum;C=Image.fromarray(np.clip(a,0,255).astype(np.uint8));I.alpha_composite(C,(max(0,int(x-S/2)),max(0,int(y-S/2))),(max(0,-int(x-S/2)),max(0,-int(y-S/2))))
def tige(I,P,w0,w1,c):
    from PIL import ImageDraw
    D=ImageDraw.Draw(I)
    for k in range(len(P)-1):
        w=w0+(w1-w0)*k/len(P);D.line([tuple(P[k]),tuple(P[k+1])],fill=c+(255,),width=max(2,int(w)));D.ellipse([P[k][0]-w/2,P[k][1]-w/2,P[k][0]+w/2,P[k][1]+w/2],fill=c+(255,))
Z=1024
def rameau(F,n,l,seed,c=(70,52,38),ouv=62,brins=5,dens=1,lum=(.62,1.12),tomb=0):
    r=np.random.default_rng(seed);I=Image.new('RGBA',(Z,Z));B=[]
    def br(x,y,a,L,k):
        P=[(x,y)];da=r.normal(0,.5)
        for i in range(12):a+=da+r.normal(0,2)+tomb*math.sin(math.radians(a))*1.5;x+=math.sin(math.radians(a))*L/12;y-=math.cos(math.radians(a))*L/12;P.append((x,y))
        B.append((P,k,a));return P
    P=br(Z/2,Z-6,r.normal(0,4),Z*.80,0)
    for i in range(brins):
        t=3+int(i*8/brins);s=1 if i%2 else -1;br(*P[t],s*(ouv*.62+r.uniform(-8,8))*(1-.35*t/12),Z*(.46-.022*t)*r.uniform(.85,1.1),1)
    E=[]
    for P,k,a in B:
        for j in range(int(n*(1 if k else 1.2)*dens)):
            t=r.uniform(.22 if k else .30,1.0);q=t*(len(P)-1);i=min(len(P)-2,int(q));u=q-i;x=P[i][0]*(1-u)+P[i+1][0]*u;y=P[i][1]*(1-u)+P[i+1][1]*u;d=math.degrees(math.atan2(P[i+1][0]-P[i][0],-(P[i+1][1]-P[i][1])));s=r.choice([-1,1]);an=d+s*r.uniform(18,ouv+18)*(1-.55*max(0,t-.8)/.2);an+=tomb*math.sin(math.radians(an))*18;E.append((r.random(),x,y,an,l*r.uniform(.72,1.12)*(1-.25*t)))
    E.sort()
    for i,(z,x,y,an,L) in enumerate(E):
        if i==int(len(E)*.45):
            for P,k,a in B:tige(I,P,13 if k==0 else 7,3,c)
        pose(I,F[r.integers(len(F))],x,y,an,L,lum[0]+(lum[1]-lum[0])*z)
    return I
def aiguilles(seed,c0,c1):
    r=np.random.default_rng(seed);S=2;I=Image.new('RGBA',(Z*S,Z*S));from PIL import ImageDraw
    D=ImageDraw.Draw(I);B=[]
    def br(x,y,a,L):
        P=[(x,y)]
        for i in range(10):a+=r.normal(0,3)-a*.05;x+=math.sin(math.radians(a))*L/10;y-=math.cos(math.radians(a))*L/10;P.append((x,y))
        B.append(P);return P
    P=br(Z,Z*S-10,0,Z*S*.60)
    for i in range(6):br(*P[2+i],(1 if i%2 else -1)*r.uniform(38,62),Z*S*r.uniform(.22,.36)*(1-.05*i))
    N=[]
    for P in B:
        for j in range(12):
            t=.35+.65*(j+r.random())/12;q=t*9.99;i=int(q);u=q-i;x=P[i][0]*(1-u)+P[i+1][0]*u;y=P[i][1]*(1-u)+P[i+1][1]*u;d=math.atan2(P[i+1][0]-P[i][0],-(P[i+1][1]-P[i][1]))
            for k in range(30):N.append((r.random()+.15*t,x+r.normal(0,5),y+r.normal(0,5),d+r.normal(0,.62)*(1.25-.4*t),Z*S*r.uniform(.085,.150)))
    N.sort()
    for i,(z,x,y,a,L) in enumerate(N):
        if i==len(N)//2:
            for P in B:tige(I,P,24,9,(82,62,46))
        k=z*r.uniform(.8,1.1);c=tuple(int(np.clip(c0[q]+(c1[q]-c0[q])*k,0,255)) for q in range(3));m=(x+math.sin(a+.10)*L*.5,y-math.cos(a+.10)*L*.5);e=(x+math.sin(a)*L,y-math.cos(a)*L);D.line([(x,y),m,e],fill=c+(255,),width=5 if z>.5 else 6)
    return I.resize((Z,Z),Image.LANCZOS)
def epis(F,n,seed,lum=(.6,1.1),l=(.5,.95),ec=26):
    r=np.random.default_rng(seed);I=Image.new('RGBA',(Z,Z))
    for z in sorted(r.random(n)):pose(I,F[r.integers(len(F))],Z/2+r.normal(0,Z*.10),Z-4,float(np.clip(r.normal(0,ec),-16,16)),Z*r.uniform(*l),lum[0]+(lum[1]-lum[0])*z,.99)
    return I
def teinte(L,k):
    R=[]
    for i in L:a=np.asarray(i).astype(np.float32);a[...,:3]=np.clip(a[...,:3]*np.array(k),0,255);R.append(Image.fromarray(a.astype(np.uint8)))
    return R
def bambou(seed):
    F=[droit(x) for x in feuilles('Foliage006',900)];F=[x for x in F if x.height>x.width*3.2] or F;r=np.random.default_rng(seed);I=Image.new('RGBA',(Z,Z));B=[]
    for k in range(4):
        x,y,a=Z/2+r.normal(0,8),Z-4,r.uniform(-34,34);P=[(x,y)]
        for i in range(12):a+=np.sign(a)*2.2+r.normal(0,2);x+=math.sin(math.radians(a))*Z*.07;y-=math.cos(math.radians(a))*Z*.07;P.append((x,y))
        B.append(P)
    E=[]
    for P in B:
        for i in range(4,13):
            for k in range(3):a=math.degrees(math.atan2(P[i][0]-P[i-1][0],-(P[i][1]-P[i-1][1])));E.append((r.random(),*P[i],a+r.normal(0,46),Z*r.uniform(.17,.30)))
    E.sort()
    for i,(z,x,y,a,L) in enumerate(E):
        if i==len(E)//3:[tige(I,P,7,3,(120,130,60)) for P in B]
        pose(I,F[r.integers(len(F))],x,y,a,L,.65+.55*z)
    return I
def planche():
    D=lambda n,m=400:[droit(x) for x in feuilles(n,m)]
    vert=D('LeafSet014');er=D('LeafSet010');ro=D('LeafSet028')+D('LeafSet027');gr=D('LeafSet022');fo=D('LeafSet025')
    ep=[x.rotate(-a,expand=True,resample=Image.BICUBIC) for x,a in [(x,-math.degrees(math.atan2(*PCA(x)))) for x in (lambda L:[q for q in L if max(q.size)>.62*max(max(w.size) for w in L)])(feuilles('Foliage002',250))]]
    J=[lambda:rameau(teinte(er,(.55,.72,.45)),17,190,1,tomb=.1),lambda:rameau(teinte(ro,(1.0,.62,.55)),17,190,2,tomb=.1),lambda:bambou(3),lambda:aiguilles(4,(26,44,24),(104,128,62)),lambda:rameau(teinte(vert,(.62,.74,.50)),20,150,5,brins=6),lambda:rameau(teinte(gr,(.6,.75,.5)),15,190,6,brins=4,ouv=50),lambda:epis(teinte(ep,(1.0,.95,.72)),16,7,ec=9),lambda:rameau(teinte(vert,(.95,1.0,.42)),26,105,8,brins=6,ouv=34,tomb=1.0,c=(110,104,52))]
    with ThreadPoolExecutor(4) as p:L=list(p.map(lambda q:q(),J))
    A=np.zeros((Z*2,Z*4,4),np.uint8)
    for k,i in enumerate(L):
        a=np.asarray(i).copy();al=a[...,3]>40;d,j=nd.distance_transform_edt(~al,return_indices=True);a[...,:3]=a[j[0],j[1],:3];a[:3,:,3]=a[:,:3,3]=a[:,-3:,3]=0;A[k//4*Z:(k//4+1)*Z,k%4*Z:(k%4+1)*Z]=a
    Image.fromarray(A).resize((Z*2,Z),Image.LANCZOS).save(O+'/feuillage.webp',quality=88,method=5,exact=True);return A
if __name__=='__main__':
    if 'f' not in sys.argv[3:]:
        with ThreadPoolExecutor(4) as p:[print(*r) for r in p.map(mat,enumerate(M))]
    A=planche();b=np.zeros(A.shape[:2]+(3,),np.float32)+[.35,.42,.5];a=A[...,3:]/255.;Image.fromarray((A[...,:3]*a+b*255*(1-a)).astype(np.uint8)).resize((1600,800)).save(sys.argv[2]+'/../../../'+'x.png' if 0 else os.environ.get('VUE','/dev/null') if os.environ.get('VUE') else '/tmp/x.png')
