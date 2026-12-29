"""GLB complet : maillages, squelette, morphs correctifs, anneaux, animations. usage: export_glb.py web|jeu"""
import bpy,json,struct,io
from habillage import *
from mathutils.bvhtree import BVHTree
from mathutils import Vector
from scipy.spatial.transform import Rotation as Ro
from PIL import Image
import importlib.util
sys.path.insert(0,'/home/user/dix-anneaux/src');s_=importlib.util.spec_from_file_location('anx0','/home/user/dix-anneaux/src/anneaux.py');ax0=importlib.util.module_from_spec(s_);s_.loader.exec_module(ax0)
MODE=sys.argv[1];WEB=MODE=='web';TX='/home/user/maitre-des-anneaux/textures/';AX='/home/user/dix-anneaux/web/'
D_=pickle.load(open(TMP+'perso.pkl','rb'));O=D_['pieces'];CL=pickle.load(open(TMP+'clips.pkl','rb'));H=D_['H'];G=D_['G'];I4=np.tile(np.eye(4),(len(OS),1,1))
gl=lambda v:np.stack([v[...,0],v[...,2],-v[...,1]],-1)
J=dict(asset=dict(version='2.0',generator='Maitre des anneaux'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],skins=[],animations=[],materials=[],textures=[],images=[],samplers=[dict(magFilter=9729,minFilter=9987,wrapS=10497,wrapT=10497)],accessors=[],bufferViews=[],extensionsUsed=[]);BUF=bytearray()
def vue(b,cible=None):
    while len(BUF)%4: BUF.append(0)
    q=dict(buffer=0,byteOffset=len(BUF),byteLength=len(b));BUF.extend(b)
    if cible: q['target']=cible
    J['bufferViews'].append(q);return len(J['bufferViews'])-1
CT={'i2':5122,'f4':5126,'u1':5121,'i1':5120,'u2':5123,'u4':5125}
def acc(a,ty,nm=False,mm=False,cible=None):
    a=np.ascontiguousarray(a);k=a.dtype.str[1:];w=a
    st=None
    if a.ndim==2 and a.shape[1]*a.itemsize%4: w=np.zeros((len(a),a.shape[1]+(4-a.shape[1]*a.itemsize%4)//a.itemsize),a.dtype);w[:,:a.shape[1]]=a;st=w.shape[1]*a.itemsize
    b=vue(w.tobytes(),cible)
    if st: J['bufferViews'][b]['byteStride']=st
    q=dict(bufferView=b,componentType=CT[k],count=len(a),type=ty)
    if nm: q['normalized']=True
    if mm: q['min'],q['max']=np.atleast_1d(a.min(0)).tolist(),np.atleast_1d(a.max(0)).tolist()
    J['accessors'].append(q);return len(J['accessors'])-1
nq8=lambda a,**k:acc(np.round(a/np.maximum(np.linalg.norm(a,axis=1,keepdims=True),1e-9)*127).astype('i1'),'VEC3',True,**k) if WEB else acc(a.astype('f4'),'VEC3',**k)
dN8=lambda a:acc(np.round(np.clip(a,-1,1)*127).astype('i1'),'VEC3',True) if WEB else acc(a.astype('f4'),'VEC3')
dP=lambda a:acc(np.round(np.clip(a,-1,1)*32767).astype('i2'),'VEC3',True,True) if WEB else acc(a.astype('f4'),'VEC3',mm=True)
idx=lambda a:acc(a.astype('u2' if a.max()<65535 else 'u4'),'SCALAR',cible=34963)
def image(im,q=86,png=False,cote=None):
    if isinstance(im,str): im=Image.open(im)
    if cote and max(im.size)>cote: im=im.resize((round(im.width*cote/max(im.size)),round(im.height*cote/max(im.size))),Image.LANCZOS)
    b=io.BytesIO()
    if WEB: im.save(b,'WEBP',quality=q,method=5,exact=True);mt='image/webp'
    elif png: im.save(b,'PNG',optimize=True);mt='image/png'
    else: im.convert('RGB').save(b,'JPEG',quality=max(q,91),subsampling=0);mt='image/jpeg'
    J['images'].append(dict(bufferView=vue(b.getvalue()),mimeType=mt));i=len(J['images'])-1;t=dict(sampler=0,extensions={'EXT_texture_webp':{'source':i}}) if WEB else dict(sampler=0,source=i);J['textures'].append(t);return dict(index=len(J['textures'])-1)
def mat(nom,coul=(1,1,1),a=1,rug=.8,met=0,tex=None,nor=None,ns=1,orm=None,emi=None,ef=None,mode=None,cut=.5,double=False):
    p=dict(baseColorFactor=[*map(float,coul),a],roughnessFactor=rug,metallicFactor=met);m=dict(name=nom,pbrMetallicRoughness=p)
    if tex: p['baseColorTexture']=tex
    if orm: p['metallicRoughnessTexture']=orm
    if nor: m['normalTexture']=dict(nor,scale=ns)
    if emi: m['emissiveTexture']=emi;m['emissiveFactor']=ef
    if mode: m['alphaMode']=mode
    if mode=='MASK': m['alphaCutoff']=cut
    if double: m['doubleSided']=True
    J['materials'].append(m);return len(J['materials'])-1
srgb=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.clip(c,1e-9,None)**(1/2.4)-.055)
def tissu_tex(c1,c2,m,r1,r2,q=512):
    M=np.asarray(Image.open(TX+m).convert('RGB').resize((q,q),Image.LANCZOS)).astype(float)/255;k=M[...,:1] if 'brocart' in m else M[...,:1]*0+M[...,:1];g=M[...,1:2];c=np.array(c1)*(1-k)+np.array(c2)*k;c=c*(1+(g-.5)*1.1);R=r1+(r2-r1)*k
    im=lambda a:Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1'));return im(srgb(c)),im(np.concatenate([np.ones_like(R),R,np.zeros_like(R)],2))
def normales_tri(V,F):
    q=F[:,3]>=0;N=np.zeros_like(V);n=np.zeros((len(F),3));f=F[q];n[q]=np.cross(V[f[:,2]]-V[f[:,0]],V[f[:,3]]-V[f[:,1]]);f=F[~q];n[~q]=np.cross(V[f[:,1]]-V[f[:,0]],V[f[:,2]]-V[f[:,0]])
    for k in range(4): m=F[:,k]>=0;np.add.at(N,F[m,k],n[m])
    return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12)
f4=lambda f:np.c_[f,np.full(len(f),-1)] if f.shape[1]==3 else np.where((f[:,3:]==f[:,:1])|(f[:,3:]==f[:,2:3]),np.c_[f[:,:3],np.full(len(f),-1)],f)
# --- materiaux
c1,o1=tissu_tex((.205,.0095,.0085),(.33,.017,.011),'brocart_m.png',.88,.50,1024)
MT={'peau':mat('Peau',(.90,.775,.655),rug=.50,tex=image(TX+'peau.png',88,cote=2048),nor=image(TX+'peau_n.png',80,cote=1024 if WEB else 2048),ns=.55),
 'oeil':mat('Oeil',rug=.12,tex=image(D+'eyes/materials/brown_eye.png',90,True,1024)),'cornee':mat('Cornee',(1,1,1),.10,.02,mode='BLEND'),
 'sourcil':mat('Sourcils',(.14,.115,.10),rug=.7,tex=image(D+'eyebrows/eyebrow008/eyebrow008.png',90,True,1024),mode='BLEND',double=True),'cil':mat('Cils',(.03,.02,.015),rug=.6,tex=image(D+'eyelashes/eyelashes01/eyelashes01.png',90,True,512),mode='BLEND',double=True),
 'veste':mat('Brocart rouge',tex=image(c1,88),orm=image(o1,84),rug=1,met=0,nor=image(TX+'brocart_n.png',80,cote=1024),ns=.85,double=True)}
tn=image(TX+'toile_n.png',78,cote=512)
for k,n,a,b,r in(('satin','Satin noir',(.012,.011,.013),(.018,.016,.018),.52),('pantalon','Toile noire',(.013,.0135,.016),(.026,.027,.031),.86),('ceinture','Ceinture',(.016,.013,.012),(.035,.028,.024),.75),('bande','Bandes de lin',(.16,.135,.105),(.27,.235,.19),.92),('chausson_','Chaussons',(.011,.011,.012),(.02,.02,.022),.9)):
    MT[k]=mat(n,rug=r,tex=image(tissu_tex(a,b,'toile_m.png',r,r)[0],84),nor=tn,ns=.7,double=k in('satin','pantalon','ceinture'))
MT['semelle']=mat('Semelle',(.42,.37,.29),rug=.85);MT['or']=mat('Fil or',(.62,.36,.10),rug=.40,met=.75);MT['medaillon']=mat('Broderie dragon',tex=image(TX+'medaillon.png',90,True,1024),nor=image(TX+'medaillon_n.png',80,cote=1024),rug=.45,met=.45,mode='BLEND');MT['cheveux']=mat('Cheveux',(.018,.0135,.0115),rug=.42,double=True)
ECH={'veste':1/.12,'satin':1/.05,'pantalon':1/.045,'ceinture':1/.04,'bande':1/.03,'chausson_':9}
# --- squelette
N=J['nodes'];kids=[[] for _ in OS]
for i,o in enumerate(OS): N.append(dict(name=o,translation=gl(H[i]-(H[PAR[i]] if PAR[i]>=0 else 0)).tolist()))
for i,p in enumerate(PAR):
    if p>=0: kids[p].append(i)
racine=[i for i,p in enumerate(PAR) if p<0]
ib=np.tile(np.eye(4),(len(OS),1,1));ib[:,:3,3]=-gl(H);J['skins'].append(dict(joints=list(range(len(OS))),skeleton=racine[0],inverseBindMatrices=acc(ib.transpose(0,2,1).reshape(-1,16).astype('f4'),'MAT4')));J['scenes'][0]['nodes']+=racine
# --- occlusion ambiante par sommet (pose de garde)
posee=lambda x,n:x['pose'][n] if n in x.get('pose',{}) else peau(x['v'],*poids4(x['W']),G[n])
Vt=[];Ft=[];off=0
for k,x in O.items():
    if k in('oeil','sourcil','cil'): continue
    f=f4(x['f']);p=posee(x,'garde');Vt.append(p);Ft+=[[a+off for a in q if a>=0] for q in f.tolist()];off+=len(p)
BV=BVHTree.FromPolygons(np.vstack(Vt).tolist(),Ft);rng=np.random.default_rng(1);nr=14 if WEB else 20
z_=1-2*(np.arange(nr)+.5)/nr*.5;ph=np.arange(nr)*2.39996;HEM=np.c_[np.sqrt(1-z_**2)*np.cos(ph),np.sqrt(1-z_**2)*np.sin(ph),z_]
def ao(P,Nn,dist=.10,double=False):
    A=np.ones(len(P));t=np.cross(Nn,[.3,.8,.5]);t/=np.linalg.norm(t,axis=1,keepdims=True)+1e-9;b=np.cross(Nn,t)
    for i in range(len(P)):
        n_v=Vector(Nn[i]);o=Vector(P[i])+n_v*.0025;s=0
        for h in HEM:
            d=BV.ray_cast(o,Vector(t[i]*h[0]+b[i]*h[1]+Nn[i]*h[2]),dist)[3]
            if d is not None: s+=1-(d/dist)**.6
        A[i]=1-s/nr
    return A
def lisse(A,F,k=2):
    f=F.copy();e=np.vstack([f[:,[a,(a+1)%4]] for a in range(4)]);e=e[(e>=0).all(1)]
    for _ in range(k): s=np.zeros(len(A));c=np.bincount(e.ravel(),minlength=len(A));np.add.at(s,e[:,0],A[e[:,1]]);np.add.at(s,e[:,1],A[e[:,0]]);A=(A+s/np.maximum(c,1))/2
    return A
def ajoute(nom,v,f,uv,W,mt,pose,sup=None,fm=None,clin=None):
    """sup : multiplicateur de couleur par sommet"""
    f=f4(f);fm=mt if fm is None else fm
    if fm is not mt and not len(f): return
    if uv.shape[1]==3: uv=np.concatenate([uv,uv[:,:1]*0],1)
    uv=uv*ECH.get(mt,1.);m=f>=0;co=f[m];U=np.stack([uv[m][:,0],1-uv[m][:,1]],1);key=np.c_[co,np.round(U*4096).astype(np.int64)];un,ix,inv=np.unique(key,axis=0,return_index=True,return_inverse=True);inv=inv.ravel();ci=np.full(f.shape,-1);ci[m]=inv;src=co[ix];T=ci[:,:3];q=ci[:,3]>=0;T=np.r_[T,ci[q][:,[0,2,3]]]
    Nn=normales_tri(v,f);K,w=poids4(W);wq=np.round(w*255).astype(int);wq[:,0]+=255-wq.sum(1)
    P0=posee(dict(v=v,W=W,pose=pose),'garde');A=lisse(ao(P0,normales_tri(P0,f)),f) if mt not in('cornee','sourcil','cil','oeil') else np.ones(len(v));col=np.clip(A,.12,1)**1.15;col=np.repeat(col[:,None],3,1)
    if sup is not None: col=col*sup
    at=dict(POSITION=acc(gl(v[src]).astype('f4'),'VEC3',mm=True,cible=34962),NORMAL=nq8(gl(Nn[src]),cible=34962),TEXCOORD_0=acc(U[ix].astype('f4'),'VEC2',cible=34962),COLOR_0=acc(np.c_[np.round(col[src]*255),np.full(len(src),255)].astype('u1'),'VEC4',True,cible=34962),JOINTS_0=acc(K[src].astype('u1'),'VEC4',cible=34962),WEIGHTS_0=acc(wq[src].astype('u1'),'VEC4',True,cible=34962))
    pr=dict(attributes=at,indices=idx(T.ravel()),material=MT[mt]);me=dict(name=nom,primitives=[pr])
    if pose:
        pr['targets']=[]
        for n in NOMS:
            M=G[n];Am=np.einsum('nk,nkij->nij',w,M[K][:,:,:3,:3]);tr=np.einsum('nk,nki->ni',w,M[K][:,:,:3,3]);Y=np.linalg.solve(Am,(pose[n]-tr)[...,None])[...,0];dN=normales_tri(Y,f)-Nn
            pr['targets'].append(dict(POSITION=dP(gl((Y-v)[src])),NORMAL=dN8(gl(dN[src]))))
        me['weights']=[1.,0.,0.];me['extras']=dict(targetNames=['tissu_'+n for n in NOMS])
    if clin is not None: dN=normales_tri(clin,f)-Nn;pr['targets']=[dict(POSITION=dP(gl((clin-v)[src])),NORMAL=dN8(gl(dN[src])))];me['weights']=[0.];me['extras']=dict(targetNames=['clignement']);CLIN.append(len(N))
    J['meshes'].append(me);N.append(dict(name=nom,mesh=len(J['meshes'])-1,skin=0));J['scenes'][0]['nodes'].append(len(N)-1);
    if pose: MORPH.append(len(N)-1)
    TRI[nom]=len(T)
MORPH=[];CLIN=[];TRI={}
def fusion(ks):
    L=[(O[k]['v'],f4(O[k]['f'])) for k in ks];v,f=joint(L);P=[k for k in ks if O[k]['pose']];return v,f,np.vstack([O[k]['uv'] if O[k]['uv'].shape[1]==4 else np.concatenate([O[k]['uv'],O[k]['uv'][:,:1]*0],1) for k in ks]),np.vstack([O[k]['W'] for k in ks]),({n:np.vstack([posee(O[k],n) for k in ks]) for n in NOMS} if P else {})
for nom,ks,mt in(('Corps',['peau'],'peau'),('Veste',['veste'],'veste'),('Parements',['parements'],'satin'),('Col',['col'],'satin'),('Pantalon',['pantalon'],'pantalon'),('Ceinture',['ceinture','noeud','pans'],'ceinture'),('Fil_or',['fermeture','boutons','lisere_ourlet'],'or'),('Lisere_col',['lisere_col'],'or'),('Bandes',['bandes'],'bande'),('Chaussons',['chaussons'],'chausson_'),('Semelles',['semelles'],'semelle'),('Sourcils',['sourcil'],'sourcil'),('Cils',['cil'],'cil')):
    v,f,uv,W,ps=fusion(ks);u,r=np.unique(f[f>=0],return_inverse=True);g=np.full(f.shape,-1);g[f>=0]=r.ravel();sup=None
    if nom=='Corps': k=(D_['cuir']*.88)[u][:,None];sup=1-k+k*np.array([[.05,.045,.045]])
    ajoute(nom,v[u],g,uv,W[u],mt,{n:p[u] for n,p in ps.items()},sup,clin=O[ks[0]]['clin'][u] if 'clin' in O[ks[0]] else None)
x=O['oeil'];im=np.asarray(Image.open(D+'eyes/materials/brown_eye.png').convert('RGBA'));uv=x['uv'];c=uv.mean(1);al=im[np.clip(((1-c[:,1])*im.shape[0]).astype(int),0,im.shape[0]-1),np.clip((c[:,0]*im.shape[1]).astype(int),0,im.shape[1]-1),3]
for nom,s,mt in(('Yeux',al>127,'oeil'),('Cornees',al<=127,'cornee')):
    if s.any(): ajoute(nom,x['v'],x['f'][s],uv[s],x['W'],mt,{})
print('oeil opaque/transparent',(al>127).sum(),(al<=127).sum())
# medaillon
a=O['veste'];V=a['v'];FA=np.r_[a['f'],O['parements']['f']];zc=(H[IB['spine02']][2]+H[IB['spine01']][2])/2+.035;R_=.112;m=(np.linalg.norm((V[a['f']]-[0,0,zc])[...,[0,2]],axis=2).min(1)<R_)&(V[a['f']].mean(1)[:,1]>.01);f=a['f'][m];uv=np.stack([.5-V[f][...,0]/(2*R_),.5+(V[f][...,2]-zc)/(2*R_)],-1);u,r=np.unique(f,return_inverse=True);dec=lambda X:(X+normales(X,FA)*.0011)[u];ajoute('Dragon_dos',dec(V),r.reshape(f.shape),uv,a['W'][u],'medaillon',{n:dec(a['pose'][n]) for n in NOMS})
# --- cheveux : rubans, enfant de la tete
C=D_['cheveux_web'];C=C if WEB else D_['cheveux_web'];ih=IB['head'];sk=O['peau'];Tk=cKDTree(sk['v']);Ns=normales(sk['v'],f4(sk['f']));mm=C.shape[1];T=np.gradient(C,axis=1);T/=np.linalg.norm(T,axis=2,keepdims=True);ix=Tk.query(C.reshape(-1,3))[1];nn=Ns[ix].reshape(C.shape);nn=nn-T*(nn*T).sum(2,keepdims=True);nn/=np.linalg.norm(nn,axis=2,keepdims=True)+1e-9;tw=rng.uniform(-.55,.55,len(C))[:,None,None];S_=np.cross(T,nn);sd=S_*np.cos(tw)+nn*np.sin(tw);u=np.linspace(0,1,mm);la=(.00115*(1-.85*u**2.2))[None,:,None]*rng.uniform(.6,1.25,len(C))[:,None,None]
V=np.stack([C-sd*la,C+sd*la],2).reshape(-1,3);nq=(nn*.92+S_*rng.uniform(-.5,.5,len(C))[:,None,None]);nq/=np.linalg.norm(nq,axis=2,keepdims=True);Nq=np.repeat(nq[:,:,None],2,2).reshape(-1,3);b=np.arange(len(C))[:,None]*(mm*2)+np.arange(mm-1)[None]*2;I=np.stack([b,b+1,b+3,b,b+3,b+2],-1).reshape(-1);h=np.linalg.norm(C-C[:,:1],axis=2);cc=np.clip(.45+.55*u,0,1)[None]*rng.uniform(.65,1.25,len(C))[:,None];cc=np.repeat(np.clip(cc,0,1)[:,:,None],2,2).reshape(-1)
tg=np.repeat(T[:,:,None],2,2).reshape(-1,3)
J['meshes'].append(dict(name='Cheveux',primitives=[dict(attributes=dict(POSITION=acc(gl(V-H[ih]).astype('f4'),'VEC3',mm=True,cible=34962),NORMAL=nq8(gl(Nq),cible=34962),COLOR_0=acc(np.c_[np.repeat(np.round(cc*255)[:,None],3,1),np.full(len(cc),255)].astype('u1'),'VEC4',True,cible=34962),**({'_FIL':acc(np.round(gl(tg)*127).astype('i1'),'VEC3',True,cible=34962)} if WEB else {})),indices=idx(I),material=MT['cheveux'])]));N.append(dict(name='Cheveux',mesh=len(J['meshes'])-1));kids[ih].append(len(N)-1);TRI['Cheveux']=len(I)//3
# --- anneaux
nu,nv=(160,32) if WEB else (220,48);r_,zz,_=ax0.profil(nv);cu=lambda a:np.r_[a,a[:1]];r_,zz=cu(r_),cu(zz);dr=np.roll(r_[:-1],-1)-np.roll(r_[:-1],1);dz=np.roll(zz[:-1],-1)-np.roll(zz[:-1],1);l=np.hypot(dr,dz);nr_,nz_=cu(dz/l),cu(-dr/l)
for i,an in enumerate(D_['anneaux']):
    if WEB: tc,tnn,td=[image(AX+f'{q}{i}.webp',g) for q,g in(('c',82),('n',78),('d',80))];mt=mat(f'Anneau_{i+1:02d}',rug=1,met=1,tex=tc,nor=tnn,orm=td,emi=td,ef=[1,1,1])
    else:
        d=np.asarray(Image.open(AX+f'd{i}.webp').convert('RGB'));e=d[...,:1].astype(float)/255;mt=mat(f'Anneau_{i+1:02d}',rug=1,met=1,tex=image(AX+f'c{i}.webp'),nor=image(AX+f'n{i}.webp'),orm=image(Image.fromarray(np.dstack([np.full(d.shape[:2],255,'u1'),d[...,1],d[...,2]]))),emi=image(Image.fromarray((np.clip(e*np.array([1,.66,.25]),0,1)*255).astype('u1'))),ef=[1,1,1])
    t=np.arange(nu+1)/nu*2*np.pi;R=ax0.rint(i)+r_;P=np.stack([np.outer(np.cos(t),R),np.outer(np.sin(t),R),np.tile(zz,(nu+1,1))],-1).reshape(-1,3)/1000;Nn=np.stack([np.outer(np.cos(t),nr_),np.outer(np.sin(t),nr_),np.tile(nz_,(nu+1,1))],-1).reshape(-1,3);U=np.stack([np.repeat(t/(2*np.pi),nv+1),1-np.tile(np.arange(nv+1)/nv,nu+1)],1);k=(np.arange(nu)[:,None]*(nv+1)+np.arange(nv)[None]);o=nv+1;I=np.stack([k,k+o,k+o+1,k,k+o+1,k+1],-1).reshape(-1)
    J['meshes'].append(dict(name=f'Anneau_{i+1:02d}',primitives=[dict(attributes=dict(POSITION=acc(P.astype('f4'),'VEC3',mm=True,cible=34962),NORMAL=nq8(Nn,cible=34962),TEXCOORD_0=acc(U.astype('f4'),'VEC2',cible=34962)),indices=idx(I),material=mt)]))
    ob=IB['lowerarm02.'+an['cote']];zv=gl(an['axe']);xv=np.cross([0,1.,0],zv);xv/=np.linalg.norm(xv);M=np.stack([xv,np.cross(zv,xv),zv],1)@rot((0,0,1),an['rang']*63);N.append(dict(name=f'Anneau_{i+1:02d}',mesh=len(J['meshes'])-1,translation=gl(an['centre']-H[ob]).tolist(),rotation=Ro.from_matrix(M).as_quat().tolist(),scale=[.82]*3));kids[ob].append(len(N)-1);TRI['anneaux']=TRI.get('anneaux',0)+len(I)//3
for i,k in enumerate(kids):
    if k: N[i]['children']=k
# --- animations
for c in CL:
    t=acc(c['t'].astype('f4'),'SCALAR',mm=True);an=dict(name=c['nom'],channels=[],samplers=[])
    def piste(nd,ch,a): an['samplers'].append(dict(input=t,output=a,interpolation='LINEAR'));an['channels'].append(dict(sampler=len(an['samplers'])-1,target=dict(node=nd,path=ch)))
    for i in range(len(OS)):
        q=Ro.from_matrix(c['R'][:,i]).as_quat();q=np.c_[q[:,0],q[:,2],-q[:,1],q[:,3]]
        for k in range(1,len(q)):
            if q[k]@q[k-1]<0: q[k]*=-1
        if not np.allclose(q,[0,0,0,1],atol=1e-6): piste(i,'rotation',acc(q.astype('f4') if np.ptp(q,0).max()>1e-6 or 1 else q[:1],'VEC4'))
    piste(racine[0],'translation',acc((gl(H[racine[0]])+gl(c['d'])).astype('f4'),'VEC3'));w=acc(c['w'].astype('f4').reshape(-1),'SCALAR')
    for nd in MORPH: piste(nd,'weights',w)
    T_=c['t'];b=np.zeros(len(T_))
    for tb in np.arange(1.15,T_[-1]-.3,2.9): b=np.maximum(b,np.interp(T_-tb,[0,.07,.11,.24],[0,1,1,0]))
    w=acc(b.astype('f4'),'SCALAR')
    for nd in CLIN: piste(nd,'weights',w)
    J['animations'].append(an)
if WEB: J['extensionsUsed']=J['extensionsRequired']=['EXT_texture_webp','KHR_mesh_quantization']
else: del J['extensionsUsed']
while len(BUF)%4: BUF.append(0)
J['buffers']=[dict(byteLength=len(BUF))];js=json.dumps(J,separators=(',',':')).encode();js+=b' '*(-len(js)%4);out='/home/user/maitre-des-anneaux/'+('web/perso.glb' if WEB else 'export/maitre_des_anneaux.glb')
open(out,'wb').write(struct.pack('<III',0x46546C67,2,28+len(js)+len(BUF))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(BUF),0x4E4942)+bytes(BUF));print(out,round(os.path.getsize(out)/1e6,2) if 'os' in globals() else len(BUF)/1e6,'Mo','tris',sum(TRI.values()),TRI)
