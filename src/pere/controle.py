"""Traversees : part des sommets de dessous visibles au-dela du tissu qui les couvre (hors bords)."""
import bpy
from habillage import *
D_=pickle.load(open(TMP+'perso.pkl','rb'));O=D_['pieces'];pp=lambda x,n:x['pose'][n] if n in x['pose'] else peau(x['v'],*poids4(x['W']),D_['G'][n])
from mathutils.bvhtree import BVHTree
from mathutils import Vector
def exposes(V,F,CV,CF,z,marge=.002):
    """sommets d'un vetement de dessous situes DEVANT le tissu : tissu trouve juste derriere eux, rien devant"""
    N=normales(V,F);T=BVHTree.FromPolygons(CV.tolist(),CF.tolist());R=[];m=0
    for i in np.where((V[:,2]>z[0])&(V[:,2]<z[1]))[0]:
        p,d=Vector(V[i]),Vector(N[i]);av=T.ray_cast(p+d*1e-5,d,.06)[3];ar=T.ray_cast(p-d*1e-5,-d,.03);m+=1
        if av is None and ar[3] is not None and ar[3]>marge and (ar[1]@d if 0 else ar[1].dot(d))>.3: R.append(i)
    return len(R),m,(V[R].mean(0).round(2).tolist(),V[R].std(0).round(2).tolist()) if R else ''
FV=np.r_[O['veste']['f'],O['parements']['f']];q4=lambda f:f if f.shape[1]==4 and (f>=0).all() else f[(f>=0).all(1)]
for n in D_['G']:
    g=D_['G'][n];ve,pa,pe,ce,bd=[pp(O[k],n) for k in('veste','pantalon','peau','ceinture','bandes')];zb=ce[:,2].min()
    print(n,'pantalon devant tunique',exposes(pa,O['pantalon']['f'],ve,FV,(zb-.25,9)),'| peau devant veste',exposes(pe,O['peau']['f'],ve,FV,(zb,9)),'| veste devant ceinture',exposes(ve,FV,ce,O['ceinture']['f'],(zb,ce[:,2].max())),'| pantalon devant bandes',exposes(pa,O['pantalon']['f'],bd,O['bandes']['f'],(-9,zb)))
