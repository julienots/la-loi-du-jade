# Niveau de detail leger des objets scannes : ajoute "l1" a chaque gros modele de web/data/objets.bin (lointain, reflets)
import numpy as np,json,struct,os,sys,bpy
F_=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../web/data/objets.bin');b=open(F_,'rb').read();l=struct.unpack('<I',b[:4])[0];h=json.loads(b[4:4+l]);B=bytearray(b[4+l:])
A=lambda t,o,n:np.frombuffer(b,t,n,4+l+o)
if any('l1' in q for q in h['L']):sys.exit('deja fait')
def met(a):
    while len(B)%4:B.append(0)
    o=len(B);B.extend(a.tobytes());return o
def comps(V,F):# composantes connexes, points soudes par position
    _,w=np.unique(np.round(V*2e4).astype(np.int64),axis=0,return_inverse=True);w=w.ravel();G=w[F];p=np.arange(w.max()+1)
    for _ in range(200):
        m=p[G].min(1);q=p.copy();[np.minimum.at(q,G[:,k],m) for k in range(3)];q=q[q]
        if (q==p).all():break
        p=q
    return p[G[:,0]]
T0=T1=0
for q in h['L']:
    nt=q['ni']//3
    if nt<1500:continue
    V=A('<f4',q['p'],q['n']*3).reshape(-1,3);N=A('i1',q['no'],q['n']*4).reshape(-1,4)[:,:3]/127;U=A('<f4',q['u'],q['n']*2).reshape(-1,2);C=A('u1',q['c'],q['n']);F=A('<u2' if q['n']<65536 else '<u4',q['i'],q['ni']).reshape(-1,3).astype(np.int64)
    k=comps(V,F);u,inv,cn=np.unique(k,return_inverse=True,return_counts=True);feu=(cn<=60)[inv]&bool(q['al']);nf=feu.sum();rng=np.random.default_rng(1);P2=V.copy();G=[]
    if nf>600:# feuillage : une touffe sur trois, agrandie d'autant
        ids=np.unique(inv[feu]);g=rng.permutation(ids);g=g[:max(1,len(g)*3//10)]
        for i in g:
            f=F[inv==i];v=np.unique(f);c=V[v].mean(0);P2[v]=c+(V[v]-c)*1.65;G.append(f)
        G=[np.concatenate(G)]
    else:feu[:]=False
    R=F[~feu];but=max(260,int(nt*.2)-(len(G[0]) if G else 0));out=[]
    def ecrit(P,No,Uv,Cc,F):out.append((P,No,Uv,Cc,F))
    if G:v,i=np.unique(G[0],return_inverse=True);ecrit(P2[v],N[v],U[v],C[v],i.reshape(-1,3))
    if len(R):
        bpy.ops.wm.read_factory_settings(use_empty=True);_,first,w=np.unique(np.round(V*2e4).astype(np.int64),axis=0,return_index=True,return_inverse=True);w=w.ravel();Fw=w[R];ok=(Fw[:,0]!=Fw[:,1])&(Fw[:,1]!=Fw[:,2])&(Fw[:,0]!=Fw[:,2]);R=R[ok];Fw=Fw[ok];me=bpy.data.meshes.new('a');me.from_pydata(V[first].tolist(),[],Fw.tolist())
        cs=np.unique(C);[me.materials.append(bpy.data.materials.new(str(c))) for c in cs]
        if len(me.polygons)!=len(R):print('!',q['nom'],len(me.polygons),len(R));continue
        me.polygons.foreach_set('material_index',np.searchsorted(cs,C[R[:,0]]).astype(np.int32));uv=me.uv_layers.new(name='u');uv.data.foreach_set('uv',U[R.ravel()].astype(np.float32).ravel());me.update()
        o=bpy.data.objects.new('a',me);bpy.context.collection.objects.link(o);m=o.modifiers.new('d','DECIMATE');m.ratio=min(1,but/len(R));m.use_collapse_triangulate=True;e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();n=len(e.loops)
        co=np.empty(len(e.vertices)*3,np.float32);e.vertices.foreach_get('co',co);co=co.reshape(-1,3);lv=np.empty(n,np.int32);e.loops.foreach_get('vertex_index',lv);uu=np.empty(n*2,np.float32);e.uv_layers[0].data.foreach_get('uv',uu);uu=uu.reshape(-1,2);nn=np.empty(len(e.vertices)*3,np.float32);e.vertices.foreach_get('normal',nn);nn=nn.reshape(-1,3)
        t=len(e.loop_triangles);tl=np.empty(t*3,np.int32);e.loop_triangles.foreach_get('loops',tl);tm=np.empty(t,np.int32);e.loop_triangles.foreach_get('material_index',tm);mm=np.repeat(tm,3)
        cle=np.c_[lv[tl],np.round(uu[tl]*8192).astype(np.int64),mm];_,fi,iv=np.unique(cle,axis=0,return_index=True,return_inverse=True);s=tl[fi];ecrit(co[lv[s]],nn[lv[s]],uu[s],cs[mm[fi]],iv.reshape(-1,3))
    P=[];d=0
    for x in out:P.append(x[4]+d);d+=len(x[0])
    V1,N1,U1,C1=[np.concatenate([x[j] for x in out]) for j in range(4)];I=np.concatenate(P)
    q['l1']=dict(n=len(V1),ni=I.size,p=met(V1.astype('<f4')),no=met(np.c_[np.clip(np.round(N1*127),-127,127),np.zeros(len(N1))].astype(np.int8)),u=met(U1.astype('<f4')),c=met(C1.astype(np.uint8)),i=met(I.astype('<u2' if len(V1)<65536 else '<u4')));T0+=nt;T1+=len(I)
    if q['nom'] in('island_tree_02','shrub_02','sofa_02','Barrel_01'):print(q['nom'],nt,'->',len(I),V1.min(0).round(2),V.min(0).round(2),V1.max(0).round(2),V.max(0).round(2))
j=json.dumps(h).encode();j+=b' '*(-len(j)%4);open(F_,'wb').write(struct.pack('<I',len(j))+j+B);print(T0,'->',T1,len(b)//1024,'->',(len(B)+len(j))//1024,'Ko')
