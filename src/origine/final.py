"""Rendus finaux. usage: final.py portrait|pied|action|dos"""
from rendu import *
from habillage import sphere,tube
OUT='/home/user/maitre-des-anneaux/rendus/';V3=lambda *a:np.array(a,float)
def emis(nom,c,f): m=bpy.data.materials.new(nom);m.use_nodes=True;N=m.node_tree.nodes;N.clear();o=N.new('ShaderNodeOutputMaterial');e=N.new('ShaderNodeEmission');e.inputs[0].default_value=(*c,1);e.inputs[1].default_value=f;m.node_tree.links.new(e.outputs[0],o.inputs[0]);return m
def decor(z,rng,halo=(0,1.9,.35),rh=1.25,braises=170,yaw=0.,oeil=None):
    bpy.ops.mesh.primitive_plane_add(size=60,location=(0,0,z));m=matiere('dalle',coul=(.035,.034,.036),rug=.4);N,L,b=noeuds(m);c=N.new('ShaderNodeTexCoord');br=N.new('ShaderNodeTexBrick');br.inputs['Scale'].default_value=1.15;br.inputs['Mortar Size'].default_value=.006;br.inputs['Mortar Smooth'].default_value=.4;br.inputs['Color1'].default_value=(.045,.043,.045,1);br.inputs['Color2'].default_value=(.026,.026,.029,1);br.inputs['Mortar'].default_value=(.006,.006,.007,1);L.new(c.outputs['Object'],br.inputs[0]);n=N.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=2.2;n.inputs['Detail'].default_value=9;L.new(c.outputs['Object'],n.inputs[0])
    r=N.new('ShaderNodeMapRange');r.inputs[1].default_value=.42;r.inputs[2].default_value=.62;r.inputs[3].default_value=.10;r.inputs[4].default_value=.55;L.new(n.outputs[0],r.inputs[0]);L.new(r.outputs[0],b.inputs['Roughness']);L.new(br.outputs[0],b.inputs['Base Color']);bu=N.new('ShaderNodeBump');bu.inputs['Strength'].default_value=.35;bu.inputs['Distance'].default_value=.01;ad=N.new('ShaderNodeMath');ad.inputs[1].default_value=-.8;ad.operation='MULTIPLY_ADD';L.new(br.outputs[1],ad.inputs[0]);L.new(n.outputs[0],ad.inputs[2]);L.new(ad.outputs[0],bu.inputs['Height']);L.new(bu.outputs[0],b.inputs['Normal']);bpy.context.object.data.materials.append(m)
    # grand gong de lumiere, trois cercles, au fond
    for k,(r_,e,f) in enumerate(((rh,.010,9),(rh*.93,.0035,5),(rh*1.09,.0035,3))): bpy.ops.mesh.primitive_torus_add(major_radius=r_,minor_radius=e,major_segments=200,minor_segments=12,location=halo,rotation=(np.pi/2,0,yaw));bpy.context.object.data.materials.append(emis(f'halo{k}',(1,.42,.10),f))
    p=np.c_[rng.normal(0,1.0,braises),rng.uniform(-1.6,1.6,braises),rng.uniform(z,z+2.4,braises)];p=p if oeil is None else p[np.linalg.norm(p-oeil,axis=1)>1.9];p=p[np.linalg.norm(p[:,:2]-[0,-.05],axis=1)>.42];vv=[];ff=[]
    for q in p: v_,f_=sphere(q,rng.uniform(.0012,.0036),4);ff.append(f_+sum(map(len,vv)));vv.append(v_)
    maille('braises',np.vstack(vv),np.vstack(ff),mat=emis('braise',(1,.38,.08),14))
if __name__=='__main__':
    q=sys.argv[1];ech=float(os.environ.get('ECH',.35));sp=int(os.environ.get('SP',24));rng=np.random.default_rng(5);n={'portrait':'garde','pied':'garde','action':'frappe','dos':'garde','salut':'salut'}[q];monte(n,5.);z=sol_z(n);G=D_['G'][n];P=lambda b:(G[OS.index(b)]@np.r_[D_['H'][OS.index(b)],1])[:3];tete=(G[OS.index('head')]@np.r_[D_['H'][OS.index('head')]+[0,-.03,.065],1])[:3]
    fond((.012,.014,.020));c=(0,-.05,.25);fo=None
    v={'portrait':(tuple(tete+[.10,-.95,.06]),tuple(tete+[.03,0,-.055]),80,1600,2000,2.2),'pied':((.95,-4.3,.0),(0,-.05,.02),66,1600,2000,4),'action':((-1.45,-2.75,.16),(-.12,-.60,.10),39,2000,1600,3.2),'dos':((-.75,3.1,.5),(0,0,.30),74,1600,2000,4),'salut':((.5,-2.7,.45),(0,-.1,.33),70,1600,2000,4)}[q]
    ci,vi=np.array(v[0],float),np.array(v[1],float);dr=vi-ci;dr/=np.linalg.norm(dr);h=dr*[1,1,0];h/=np.linalg.norm(h);HA=np.array([0,-.05,0])+h*1.9;HA[2]=.35
    if q=='action': HA+=np.cross(h,[0,0,1.])*.25
    decor(z,rng,tuple(HA),rh=1.13 if q=='pied' else 1.25,yaw=float(np.arctan2(h[1],h[0])-np.pi/2),oeil=ci)
    s=-1 if q=='dos' else 1
    lampe((-1.6*s,-2.3*s,1.7),c,(1.,1.),88,(1,.90,.80));lampe((1.9*s,1.4*s,1.5),c,(.5,1.8),90,(1,.62,.34));lampe((-2.0*s,1.5*s,1.4),c,(.5,1.8),85,(.45,.66,1));lampe((2.0*s,-2.2*s,.5),c,(1,1),20,(.6,.75,1))
    if q=='action':
        # les cinq anneaux du bras droit partent dans l'axe du poing
        w,e=P('wrist.R'),P('lowerarm01.R');ax=(w-e)/np.linalg.norm(w-e);A=[o for o in bpy.data.objects if o.name.startswith('anneau_')];A.sort(key=lambda o:o.name);e1=np.cross(ax,[0,0,1.]);e1/=np.linalg.norm(e1);e2=np.cross(e1,ax);m=emis('trainee',(1,.30,.06),7)
        for k,o in enumerate(A[5:]):
            c_=w+ax*(.14+.115*k)+e1*(.012*np.sin(k*2.1))+e2*(.012*np.cos(k*1.7));x=ax+e1*.16*np.sin(k*1.9+.4)+e2*.16*np.cos(k*2.3);o.matrix_world=Matrix.Translation(c_)@Vector(x).to_track_quat('Z','Y').to_matrix().to_4x4()@Matrix.Rotation(k*1.1,4,'Z')@Matrix.Scale(.86+.05*k,4)
        for k in range(16):
            a0,r0=rng.uniform(0,6.28),rng.uniform(.040,.066);t=np.linspace(0,1,60);l=rng.uniform(.18,.50);d0=rng.uniform(-.02,.32);a=a0+t*rng.uniform(1.,3.2);r_=r0*(1+.25*t);p=w+np.outer(d0+l*t,ax)+(r_*np.cos(a))[:,None]*e1+(r_*np.sin(a))[:,None]*e2;v_,f_=tube(p,.0010*np.sin(np.pi*t)**.8+1e-5,6);maille(f'tr{k}',v_,f_,mat=m)
        bpy.ops.object.light_add(type='POINT',location=tuple(w+ax*.42));bpy.context.object.data.energy=5;bpy.context.object.data.color=(1,.5,.16);bpy.context.object.data.shadow_soft_size=.12
    cam(*v[:3]);co=bpy.context.scene.camera.data;co.dof.use_dof=True;co.dof.focus_distance=float(np.linalg.norm(np.array(v[0])-(tete+[0,-.06,0]))) if q!='action' else 2.98;co.dof.aperture_fstop=v[5]*(1.6 if q=='portrait' else 1)
    final((OUT if ech>=1 else '/tmp/claude-0/s/444875041843/scratchpad/f_')+q+'.png',int(v[3]*ech),int(v[4]*ech),sp,1.,.8)
