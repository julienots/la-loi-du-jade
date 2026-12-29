"""Fabrique des personnages du jeu -> web/data/<nom>.bin (entete JSON + tampons) + textures webp + gestes.bin
usage : troupe.py heros | gestes | <pnj...>"""
import sys,json,struct,io;sys.path.insert(0,'/home/user/la-loi-du-jade/src/origine')
import bpy
from habillage import *
import corps as C0
from mathutils.bvhtree import BVHTree
from mathutils import Vector
from scipy.spatial.transform import Rotation as Ro
from PIL import Image,ImageDraw,ImageFilter
OUT='/home/user/la-loi-du-jade/web/data/';TX='/home/user/la-loi-du-jade/textures/';gl=lambda v:np.stack([v[...,0],v[...,2],-v[...,1]],-1);FB=BASE['nf']==0;WB=poids()
def tri4(f):
    f=np.asarray(f)
    if f.shape[1]==3: return np.c_[f,np.full(len(f),-1)]
    d=(f[:,3]==f[:,0])|(f[:,3]==f[:,2]);f=f.copy();f[d,3]=-1;return f
_X='expression/units/asian/'
def visages():
    """parle, ferme, triste, colere, sourire : deplacements du corps de base"""
    c=lambda *L:sum(cible(_X+n)*w for n,w in L)
    return np.array([c(('mouth-open',1.),('mouth-parling',.25)),c(('eye-left-closure',1.),('eye-right-closure',1.)),
     c(('eyebrows-left-inner-up',1.),('eyebrows-right-inner-up',1.),('mouth-depression',.75),('eye-left-slit',.35),('eye-right-slit',.35)),
     c(('eyebrows-left-down',1.),('eyebrows-right-down',1.),('mouth-compression',.7),('nose-compression',.5),('eye-left-slit',.4),('eye-right-slit',.4)),
     c(('mouth-corner-puller',.9),('eye-left-slit',.3),('eye-right-slit',.3))])
def palais(V,P0,E,N0,BV):
    """1 au fond de la bouche, 0 sur la peau"""
    m=np.linalg.norm(E[0],axis=1);q=P0[(m>.004)&(np.abs(P0[:,0])<.012)];q=q[q[:,1]<q[:,1].min()+.006];y=q[:,1].min();z=q[:,2].mean();b=(np.abs(P0[:,0])<.032)&(np.abs(P0[:,2]-z)<.030)&(P0[:,1]<y+.075)&(P0[:,1]>y+.004);c=np.zeros(len(P0));i=np.nonzero(b)[0];c[i]=np.clip((.42-occl(P0[i],N0[i],BV,.045))/.22,0,1);d,j=cKDTree(P0).query(V,k=3);w=1/(d+1e-5)**2;w/=w.sum(1,keepdims=True);return ((c[j]*w).sum(1))[:,None]
def vis_de(V,P0,E):
    """E (k,n,3) porte par les points P0 -> points V"""
    d,i=cKDTree(P0).query(V,k=4);w=1/(d+1e-5)**2;w[d[:,0]<1e-5,1:]=0;w/=w.sum(1,keepdims=True);return np.einsum('nk,mnkj->mnj',w,E[:,i])
def decime(v,f,uv,cible,garde=None):
    """Blender : reduit a ~cible triangles ; renvoie v, triangles, uv par coin"""
    f=tri4(f);u,r=np.unique(f[f>=0],return_inverse=True);g=np.full(f.shape,-1);g[f>=0]=r.ravel();v=v[u];n=(g>=0).sum(1);me=bpy.data.meshes.new('d');me.from_pydata(v.tolist(),[],[[a for a in q if a>=0] for q in g.tolist()]);L=me.uv_layers.new(name='u');L.data.foreach_set('uv',uv[...,:2][g>=0].astype('f4').ravel());o=bpy.data.objects.new('d',me);bpy.context.scene.collection.objects.link(o);nt=(n-2).sum()
    if nt>cible: m=o.modifiers.new('d','DECIMATE');m.ratio=cible/nt;m.use_collapse_triangulate=True
    if nt>cible and garde is not None: gr=o.vertex_groups.new(name='g');gr.add([int(i) for i in np.nonzero(~garde[u])[0]],1.,'REPLACE');m.vertex_group='g';m.vertex_group_factor=1000.
    dg=bpy.context.evaluated_depsgraph_get();e=o.evaluated_get(dg);k=e.to_mesh();k.calc_loop_triangles();V=np.zeros(len(k.vertices)*3,'f4');k.vertices.foreach_get('co',V);T=np.zeros(len(k.loop_triangles)*3,'i4');k.loop_triangles.foreach_get('vertices',T);l=np.zeros_like(T);k.loop_triangles.foreach_get('loops',l);U=np.zeros(len(k.loops)*2,'f4');k.uv_layers[0].data.foreach_get('uv',U);R=V.reshape(-1,3).astype(float),T.reshape(-1,3),U.reshape(-1,2)[l].reshape(-1,3,2).astype(float);e.to_mesh_clear();bpy.data.objects.remove(o);bpy.data.meshes.remove(me);return R
def ntri(V,T):
    n=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]);N=np.zeros_like(V);[np.add.at(N,T[:,k],n) for k in range(3)];return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12)
_r=np.arange(12);_z=1-(_r+.5)/12*.9;_p=_r*2.39996;HEM=np.c_[np.sqrt(1-_z**2)*np.cos(_p),np.sqrt(1-_z**2)*np.sin(_p),_z]
def occl(P,N,BV,dist=.11):
    t=np.cross(N,[.3,.8,.5]);t/=np.linalg.norm(t,axis=1,keepdims=True)+1e-9;b=np.cross(N,t);A=np.ones(len(P))
    for i in range(len(P)):
        o=Vector(P[i]+N[i]*.003);s=0
        for h in HEM:
            d=BV.ray_cast(o,Vector(t[i]*h[0]+b[i]*h[1]+N[i]*h[2]),dist)[3]
            if d is not None: s+=1-(d/dist)**.6
        A[i]=1-s/12
    return A
def poidsn(W,n): K=np.argsort(-W,1)[:,:n];w=np.take_along_axis(W,K,1);return K,w/w.sum(1,keepdims=True)
class Perso:
    def __init__(s,nom,H): s.nom=nom;s.H=H;s.M=[];s.B=bytearray();s.x={}
    def t(s,a):
        while len(s.B)%4: s.B.append(0)
        o=len(s.B);a=np.ascontiguousarray(a);s.B.extend(a.tobytes());return [o,int(a.size)]
    def maille(s,nom,mat,P):
        """P : liste de (v,tri,uvcoin,W,couleur(n,3)|None) ; fusionne en un appel de dessin"""
        s.M.append((nom,mat,P))
    def ecrit(s,normales_fixes=None):
        V=[];T=[];o=0
        for _,_,P in s.M:
            for p in P:
                if len(p)<6 or not p[5].get('sans'): V.append(p[0]);T.append(p[1]+o);o+=len(p[0])
        V=np.vstack(V);BV=BVHTree.FromPolygons(V.tolist(),np.vstack(T).tolist());J=[];nt=0
        for nom,mat,P in s.M:
            A=dict(p=[],n=[],u=[],c=[],j=[],w=[],i=[],m=[]);VI=[];vq=any(len(p)>5 and 'vis' in p[5] for p in P);o=0;mo=any(len(p)>5 and 'morph' in p[5] for p in P)
            for p in P:
                v,t,uv,W,c=p[:5];k=p[5] if len(p)>5 else {};N=k['N'] if 'N' in k else ntri(v,t);a=np.ones(len(v)) if k.get('sans') else np.clip(occl(v,N,BV),.15,1)**1.2;c=np.ones((len(v),3)) if c is None else np.broadcast_to(c,(len(v),3));c=c*a[:,None]
                co=t.ravel();U=uv.reshape(-1,2);key=np.c_[co,np.round(U*8192).astype(np.int64)];_,ix,inv=np.unique(key,axis=0,return_index=True,return_inverse=True);q=co[ix];K,w=(poidsn(W,8) if s.x.get('os8') else poids4(W));wq=np.round(w*255).astype(int);wq[:,0]+=255-wq.sum(1)
                if vq: z_=k['vis'] if 'vis' in k else np.zeros((5,len(v),3));VI.append(np.stack([gl(z[q]) for z in z_]))
                A['m'].append(gl((k['morph'] if 'morph' in k else np.zeros_like(v))[q]));A['p'].append(gl(v[q]));A['n'].append(gl(N[q]));A['u'].append(U[ix]);A['c'].append(c[q]);A['j'].append(K[q]);A['w'].append(wq[q]);A['i'].append(inv.ravel()+o);o+=len(q)
            A={k:np.concatenate(x) for k,x in A.items()};nt+=len(A['i'])//3
            J.append(dict(nom=nom,mat=mat,n=len(A['p']),p=s.t(A['p'].astype('f4')),no=s.t(np.c_[np.round(np.clip(A['n'],-1,1)*127),np.zeros(len(A['n']))].astype('i1')),u=s.t(A['u'].astype('f4')),c=s.t(np.c_[np.round(np.clip(A['c'],0,1)*255),np.full(len(A['c']),255)].astype('u1')),j=s.t(A['j'][:,:4].astype('u1')),w=s.t(A['w'][:,:4].astype('u1')),**(dict(j2=s.t(A['j'][:,4:].astype('u1')),w2=s.t(A['w'][:,4:].astype('u1'))) if A['j'].shape[1]>4 else {}),i=s.t(A['i'].astype('u4' if o>65535 else 'u2')),i32=bool(o>65535),**({'mo':s.t(A['m'].astype('f4'))} if mo else {}),**({'vi':s.t(np.round(np.concatenate(VI,1).clip(-.9,.9)*32767).astype('i2'))} if vq else {})))
        s.x.update(nom=s.nom,H=gl(s.H).round(5).ravel().tolist(),mailles=J);h=json.dumps(s.x,separators=(',',':')).encode();h+=b' '*(-len(h)%4);open(OUT+s.nom+'.bin','wb').write(struct.pack('<I',len(h))+h+bytes(s.B));print(f"{s.nom:10s} {nt} tris {len(J)} dessins {(len(s.B)+len(h))/1e6:.2f} Mo")
def webp(im,nom,q=84): im.save(OUT+nom+'.webp','WEBP',quality=q,method=5,exact=True);print('  image',nom,im.size,os.path.getsize(OUT+nom+'.webp')//1024,'ko')
srgb=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055)
def rubans(X,W,larg,coul,P0,N0,rng,tw=.55):
    """meches -> rubans, normales du crane pour un eclairage doux"""
    m=X.shape[1];T=np.gradient(X,axis=1);T/=np.linalg.norm(T,axis=2,keepdims=True)+1e-9;ix=cKDTree(P0).query(X.reshape(-1,3))[1];n=N0[ix].reshape(X.shape);n=n-T*(n*T).sum(2,keepdims=True);n/=np.linalg.norm(n,axis=2,keepdims=True)+1e-9;a=rng.uniform(-tw,tw,len(X))[:,None,None];Sd=np.cross(T,n);sd=Sd*np.cos(a)+n*np.sin(a);u=np.linspace(0,1,m);la=(larg*(1-.85*u**2.2))[None,:,None]*rng.uniform(.6,1.3,len(X))[:,None,None];V=np.stack([X-sd*la,X+sd*la],2).reshape(-1,3);nq=n*.9+Sd*rng.uniform(-.5,.5,len(X))[:,None,None];nq/=np.linalg.norm(nq,axis=2,keepdims=True);b=np.arange(len(X))[:,None]*(m*2)+np.arange(m-1)[None]*2;t=np.stack([b,b+1,b+3,b,b+3,b+2],-1).reshape(-1,3)
    c=np.repeat(np.repeat((coul*rng.uniform(.6,1.3,len(X))[:,None])[:,None]*(.45+.55*u)[None,:,None],2,1).reshape(len(X),m,2,3) if 0 else ((coul*rng.uniform(.6,1.3,len(X))[:,None])[:,None]*(.45+.55*u)[None,:,None])[:,:,None],2,2).reshape(-1,3);uv=np.zeros((len(t),3,2));return V,t,uv,np.repeat(np.repeat(W[:,None],m,1)[:,:,None],2,2).reshape(-1,W.shape[1]) if W.ndim==2 and len(W)==len(X) else np.tile(W,(len(V),1)),np.clip(c,0,1),dict(sans=1,N=np.repeat(nq[:,:,None],2,2).reshape(-1,3))
# ------------------------------------------------------------------ HEROS : le modele d'origine, inchange
def heros():
    D_=pickle.load(open(TMP+'perso.pkl','rb'));O=D_['pieces'];H=D_['H'];G=D_['G'];rng=np.random.default_rng(5);v=morpho();Pv=vers(v);F=BASE['f'][FB];ku=np.unique(F);Nv=normales(Pv,F);P=Perso('duan',H);P.x['os8']=1
    # tissu : huit os par point et drape lisse, sinon la coupe a quatre os plisse et dechire la jupe
    from scipy import sparse
    ve=O['veste'];FT=np.r_[ve['f'],O['parements']['f']];e_=aretes(FT);n_=len(ve['v']);Am=sparse.coo_matrix((np.ones(2*len(e_)),(np.r_[e_[:,0],e_[:,1]],np.r_[e_[:,1],e_[:,0]])),(n_,n_)).tocsr();Am=sparse.diags(1/np.maximum(np.asarray(Am.sum(1)).ravel(),1))@Am;WT=ve['W']
    for _ in range(40): WT=.5*WT+.5*(Am@WT)
    TV=cKDTree(ve['v'])
    for k_ in('fermeture','boutons','ceinture','noeud','lisere_ourlet'): O[k_]['W']=poids_de(O[k_]['v'],ve['v'],WT,6)
    ve['W']=O['parements']['W']=WT
    def defait(x,n):
        d0=defait0(x,n)
        if n not in LIS:
            r=defait0(ve,n);d=r-ve['v']
            for _ in range(40): d=.4*d+.6*(Am@d)
            LIS[n]=ve['v']+d-r
        if len(x['v'])==n_: return d0+LIS[n]
        if x is O['pantalon']: return d0
        return d0+LIS[n][TV.query(x['v'],k=6)[1]].mean(1)
    LIS={}
    def defait0(x,n):
        K,w=poidsn(x['W'],8);M=G[n];A=np.einsum('nk,nkij->nij',w,M[K][:,:,:3,:3]);t=np.einsum('nk,nki->ni',w,M[K][:,:,:3,3]);return np.linalg.solve(A,(x['pose'][n]-t)[...,None])[...,0]
    def interp4(V,V0,X): d,i=cKDTree(V0).query(V,k=4);w=1/(d+1e-4)**2;w/=w.sum(1,keepdims=True);return np.einsum('nk,nkj->nj',w,X[i])
    def pc(k,cible,ech=1.,coul=None,sel=None,dec=0,uv=None):
        x=O[k];ps=bool(x.get('pose'));vr=defait(x,'salut') if ps else x['v'];g=defait(x,'garde') if ps else None;f=x['f'];u=x['uv'] if uv is None else uv
        if dec: nf=np.r_[O['veste']['f'],O['parements']['f']];vr=vr+normales(vr,nf)*dec;g=g+normales(g,nf)*dec
        if sel is not None: f,u=f[sel],u[sel]
        V,T,U=decime(vr,f,u,cible);return V,T,U*ech,poids_de(V,vr,x['W'],4),coul,({'morph':interp4(V,vr,g-vr)} if ps else {})
    V,T,U,W,_,k_=pc('peau',30000);q=interp4(V,O['peau']['v'],D_['cuir'][:,None].astype(float))*.88;E_=np.array([vers(v+z)-Pv for z in visages()]);P.maille('peau','peau',[(V,T,U,W,(1-q+q*np.array([[.05,.045,.045]]))*(1-palais(V,Pv[ku],E_[:,ku],Nv[ku],BVHTree.FromPolygons(Pv.tolist(),tri4(F)[:,:3].tolist()+[q for q in tri4(F)[:,[0,2,3]].tolist() if q[2]>=0]))*.93),dict(vis=vis_de(V,Pv[ku],E_[:,ku])))])
    P.maille('veste','veste',[pc('veste',24000,1/.12)])
    zc=(H[IB['spine02']][2]+H[IB['spine01']][2])/2+.035;R_=.112;x=O['veste'];C_=x['v'][x['f']];s=(np.linalg.norm((C_-[0,0,zc])[...,[0,2]],axis=2).min(1)<R_)&(C_.mean(1)[:,1]>.01);ud=np.stack([.5-C_[...,0]/(2*R_),.5+(C_[...,2]-zc)/(2*R_)],-1);P.maille('dragon','dragon',[pc('veste',2600,1,None,s,.0011,ud)])
    A=lambda *c:np.array(c)
    P.maille('metal','metal',[pc('boutons',3000,1,A(.86,.52,.15)),pc('fermeture',900,1,A(.86,.52,.15)),pc('lisere_col',1400,1,A(.86,.52,.15)),pc('lisere_ourlet',1500,1,A(.86,.52,.15))])
    P.maille('ceinture','ceinture',[pc('ceinture',2800,1/.04,A(.040,.032,.028)),pc('noeud',900,1/.04,A(.040,.032,.028))]);P.maille('bord','bord',[pc('col',2600,1/.05,A(.022,.020,.023)),pc('parements',2000,1/.05,A(.022,.020,.023))])
    P.maille('toile','toile',[pc('pantalon',14000,1/.045,A(.030,.031,.037)),pc('bandes',4000,1/.03,A(.36,.31,.245)),pc('chaussons',4000,9,A(.024,.024,.026)),pc('semelles',1200,1,A(.60,.53,.42))])
    # pans de la ceinture : deux chaines d'os simulees dans le jeu
    x=O['pans'];nx=7;ny=[int(l/.0085) for l in(.40,.34)];NR=4;nb=len(OS);W=np.zeros((len(x['v']),nb+2*NR));HJ=[];o=0
    for c_,m in enumerate(ny):
        g=x['v'][o:o+m*nx].reshape(m,nx,3);mi=g.mean(1);HJ.append(np.array([[np.interp(r/NR*(m-1),np.arange(m),mi[:,a]) for a in range(3)] for r in range(NR+1)]))
        for i in range(m): b_=np.clip(i/(m-1)*NR-.5,0,NR-1);r0=int(b_);r1=min(r0+1,NR-1);W[o+i*nx:o+(i+1)*nx,nb+c_*NR+r0]+=1-(b_-r0);W[o+i*nx:o+(i+1)*nx,nb+c_*NR+r1]+=b_-r0
        o+=m*nx
    P.x['pans']=dict(n=2,r=NR,pts=gl(np.array(HJ)).round(5).ravel().tolist());f=x['f'];P.maille('pans','ceinture',[(x['v'],np.r_[f[:,[0,1,2]],f[:,[0,2,3]]],np.r_[x['uv'][:,[0,1,2]],x['uv'][:,[0,2,3]]][...,:2]/.04,W,A(.040,.032,.028),dict(sans=1))])
    x=O['oeil'];P.maille('yeux','yeux',[(x['v'],np.r_[x['f'][:,[0,1,2]],x['f'][:,[0,2,3]]],np.r_[x['uv'][:,[0,1,2]],x['uv'][:,[0,2,3]]],x['W'],None,dict(sans=1))]);q=[]
    for k,dv,cl in(('sourcil',0,.30),('cil',.5,.12)): x=O[k];f=tri4(x['f']);s=f[:,3]>=0;u_=x['uv'][...,:2].copy();u_[...,0]=u_[...,0]*.5+dv;q.append((x['v'],np.r_[f[:,:3],f[s][:,[0,2,3]]],np.r_[u_[:,[0,1,2]],u_[s][:,[0,2,3]]],x['W'],np.array([cl]*3),dict(sans=1,vis=vis_de(x['v'],Pv[ku],E_[:,ku]))))
    P.maille('poils','poils',q);C=D_['cheveux_web'];C=C[rng.choice(len(C),min(len(C),7000),replace=False)][:,[0,1,3,4,6] if C.shape[1]==7 else slice(None)];wh=np.zeros((1,len(OS)));wh[0,IB['head']]=1;P.maille('cheveux','cheveux',[rubans(C,wh,.00135,np.tile([.030,.0225,.019],(len(C),1)),Pv[ku],Nv[ku],rng)])
    P.x['han']=float(H[IB['upperleg01.L']][2]-H[IB['foot.L']][2]);P.x['bas']=float(O['semelles']['v'][:,2].min());P.ecrit()
    B_=np.asarray(Image.open(TX+'peau.png').convert('RGB').resize((2048,2048),Image.LANCZOS)).astype(float)/255;webp(Image.fromarray((srgb((((B_+.055)/1.055)**2.4)*np.array([.90,.775,.655])).clip(0,1)*255).astype('u1')),'duan_peau',88);webp(Image.open(TX+'peau_n.png').convert('RGB').resize((1024,1024),Image.LANCZOS),'peau_n',80)
    M=np.asarray(Image.open(TX+'brocart_m.png').convert('RGB').resize((1024,1024),Image.LANCZOS)).astype(float)/255;k=M[...,:1];g=M[...,1:2];c=np.array([.205,.0095,.0085])*(1-k)+np.array([.33,.017,.011])*k;c=c*(1+(g-.5)*1.1);webp(Image.fromarray((np.clip(srgb(c),0,1)*255).astype('u1')),'brocart',86);webp(Image.fromarray((np.concatenate([np.ones_like(k),.88-.38*k,np.zeros_like(k)],2)*255).astype('u1')),'brocart_r',82);webp(Image.open(TX+'brocart_n.png').convert('RGB').resize((1024,1024),Image.LANCZOS),'brocart_n',80)
    t=np.asarray(Image.open(TX+'toile_m.png').convert('RGB').resize((512,512),Image.LANCZOS)).astype(float)/255;webp(Image.fromarray(np.clip((.80+(t[...,1:2]-.5)*1.1+.10*t[...,:1])*255,0,255).astype('u1').repeat(3,2)),'toile',82);webp(Image.open(TX+'toile_n.png').convert('RGB').resize((512,512),Image.LANCZOS),'toile_n',80);webp(Image.open(D+'eyes/materials/brown_eye.png').convert('RGBA').resize((512,512),Image.LANCZOS),'oeil',90);webp(Image.open(TX+'medaillon.png').convert('RGBA').resize((1024,1024),Image.LANCZOS),'dragon',88)
    I=Image.new('RGBA',(1024,512));I.paste(Image.open(D+'eyebrows/eyebrow008/eyebrow008.png').convert('RGBA').resize((512,512),Image.LANCZOS),(0,0));I.paste(Image.open(D+'eyelashes/eyelashes01/eyelashes01.png').convert('RGBA').resize((512,512),Image.LANCZOS),(512,0));webp(I,'poils',88)
# ------------------------------------------------------------------ PNJ
def corps_(sexe,age,mus,gras,taille,extra):
    v=BASE['v'].copy();s='male' if sexe=='m' else 'female'
    def ap(p,w):
        nonlocal v
        if w: v=v+cible(p)*w
    for a,wa in age.items():
        ap(f'macrodetails/asian-{s}-{a}',wa)
        for m,wm in(('maxmuscle',mus),('averagemuscle',1-mus)):
            for g,wg in(('maxweight',gras),('averageweight',1-gras)):
                ap(f'macrodetails/universal-{s}-{a}-{m}-{g}',wa*wm*wg)
                if taille: ap(f'macrodetails/height/{s}-{a}-{m}-{g}-'+('max' if taille>0 else 'min')+'height',wa*wm*wg*abs(taille))
    for k,w in extra.items():
        if k[0]=='*': [ap(k[1:].replace('@',c),w) for c in'lr']
        else: ap(k,w)
    return v
J1={'young':1.};MR={'head/head-rectangular':.3,'chin/chin-width-incr':.25,'chin/chin-bones-incr':.4,'eyebrows/eyebrows-angle-down':.3,'eyebrows/eyebrows-trans-down':.3}
def q_(c): return np.array(c)
NPC={ # sexe, age, muscle, gras, taille, extra, vetement, teinte(fonction), cheveux, teinte cheveux, chaussures, peau
 'sbire':('m',J1,.45,.1,.15,MR,'male_elegantsuit01',(None,(.55,.57,.62)),'short02',.35,'shoes01','young_lightskinned_male_diffuse'),
 'lame':('m',J1,.6,.0,.05,{**MR,'nose/nose-hump-incr':.5,'head/head-fat-decr':.6},'male_casualsuit01',((.30,.07,.07),(.6,.6,.62)),'short04',.35,'shoes06','young_lightskinned_male_diffuse2'),
 'tireur':('m',{'young':.6,'old':.4},.4,.3,.1,{'head/head-square':.4,'chin/chin-width-incr':.4,'eyebrows/eyebrows-angle-down':.3},'male_casualsuit03',((.20,.20,.23),(.35,.36,.40)),'short03',.35,'shoes06','middleage_lightskinned_male_diffuse2'),
 'colosse':('m',{'young':.7,'old':.3},1.,.85,.55,{**MR,'head/head-square':.7,'neck/neck-scale-horiz-incr':.9,'neck/neck-scale-depth-incr':.7,'*armslegs/@-upperarm-muscle-incr' if 0 else '*arms/@-upperarm-muscle-incr':.7},'male_casualsuit06',((.10,.10,.11),(.30,.30,.33)),None,0,'shoes06','middleage_lightskinned_male_diffuse2'),
 'gao':('m',{'young':.35,'old':.65},.5,.25,.45,{'head/head-rectangular':.5,'head/head-fat-decr':.5,'nose/nose-hump-incr':.5,'chin/chin-prominent-incr':.4,'eyebrows/eyebrows-angle-down':.05},'male_elegantsuit01',('blanc',None),'short01',1.9,'shoes01','old_lightskinned_male_diffuse2'),
 'lan':('f',J1,.2,.0,.1,{},'female_elegantsuit01',((.42,.62,.55),(.30,.34,.36)),'long01',.35,'shoes02','young_lightskinned_female_diffuse'),
 'kai':('m',{'child':.42,'young':.58},.25,.0,-.15,{},'male_casualsuit04',((.20,.38,.33),(.55,.58,.65)),'short02',.35,'shoes06','young_lightskinned_male_diffuse'),
 'mei':('f',{'child':1.},.3,.0,-.4,{},'female_casualsuit01',((.62,.26,.24),(.6,.62,.7)),'ponytail01',.35,'shoes06','young_lightskinned_female_diffuse'),
 'passant':('m',{'young':.7,'old':.3},.3,.35,.0,{},'male_casualsuit03',((.42,.44,.50),(.8,.8,.85)),'short01',.4,'shoes06','middleage_lightskinned_male_diffuse2'),
 'ancien':('m',{'old':1.},.15,.1,-.15,{'head/head-oval':.4},'male_casualsuit03',((.42,.44,.50),(.8,.8,.85)),'short01',1.9,'shoes06','old_lightskinned_male_diffuse2'),
 'passante':('f',J1,.3,.1,.0,{},'female_casualsuit01',((.75,.70,.62),(.55,.56,.62)),'bob02',.5,'shoes06','young_lightskinned_female_diffuse2')}
HAB={ # longueur sous la hanche, evasement, plis, manches ; haut, bas, col, motif
 'lan':(dict(long=.62,evase=.13,plis=.016,ample=.050,seed=3,cein=.085,pan=.42,n=16,jambes=1),((.36,.56,.47),(.80,.77,.69),(.17,.30,.25),(.86,.80,.62))),
 'mei':(dict(long=.17,evase=.16,plis=.008,ample=.022,seed=5,cein=.045,pan=.16,taille=.09,col=.024,noeud=-.7),((.66,.21,.16),(.26,.27,.30),(.90,.84,.70),(.42,.10,.08))),
 'passante':(dict(long=.55,evase=.15,plis=.014,ample=.030,seed=8,cein=.07,pan=.25,n=15),((.78,.74,.66),(.34,.36,.42),(.40,.44,.52),(.85,.83,.76))),
 'kai':(dict(long=.13,evase=.10,plis=.006,ample=.012,seed=21,cein=.045,pan=.14,taille=.09,col=.024,manche=.80),((.30,.38,.34),(.36,.31,.26),(.22,.19,.16),(.62,.55,.42))),
 'sbire':(dict(long=.20,evase=.10,plis=.008,ample=.014,seed=31,cein=.07,pan=.26),((.105,.10,.105),(.075,.072,.078),(.33,.035,.025),(.60,.52,.38))),
 'lame':(dict(long=.38,evase=.15,plis=.012,ample=.010,seed=33,cein=.085,pan=.34,manche=.90),((.20,.045,.04),(.075,.07,.075),(.07,.065,.07),(.55,.42,.22))),
 'tireur':(dict(long=.12,evase=.07,plis=.006,ample=.010,seed=35,cein=.06,pan=.15,manche=.88),((.17,.165,.15),(.115,.10,.085),(.10,.055,.035),(.45,.36,.24))),
 'colosse':(dict(long=.22,evase=.10,plis=.010,ample=.030,seed=37,cein=.11,pan=.30,manche=.62),((.115,.105,.10),(.085,.08,.08),(.30,.05,.03),(.62,.54,.40))),
 'gao':(dict(long=.60,evase=.13,plis=.015,ample=.055,seed=39,cein=.08,pan=.45,n=16),((.80,.77,.70),(.10,.09,.09),(.075,.06,.06),(.72,.50,.18))),
 'ancien':(dict(long=.50,evase=.12,plis=.013,ample=.042,seed=14,cein=.06,pan=.26,n=14),((.30,.29,.33),(.24,.23,.22),(.16,.15,.17),(.55,.50,.42))),
 'passant':(dict(long=.26,evase=.10,plis=.009,ample=.032,seed=11,cein=.06,pan=.22),((.74,.71,.66),(.42,.40,.38),(.33,.32,.31),(.70,.66,.58)))}
def pnj(nom):
    sx,age,mu,gr,ta,ex,vet,tei,che,tch,cha,sk=NPC[nom];v=corps_(sx,age,mu,gr,ta,ex);Pv=vers(v);H,Q=articulations(v);P=Perso(nom,H);F=BASE['f'][FB];FU=BASE['fuv'][FB]
    def acc(d,n,k=4):
        a=accessoire(d,n,v);W=np.einsum('nk,nkj->nj',np.maximum(a['w'],0),WB[a['idx']]);W/=np.maximum(W.sum(1,keepdims=True),1e-9);L=open(f'{D}{d}/{n}.mhclo').read().split();dl=set()
        if 'delete_verts' in L:
            z=L[L.index('delete_verts')+1:];i=0
            while i<len(z) and z[i].isdigit():
                if i+2<len(z) and z[i+1]=='-': dl|=set(range(int(z[i]),int(z[i+2])+1));i+=3
                else: dl.add(int(z[i]));i+=1
        return vers(a['v']),a['f'],np.clip(a['uv'][a['fuv']],0,1),W,dl
    cache=set();S_={}
    for cle,d,n in(('vet','clothes/'+vet,vet),('cha','clothes/'+cha,cha))+((('che','hair/'+che,che),) if che else ()):
        x=acc(d,n);S_[cle]=x;cache|=x[4]
    if nom in HAB:
        from habits import habit,etoffe
        for q in S_['vet'][4]-S_['cha'][4]:cache.discard(q)
        HX,hc=habit(Pv,WB,H,IB,poids_de,HAB[nom][0]);cache|=set(np.nonzero(hc)[0].tolist())
    vis=np.ones(len(Pv),bool);vis[list(cache)]=0;f=vis[F].any(1);tete=(WB[F][:,:,[IB[b] for b in('head','neck03')]].sum(2).mean(1)>.4)&f;Vb=[]
    E_=np.array([vers(v+z)-Pv for z in visages()]);ku=np.unique(F);e0=np.linalg.norm(E_,axis=2);bo=e0[0]>.004;TF=tri4(F);TF=np.r_[TF[:,:3],TF[TF[:,3]>=0][:,[0,2,3]]];NF=normales(Pv,F);BF=BVHTree.FromPolygons(Pv.tolist(),TF.tolist());cb=Pv[bo].mean(0);ga_=(e0[1]>.0008)|((e0[0]>.0012)&(np.linalg.norm(Pv-cb,axis=1)<.045))
    for m,c in((tete,5600),(f&~tete,2600)):
        if m.any(): V,T,U=decime(Pv,F[m],BASE['uv'][FU[m]],c,ga_ if c==5600 else None);Vb.append((V,T,U,poids_de(V,Pv[ku],WB[ku],3),1-palais(V,Pv[ku],E_[:,ku],NF[ku],BF)*np.array([[.93]*3]) if c==5600 else None,dict(vis=vis_de(V,Pv[ku],E_[:,ku])) if c==5600 else {}))
    P.maille('peau','peau_'+sk,Vb);AT=1024;TU={'vet':(0,0,704),'che':(704,0,320),'oeil':(704,320,320),'cha':(0,704,320),'sou':(320,704,320),'cil':(640,704,320)};atl=np.zeros((AT,AT,4))
    def tuile(k,im): x,y,c=TU[k];atl[y:y+c,x:x+c]=np.asarray(im.convert('RGBA').resize((c,c),Image.LANCZOS)).astype(float)/255
    def uvt(k,U): x,y,c=TU[k];return np.stack([(x+1.5+U[...,0]*(c-3))/AT,1-(y+1.5+(1-U[...,1])*(c-3))/AT],-1)
    L=[]
    for k,c in(('vet',5200),('cha',1100),('che',2600)):
        if k not in S_: continue
        if k=='vet' and nom in HAB:
            L+=[(V,T,uvt('vet',U),W,x) for V,T,U,W,x in HX];continue
        V0,f0,u0,W0,_=S_[k];V,T,U=decime(V0,f0,u0,c);L.append((V,T,uvt(k,U),poids_de(V,V0,W0,3),None))
    for d,n,k in(('eyes/low-poly' if os.path.isdir(D+'eyes/low-poly') else 'eyes/high-poly','low-poly' if os.path.isdir(D+'eyes/low-poly') else 'high-poly','oeil'),('eyebrows/eyebrow001' if sx=='f' or nom=='kai' else 'eyebrows/eyebrow008',)*1+('eyebrow001' if sx=='f' or nom=='kai' else 'eyebrow008','sou'),('eyelashes/eyelashes01','eyelashes01','cil')):
        V,f0,u0,W,_=acc(d,n)
        if k=='oeil': W=np.zeros_like(W);W[V[:,0]>0,IB['eye.L']]=1;W[V[:,0]<=0,IB['eye.R']]=1
        f0=tri4(f0);s=f0[:,3]>=0;T=np.r_[f0[:,:3],f0[s][:,[0,2,3]]];U=np.r_[u0[:,:3],u0[s][:,[0,2,3]]] if u0.shape[1]==4 else u0;L.append((V,T,uvt(k,U),W,None,dict(sans=1,**({} if k=='oeil' else dict(vis=vis_de(V,Pv[ku],E_[:,ku]))))))
    P.maille('tenue','atlas_'+nom,L)
    im=Image.open(f'{D}clothes/{vet}/{vet}_diffuse.png').convert('RGBA');a=np.asarray(im.resize((1024,1024),Image.LANCZOS)).astype(float)/255;g=a[...,:3].mean(2,keepdims=True)
    haut,bas=tei
    if vet in('male_casualsuit04','female_casualsuit01','male_casualsuit06'): ao=np.asarray(Image.open(f'{D}clothes/{vet}/{vet}_ao.png').convert('L').resize((1024,1024),Image.LANCZOS)).astype(float)[...,None]/255;gA=np.clip(.35+.65*ao,0,1)
    else: gA=None;haut,bas=tei
    # haut / bas du vetement reperes par la hauteur des sommets projetee dans l'UV
    V0,f0,u0,_,_=S_['vet'];hz=H[IB['upperleg01.L']][2]+.045;masq=Image.new('L',(1024,1024));dr=ImageDraw.Draw(masq)
    for q,uq in zip(V0[f0][...,2].mean(1),u0):
        if q<hz: dr.polygon([(x*1023,(1-y)*1023) for x,y in uq],fill=255,outline=255)
    mk=np.asarray(masq.filter(ImageFilter.GaussianBlur(1.2))).astype(float)[...,None]/255
    if haut=='blanc': c=np.clip(a[...,:3]*0+.50+(g-g.mean())*1.9,0,.86)*np.array([1,.97,.92]);sat=a[...,:3].max(2,keepdims=True)-a[...,:3].min(2,keepdims=True)
    else:
        n1=np.clip(g/np.percentile(g[a[...,3]>.5],70),0,1.7);ch=a[...,:3] if haut is None else (n1 if gA is None else gA)*np.array(haut);cb=a[...,:3]*np.array(bas) if haut is not None else ch;c=ch*(1-mk)+cb*mk
    tuile('vet',etoffe(*HAB[nom][1],seed=len(nom)) if nom in HAB else Image.fromarray((np.dstack([np.clip(c,0,1),a[...,3:]])*255).astype('u1')));s_=np.asarray(Image.open(f'{D}clothes/{cha}/{cha}_diffuse.png').convert('RGBA')).astype(float);gs=s_[...,:3].mean(2,keepdims=True);s_[...,:3]=np.clip(gs*np.array({'shoes01':[.38,.31,.27],'shoes06':[.42,.42,.45],'shoes02':[.8,.78,.76]}[cha]),0,255);tuile('cha',Image.fromarray(s_.astype('u1')))
    if che:
        h=np.asarray(Image.open(f'{D}hair/{che}/{che}_diffuse.png').convert('RGBA')).astype(float);gh=h[...,:3].mean(2,keepdims=True);b=gh/max(np.percentile(gh[h[...,3]>128],80),1);tn=np.array([.12,.105,.10])*1.6 if tch<1 else np.array([.42,.42,.43]);h[...,:3]=np.clip(b*tn*255*(1 if tch>1 else tch/.35),0,235);tuile('che',Image.fromarray(h.astype('u1')))
    tuile('oeil',Image.open(D+'eyes/materials/brown_eye.png'));
    for k,n in(('sou','eyebrows/eyebrow001/eyebrow001' if sx=='f' or nom=='kai' else 'eyebrows/eyebrow008/eyebrow008'),('cil','eyelashes/eyelashes01/eyelashes01')): h=np.asarray(Image.open(D+n+'.png').convert('RGBA')).astype(float);h[...,:3]*=.35;tuile(k,Image.fromarray(h.astype('u1')))
    webp(Image.fromarray((atl*255).astype('u1')),'atlas_'+nom,82);p='peau_'+sk
    if not os.path.exists(OUT+p+'.webp'): a=np.asarray(Image.open(D+f'skins/textures/{sk}.png').convert('RGB').resize((1024,1024),Image.LANCZOS)).astype(float)*(np.array([.93,.83,.73]) if sk[:3]!='old' else np.array([.88,.90,.90]));webp(Image.fromarray(a.clip(0,255).astype('u1')),p,82)
    if nom in('lan','mei'):
        rg=np.random.default_rng(3);hc=S_['che'][0];d_=hc[np.abs(hc[:,0])<.02];tt=Pv[ku];tt=tt[tt[:,2]>tt[:,2].max()-.13];d_=d_[(d_[:,1]<tt[:,1].min()+.045)&(d_[:,2]>tt[:,2].max()-.13)];zf=d_[:,2].min();ty=Pv[ku];ty=ty[ty[:,2]>zf-.02];cy=(ty[:,1].min()+ty[:,1].max())/2;BH=BVHTree.FromPolygons(np.r_[Pv,hc].tolist(),TF.tolist()+[[a+len(Pv) for a in q if a>=0] for q in tri4(S_['che'][1]).tolist()]);M=[]
        def pose(a,z,e):
            dr=np.array([np.sin(a),-np.cos(a),0]);p=BH.ray_cast(Vector((0,cy,z))+Vector(dr*.4),Vector(-dr),.42)[0];return (np.array(p) if p is not None else M_[-1]-[0,0,.01])+dr*e
        for k in range(1100 if nom=='mei' else 1100):
            M_=[];m=10;sd=rg.choice([-1,1])
            if nom=='mei':
                fr=rg.random()<.62;a0=rg.uniform(-.95,.95) if fr else sd*rg.uniform(.9,1.45);l=(rg.uniform(.014,.034)-.007*np.cos(a0*9) if fr else rg.uniform(.085,.125))+.028;a1=a0*(1.06 if fr else 1.03)+rg.normal(0,.05);z0=zf+.030
            else:a0=sd*rg.uniform(.02,.12);a1=sd*rg.uniform(1.15,1.5);l=rg.uniform(.13,.21);z0=zf+rg.uniform(.012,.040)
            for t in np.linspace(0,1,m):
                z=z0-l*(t if nom=='mei' else t**1.35);a=a0+(a1-a0)*(t if nom=='mei' else min(1,t*1.9)**.75);M_.append(pose(a,z,.0025+.005*np.sin(t*2.2)+rg.normal(0,.0006)))
            M.append(M_)
        M=np.array(M);print('meches',zf,M.min((0,1)),M.max((0,1)),'tete',ty.min(0),ty.max(0));M[:,1:-1]=(M[:,:-2]+M[:,1:-1]*2+M[:,2:])/4;wh=np.zeros((1,len(OS)));wh[0,IB['head']]=1;P.maille('cheveux','cheveux',[rubans(M,wh,.0016,np.tile([.030,.0225,.019],(len(M),1)),Pv[ku],NF[ku],rg)])
    if nom=='ancien':
        rg=np.random.default_rng(4);cb_=Pv[bo].mean(0);M=[]
        for k in range(1500):
            mo_=k%5==0;a=rg.uniform(-.55,.55)*(.72 if mo_ else 1.);dr=np.array([np.sin(a),-np.cos(a),0]);z=cb_[2]+(rg.uniform(.010,.016) if mo_ else rg.uniform(-.036,-.013)-.006*np.cos(a*3));p=BF.ray_cast(Vector((0,cb_[1]+.055,z))+Vector(dr*.3),Vector(-dr),.32)[0]
            if p is None:continue
            p=np.array(p);l=rg.uniform(.013,.024) if mo_ else rg.uniform(.055,.115)*(1-.55*abs(a));t=np.linspace(0,1,10)[:,None];sx=np.sign(a+1e-9)
            M.append(p+(dr*.004+(np.array([sx*.55,0,-.80])*l+dr*.004*np.sin(t*3)) *t if mo_ else dr*(.003+.014*np.sin(t*2.0)*1.)+np.array([0,.004,-1.])*l*t+np.array([-p[0]*.55,0,0])*t**1.5+rg.normal(0,.002,3)*t))
        M=np.array(M);wh=np.zeros((1,len(OS)));wh[0,IB['head']]=1;P.maille('cheveux','cheveux',[rubans(M,wh,.0011,np.tile([.34,.335,.33],(len(M),1)),Pv[ku],NF[ku],rg)])
    ga={'lame':'sabre','gao':'epee','tireur':'pistolet','colosse':'gourdin'}.get(nom)
    if ga:
        from armes import arme
        AX,P.x['poing']=arme(ga,H,IB,len(OS),gl);P.maille('arme','arme',AX)
    P.x['han']=float(H[IB['upperleg01.L']][2]-H[IB['foot.L']][2]);P.x['bas']=float(S_['cha'][0][:,2].min());P.x['taille']=float(Pv[np.unique(F)][:,2].max()-P.x['bas']);P.ecrit()
def gestes():
    D_=pickle.load(open(TMP+'gestes.pkl','rb'));B=bytearray();J={}
    for n,c in D_['clips'].items():
        q=Ro.from_matrix(c['R'].reshape(-1,3,3)).as_quat().reshape(len(c['R']),-1,4);q=np.stack([q[...,0],q[...,2],-q[...,1],q[...,3]],-1)
        for k in range(1,len(q)): s=(q[k]*q[k-1]).sum(1)<0;q[k][s]*=-1
        a=np.round(q*32767).astype('i2');o=len(B);B+=a.tobytes();J[n]=dict(o=o,f=len(q),d=gl(c['d']).round(4).ravel().tolist(),**{k:float(x) for k,x in c.items() if k in('v','impact','portee')})
    h=json.dumps(dict(os=OS,par=[int(p) for p in PAR],han=float(D_['han']),fps=30,clips=J),separators=(',',':')).encode();h+=b' '*(-len(h)%4);open(OUT+'gestes.bin','wb').write(struct.pack('<I',len(h))+h+bytes(B));print('gestes',(len(B)+len(h))/1e6,'Mo',len(J))
for a in sys.argv[1:]: {'heros':heros,'gestes':gestes}.get(a,lambda:pnj(a))()
