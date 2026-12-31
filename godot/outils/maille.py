import json,numpy as np
class M:
    def __init__(s,f):
        b=open(f,'rb').read();l=b.index(b'\n');e=s.e=json.loads(b[:l]);o=l+1;n,ni,nb=[int(e[k]) for k in('nv','ni','nb')]
        def t(c,dt):
            nonlocal o;a=np.frombuffer(b,dt,c,o).copy();o+=c*4;return a
        s.v=t(n*3,'<f4').reshape(-1,3);s.n=t(n*3,'<f4').reshape(-1,3);s.uv=t(n*2,'<f4').reshape(-1,2);s.i=t(ni,'<i4').reshape(-1,3);s.b=t(n*nb,'<i4').reshape(-1,nb);s.w=t(n*nb,'<f4').reshape(-1,nb)
        s.c=t(n*4,'<f4').reshape(-1,4) if e['cou'] else None;s.f=[[t(n*3,'<f4').reshape(-1,3),t(n*3,'<f4').reshape(-1,3)] for _ in range(int(e['nf']))]
    def ecrit(s,f):
        s.e['nv']=len(s.v);s.e['ni']=s.i.size
        with open(f,'wb') as h:
            h.write((json.dumps(s.e)+'\n').encode())
            for a in[s.v,s.n,s.uv]:h.write(a.astype('<f4').tobytes())
            h.write(s.i.astype('<i4').tobytes());h.write(s.b.astype('<i4').tobytes());h.write(s.w.astype('<f4').tobytes())
            if s.c is not None:h.write(s.c.astype('<f4').tobytes())
            for a in s.f:h.write(a[0].astype('<f4').tobytes());h.write(a[1].astype('<f4').tobytes())
    def soude(s,p=5):
        k=np.round(s.v,p);_,inv=np.unique(k,axis=0,return_inverse=True);return inv.ravel()
def morceaux(g,ng):
    from scipy.sparse import coo_matrix;from scipy.sparse.csgraph import connected_components
    e=np.concatenate([g[:,[0,1]],g[:,[1,2]]]);return connected_components(coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),(ng,ng)),False)
def bords(g):
    e=np.concatenate([g[:,[0,1]],g[:,[1,2]],g[:,[2,0]]]);k=np.sort(e,1);u,inv,c=np.unique(k,axis=0,return_inverse=True,return_counts=True);b=e[c[inv.ravel()]==1];nx={}
    for x,y in b:nx.setdefault(x,[]).append(y)
    L=[];vu=set()
    for a in list(nx):
        if a in vu:continue
        l=[];x=a
        while x in nx and x not in vu:vu.add(x);l.append(x);x=nx[x][0]
        L.append(l)
    return L
