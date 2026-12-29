import sys,os,pickle;sys.path.insert(0,'/home/user/dix-anneaux/src')
import importlib.util
sp_=importlib.util.spec_from_file_location('anx','/home/user/dix-anneaux/src/scene.py');anx=importlib.util.module_from_spec(sp_);sp_.loader.exec_module(anx)
from essai import *
from mathutils import Matrix
TX='/home/user/maitre-des-anneaux/textures/';DEC=D;D_=pickle.load(open('/tmp/claude-0/s/444875041843/scratchpad/perso/perso.pkl','rb'))
def noeuds(m): N=m.node_tree.nodes;return N,m.node_tree.links,next(n for n in N if n.type=='BSDF_PRINCIPLED')
def img(N,f,srgb=False): t=N.new('ShaderNodeTexImage');t.image=bpy.data.images.load(f,check_existing=True);t.image.colorspace_settings.name='sRGB' if srgb else 'Non-Color';return t
def echelle(N,L,s,t):
    u=N.new('ShaderNodeTexCoord');m=N.new('ShaderNodeMapping');m.inputs['Scale'].default_value=(s,s,s);L.new(u.outputs['UV'],m.inputs[0]);L.new(m.outputs[0],t.inputs[0])
def tissu(nom,c1,c2,mas,nor,ech,r1,r2,force=.8,sheen=.25,spec=.4,canal=0,coord='UV'):
    m=matiere(nom,rug=r1,spec=spec);N,L,b=noeuds(m);a=img(N,TX+mas);n=img(N,TX+nor);echelle(N,L,ech,a);echelle(N,L,ech,n);s=N.new('ShaderNodeSeparateColor');L.new(a.outputs[0],s.inputs[0]);k=N.new('ShaderNodeMix');k.data_type='RGBA';i=[q for q in k.inputs if q.type=='RGBA'];i[0].default_value=(*c1,1);i[1].default_value=(*c2,1);L.new(s.outputs[canal],k.inputs[0]);o=next(q for q in k.outputs if q.type=='RGBA')
    v=N.new('ShaderNodeMix');v.data_type='RGBA';v.blend_type='OVERLAY';v.inputs[0].default_value=.55;j=[q for q in v.inputs if q.type=='RGBA'];L.new(o,j[0]);L.new(s.outputs[1],j[1]);L.new(next(q for q in v.outputs if q.type=='RGBA'),b.inputs['Base Color'])
    mr=N.new('ShaderNodeMapRange');mr.inputs[3].default_value=r1;mr.inputs[4].default_value=r2;L.new(s.outputs[canal],mr.inputs[0]);L.new(mr.outputs[0],b.inputs['Roughness']);nm=N.new('ShaderNodeNormalMap');nm.inputs['Strength'].default_value=force;L.new(n.outputs[0],nm.inputs['Color']);L.new(nm.outputs[0],b.inputs['Normal']);b.inputs['Sheen Weight'].default_value=sheen;b.inputs['Sheen Roughness'].default_value=.4;return m
def materiaux():
    M={};m=matiere('peau',TX+'peau.png',sss=.35,teinte=(.90,.775,.655),spec=.42);N,L,b=noeuds(m);n=img(N,TX+'peau_n.png');nm=N.new('ShaderNodeNormalMap');nm.inputs['Strength'].default_value=.55;L.new(n.outputs[0],nm.inputs['Color']);L.new(nm.outputs[0],b.inputs['Normal']);q=N.new('ShaderNodeTexNoise');q.inputs['Scale'].default_value=60;r=N.new('ShaderNodeMapRange');r.inputs[3].default_value=.36;r.inputs[4].default_value=.60;L.new(q.outputs[0],r.inputs[0]);L.new(r.outputs[0],b.inputs['Roughness']);b.inputs['Subsurface Scale'].default_value=.0035;b.inputs['Coat Weight'].default_value=.04;M['peau']=m
    at=N.new('ShaderNodeAttribute');at.attribute_name='cuir';lk=b.inputs['Base Color'].links[0].from_socket;mx=N.new('ShaderNodeMix');mx.data_type='RGBA';i=[q for q in mx.inputs if q.type=='RGBA'];L.new(at.outputs['Fac'],mx.inputs[0]);L.new(lk,i[0]);i[1].default_value=(.022,.016,.013,1);L.new(next(q for q in mx.outputs if q.type=='RGBA'),b.inputs['Base Color'])
    M['oeil']=matiere('oeil',DEC+'eyes/materials/brown_eye.png',rug=.06,alpha=True,spec=.7)
    M['sourcil']=matiere('sourcil',DEC+'eyebrows/eyebrow008/eyebrow008.png',rug=.6,alpha=True,teinte=(.14,.115,.10));M['cil']=matiere('cil',DEC+'eyelashes/eyelashes01/eyelashes01.png',rug=.5,alpha=True,teinte=(.03,.02,.015))
    M['veste']=tissu('veste',(.205,.0095,.0085),(.33,.017,.011),'brocart_m.png','brocart_n.png',1/.12,.88,.46,.85,.35,.18)
    M['satin']=tissu('satin',(.012,.011,.013),(.018,.016,.018),'toile_m.png','toile_n.png',1/.05,.58,.48,.4,.25,.35)
    M['pantalon']=tissu('pantalon',(.013,.0135,.016),(.026,.027,.031),'toile_m.png','toile_n.png',1/.045,.85,.75,.8,.35)
    M['ceinture']=tissu('ceinture',(.016,.013,.012),(.035,.028,.024),'toile_m.png','toile_n.png',1/.04,.6,.5,.7,.3)
    M['bande']=tissu('bande',(.16,.135,.105),(.27,.235,.19),'toile_m.png','toile_n.png',1/.03,.9,.8,.9,.2)
    M['or']=matiere('or',coul=(.62,.36,.10),rug=.42);noeuds(M['or'])[2].inputs['Metallic'].default_value=.75
    M['chausson']=tissu('chausson',(.011,.011,.012),(.02,.02,.022),'toile_m.png','toile_n.png',9,.95,.85,.8,.3,.2);M['chausson_']=M['chausson'];M['semelle']=matiere('semelle',coul=(.42,.37,.29),rug=.85)
    m=matiere('medaillon',TX+'medaillon.png',rug=.42,alpha=True);N,L,b=noeuds(m);n=img(N,TX+'medaillon_n.png');nm=N.new('ShaderNodeNormalMap');L.new(n.outputs[0],nm.inputs['Color']);L.new(nm.outputs[0],b.inputs['Normal']);b.inputs['Metallic'].default_value=.45;M['medaillon']=m
    m=bpy.data.materials.new('cheveux');m.use_nodes=True;N=m.node_tree.nodes;L=m.node_tree.links;N.clear();o=N.new('ShaderNodeOutputMaterial');h=N.new('ShaderNodeBsdfHairPrincipled');h.parametrization='MELANIN';h.inputs['Melanin'].default_value=.975;h.inputs['Melanin Redness'].default_value=.25;h.inputs['Roughness'].default_value=.24;h.inputs['Radial Roughness'].default_value=.35;h.inputs['Random Roughness'].default_value=.3;L.new(h.outputs[0],o.inputs[0]);M['cheveux']=m;return M
def pose_piece(x,n): return x['pose'][n] if n in x['pose'] else peau(x['v'],*poids4(x['W']),D_['G'][n])
def tri4(f): return np.where(f[:,3:]<0,f[:,:1],f[:,3:]) 
def medaillon(n):
    a,b=D_['pieces']['veste'],D_['pieces']['parements'];V=a['v'];F=a['f'];c=V[F].mean(1);zc=(D_['H'][OS.index('spine02')][2]+D_['H'][OS.index('spine01')][2])/2+.035;R=.112;m=(np.linalg.norm((V[F]-[0,0,zc])[...,[0,2]],axis=2).min(1)<R)&(c[:,1]>0.01);f=F[m];X=pose_piece(a,n);N=anx_n(X,F);uv=np.stack([.5-(V[f][...,0])/(2*R),.5+(V[f][...,2]-zc)/(2*R)],-1);return X+N*.0009,f,uv
def anx_n(V,F):
    n=np.cross(V[F[:,2]]-V[F[:,0]],V[F[:,3]]-V[F[:,1]]);N=np.zeros_like(V);[np.add.at(N,F[:,k],n) for k in range(4)];return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12)
def monte(n,energie=4.,teinte=None,nu=700,anneaux=True):
    nettoie();M=materiaux();O={}
    for k,x in D_['pieces'].items():
        f=x['f'];f=np.c_[f[:,:3],tri4(f)] if f.shape[1]==4 else f;o,_=maille(k,pose_piece(x,n),f,x['uv'].reshape(-1,2),np.arange(f.size).reshape(f.shape),M[x['mat']]);O[k]=o
        if k=='sourcil': maille('sourcil2',pose_piece(x,n)+[0,0,.0016],f,x['uv'].reshape(-1,2),np.arange(f.size).reshape(f.shape),M['sourcil'])
        if k=='peau': o.data.attributes.new('cuir','FLOAT','POINT').data.foreach_set('value',(D_['cuir']*.88).astype('f4'))
        if k in('peau','chaussons','ceinture','noeud','col','bandes','semelles'): o.modifiers.new('s','SUBSURF').render_levels=1
        if k in('veste','pantalon','parements','pans'):
            if k!='parements' and k!='veste': o.modifiers.new('s','SUBSURF').render_levels=1
            q=o.modifiers.new('e','SOLIDIFY');q.thickness=.0022 if k!='pans' else .0025;q.offset=1 if k!='veste' else 1
    X,f,uv=medaillon(n);X=X+0;o,_=maille('medaillon',X,f,uv.reshape(-1,2),np.arange(f.size).reshape(f.shape),M['medaillon']);q=o.modifiers.new('d','DISPLACE');q.strength=.0026;q.mid_level=0
    hc=bpy.data.hair_curves.new('cheveux');C=D_['cheveux'];g=D_['G'][n][OS.index('head')];C=C@g[:3,:3].T+g[:3,3];hc.add_curves([C.shape[1]]*len(C));hc.points.foreach_set('position',C.astype('f4').ravel());u=np.linspace(0,1,C.shape[1]);hc.points.foreach_set('radius',np.tile(.000050*(1-.7*u**2),len(C)).astype('f4'));hc.materials.append(M['cheveux']);o=bpy.data.objects.new('cheveux',hc);bpy.context.scene.collection.objects.link(o)
    if anneaux:
        for i,a in enumerate(D_['anneaux']):
            me=anx.maillage(f'anneau_{i+1:02d}',i,nu,110,np.load(f'/tmp/claude-0/s/444875041843/scratchpad/macro{i}.npy'));mt=anx.materiau(i,'micro',energie,teinte or anx.OR);o=anx.objet(me,mt);o.matrix_world=pose_anneau(a,n)
    return O
KA=.82
def pose_anneau(a,n):
    g=D_['G'][n][OS.index('lowerarm02.'+a['cote'])];p=(g@np.r_[a['centre'],1])[:3];x=g[:3,:3]@a['axe'];return Matrix.Translation(p)@Vector(x).to_track_quat('Z','Y').to_matrix().to_4x4()@Matrix.Rotation(a['rang']*1.1,4,'Z')@Matrix.Scale(KA,4)
def sol_z(n): return D_['pieces']['chaussons'] and pose_piece(D_['pieces']['chaussons'],n)[:,2].min()
def final(nom,x,y,sp,expo=1.,lueur=1.):
    s=bpy.context.scene;anx.EXPO=expo;anx.LUEUR=lueur;bpy.ops.preferences.addon_enable(module='cycles');s.render.engine='CYCLES';s.cycles.device='CPU';s.cycles.samples=sp;s.cycles.use_adaptive_sampling=True;s.cycles.adaptive_threshold=.02;s.cycles.use_denoising=True;s.cycles.max_bounces=8;s.cycles.transparent_max_bounces=16;s.cycles.sample_clamp_indirect=5;s.render.resolution_x,s.render.resolution_y=x,y;e=nom[:-4]+'.exr';s.render.filepath=e;s.render.image_settings.file_format='OPEN_EXR';s.render.image_settings.color_depth='32';bpy.ops.render.render(write_still=True);anx.developpe(e,nom)
if __name__=='__main__':
    n,vue=sys.argv[1:3];ech=float(os.environ.get('ECH',.4));sp=int(os.environ.get('SP',20));monte(n);z=sol_z(n);G=D_['G'][n];tete=(G[OS.index('head')]@np.r_[D_['H'][OS.index('head')]+[0,-.03,.065],1])[:3]
    bpy.ops.mesh.primitive_plane_add(size=30,location=(0,0,z));bpy.context.object.data.materials.append(matiere('sol',coul=(.05,.05,.055),rug=.5));fond((.05,.055,.065));c=(0,-.05,.2)
    lampe((-1.7,-2.4,1.9),c,(1.1,1.1),75,(1,.94,.86));lampe((2.1,1.4,1.7),c,(.6,1.8),95,(.72,.84,1));lampe((-2.2,1.6,1.2),c,(.5,1.6),45,(1,.80,.62));lampe((1.8,-2.4,.6),c,(1,1),14,(.85,.9,1))
    v={'av':((1.1,-3.7,.35),(0,-.08,.08),62,1000,1250),'dos':((-1.4,3.5,.6),(0,0,.1),62,1000,1250),'face':(tuple(tete+[.28,-.95,.03]),tuple(tete+[0,0,-.02]),85,1100,1250),'buste':((.55,-1.9,.62),(0,-.1,.42),62,1100,1250),'pieds':((.7,-1.5,z+.45),(0,-.05,z+.17),50,1100,1250),'crane':(tuple(tete+[-.65,-.65,.42]),tuple(tete+[0,.03,0]),85,1100,1250)}[vue];cam(*v[:3]);final(f'/tmp/claude-0/s/444875041843/scratchpad/r_{n}_{vue}.png',int(v[3]*ech),int(v[4]*ech),sp)
