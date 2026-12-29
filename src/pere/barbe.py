"""Barbe, moustache et tempes grises du pere. Donne des meches (n,pas,3) au repos et une teinte par meche."""
from habillage import *
def zone(v,P,F,H):
    """densite de barbe par sommet (0..1), levres exclues grace aux cibles de la bouche"""
    lev=np.zeros(len(v))
    for c in('mouth/mouth-lowerlip-volume-incr','mouth/mouth-upperlip-volume-incr'): lev=np.maximum(lev,np.linalg.norm(cible(c),axis=1))
    L=lev>.35*lev.max();lp=P[L];b=(lp.max(0)+lp.min(0))/2;hl=(lp[:,0].max()-lp[:,0].min())/2;yo=(H[IB['eye.L']]+H[IB['eye.R']])/2
    ku=np.unique(F);cou=P[ku];men=cou[(np.abs(cou[:,0])<.012)&(cou[:,1]<b[1]+.03)&(cou[:,2]<b[2]-.015)&(cou[:,2]>b[2]-.075)];zm=men[men[:,1].argmin()][2]
    x,y,z=np.abs(P[:,0]),P[:,1],P[:,2];d=y-b[1]                                      # d : recul depuis la bouche
    s=lambda a,b_,t:np.clip((t-a)/(b_-a),0,1)**2*(3-2*np.clip((t-a)/(b_-a),0,1))
    ligne=b[2]-.004+.55*np.clip(d-.018,0,.075)+.004*np.sin(x*90)                         # bord haut sur la joue, remonte vers l'oreille
    m=s(-.006,.006,ligne-z)*s(-.034,-.020,z-zm+.35*np.clip(d,0,.08)*0-.0)               # sous la machoire, pas le cou
    m*=s(-.110,-.098,-d)                                                                 # s'arrete avant l'oreille
    mou=s(.0,.003,z-(b[2]+.0035))*s(-.027,-.018,-(z-b[2]))*s(-1.30,-1.05,-x/hl)*(d<.026)
    coin=s(-1.45,-1.15,-x/hl)*s(.85,1.0,x/hl)*(d<.026)*s(-.022,-.012,-(z-b[2]))*s(-.03,-.01,z-b[2]);m*=1-s(.10,.30,lev/lev.max());m=np.maximum(m,np.maximum(mou,coin)*(1-s(.45,.80,lev/lev.max())));rl=np.hypot((P[:,0]-b[0])/(hl*1.0),(z-b[2])/.0068);m*=np.where(d<.02,s(.95,1.25,rl),1);return m,b,hl,zm
def barbe(v,P,F,H,rng,n,pas_=5):
    m,b,hl,zm=zone(v,P,F,H);ku=np.unique(F);N=normales(P,F);fm=m[F].mean(1)>.02;f=F[fm&(P[F][:,:,2].min(1)>zm-.05)];ar=np.linalg.norm(np.cross(P[f[:,2]]-P[f[:,0]],P[f[:,3]]-P[f[:,1]]),axis=1)*m[f].mean(1);i=rng.choice(len(f),n,p=ar/ar.sum());u=rng.random((n,2));q=lambda X:(1-u[:,:1])*(1-u[:,1:])*X[f[i,0]]+u[:,:1]*(1-u[:,1:])*X[f[i,1]]+u[:,:1]*u[:,1:]*X[f[i,2]]+(1-u[:,:1])*u[:,1:]*X[f[i,3]]
    R=q(P);no=q(N);no/=np.linalg.norm(no,axis=1,keepdims=True);dn=q(m[:,None])[:,0];k=rng.random(n)<dn**.7;R,no,dn=R[k],no[k],dn[k];n=len(R);d=R[:,1]-b[1];men=np.exp(-((R[:,0]/.026)**2))*(R[:,2]<b[2]-.014);mo=(R[:,2]>b[2]+.002)&(d<.025)&(np.abs(R[:,0])<hl*1.2)
    L=(.0075+.012*men+.0035*np.exp(-np.abs(d-.03)/.03))*rng.uniform(.7,1.2,n);L[mo]=.0115*rng.uniform(.8,1.15,mo.sum());D=np.stack([-.10*np.sign(R[:,0])*np.clip(np.abs(R[:,0])/.05,0,1),-.15*np.ones(n)+.25*np.clip(d/.08,0,1)*0,-np.ones(n)],1);D[mo]=np.stack([np.sign(R[mo,0]+1e-6)*(.55+.5*np.abs(R[mo,0])/hl),-.10*np.ones(mo.sum()),-.75*np.ones(mo.sum())],1)
    e=no*.55+D*.75+rng.normal(0,.13,(n,3));e/=np.linalg.norm(e,axis=1,keepdims=True);X=[R-no*.0006];T=cKDTree(P[ku]);h=L/(pas_-1)
    for j in range(1,pas_):
        e=e+D*.32+rng.normal(0,.06,(n,3));e/=np.linalg.norm(e,axis=1,keepdims=True);x=X[-1]+e*h[:,None];g,w=T.query(x);sd=((x-P[ku][w])*N[ku][w]).sum(1);x+=N[ku][w]*np.maximum(.0012+.0016*j/pas_-sd,0)[:,None];X.append(x)
    gris=np.clip(.10+.95*men*np.exp(-((R[:,0]/.017)**2))+.22*np.clip((d-.05)/.04,0,1),0,1);return np.stack(X,1),(rng.random(n)<gris*.75).astype(float),m
if __name__=='__main__':
    from essai import *
    v=morpho();Pv=vers(v);H,Q=articulations(v);fb=BASE['nf']==0;F=BASE['f'][fb];rng=np.random.default_rng(3);nettoie();SK=D+'skins/textures/middleage_lightskinned_male_diffuse2.png'
    mt=matiere('peau',SK,rug=.45,sss=.3,teinte=(.88,.75,.63));o,kk=maille('corps',Pv,F,BASE['uv'],BASE['fuv'][fb],mt);X,g,m=barbe(v,Pv,F,H,rng,26000);print('poils',len(X),'gris',g.mean().round(2))
    o.data.attributes.new('b','FLOAT','POINT').data.foreach_set('value',(m[kk]*.74).astype('f4'));N_=mt.node_tree.nodes;L_=mt.node_tree.links;bs=next(q for q in N_ if q.type=='BSDF_PRINCIPLED');at=N_.new('ShaderNodeAttribute');at.attribute_name='b';mx=N_.new('ShaderNodeMix');mx.data_type='RGBA';i=[q for q in mx.inputs if q.type=='RGBA'];lk=bs.inputs['Base Color'].links[0].from_socket;L_.new(at.outputs['Fac'],mx.inputs[0]);L_.new(lk,i[0]);i[1].default_value=(.05,.038,.032,1);L_.new(next(q for q in mx.outputs if q.type=='RGBA'),bs.inputs['Base Color']);o.modifiers.new('s','SUBSURF').render_levels=1
    C,_=cheveux(Pv,np.unique(F),F,H,Q,np.random.default_rng(7),60000)
    def poils(nom,X,mel,r):
        hc=bpy.data.hair_curves.new(nom);hc.add_curves([X.shape[1]]*len(X));hc.points.foreach_set('position',X.astype('f4').ravel());u=np.linspace(0,1,X.shape[1]);hc.points.foreach_set('radius',np.tile(r*(1-.75*u**2),len(X)).astype('f4'));M=bpy.data.materials.new(nom);M.use_nodes=True;n=M.node_tree.nodes;n.clear();a=n.new('ShaderNodeOutputMaterial');h=n.new('ShaderNodeBsdfHairPrincipled');h.parametrization='MELANIN';h.inputs['Melanin'].default_value=mel;h.inputs['Melanin Redness'].default_value=.2;h.inputs['Roughness'].default_value=.3;M.node_tree.links.new(h.outputs[0],a.inputs[0]);hc.materials.append(M);bpy.context.scene.collection.objects.link(bpy.data.objects.new(nom,hc))
    poils('b0',X[g<.5],.985,.00005);poils('b1',X[g>.5],.12,.00005);yo=(H[IB['eye.L']]+H[IB['eye.R']])/2;tp=np.clip(1-(C[:,0,2]-(yo[2]+.0))/.045,0,1)*(np.abs(C[:,0,0])>.045);gr=rng.random(len(C))<.06+.5*tp;poils('c0',C[~gr],.965,.00005);poils('c1',C[gr],.12,.00005)
    for d,n,t in(('eyes/high-poly','high-poly',D+'eyes/materials/brown_eye.png'),('eyebrows/eyebrow008','eyebrow008',D+'eyebrows/eyebrow008/eyebrow008.png'),('eyelashes/eyelashes01','eyelashes01',D+'eyelashes/eyelashes01/eyelashes01.png')):
        a=accessoire(d,n,v)
        for k in range(3 if 'brow' in n else 1): maille(n+str(k),vers(a['v'])+[0,0,.0016*k],a['f'],a['uv'],a['fuv'],matiere(n+str(k),t,rug=.4,alpha=True,teinte=None if 'poly' in n else (.10,.08,.07)))
    fond((.10,.11,.13));Z=yo[2]-.02;lampe((-.8,-1,Z+.6),(0,0,Z),(.5,.5),13,(1,.93,.86));lampe((.9,.5,Z+.3),(0,0,Z),(.3,.6),18,(.75,.85,1))
    f='trois' in sys.argv;cam(*(((.72,-.85,Z+.02),(0,-.03,Z),80) if f else ((0,-1.1,Z),(0,0,Z),85)));rend(f'/tmp/claude-0/s/444875041843/scratchpad/b{int(f)}.png',620,700,40)
