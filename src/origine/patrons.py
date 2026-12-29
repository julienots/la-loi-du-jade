"""Patrons de la veste et du pantalon, tires du corps au repos. -> patrons.npz"""
from essai import *;from poses import *
import bmesh
v=morpho();P=vers(v);H,Q=articulations(v);WB=poids();fb=BASE['nf']==0;F=BASE['f'][fb];J=lambda b:H[IB[b]]
bras=[IB[b] for b in OS if b.split('.')[0] in('upperarm01','upperarm02','lowerarm01','lowerarm02','wrist') or b.startswith(('finger','meta'))]
from scipy.spatial import cKDTree
ku=np.unique(F);zcr=P[ku][(abs(P[ku][:,0])<.012)&(P[ku][:,2]<J('upperleg01.L')[2]+.02)][:,2].min();print('entrejambe',zcr,'hanche',J('upperleg01.L')[2],'cou',J('neck01'))
ZT=J('spine03')[2]-.012;print('taille',ZT)     # hauteur de la ceinture
def bm_corps():
    nettoie();o,k=maille('c',P,F);bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table();w=WB[k][:,bras].sum(1);d=bm.verts.layers.float.new('bras');
    for x,y in zip(bm.verts,w): x[d]=y
    return bm,d
def coupe(bm,co,no,faces,garde_dessous=True):
    g=list(faces);g=list({e for f in g for e in list(f.verts)+list(f.edges)})+g
    bmesh.ops.bisect_plane(bm,geom=g,dist=1e-5,plane_co=Vector(co),plane_no=Vector(no),clear_outer=True)
def lisse(bm,n,f=.5,bord=True):
    for _ in range(n):
        bmesh.ops.smooth_vert(bm,verts=[x for x in bm.verts if not x.is_boundary],factor=f,use_axis_x=True,use_axis_y=True,use_axis_z=True)
        c={}
        for x in bm.verts:
            if x.is_boundary:
                q=[e.other_vert(x).co for e in x.link_edges if e.is_boundary];c[x]=(q[0]+q[1])/2 if len(q)==2 else x.co.copy()
        for x,y in c.items(): x.co=x.co.lerp(y,.5)
def boucle(bm,test):
    """boucle de bord ordonnee dont le centre verifie test"""
    vus=set();B=[]
    for e in bm.edges:
        if e.is_boundary and e.verts[0] not in vus:
            L=[e.verts[0]];p=None;c=e.verts[0]
            while True:
                vus.add(c);s=[x.other_vert(c) for x in c.link_edges if x.is_boundary and x.other_vert(c) is not p]
                s=[x for x in s if x is L[0] or x not in vus]
                if not s or s[0] is L[0]: break
                p,c=c,s[0];L.append(c)
            B.append(L)
    return [L for L in B if len(L)>8 and test(sum((x.co for x in L),Vector())/len(L))]
def prolonge(bm,L,depl):
    """ajoute des rangs reguliers ; depl = liste de fonctions (vertex d'origine, k)->position"""
    ref=[x.co.copy() for x in L];R=[L];f0=L[0].link_edges;e=next(e for e in f0 if e.other_vert(L[0]) is L[1]);f=e.link_faces[0];vs=list(f.verts);inv=vs[(vs.index(L[0])+1)%len(vs)] is L[1]
    for fn in depl:
        N=[bm.verts.new(fn(c,k)) for k,c in enumerate(ref)];A=R[-1];n=len(L)
        for k in range(n):
            q=(A[k],A[(k+1)%n],N[(k+1)%n],N[k]);bm.faces.new(q[::-1] if inv else q)
        R.append(N)
    return R
def subdiv(bm,n):
    for _ in range(n):
        me=bpy.data.meshes.new('t');bm.to_mesh(me);o=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(o);m=o.modifiers.new('s','SUBSURF');m.levels=1;m.boundary_smooth='ALL'
        d=bpy.context.evaluated_depsgraph_get();e=o.evaluated_get(d).to_mesh();bm.clear();bm.from_mesh(e);bpy.data.objects.remove(o)
def sort(bm,nom,**K):
    bm.verts.ensure_lookup_table();bm.verts.index_update();V=np.array([x.co[:] for x in bm.verts]);q=np.array([[x.index for x in f.verts] if len(f.verts)==4 else [x.index for x in f.verts]+[f.verts[0].index] for f in bm.faces if len(f.verts) in(3,4)])
    print(nom,len(V),'sommets',len(q),'faces','ngones',sum(len(f.verts)>4 for f in bm.faces),'bords',sum(e.is_boundary for e in bm.edges));return V,q
R={}
# ---- pantalon
def axe_jambe(c):
    s='L' if c.x>0 else 'R';h,g,a=J('upperleg01.'+s),J('lowerleg01.'+s),J('foot.'+s)
    return h+(g-h)*(h[2]-c.z)/(h[2]-g[2]) if c.z>g[2] else g+(a-g)*(g[2]-c.z)/(g[2]-a[2])
bm,d=bm_corps();coupe(bm,(0,0,ZT+.035),(0,0,1),bm.faces)
bmesh.ops.delete(bm,geom=[f for f in bm.faces if sum(x[d] for x in f.verts)/len(f.verts)>.05],context='FACES')
zch=J('foot.L')[2]+.075;coupe(bm,(0,0,zch),(0,0,-1),bm.faces);lisse(bm,6);bm.normal_update();pos=[]
for x in bm.verts:
    c=x.co;A=axe_jambe(c);t=float(np.clip((zcr+.02-c.z)/.10,0,1));u=float(np.clip((c.z-zch)/.16,0,1));u=u*u*(3-2*u)
    bas=float(np.clip((zcr-c.z)/(zcr-zch),0,1));k=1+t*(.32+.50*bas)*u+.05*t
    y=Vector((A[0]+(c.x-A[0])*k,A[1]+(c.y-A[1])*k,c.z))+x.normal*(.009*(1-t)+.004)
    if c.z<zcr+.02 and abs(c.x)>1e-4: y.x=max(y.x,.004) if c.x>0 else min(y.x,-.004)
    pos.append(y)
for x,y in zip(bm.verts,pos): x.co=y
lisse(bm,2);subdiv(bm,2);V,q=sort(bm,'pantalon')
R['pant_v'],R['pant_f']=V,q
R['pant_pin']=np.where(V[:,2]>ZT-.012,1.,0)+np.where(V[:,2]<zch+.018,1.,0)
# ---- veste
bm,d=bm_corps();coupe(bm,(0,0,zcr+.062),(0,0,-1),bm.faces)
for s in'LR':
    e,p=J('upperarm01.'+s),J('lowerarm01.'+s);a=(p-e)/np.linalg.norm(p-e);sg=1 if s=='L' else -1
    fs=[f for f in bm.faces if sum(x[d] for x in f.verts)/len(f.verts)>.5 and f.calc_center_median().x*sg>0]
    coupe(bm,e+(p-e)*.86,a,fs)
    # restes au dela du coude
    bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().x*sg>0 and sum(x[d] for x in f.verts)/len(f.verts)>.5 and (np.array(f.calc_center_median()[:])-(e+(p-e)*.86))@a>1e-4],context='FACES')
n1=J('neck01');coupe(bm,(0,n1[1]+.0,n1[2]-.004),(0,-.42,.91),[f for f in bm.faces if abs(f.calc_center_median().x)<.13 and f.calc_center_median().z>n1[2]-.11])
bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().z>n1[2]+.10],context='FACES')
lisse(bm,9);bm.normal_update();pos=[]
for x in bm.verts:
    c=x.co.copy();b=x[d];o=.012+.004*float(np.clip((c.z-ZT)/.1,0,1))*(1-b);y=c+x.normal*o
    if b>.3:
        s='L' if c.x>0 else 'R';e,p=J('upperarm01.'+s),J('lowerarm01.'+s);a=(p-e)/np.linalg.norm(p-e);t=(np.array(c[:])-e)@a;A=e+a*t;r=np.array(y[:])-A;y=Vector(A+r*(1+.24*np.clip(t/np.linalg.norm(p-e),0,1)*min(1,(b-.3)/.5)))
    pos.append(y)
for x,y in zip(bm.verts,pos): x.co=y
lisse(bm,2);subdiv(bm,2)
tag=bm.verts.layers.int.new('tag');B=boucle(bm,lambda c:c.z<ZT and abs(c.x)<.05);print('ourlet',[len(L) for L in B]);L=B[0];cen=sum((x.co for x in L),Vector())/len(L);NB=18
jupe=[(lambda j:(lambda c,k:Vector((cen.x+(c.x-cen.x)*(1+.018*j),cen.y+(c.y-cen.y)*(1+.020*j),c.z-.0105*j))))(j) for j in range(1,NB+1)]
RG=prolonge(bm,L,jupe)
for j,rg in enumerate(RG):
    for x in rg: x[tag]=100+j
# fentes sur les cotes
n=len(L)
for sg in(1,-1):
    k=max(range(n),key=lambda k:sg*L[k].co.x-3*abs(L[k].co.y-cen.y));ed=[e for j in range(3,NB) for e in RG[j][k].link_edges if e.other_vert(RG[j][k]) is RG[j+1][k]];bmesh.ops.split_edges(bm,edges=ed)
for s in(1,-1):
    B=boucle(bm,lambda c:c.x*s>.2);M=B[0];S_='L' if s>0 else 'R';e,p=J('upperarm01.'+S_),J('lowerarm01.'+S_);a=Vector((p-e)/np.linalg.norm(p-e));cc=sum((x.co for x in M),Vector())/len(M)
    for j,rg in enumerate(prolonge(bm,M,[(lambda j:(lambda c,k:c+a*(.0075*j)+(c-cc)*(.012*j)))(j) for j in range(1,6)])):
        for x in rg: x[tag]=200+j
bm.verts.ensure_lookup_table();R['veste_tag']=np.array([x[tag] for x in bm.verts]);V,q=sort(bm,'veste');R['veste_v'],R['veste_f']=V,q
cou=boucle(bm,lambda c:c.z>n1[2]-.08 and abs(c.x)<.04);R['veste_col']=np.array([x.index for x in cou[0]]);print('col',len(cou[0]),V[R['veste_col']][:,2].min(),V[R['veste_col']][:,2].max())
pin=np.where(abs(V[:,2]-ZT)<.016,1.,0)*(np.abs(V[:,0])<.25);t=cKDTree(V[R['veste_col']]).query(V)[0];pin=np.maximum(pin,(t<.010)*1.);R['veste_pin']=pin
# ---- poids par voisinage du corps
A=cKDTree(P[ku])
for n in('pant','veste'):
    g,i=A.query(R[n+'_v'],k=12);w=1/(g+.004)**2;w/=w.sum(1,keepdims=True);W=np.einsum('nk,nkj->nj',w,WB[ku][i])
    f=R[n+'_f'];e=np.unique(np.sort(np.r_[f[:,[0,1]],f[:,[1,2]],f[:,[2,3]],f[:,[3,0]]],1),axis=0);e=e[e[:,0]!=e[:,1]];dg=np.bincount(e.ravel(),minlength=len(W))[:,None]
    for _ in range(14): s=np.zeros_like(W);np.add.at(s,e[:,0],W[e[:,1]]);np.add.at(s,e[:,1],W[e[:,0]]);W=.4*W+.6*s/np.maximum(dg,1)
    R[n+'_W']=W
R['ZT'],R['zcr'],R['zch']=ZT,zcr,zch
np.savez('/tmp/claude-0/s/444875041843/scratchpad/perso/patrons.npz',**R)
if len(sys.argv)>1:
    nettoie();maille('corps',P,F,mat=matiere('p',coul=(.45,.3,.22)));maille('pantalon',R['pant_v'],R['pant_f'],mat=matiere('n',coul=(.03,.03,.04)));maille('veste',R['veste_v'],R['veste_f'],mat=matiere('r',coul=(.4,.02,.02)))
    fond((.4,.4,.42));lampe((-2,-3,2),(0,0,0),(1.5,1.5),130);lampe((2,2,2),(0,0,0),(1,2),130);cam((1.7,-3.6,.4),(0,0,.12),55);rend('/tmp/claude-0/s/444875041843/scratchpad/f1.png',760,760,12);cam((-1.7,3.4,.4),(0,0,.12),55);rend('/tmp/claude-0/s/444875041843/scratchpad/f2.png',760,760,12)
