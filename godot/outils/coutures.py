# Epaules et encolures refermees, yeux remis sous les paupieres. python -I coutures.py dossier noms...
import sys;sys.path.insert(0,sys.argv[1]);from maille import *
D=sys.argv[1]
for nom in sys.argv[2:]:
    m=M(f'{D}/cout/{nom}_tenue.bin');s=M(f'{D}/cout/{nom}_peau.bin');q=m.soude();g=q[m.i];ok=(g[:,0]!=g[:,1])&(g[:,1]!=g[:,2])&(g[:,0]!=g[:,2]);g=g[ok];T=m.i[ok];ng=q.max()+1;P=np.zeros((ng,3));P[q]=m.v;c,l=morceaux(g,ng);B=bords(g)
    absolu=len(m.f)==0 or np.abs(m.f[0][0]-m.v).mean()<np.abs(m.f[0][0]).mean();yeux=[k for k in range(c) if (l==k).sum()==48 and np.ptp(P[l==k],0).max()<.045];ye=np.mean([P[l==k].mean(0)[1] for k in yeux]);A=np.ones(len(m.v),'f4')
    for k in range(c):
        x=P[l==k];d=np.ptp(x,0);y=x.mean(0)
        if k in yeux:A[l[q]==k]=0
        elif len(x)<80 and abs(y[1]-ye)<.03 and d[0]<.06 and y[2]>.08:A[l[q]==k]=.35
    m.c[:,3]=A;H=[b for b in B if len(b)==36 and sum(len(o)==36 and l[o[0]]==l[b[0]] for o in B)==2];cou=max(H,key=lambda b:P[b][:,1].mean());yc=P[cou][:,1].mean()
    J=[(b,'e') for b in B if len(b)==18 and abs(P[b][:,0].mean())>.05 and yc-.17<P[b][:,1].mean()<yc]+[(cou,'c')];assert len(J)==3,(nom,len(J))
    e=np.concatenate([g[:,[0,1]],g[:,[1,2]],g[:,[2,0]]]);eo=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]]);to=np.concatenate([T[:,2],T[:,0],T[:,1]])
    for b,typ in J:
        S_=set(b);nx={x:b[(i+1)%len(b)] for i,x in enumerate(b)};k=[i for i in range(len(e)) if e[i,0] in S_ and nx.get(e[i,0])==e[i,1]];E=eo[k];tr=to[k];o=np.unique(E);pos={x:i for i,x in enumerate(o)};V0=m.v[o].astype(float);C=P[b].mean(0)
        du=np.zeros((len(o),2));nu=np.zeros(len(o))
        for (x,y),t in zip(E,tr):
            for z in(x,y):du[pos[z]]+=m.uv[t]-m.uv[z];nu[pos[z]]+=1
        du/=nu[:,None]
        # un quart de tour vers l'interieur du corps
        R=[]
        if typ=='e':
            U,_,W=np.linalg.svd(P[b]-C);a=W[2];a=a*np.sign(-a[0]*C[0]);r=np.linalg.norm(V0-C,axis=1).mean()
            for t in(18,38,60,82):t=np.radians(t);R.append(C+a*(np.sin(t)*r*.78)+(V0-C)*np.cos(t))
        else:
            sv=s.v[(np.abs(s.v[:,1]-(yc+.012))<.016)&(np.abs(s.v[:,0])<.12)];cs=(sv.min(0)+sv.max(0))/2;an=np.arctan2(sv[:,0]-cs[0],sv[:,2]-cs[2]);rs=np.hypot(sv[:,0]-cs[0],sv[:,2]-cs[2]);F=[]
            for v in V0:
                th=np.arctan2(v[0]-cs[0],v[2]-cs[2]);w=np.abs(np.angle(np.exp(1j*(an-th))));z=w<.35;rr=(rs[z].min() if z.any() else rs.min())*.90;F.append([cs[0]+np.sin(th)*rr,v[1]+.004,cs[2]+np.cos(th)*rr])
            F=np.array(F)
            for t in(.22,.48,.76,1.):R.append(V0+(F-V0)*t+np.array([0,.012*np.sin(t*np.pi*.8),0]))
        base=o
        for j,X in enumerate(R):
            n0=len(m.v);nv=np.arange(n0,n0+len(o));m.v=np.vstack([m.v,X.astype('f4')]);m.uv=np.vstack([m.uv,(m.uv[o]+du*(j+1)*.45).astype('f4')]);m.b=np.vstack([m.b,m.b[o]]);m.w=np.vstack([m.w,m.w[o]]);m.c=np.vstack([m.c,m.c[o]]);tr_=[]
            for x,y in E:
                x,y=pos[x],pos[y];tr_+=[[base[y],base[x],nv[x]],[base[y],nv[x],nv[y]]]
            tr_=np.array(tr_);m.i=np.vstack([m.i,tr_]);N=np.zeros((len(m.v),3));fn=np.cross(m.v[tr_[:,1]]-m.v[tr_[:,0]],m.v[tr_[:,2]]-m.v[tr_[:,0]])
            for i in range(3):np.add.at(N,tr_[:,i],fn)
            sg=1.0
            # sens des normales : celui du bord d'origine
            if j==0:sens=np.sign((N[o]*m.n[o]).sum()) or 1.0
            nn=N[nv]*sens;nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9;t=(j+1)/len(R);nn=nn*(.4+.6*t)+m.n[o]*(.6-.6*t);nn/=np.linalg.norm(nn,axis=1,keepdims=True)+1e-9;m.n=np.vstack([m.n,nn.astype('f4')])
            for f in m.f:f[0]=np.vstack([f[0],X.astype('f4') if absolu else X.astype('f4')*0]);f[1]=np.vstack([f[1],nn.astype('f4') if absolu else nn.astype('f4')*0])
            base=nv
    m.ecrit(f'{D}/cout/{nom}_tenue.bin');print(nom,len(m.v),'yeux',len(yeux),'absolu',absolu,'avances',np.unique(A,return_counts=True)[1])
