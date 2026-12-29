# Dragon des dix anneaux : sculpture par volumes fondus (SDF), maillage, reduction, occlusion par sommet -> web/data/dragon3d.bin
import numpy as np,json,struct,os,sys
from skimage.measure import marching_cubes
R_=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')
rng=np.random.default_rng(4)
class S:# chaque volume : distance + matiere ; fondu progressif
    def __init__(s,P):s.P=P;s.d=np.full(P.shape[:-1],9.,np.float32);s.m=np.zeros(P.shape[:-1],np.float32)
    def add(s,d,k=.03,m=0,sous=False):
        d=d.astype(np.float32)
        if sous:
            h=np.clip(.5-.5*(s.d+d)/k,0,1);s.d=s.d*(1-h)-d*h+k*h*(1-h);return
        h=np.clip(.5+.5*(s.d-d)/k,0,1);s.d=s.d*(1-h)+d*h-k*h*(1-h);s.m=np.where(h>.5,m,s.m)
    def ell(s,c,r,**k):
        q=(s.P-np.array(c))/np.array(r);l=np.linalg.norm(q,axis=-1);g=np.linalg.norm(q/np.array(r),axis=-1);s.add(l*(l-1)/np.maximum(g,1e-6),**k)
    def cap(s,a,b,ra,rb,ecr=(1,1,1),**k):
        e=1/np.array(ecr);a=np.array(a)*e;b=np.array(b)*e;P=s.P*e;ab=b-a;t=np.clip(((P-a)@ab)/(ab@ab),0,1);s.add((np.linalg.norm(P-a-t[...,None]*ab,axis=-1)-(ra+(rb-ra)*t))*min(ecr),**k)
    def courbe(s,pts,r0,r1,n=9,pw=1,**k):
        pts=np.array(pts,float);T=np.linspace(0,1,n);m=len(pts)-1;Q=[]
        for t in T:
            q=pts.copy()
            for j in range(m):q=q[:-1]*(1-t)+q[1:]*t
            Q.append(q[0])
        for i in range(n-1):
            f=lambda t:r0+(r1-r0)*t**pw
            # boite locale : on n'evalue que pres du segment
            lo=np.minimum(Q[i],Q[i+1])-r0-.07;hi=np.maximum(Q[i],Q[i+1])+r0+.07;s.loc(lo,hi,lambda z,i=i:z.cap(Q[i],Q[i+1],f(T[i]),f(T[i+1]),**k))
    def loc(s,lo,hi,f):
        i=[slice(max(0,np.searchsorted(s.ax[a],lo[a])-1),np.searchsorted(s.ax[a],hi[a])+1) for a in range(3)]
        if any(x.stop-x.start<2 for x in i):return
        z=S.__new__(S);z.P=s.P[i[0],i[1],i[2]];z.d=s.d[i[0],i[1],i[2]].copy();z.m=s.m[i[0],i[1],i[2]].copy();f(z);s.d[i[0],i[1],i[2]]=z.d;s.m[i[0],i[1],i[2]]=z.m
def grille(lo,hi,p):
    ax=[np.arange(lo[a],hi[a]+p,p,dtype=np.float32) for a in range(3)];P=np.stack(np.meshgrid(*ax,indexing='ij'),-1);P=np.concatenate([P[...,:1],P[...,1:]],-1);z=S(P);z.ax=ax;z.lo=np.array(lo);z.p=p;return z
SY=lambda f:(f(1),f(-1))
# matieres : 0 peau 1 corne/croc 2 oeil 3 criniere 4 gueule
def tete():
    z=grille((-.62,-.34,-1.05),(.62,.95,.92),.0085);P=z.P
    z.ell((0,.05,-.12),(.225,.20,.30),k=.05);z.cap((0,.055,.02),(0,.015,.60),.165,.115,ecr=(1.05,.78,1),k=.08)
    z.ell((0,.055,.66),(.125,.080,.105),k=.05)
    for s in(1,-1):
        z.ell((s*.075,.085,.70),(.062,.055,.065),k=.03);z.ell((s*.088,.098,.752),(.026,.022,.034),k=.018,sous=True)
        z.courbe([(s*.17,-.045,-.02),(s*.175,-.075,.25),(s*.13,-.05,.48),(s*.115,-.075,.70)],.036,.026,k=.03)
        z.courbe([(s*.055,.165,.30),(s*.13,.215,.14),(s*.235,.225,-.02),(s*.30,.30,-.20)],.034,.012,k=.035)# arcade
        z.ell((s*.165,.115,.105),(.075,.062,.085),k=.02,sous=True);z.ell((s*.142,.112,.10),(.055,.055,.060),k=.006,m=2)
        z.courbe([(s*.10,.075,.19),(s*.19,.055,.12),(s*.225,.09,-.01)],.020,.014,k=.02)# paupiere
        z.ell((s*.19,-.055,-.14),(.085,.125,.15),k=.05)
        z.courbe([(s*.20,.12,-.16),(s*.36,.20,-.24),(s*.44,.17,-.42)],.045,.008,pw=1.4,k=.03)# oreille
        # bois ramifies
        z.courbe([(s*.105,.19,-.14),(s*.17,.42,-.26),(s*.20,.52,-.55),(s*.34,.80,-.72)],.046,.013,n=13,k=.02,m=1)
        z.courbe([(s*.165,.40,-.34),(s*.29,.47,-.30),(s*.36,.62,-.24)],.028,.006,k=.02,m=1);z.courbe([(s*.21,.54,-.52),(s*.18,.68,-.56),(s*.12,.84,-.52)],.024,.006,k=.02,m=1)
        # crocs
        z.courbe([(s*.098,-.065,.655),(s*.108,-.16,.675),(s*.098,-.235,.64)],.024,.003,k=.008,m=1)
        for i,q in enumerate(np.linspace(.12,.57,7)):z.courbe([(s*(.150-.055*(q-.12)/.45),-.075,q),(s*(.148-.055*(q-.12)/.45),-.12-.018*(i%2),q+.01)],.017,.003,n=3,k=.006,m=1)
        # rides du museau
        for i in range(5):z.courbe([(s*.02,.150-.014*i,.30+.066*i),(s*.075,.135-.012*i,.32+.066*i),(s*.125,.055,.29+.066*i)],.012,.005,n=5,k=.016)
        # meches de criniere, en couronne
        for i in range(17):
            a=-1.05+i*.145;r=.17+.05*rng.random();c,q=np.cos(a),np.sin(a);L=.50+.38*rng.random();e=.55+.5*rng.random()
            z.courbe([(s*c*r,.03+q*r,-.17),(s*c*(r+.17*e),.04+q*(r+.15*e),-.30),(s*c*(r+.10*e),.05+q*(r+.20*e),-.30-L*.6),(s*c*(r+.22*e),.10+q*(r+.12*e)+.08*rng.random(),-.22-L)],.046,.004,n=9,pw=.9,k=.012,m=3)
        # moustaches
        z.courbe([(s*.12,.035,.70),(s*.30,.05,.90),(s*.44,.20,.55),(s*.58,.05,.18)],.017,.005,n=15,k=.012,m=3)
    z.courbe([(0,.20,.02),(0,.27,-.05),(0,.33,-.20)],.04,.006,k=.03);z.cap((0,0,-.25),(0,-.02,-.60),.185,.20,k=.05)
    z.cap((0,-.045,.10),(0,-.055,.60),.10,.065,ecr=(1,.32,1),k=.012,m=4)
    return z
def machoire():# pivot a l'origine
    z=grille((-.24,-.34,-.16),(.24,.14,.82),.0075)
    z.cap((0,-.03,0),(0,-.045,.60),.125,.082,ecr=(1.05,.55,1),k=.05);z.ell((0,-.055,.64),(.088,.05,.075),k=.04);z.ell((0,.030,.36),(.095,.035,.36),k=.02,sous=True);z.cap((0,.0,.08),(0,.012,.54),.052,.034,ecr=(1,.42,1),k=.012,m=4)
    for s in(1,-1):
        z.ell((s*.13,.02,-.02),(.055,.09,.10),k=.05);z.courbe([(s*.075,.0,.635),(s*.085,.075,.655),(s*.078,.125,.63)],.019,.003,k=.008,m=1)
        for q in np.linspace(.18,.55,6):z.courbe([(s*(.125-.045*(q-.18)/.37),.0,q),(s*(.122-.045*(q-.18)/.37),.045,q+.005)],.014,.003,n=3,k=.006,m=1)
        for i in range(4):z.courbe([(s*.03*i,-.075,.62-.10*i),(s*.035*i,-.17,.62-.13*i),(s*.03*i,-.27+.03*i,.50-.13*i)],.026,.003,n=6,k=.012,m=3)
        for i in range(3):z.courbe([(s*.12,-.02,-.02+.05*i),(s*.19,-.07,-.08+.05*i),(s*.20,-.15,-.15+.03*i)],.026,.004,n=5,k=.012,m=3)
    return z
def patte():# epaule a l'origine, griffes vers +Z -Y
    z=grille((-.30,-.92,-.42),(.30,.16,.52),.0085)
    z.ell((0,-.05,0),(.13,.17,.16),k=.05);z.courbe([(0,-.02,0),(.0,-.28,-.12),(.0,-.42,-.22)],.12,.075,k=.05);z.courbe([(0,-.42,-.22),(0,-.52,-.10),(0,-.68,.05)],.072,.052,k=.04);z.ell((0,-.70,.09),(.085,.05,.10),k=.04)
    for a in(-.62,-.21,.21,.62):
        s,c=np.sin(a),np.cos(a);z.courbe([(s*.05,-.70,.12),(s*.17,-.64,.10+c*.14),(s*.23,-.75,.10+c*.24)],.034,.024,n=7,k=.02);z.courbe([(s*.225,-.735,.10+c*.235),(s*.27,-.72,.10+c*.33),(s*.275,-.84,.10+c*.37)],.023,.003,n=7,k=.008,m=1)
    z.courbe([(0,-.70,.03),(0,-.67,-.06),(0,-.76,-.12)],.03,.02,n=6,k=.02);z.courbe([(0,-.75,-.115),(0,-.78,-.18),(0,-.86,-.17)],.02,.003,n=6,k=.008,m=1)
    for i in range(6):
        t=i/5;z.courbe([(0,-.16-.22*t,-.12-.12*t),(0,-.13-.22*t,-.26-.12*t),(0,-.04-.20*t,-.36-.06*t)],.03,.003,n=6,k=.014,m=3)
    return z
def epine():
    z=grille((-.07,-.08,-.34),(.07,.36,.16),.007);z.courbe([(0,-.05,.04),(0,.12,.0),(0,.22,-.10),(0,.30,-.28)],.052,.003,n=11,k=.02,m=3);z.d=np.maximum(z.d,np.abs(z.P[...,0])-.030);return z
def maille(z,cible):
    from scipy.ndimage import map_coordinates,gaussian_filter
    d=gaussian_filter(z.d,.6);V,F,_,_=marching_cubes(d,0.,spacing=(z.p,)*3);V+=z.lo
    import bpy;bpy.ops.wm.read_factory_settings(use_empty=True);me=bpy.data.meshes.new('a');me.from_pydata(V.tolist(),[],F.tolist());o=bpy.data.objects.new('a',me);bpy.context.collection.objects.link(o);m=o.modifiers.new('d','DECIMATE');m.ratio=min(1,cible/len(F));e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles()
    V=np.empty(len(e.vertices)*3,np.float32);e.vertices.foreach_get('co',V);V=V.reshape(-1,3);F=np.empty(len(e.loop_triangles)*3,np.int32);e.loop_triangles.foreach_get('vertices',F);F=F.reshape(-1,3)
    ech=lambda a,P,o=1:map_coordinates(a,((P-z.lo)/z.p).T,order=o,mode='nearest');h=z.p
    N=np.stack([ech(d,V+np.eye(3)[a]*h)-ech(d,V-np.eye(3)[a]*h) for a in range(3)],-1);N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9
    ao=np.ones(len(V))
    for r in(.015,.035,.07,.12):ao-=.42*np.clip(1-ech(d,V+N*r)/r,0,1)*(.6 if r>.05 else .5)
    cav=np.clip(.5+(ech(gaussian_filter(z.d,3.2),V)-ech(d,V))*24,0,1)
    fl=np.einsum('ij,ij->i',np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]),N[F[:,0]]).mean();F=F if fl>0 else F[:,::-1]
    return V,N,np.stack([np.clip(ao,.05,1),ech(z.m,V,0)/4,cav,np.ones(len(V))],-1),F
if __name__=='__main__':
    h={};B=b''
    for n,f,c in(('tete',tete,34000),('machoire',machoire,9000),('patte',patte,7000),('epine',epine,420)):
        V,N,C,F=maille(f(),c);e={'n':len(V),'ni':F.size}
        for k,a in(('p',V.astype('<f4')),('no',np.c_[np.round(N*127),np.zeros(len(N))].astype(np.int8)),('c',np.round(C*255).astype(np.uint8)),('i',F.astype('<u2' if len(V)<65536 else '<u4'))):
            B+=b'\0'*(-len(B)%4);e[k]=len(B);B+=a.tobytes()
        h[n]=e;print(n,len(V),len(F),V.min(0).round(2),V.max(0).round(2))
    j=json.dumps(h).encode();j+=b' '*(-len(j)%4);open(R_+'/web/data/dragon3d.bin','wb').write(struct.pack('<I',len(j))+j+B);print((len(B)+len(j))//1024,'Ko')
