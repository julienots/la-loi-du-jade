# Voitures CC0 (Zuujis) : carrosserie allegee, deux niveaux de detail, roues reperees pour tourner
import bpy,sys,json,struct,glob,os,numpy as np
T,O=sys.argv[1:3];MN=['paint','glass','trim','chrome','headlight','taillight','signal','tyre','rim','interior'];H=[];buf=bytearray()
def met(a):
    while len(buf)%4:buf.append(0)
    o=len(buf);buf.extend(a.tobytes());return o
def lis(o):
    me=o.data;me.calc_loop_triangles();n=len(me.loop_triangles);V=np.empty(len(me.vertices)*3,np.float32);me.vertices.foreach_get('co',V);N=np.empty(len(me.loops)*3,np.float32);me.corner_normals.foreach_get('vector',N);l=np.empty(n*3,np.int32);me.loop_triangles.foreach_get('loops',l);vi=np.empty(len(me.loops),np.int32);me.loops.foreach_get('vertex_index',vi);mi=np.empty(n,np.int32);me.loop_triangles.foreach_get('material_index',mi)
    ids=np.array([MN.index(s.material.name.split('.')[0]) for s in o.material_slots]);V=V.reshape(-1,3);N=N.reshape(-1,3);return V[vi[l]][:,[0,2,1]]*[1,1,-1],N[l][:,[0,2,1]]*[1,1,-1],np.repeat(ids[mi],3)
for f in sorted(glob.glob(T+'/*.glb')):
    r=dict(nom=os.path.basename(f)[:-4],lod=[]);sc=None
    for but_c,but_r in((6200,620),(1000,70)):
        bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=f);ob=[o for o in bpy.data.objects if o.type=='MESH'];P=[];N=[];M=[];R=[]
        for o in ob:o.data=o.data.copy()
        bpy.ops.object.select_all(action='SELECT');bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM');bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
        nc=sum(len(o.data.polygons) for o in ob if not o.name.startswith('wheel'))
        for o in ob:
            w=o.name.startswith('wheel');bpy.context.view_layer.objects.active=o;bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.remove_doubles(threshold=1e-4);bpy.ops.object.mode_set(mode='OBJECT');k=(but_r/len(o.data.polygons)) if w else but_c/nc
            if k<1:
                m=o.modifiers.new('d','DECIMATE');m.ratio=k;bpy.ops.object.modifier_apply(modifier='d')
            p,n,mm=lis(o);c=(p.min(0)+p.max(0))/2;P.append(p);N.append(n);M.append(mm);R.append(np.tile([c[1],c[2],1.] if w else [0,0,0],(len(p),1)))
        P=np.concatenate(P);N=np.concatenate(N);M=np.concatenate(M);R=np.concatenate(R);lo,hi=P.min(0),P.max(0)
        if sc is None:sc=4.55/(hi[2]-lo[2])
        P=P*sc;R[:,:2]*=sc;q=np.concatenate([np.round(P*2e3),np.round(N*60),M[:,None],R[:,2:]],1).astype(np.int64);_,i0,inv=np.unique(q,axis=0,return_index=True,return_inverse=True);n=len(i0)
        r['lod'].append(dict(n=n,ni=len(inv),p=met(P[i0].astype(np.float32)),no=met(np.concatenate([np.clip(np.round(N[i0]*127),-127,127),np.zeros((n,1))],1).astype(np.int8)),m=met(M[i0].astype(np.uint8)),r=met(R[i0].astype(np.float32)),i=met(inv.reshape(-1).astype(np.uint16))));r['dim']=((hi-lo)*sc).round(2).tolist()
        print(r['nom'],n,'sommets',len(inv)//3,'tri',r['dim'],flush=True)
    H.append(r)
j=json.dumps(H).encode();j+=b' '*(-len(j)%4);open(O,'wb').write(struct.pack('<I',len(j))+j+bytes(buf));print(len(buf)//1024,'ko')
