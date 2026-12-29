# Objets scannes CC0 (Poly Haven) : import glTF, reduction, textures 512 px en couches, un seul fichier binaire
import bpy,sys,json,struct,os,glob,pickle
import numpy as np
from PIL import Image
T,O,part,npart=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
GROS={'chinese_armchair':5000,'chinese_cabinet':4500,'chinese_sofa':5000,'chinese_chandelier':5000,'chinese_screen_panels':4000,'tea_set_01':3500,'namaqualand_boulder_02':3000,'Chandelier_03':6000,'marble_bust_01':5000,'horse_statue_01':5000,'gothic_statue':6000,'lion_head':4000,'bronze_shark_statue':3000,'covered_car':5000,'island_tree_02':9000,'tree_small_02':9000,'potted_plant_01':4500,'potted_plant_02':4500,'potted_plant_04':4000,'shrub_02':3500,'korean_public_payphone_01':3500,'outdoor_table_chair_set_01':4500,'hand_truck':2500,'exterior_aircon_unit':2200,'wine_bottles_01':1500,'cardboard_box_01':1200,'plastic_crate_01':1500,'plastic_crate_02':1500,'trashbag':1600,'metal_trash_can':1500,'fire_hydrant':2500,'old_tyre':1200,'street_rat':1500,'sofa_02':4000,'sofa_03':4000,'modern_arm_chair_01':3500,'katana_stand_01':3500,'boombox':2500}
def srgb(x):return np.where(x<=.0031308,x*12.92,1.055*np.maximum(x,1e-9)**(1/2.4)-.055)
lin=lambda x:np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4)
L=sorted(os.listdir(T+'/mod'))[part::npart];R=[]
for nom in L:
    g=glob.glob(f'{T}/mod/{nom}/1k/*.gltf')
    if not g:print('sans gltf',nom);continue
    d=json.load(open(g[0]));b=os.path.dirname(g[0]);bpy.ops.wm.read_factory_settings(use_empty=True)
    try:bpy.ops.import_scene.gltf(filepath=g[0])
    except Exception as e:print('echec',nom,str(e)[:200]);continue
    ob=[o for o in bpy.data.objects if o.type=='MESH']
    if not ob:continue
    bpy.ops.object.select_all(action='DESELECT')
    for o in ob:o.select_set(True)
    bpy.context.view_layer.objects.active=ob[0];bpy.ops.object.make_single_user(object=True,obdata=True);bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM');bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    for q in ob:
        if q.data.shape_keys:q.shape_key_clear()
    if len(ob)>1:bpy.ops.object.join()
    o=bpy.context.view_layer.objects.active;me=o.data
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.remove_doubles(threshold=1e-5);bpy.ops.object.mode_set(mode='OBJECT')
    me.calc_loop_triangles();n=len(me.loop_triangles);B=GROS.get(nom,2500)
    if n>B:
        m=o.modifiers.new('d','DECIMATE');m.ratio=B/n;m.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier='d');me=o.data
    me.calc_loop_triangles();nt=len(me.loop_triangles);uvl=me.uv_layers.active
    V=np.empty(len(me.vertices)*3,np.float32);me.vertices.foreach_get('co',V);V=V.reshape(-1,3);N=np.empty(len(me.loops)*3,np.float32);me.corner_normals.foreach_get('vector',N);N=N.reshape(-1,3)
    U=np.zeros(len(me.loops)*2,np.float32);uvl and uvl.data.foreach_get('uv',U);U=U.reshape(-1,2);lt=np.empty(nt*3,np.int32);me.loop_triangles.foreach_get('loops',lt);vi=np.empty(len(me.loops),np.int32);me.loops.foreach_get('vertex_index',vi);mi=np.empty(nt,np.int32);me.loop_triangles.foreach_get('material_index',mi)
    P=V[vi[lt]];Nn=N[lt];Uu=U[lt];M=np.repeat(mi,3);P=P[:,[0,2,1]]*[1,1,-1];Nn=Nn[:,[0,2,1]]*[1,1,-1]
    lo,hi=P.min(0),P.max(0);P-=[(lo[0]+hi[0])/2,lo[1],(lo[2]+hi[2])/2]
    # couches de textures
    noms=[s.material.name if s.material else '' for s in o.material_slots];C=[]
    im=lambda i:Image.open(b+'/'+d['images'][d['textures'][i]['source']]['uri'].replace('%20',' '))
    for k,mn in enumerate(noms):
        gm=next((m for m in d['materials'] if mn==m['name'] or mn.rsplit('.',1)[0]==m['name']),d['materials'][min(k,len(d['materials'])-1)]);p=gm.get('pbrMetallicRoughness',{});s=512
        c=im(p['baseColorTexture']['index']).convert('RGBA').resize((s,s),Image.LANCZOS) if 'baseColorTexture' in p else Image.new('RGBA',(s,s),tuple(int(255*x) for x in p.get('baseColorFactor',[.6,.6,.6,1])))
        a=np.asarray(im(p['metallicRoughnessTexture']['index']).convert('RGB').resize((s,s)),np.float32)/255 if 'metallicRoughnessTexture' in p else np.dstack([np.ones((s,s)),np.full((s,s),p.get('roughnessFactor',.6)),np.full((s,s),p.get('metallicFactor',0))])
        no=np.asarray(im(gm['normalTexture']['index']).convert('RGB').resize((s,s),Image.LANCZOS),np.float32)/255 if 'normalTexture' in gm else np.full((s,s,3),.5)
        ca=np.asarray(c,np.float32)/255;al=gm.get('alphaMode','OPAQUE')!='OPAQUE';rgb=srgb(lin(ca[...,:3])*(.3+.7*a[...,:1]));ro=np.clip(a[...,1],.03,.97)
        C.append((np.dstack([rgb,ca[...,3] if al else np.ones((s,s))]),np.dstack([no[...,0],no[...,1],np.where(a[...,2]>.5,.5+ro*.5,ro*.5)]),al))
    q=np.concatenate([np.round(P*1e4),np.round(Nn*100),np.round(Uu*4096),M[:,None]],1).astype(np.int64);_,i0,inv=np.unique(q,axis=0,return_index=True,return_inverse=True)
    R.append(dict(nom=nom,P=P[i0].astype(np.float32),N=Nn[i0],U=Uu[i0].astype(np.float32),M=M[i0],I=inv.reshape(-1),dim=(hi-lo).tolist(),C=C));print(nom,n,'->',nt,'couches',len(C),'dim',np.round(hi-lo,2),flush=True)
pickle.dump(R,open(f'{O}/part{part}.pkl','wb'))
