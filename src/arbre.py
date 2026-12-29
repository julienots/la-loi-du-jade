# Arbre : on garde des feuilles entieres (plus grandes, moins nombreuses) au lieu de les ecraser par la decimation
import bpy,sys,glob,pickle,numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components as cc
T,nom,NF,BB=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=glob.glob(f'{T}/mod/{nom}/1k/*.gltf')[0])
R=[r for f in glob.glob(T+'/part*.pkl') for r in pickle.load(open(f,'rb')) if r['nom']==nom][0];rng=np.random.default_rng(4);S=[]
for o in [o for o in bpy.data.objects if o.type=='MESH']:
    me=o.data;me.calc_loop_triangles();n=len(me.loop_triangles);W=np.array(o.matrix_world)
    def lis(me):
        n=len(me.loop_triangles);V=np.empty(len(me.vertices)*3,np.float32);me.vertices.foreach_get('co',V);N=np.empty(len(me.loops)*3,np.float32);me.corner_normals.foreach_get('vector',N);U=np.empty(len(me.loops)*2,np.float32);me.uv_layers.active.data.foreach_get('uv',U);l=np.empty(n*3,np.int32);me.loop_triangles.foreach_get('loops',l);vi=np.empty(len(me.loops),np.int32);me.loops.foreach_get('vertex_index',vi);mi=np.empty(n,np.int32);me.loop_triangles.foreach_get('material_index',mi);return V.reshape(-1,3)@W[:3,:3].T+W[:3,3],N.reshape(-1,3)@W[:3,:3].T,U.reshape(-1,2),l,vi,mi
    V,N,U,l,vi,mi=lis(me);t=vi[l].reshape(-1,3);k,c=cc(coo_matrix((np.ones(len(t)*2),(np.r_[t[:,0],t[:,1]],np.r_[t[:,1],t[:,2]])),shape=(len(V),len(V))),False);ct=c[t[:,0]];sz=np.bincount(ct,minlength=k)
    P=V[t];Nn=N[l].reshape(-1,3,3);Uu=U[l].reshape(-1,3,2);PP=[];NN=[];UU=[];MM=[]
    # feuilles : un quadrilatere par feuille, cale sur la correspondance uv -> position
    f=mi==1;ids=np.unique(ct[f]);g=rng.choice(ids,NF,replace=False);cen=V[t[f].ravel()].mean(0);ordre=np.argsort(ct);deb=np.searchsorted(ct[ordre],g);fin=np.searchsorted(ct[ordre],g,'right');E=(len(ids)/NF)**.5*.62
    for a,b in zip(deb,fin):
        q=ordre[a:b];p=P[q].reshape(-1,3);u=Uu[q].reshape(-1,2);A=np.c_[u,np.ones(len(u))];M=np.linalg.lstsq(A,p,rcond=None)[0];lo,hi=u.min(0),u.max(0);c4=np.array([[lo[0],lo[1]],[hi[0],lo[1]],[hi[0],hi[1]],[lo[0],hi[1]]]);x=np.c_[c4,np.ones(4)]@M;pc=x.mean(0);x=pc+(x-pc)*E;no=np.cross(x[1]-x[0],x[3]-x[0]);no/=np.linalg.norm(no)+1e-12;d=pc-cen;d/=np.linalg.norm(d)+1e-9;no=no*np.sign(no@d or 1)*.45+d*.75;no/=np.linalg.norm(no)
        for k3 in((0,1,2),(0,2,3)):
            PP+=[x[i] for i in k3];NN+=[no]*3;UU+=[c4[i] for i in k3];MM+=[1]*3
    # bois : les plus gros morceaux, puis decimation
    for m,nb in((0,BB//3),(2,BB*2//3)):
        s=mi==m;ids=np.unique(ct[s]);lon=np.array([np.ptp(P[ct==i].reshape(-1,3),0).max() for i in (ids if len(ids)<100 else ids[np.argsort(-sz[ids])[:1100]])]);garde=(ids if len(ids)<100 else ids[np.argsort(-sz[ids])[:1100]])[np.argsort(-lon)[:700]];q=np.isin(ct,garde)&s;tt=t[q];vu,inv=np.unique(tt,return_inverse=True);me2=bpy.data.meshes.new('b');me2.from_pydata(V[vu].tolist(),[],inv.reshape(-1,3).tolist());uv=me2.uv_layers.new();uv.data.foreach_set('uv',Uu[q].reshape(-1).astype(np.float32));o2=bpy.data.objects.new('b',me2);bpy.context.scene.collection.objects.link(o2);bpy.context.view_layer.objects.active=o2;o2.select_set(True);md=o2.modifiers.new('d','DECIMATE');md.ratio=min(1,nb/len(tt));bpy.ops.object.modifier_apply(modifier='d');me2=o2.data;me2.shade_smooth();me2.calc_loop_triangles();n2=len(me2.loop_triangles);v2=np.empty(len(me2.vertices)*3,np.float32);me2.vertices.foreach_get('co',v2);nn=np.empty(len(me2.loops)*3,np.float32);me2.corner_normals.foreach_get('vector',nn);u2=np.empty(len(me2.loops)*2,np.float32);me2.uv_layers.active.data.foreach_get('uv',u2);l2=np.empty(n2*3,np.int32);me2.loop_triangles.foreach_get('loops',l2);vi2=np.empty(len(me2.loops),np.int32);me2.loops.foreach_get('vertex_index',vi2)
        PP+=list(v2.reshape(-1,3)[vi2[l2]]);NN+=list(nn.reshape(-1,3)[l2]);UU+=list(u2.reshape(-1,2)[l2]);MM+=[m]*len(l2);print('bois',m,len(tt),'->',n2)
P=np.array(PP,np.float32)[:,[0,2,1]]*[1,1,-1];Nn=np.array(NN,np.float32)[:,[0,2,1]]*[1,1,-1];Uu=np.array(UU,np.float32);M=np.array(MM);lo,hi=P.min(0),P.max(0);tr=P[(M==0)&(P[:,1]<lo[1]+.3)].mean(0);P-=[tr[0],lo[1],tr[2]]
q=np.concatenate([np.round(P*1e4),np.round(Nn*100),np.round(Uu*4096),M[:,None]],1).astype(np.int64);_,i0,inv=np.unique(q,axis=0,return_index=True,return_inverse=True)
R.update(P=P[i0].astype(np.float32),N=Nn[i0],U=Uu[i0],M=M[i0],I=inv.reshape(-1));pickle.dump([R],open(T+'/partarbre.pkl','wb'));print(len(P)//3,'tri',np.round(hi-lo,2))
