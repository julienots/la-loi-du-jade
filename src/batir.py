# Charpente, pierre, tuile, enduit : les briques de toutes les maisons de la vallee. Rien n'est droit au cordeau.
import numpy as np,math
from scipy import ndimage as nd
TAU=2*math.pi;v3=lambda *a:np.array(a,float)
def nrm(a):return a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-9)
class G:
    # P,N,U,M,C par sommet ; I triangles
    def __init__(s,q=0,g=1):s.L=[];s.n=0;s.I=[];s.K=[];s.q=q;s.r=np.random.default_rng(g);s.T=[np.eye(4)];s.col=[];s.g=g
    def pousse(s,x=0,y=0,z=0,ry=0,rx=0,rz=0,e=1):
        c,S=math.cos(ry),math.sin(ry);A=np.array([[c,0,S],[0,1,0],[-S,0,c]]);c,S=math.cos(rx),math.sin(rx);B=np.array([[1,0,0],[0,c,-S],[0,S,c]]);c,S=math.cos(rz),math.sin(rz);K=np.array([[c,-S,0],[S,c,0],[0,0,1]]);M=np.eye(4);M[:3,:3]=A@B@K*e;M[:3,3]=[x,y,z];s.T.append(s.T[-1]@M);return s
    def tire(s):s.T.pop()
    def met(s,P,N,U,m,c,I):
        P=np.asarray(P,float).reshape(-1,3);N=np.asarray(N,float).reshape(-1,3);U=np.asarray(U,float).reshape(-1,2);n=len(P);c=np.broadcast_to(np.asarray(c,float),(n,3));T=s.T[-1];s.L.append((P@T[:3,:3].T+T[:3,3],nrm(N@T[:3,:3].T),U,np.full(n,m),c));s.I.append(np.asarray(I,int).reshape(-1,3)+s.n);s.n+=n
    # grille reguliere de points (a x b) ; normales lissees
    def nappe(s,P,U,m,c,ferme=False,plat=False,inv=False):
        P=np.asarray(P,float);a,b=P.shape[:2];Q=P
        if ferme:Q=np.concatenate([P[:,-2:-1],P,P[:,1:2]],1);dv=(Q[:,2:]-Q[:,:-2])
        else:dv=np.gradient(P,axis=1)
        du=np.gradient(P,axis=0);N=np.cross(dv,du);i=np.arange(a*b).reshape(a,b);A,B,C,D=i[:-1,:-1].ravel(),i[1:,:-1].ravel(),i[1:,1:].ravel(),i[:-1,1:].ravel();I=np.concatenate([np.c_[A,C,B],np.c_[A,D,C]])
        if inv:I=I[:,[0,2,1]];N=-N
        if plat:
            T=P.reshape(-1,3)[I];n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]);UU=np.asarray(U,float).reshape(-1,2)[I].reshape(-1,2);cc=np.broadcast_to(np.asarray(c,float),(a,b,3)).reshape(-1,3)[I].reshape(-1,3);s.met(T.reshape(-1,3),np.repeat(n,3,0),UU,m,cc,np.arange(len(I)*3));return
        s.met(P.reshape(-1,3),N.reshape(-1,3),U,m,np.broadcast_to(np.asarray(c,float),(a,b,3)).reshape(-1,3),I)
    def var(s,c,k=.12):return np.asarray(c,float)*(1+s.r.uniform(-k,k))
    # piece de bois equarrie, aretes abattues, leger devers
    def poutre(s,a,b,l,h,c,m=6,haut=(0,1,0),bi=.12,tors=.006,bouts=True,k=.12):
        a=v3(*a);b=v3(*b);d=b-a;L=np.linalg.norm(d);
        if L<1e-6:return
        d/=L;x=np.cross(haut,d);x=nrm(x) if np.linalg.norm(x)>1e-4 else v3(1,0,0);y=np.cross(d,x);c=s.var(c,k);e=min(l,h)*bi
        if s.q==2 or bi==0:S=[(-l/2,-h/2),(l/2,-h/2),(l/2,h/2),(-l/2,h/2)]
        else:S=[(-l/2+e,-h/2),(l/2-e,-h/2),(l/2,-h/2+e),(l/2,h/2-e),(l/2-e,h/2),(-l/2+e,h/2),(-l/2,h/2-e),(-l/2,-h/2+e)]
        n=1 if s.q or L<2.4 or max(l,h)<.1 else 2;o=s.r.random()*7;pr=np.cumsum([0]+[math.hypot(S[(i+1)%len(S)][0]-S[i][0],S[(i+1)%len(S)][1]-S[i][1]) for i in range(len(S))]);J=s.r.normal(0,tors if s.q==0 else 0,(n+1,2));PP=[];NN=[];UU=[];II=[];q=0
        for i in range(len(S)):
            p,r=S[i],S[(i+1)%len(S)];nv=x*(r[1]-p[1])-y*(r[0]-p[0])
            for t in range(n+1):
                w=a+d*L*t/n+x*J[t,0]+y*J[t,1]
                for u,z in((p,0),(r,1)):PP.append(w+x*u[0]+y*u[1]);NN.append(nv);UU.append((pr[i+z]+o,L*t/n+o))
            for t in range(n):j=q+t*2;II+=[(j,j+1,j+3),(j,j+3,j+2)]
            q+=2*(n+1)
        if bouts:
            for t,sg in((0,-1),(n,1)):
                w=a+d*L*t/n+x*J[t,0]+y*J[t,1];z=len(PP)
                for u in S:PP.append(w+x*u[0]+y*u[1]);NN.append(d*sg);UU.append((u[0]+o,u[1]+o))
                for i in range(1,len(S)-1):II.append((z,z+i,z+i+1) if sg>0 else (z,z+i+1,z+i))
        s.met(PP,NN,UU,m,c,II)
    def rondin(s,a,b,r0,r1,c,m=6,n=10,seg=1,bouts=True,galbe=0,k=.12,flou=.0):
        a=v3(*a);b=v3(*b);d=b-a;L=np.linalg.norm(d);d/=L;x=nrm(np.cross(v3(0,1,0) if abs(d[1])<.9 else v3(1,0,0),d));y=np.cross(d,x);n=max(5,n>>s.q) if s.q else n;c=s.var(c,k);t=np.linspace(0,1,seg+1);an=np.linspace(0,TAU,n+1);r=(r0+(r1-r0)*t+galbe*np.sin(t*math.pi))[:,None]*(1+(s.r.normal(0,flou,(seg+1,1)) if flou else 0));o=s.r.random()*5
        P=a+d*(t*L)[:,None,None]+r[...,None]*(np.cos(an)[None,:,None]*x+np.sin(an)[None,:,None]*y);U=np.dstack([np.broadcast_to(an*max(r0,r1)+o,(seg+1,n+1)),np.broadcast_to((t*L)[:,None]+o,(seg+1,n+1))]);s.nappe(P,U,m,c,ferme=True)
        if bouts:
            for e,sg in((0,-1),(-1,1)):
                p=P[e,:-1];s.met(np.vstack([p.mean(0),p]),np.tile(d*sg,(n+1,1)),np.vstack([[0,0],np.c_[np.cos(an[:-1]),np.sin(an[:-1])]*r0])+o,m,c*.9,[(0,1+(i+(sg<0))%n,1+(i+(sg>0))%n) for i in range(n)])
    # pierre taillee a la main : cube gonfle et cabosse
    def pierre(s,x,y,z,a,b,c,ry=0,col=(.30,.29,.27),dos=True,m=10,cab=.10,k=.22,dessous=False,fin=0):
        if s.q==2:
            if a*b*c>.03:s.pousse(x,y,z,ry);s.poutre((-a/2,0,0),(a/2,0,0),c,b,col,m,bi=0,tors=0);s.tire()
            return
        n=(fin if fin and s.q==0 else 3 if s.q==0 else 2);t=np.linspace(-1,1,n);col=s.var(col,k)*(1+s.r.normal(0,.03,3));h=s.r.normal(0,cab,(3,3,3,3));o=s.r.random(2)*9;cR,sR=math.cos(ry),math.sin(ry);J,K=np.meshgrid(t,t)
        for q,(ax,sg) in enumerate(((2,1),(0,1),(0,-1),(1,1),(2,-1),(1,-1))):
            if q==4 and not dos or q==5 and not dessous:continue
            W=np.full((n,n),sg*1.);p=[None]*3;p[ax]=W;p[(ax+1)%3]=J*sg;p[(ax+2)%3]=K;p=np.dstack(p);l=np.abs(p);w=p*(1-.075*(l[...,[1,2,0]]**4+l[...,[2,0,1]]**4));i=np.round((p+1)).astype(int);w=w+(np.stack([nd.map_coordinates(h[...,k_],[p[...,0]+1,p[...,1]+1,p[...,2]+1],order=1) for k_ in(0,1,2)],-1) if n>3 else h[i[...,0],i[...,1],i[...,2]]*(1 if n==3 else .5));w=w*[a/2,b/2,c/2];P=np.dstack([x+w[...,0]*cR+w[...,2]*sR,y+w[...,1],z-w[...,0]*sR+w[...,2]*cR]);U=np.dstack([w[...,(ax+1)%3],w[...,(ax+2)%3]])+o;s.nappe(P,U,m,col)
    # mur de pierres en assises irregulieres, face tournee vers n (a gauche de a->b)
    def murpierre(s,a,b,y0,y1,ep=.3,h=.24,l=.42,col=(.30,.29,.27),m=10,dos=False):
        yf=y0;y0=max(y0,-.30)
        a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);d=(b-a)/L;n=np.array([d[1],-d[0]]);ry=math.atan2(d[1],-d[0])
        if s.q==2:
            P=[[ [*(a+n*ep/2),][0],y0,(a+n*ep/2)[1]],[(b+n*ep/2)[0],y0,(b+n*ep/2)[1]],[(b+n*ep/2)[0],y1,(b+n*ep/2)[1]],[(a+n*ep/2)[0],y1,(a+n*ep/2)[1]]];s.met(P,[[n[0],0,n[1]]]*4,[[0,y0],[L,y0],[L,y1],[0,y1]],5,np.array(col)*.9,[(0,1,2),(0,2,3)]);return
        ni=max(1,round((y1-y0)/h));y=y0
        for i in range(ni):
            H=(y1-y0)/ni;x=-s.r.random()*l*.5 if i%2 else 0
            while x<L-.02:
                w=l*s.r.uniform(.6,1.5)*(1.6 if s.q else 1);x0=max(0,x);x1=min(L,x+w);
                if L-x1<.14:x1=L
                if x1-x0>.05:
                    p=a+d*(x0+x1)/2+n*s.r.normal(0,.012);s.pierre(p[0],y+H/2,p[1],(x1-x0)*1.02,H*1.03,ep,ry,col,dos=dos,m=m)
                x=x1
            y+=H
        p=np.array([[a[0]+n[0]*ep*.28,a[1]+n[1]*ep*.28],[b[0]+n[0]*ep*.28,b[1]+n[1]*ep*.28]]);s.met([[p[0,0],yf,p[0,1]],[p[1,0],yf,p[1,1]],[p[1,0],y1,p[1,1]],[p[0,0],y1,p[0,1]]],[[n[0],0,n[1]]]*4,[[0,yf],[L,yf],[L,y1],[0,y1]],8,(.10,.09,.08),[(0,1,2),(0,2,3)])
    # enduit : bosses, creux, pied use qui laisse voir la terre
    def enduit(s,a,b,y0,y1,col=(.62,.56,.46),pas=.30,rel=.022,use=.35):
        if getattr(s,'deux',0)==1:
            a=np.array(a,float);b=np.array(b,float);n=np.array([b[1]-a[1],a[0]-b[0]])/np.linalg.norm(b-a);s.deux=2;s.enduit(b-n*.07,a-n*.07,y0,y1,col,pas,rel,use);s.deux=1
        a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);d=(b-a)/L;n=np.array([d[1],-d[0]]);nx=max(2,int(L/pas)+1) if s.q==0 else 2;ny=max(2,int((y1-y0)/pas)+1) if s.q==0 else 2;u,v=np.meshgrid(np.linspace(0,L,nx),np.linspace(y0,y1,ny),indexing='ij');f=nd.zoom(s.r.normal(0,1,(max(2,nx//3+2),max(2,ny//3+2))),(nx/max(2,nx//3+2),ny/max(2,ny//3+2)),order=1)[:nx,:ny] if s.q==0 else np.zeros((nx,ny))
        if f.shape!=(nx,ny):f=np.resize(f,(nx,ny))
        bd=np.minimum(np.minimum(u,L-u)/.2,np.minimum(v-y0,y1-v)/.2).clip(0,1);z=rel*f*bd;P=np.dstack([a[0]+d[0]*u+n[0]*z,v,a[1]+d[1]*u+n[1]*z]);w=np.clip(1-(v-y0)/max(.3,(y1-y0)*.35)+.35*f,0,1)*use;c=np.array(s.var(col,.06))*(1-w[...,None])+np.array([.27,.20,.14])*w[...,None];c=c*(1+.05*f[...,None]);s.nappe(P,np.dstack([u,v])+s.r.random(2)*8,8,c)
    def planches(s,o,u,v,n,L,H,l=.18,ep=.03,c=(.25,.18,.12),m=7,jeu=.006,rel=.004):
        # rangee de planches : o origine, u le long de la rangee, v le long des planches
        o=v3(*o);u=v3(*u);v=v3(*v);n=v3(*n)
        if s.q==2 or s.q==1 and L*H<1.2:P=[o,o+u*L,o+u*L+v*H,o+v*H];s.met(P,[n]*4,[[0,0],[L,0],[L,H],[0,H]],7,c,[(0,1,2),(0,2,3)] if np.dot(np.cross(u,v),n)>0 else [(0,2,1),(0,3,2)]);return
        if s.q==1:l*=2
        x=0
        while x<L-.01:
            w=min(L-x,l*s.r.uniform(.75,1.25));w=L-x if L-x-w<.05 else w;p=o+u*(x+w/2)+n*(ep/2+s.r.normal(0,rel));s.poutre(p,p+v*H,w-jeu,ep,c,m,haut=n,bi=.10 if s.q==0 else 0,tors=.002);x+=w
    # treillis de fenetre et papier derriere
    def treillis(s,a,b,y0,y1,c=(.20,.10,.06),pas=.16,ep=.05,papier=(.80,.70,.50),cadre=.07,motif=0,deux=False):
        a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);d=(b-a)/L;n=np.array([d[1],-d[0]]);f=lambda u,y,z=0:(a[0]+d[0]*u+n[0]*z,y,a[1]+d[1]*u+n[1]*z)
        P=[f(0,y0,-.012),f(L,y0,-.012),f(L,y1,-.012),f(0,y1,-.012)];s.met(P,[[n[0],0,n[1]]]*4,[[0,y0],[L,y0],[L,y1],[0,y1]],16,papier,[(0,1,2),(0,2,3)])
        if deux or getattr(s,'deux',0):s.met(P,[[-n[0],0,-n[1]]]*4,[[0,y0],[L,y0],[L,y1],[0,y1]],16,papier,[(0,2,1),(0,3,2)])
        H=(0,1,0);N=(n[0],0,n[1])
        for y in(y0+cadre/2,y1-cadre/2):s.poutre(f(0,y),f(L,y),cadre,ep,c,haut=N)
        for u in(cadre/2,L-cadre/2):s.poutre(f(u,y0+cadre),f(u,y1-cadre),cadre,ep,c,haut=N)
        if s.q==2:return
        e=.018 if s.q==0 else .03;pas=pas if s.q==0 else pas*1.6;A,B,C,D=cadre,L-cadre,y0+cadre,y1-cadre;nu=max(2,round((B-A)/pas));nv=max(2,round((D-C)/pas));gu=np.linspace(A,B,nu+1);gv=np.linspace(C,D,nv+1);k=lambda p,q:s.poutre(p,q,e,.022,c,haut=N,bi=0,tors=0,bouts=False,k=.05)
        if motif==0:
            for u in gu[1:-1]:k(f(u,C),f(u,D))
            for y in gv[1:-1]:k(f(A,y,.004),f(B,y,.004))
        elif motif==1: # brique decalee
            for y in gv[1:-1]:k(f(A,y),f(B,y))
            for j in range(nv):
                for i in range(1,nu):
                    if (i+j)%2:k(f(gu[i],gv[j],.004),f(gu[i],gv[j+1],.004))
        else: # cadres emboites
            for t in(.16,.32):
                U0,U1,V0,V1=A+(B-A)*t,B-(B-A)*t,C+(D-C)*t,D-(D-C)*t
                for p,q in((f(U0,V0),f(U1,V0)),(f(U0,V1),f(U1,V1)),(f(U0,V0),f(U0,V1)),(f(U1,V0),f(U1,V1))):k(p,q)
            for t in(.25,.5,.75):k(f(A,C+(D-C)*t,.004),f(A+(B-A)*.32,C+(D-C)*t,.004));k(f(B,C+(D-C)*t,.004),f(B-(B-A)*.32,C+(D-C)*t,.004));k(f(A+(B-A)*t,C,.004),f(A+(B-A)*t,C+(D-C)*.32,.004));k(f(A+(B-A)*t,D,.004),f(A+(B-A)*t,D-(D-C)*.32,.004))
    # ---------- toits. Egout de a vers b (au sol : x,z), montee vers l'interieur (a gauche), profondeur T, hauteur H, y a l'egout
    def pan(s,a,b,y,T,H,ar=0,lev=.35,pts=6,creux=.42):
        a=np.array(a,float);b=np.array(b,float);L=np.linalg.norm(b-a);d=(b-a)/L;n=np.array([-d[1],d[0]])*-1
        def f(u,t,dy=0):
            u,t=np.broadcast_arrays(np.asarray(u,float),np.asarray(t,float));q=t/T;w=np.abs(2*u/L-1)**pts;yy=y+H*((1-creux)*q+creux*q*q)+lev*w*(1-q)**2+dy;return np.stack([a[0]+d[0]*u+n[0]*t,yy,a[1]+d[1]*u+n[1]*t],-1)
        lim=(lambda u:np.minimum(T,np.minimum(u,L-u)/ar)) if ar else (lambda u:np.full(np.shape(u),T,float));return f,L,lim,d,n
    def tuiles(s,a,b,y,T,H,ar=0,lev=.35,c=(.115,.120,.125),ch=(.24,.13,.08),e=.29,lg=.40,sous=True,creux=.42,mousse=.35):
        c=np.array(c,float)
        f,L,lim,d,n=s.pan(a,b,y,T,H,ar,lev,creux=creux);d3=v3(d[0],0,d[1]);n3=v3(n[0],0,n[1])
        if s.q==2:
            U=L*(.5-.5*np.cos(np.linspace(0,math.pi,8)));V=np.linspace(0,1,4);u,v=np.meshgrid(U,V,indexing='ij');t=v*lim(u);s.nappe(f(u,t,.08),np.dstack([u,t*1.15]),9,c,inv=True);return
        k=max(1,int(round(L/e)));e=L/k;nl=int(round(T*math.hypot(1,H/T)/lg));R=[];nc=5 if s.q==0 else 4;an=np.linspace(0,math.pi,nc)
        for i in range(k+1):
            u0=i*e;tm=float(lim(np.array(min(max(u0,.02),L-.02))))
            if tm<.15:continue
            m=max(1,int(round(nl*tm/T))) if s.q==0 else 3;tt=np.linspace(0,tm,m+1);r=.066;teint=c*(1+s.r.normal(0,.10,(m,1)));mo=np.clip(s.r.normal(-.1,.5,(m,1)),0,1)*mousse;teint=teint*(1-mo)+np.array([.10,.115,.055])*mo
            # couvre-joint, un tuileau par rang, releve au bas
            for j in range(m):
                t0,t1=tt[j],tt[j+1]+(0.03 if s.q==0 else 0);dy0,dy1=(.105,.075) if s.q==0 else(.09,.09);x=np.cos(an)*r*(1+.06*(s.q==0));h=np.sin(an)*r;A=f(np.full(nc,u0),np.full(nc,t0))+d3*x[:,None]+v3(0,1,0)*(h+dy0)[:,None];B=f(np.full(nc,u0),np.full(nc,t1))+d3*x[:,None]*.9+v3(0,1,0)*(h*.92+dy1)[:,None];s.nappe(np.stack([A,B]),np.stack([np.c_[an*.1,np.full(nc,t0)],np.c_[an*.1,np.full(nc,t1)]])+j*.37,10,teint[j],inv=True)
                if s.q==0:s.met(np.vstack([A.mean(0),A]),np.tile(-n3,(nc+1,1)),np.zeros((nc+1,2)),10,teint[j]*.8,[(0,q+1,q+2) if 1 else 0 for q in range(nc-1)])
            if s.q==0: # disque d'egout
                p=f(u0,0.)+v3(0,.115,0)-n3*.012;q=np.linspace(0,TAU,9)[:-1];s.met(np.vstack([p,p+np.cos(q)[:,None]*d3*.075+np.sin(q)[:,None]*v3(0,.075,0)]),np.tile(-n3,(9,1)),np.zeros((9,2)),10,c*.9,[(0,1+(z)%8,1+(z+1)%8) for z in range(8)])
            # gouttiere entre deux couvre-joints
            if i<k:
                w0=u0+.02;w1=u0+e-.02;tm2=min(float(lim(np.array(max(w0,.02)))),float(lim(np.array(min(w1,L-.02)))));tm2=max(tm2,min(tm,.3));m2=max(1,int(round(nl*tm2/T))) if s.q==0 else 3;tt=np.linspace(0,tm2,m2+1)
                for j in range(m2):
                    t0,t1=tt[j]-(.05 if j==0 else 0),tt[j+1]+.02;dy0,dy1=(.055,.022) if s.q==0 else(.03,.03);us=np.array([w0,(w0+w1)/2,w1]);cr=np.array([.03,0,.03]);A=f(us,np.full(3,t0))+v3(0,1,0)*(cr+dy0)[:,None];B=f(us,np.full(3,t1))+v3(0,1,0)*(cr+dy1)[:,None];s.nappe(np.stack([A,B]),np.stack([np.c_[us,np.full(3,t0)],np.c_[us,np.full(3,t1)]]),10,c*(.82+s.r.normal(0,.07)))
        if sous:
            U=L*(.5-.5*np.cos(np.linspace(0,math.pi,13 if s.q==0 else 9)));V=np.linspace(0,1,5 if s.q==0 else 4);u,v=np.meshgrid(U,V,indexing='ij');t=v*lim(u);s.nappe(f(u,t,-.03),np.dstack([t,u]),7,np.array(ch)*.8,inv=False)
            # chevrons ronds et planche d'egout
            nb=int(L/(.42 if s.q==0 else .9));pv=min(T,1.7)
            for i in range(nb+1):
                u0=min(L-.06,max(.06,i*L/nb));tm=min(pv,float(lim(np.array(u0))))
                if tm>.3:s.rondin(f(u0,-.07,-.075),f(u0,tm,-.075),.042,.045,ch,n=7 if s.q==0 else 5)
            U=L*(.5-.5*np.cos(np.linspace(0,math.pi,11 if s.q==0 else 6)))
            for i in range(len(U)-1):s.poutre(f(U[i],.02,.02),f(U[i+1],.02,.02),.035,.10,ch,bouts=False)
    def faite(s,P,c=(.10,.105,.11),h=.26,l=.20,corne=.5):
        # faitage maconne, aux bouts qui se redressent
        P=np.asarray(P,float);n=len(P);d=np.gradient(P,axis=0);d=nrm(d);S=np.array([(-.5,-.2),(-.5,.45),(-.62,.5),(-.62,.62),(-.3,.95),(0,1.05),(.3,.95),(.62,.62),(.62,.5),(.5,.45),(.5,-.2)])
        if s.q:S=S[[0,1,4,6,9,10]]
        x=nrm(np.cross(v3(0,1,0),d));Q=P[:,None]+x[:,None]*S[None,:,:1]*l+v3(0,1,0)*S[None,:,1:]*h;L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(P,axis=0),axis=1))];U=np.dstack([np.broadcast_to(np.arange(len(S))*.07,(n,len(S))),np.broadcast_to(L[:,None],(n,len(S)))]);s.nappe(Q,U,10,c,inv=True)
        for e,sg in((0,-1),(-1,1)):
            p=Q[e];s.met(np.vstack([p.mean(0),p]),np.tile(d[e]*sg,(len(p)+1,1)),np.zeros((len(p)+1,2)),10,np.array(c)*.8,[(0,i+1,i+2) if sg<0 else (0,i+2,i+1) for i in range(len(p)-1)])
            if s.q==0 and corne: # ornement en volute
                t=np.linspace(0,1,8);o=P[e]+v3(0,h*.7,0);w=[o+d[e]*sg*(.05+.34*k*corne*(1-.55*k))+v3(0,.62*corne*k**1.4,0) for k in t]
                for i in range(7):s.rondin(w[i],w[i+1],.075*(1-t[i]*.72),.075*(1-t[i+1]*.72),c,m=10,n=7,bouts=i==6)
    def arete(s,f,L,T,sg,c):
        # aretier du coin (croupe)
        t=np.linspace(0,1,7)*T;u=t if sg>0 else L-t;P=f(u,t,.10);P[0]+=v3(0,.05,0);s.faite(P,c,h=.17,l=.15,corne=.42)
    def chaume(s,a,b,y,T,H,ep=.36,c=(.36,.27,.15),lev=.0):
        f,L,lim,d,n=s.pan(a,b,y,T,H,0,lev,creux=.18);n3=v3(n[0],0,n[1]);nu=max(3,int(L/.32)) if s.q==0 else 8 if s.q==1 else 3;nv=max(3,int(T/.30)) if s.q==0 else 5 if s.q==1 else 3;U=np.linspace(0,L,nu);V=np.linspace(0,T,nv);u,t=np.meshgrid(U,V,indexing='ij');z=nd.gaussian_filter(s.r.normal(0,1,(nu,nv)),1.1)*.10*(s.q<2);bo=np.minimum(u,L-u);bo=np.clip(bo/.35,0,1);dy=ep*np.sqrt(np.clip(1-(1-np.clip(t/.32,0,1))**2,0,1))*(.55+.45*np.sqrt(np.clip(1-(1-bo)**2,0,1)))+z
        P=f(u,t)+np.stack([np.zeros_like(dy),dy,np.zeros_like(dy)],-1);cc=np.array(c)*(1+nd.gaussian_filter(s.r.normal(0,1,(nu,nv)),1)[...,None]*.5);mo=np.clip(nd.gaussian_filter(s.r.normal(0,1,(nu,nv)),1.6)*3-.3,0,1)[...,None]*.55;cc=cc*(1-mo)+np.array([.13,.15,.06])*mo;s.nappe(P,np.dstack([u,t*1.2]),11,cc,inv=True);s.nappe(f(u,t,-.01),np.dstack([u,t]),11,np.array(c)*.45,inv=False)
        for k in(0,-1):e=np.stack([P[k],f(u[k],t[k],-.01)]);s.nappe(e,np.dstack([np.stack([t[k],t[k]]),np.stack([dy[k],0*dy[k]])]),11,np.array(c)*.8,inv=k==-1)
        e=np.stack([P[:,0]+v3(0,.10,0)*0,f(u[:,0],t[:,0],-.01)]);
        if s.q==0: # brins qui depassent
            for w in range(int(L*46)):
                u0=s.r.uniform(0,L);t0=s.r.uniform(-.01,.10);p=f(u0,t0,s.r.uniform(0,.20)*min(1,t0/.05+.3));q=p-n3*s.r.uniform(.05,.17)+v3(s.r.normal(0,.03),-s.r.uniform(.03,.13),s.r.normal(0,.03));g=v3(d[0],0,d[1])*.010;s.met([p-g,p+g,q],[nrm(-n3+v3(0,.6,0))]*3,[[0,0],[.02,0],[0,.15]],11,s.var(c,.4),[(0,1,2)]);s.met([p-g,p+g,q],[nrm(-n3+v3(0,.6,0))]*3,[[0,0],[.02,0],[0,.15]],11,s.var(c,.4)*.7,[(0,2,1)])
        return f
    def lanterne(s,x,y,z,r=.17,h=.34,c=(.75,.10,.05),fil=.25):
        s.rondin((x,y+h/2,z),(x,y+h/2+fil,z),.006,.006,(.05,.04,.03),n=5,bouts=False);n=12 if s.q==0 else 7;t=np.linspace(0,1,7 if s.q==0 else 4);an=np.linspace(0,TAU,n+1);R=r*(.52+.48*np.sin(t*math.pi)**.6);w=1+(.05*(np.arange(n+1)%2) if s.q==0 else 0);P=np.stack([x+np.cos(an)*R[:,None]*w,np.broadcast_to((y-h/2+h*t)[:,None],(len(t),n+1)),z+np.sin(an)*R[:,None]*w],-1);s.nappe(P,np.dstack([np.broadcast_to(an,(len(t),n+1)),np.broadcast_to(t[:,None],(len(t),n+1))]),18,c,ferme=True,inv=True)
        for yy in(y-h/2,y+h/2):s.rondin((x,yy-.02,z),(x,yy+.02,z),r*.55,r*.55,(.06,.045,.035),n=10,m=17)
    def jarre(s,x,y,z,h=.6,r=.24,c=(.18,.10,.06)):
        t=np.array([0,.06,.25,.5,.72,.86,.92,1,1.0,.9]);R=np.array([.55,.60,.86,1,.86,.58,.52,.60,.50,.44])*r;n=16 if s.q==0 else 8;an=np.linspace(0,TAU,n+1);P=np.stack([x+np.cos(an)*R[:,None],np.broadcast_to((y+h*t)[:,None],(10,n+1)),z+np.sin(an)*R[:,None]],-1);s.nappe(P,np.dstack([np.broadcast_to(an*.2,(10,n+1)),np.broadcast_to(t[:,None]*h,(10,n+1))]),17,s.var(c,.3),ferme=True,inv=True)
        s.met(np.vstack([[x,y+h*.9,z],P[-1,:-1]]),np.tile([0,1,0],(n+1,1)),np.zeros((n+1,2)),17,(.01,.01,.01),[(0,1+(i+1)%n,1+i) for i in range(n)])
    def buches(s,x,y,z,L=1.6,H=.9,l=.45,ry=0):
        s.pousse(x,y,z,ry);r=.06
        if s.q==2:s.poutre((-L/2,H/2,0),(L/2,H/2,0),l,H,(.22,.15,.09),bi=0)
        else:
            j=0;yy=r
            while yy<H:
                xx=-L/2+(r if j%2 else 0)
                while xx<L/2:
                    q=r*s.r.uniform(.7,1.05);s.rondin((xx,yy,-l/2+s.r.normal(0,.02)),(xx,yy,l/2+s.r.normal(0,.02)),q,q,(.24,.17,.11),m=13,n=7 if s.q==0 else 5,k=.3);xx+=r*1.95
                yy+=r*1.72;j+=1
        s.tire()
    def arrays(s):
        P,N,U,M,C=[np.concatenate([l[i] for l in s.L]) for i in range(5)];I=np.concatenate(s.I);return P,N,U,M,C,I
