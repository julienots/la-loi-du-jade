"""Habits de village tailles sur le corps : tunique croisee, manches amples, ceinture nouee, pantalon resserre ou jupe longue"""
import numpy as np
from PIL import Image,ImageFilter
TAU=2*np.pi
def habit(Pv,WB,H,IB,poids_de,o):
    arm=[i for b,i in IB.items() if b.split('.')[0].startswith(('upperarm','lowerarm','wrist','finger','metacarpal'))];jam=[i for b,i in IB.items() if b.startswith(('lowerleg','foot','toe')) or b.startswith('upperleg02')]
    wa=WB[:,arm].sum(1);wj=WB[:,jam].sum(1);h=lambda b:H[IB[b]];zc=h('neck01')[2];hip=(h('upperleg01.L')[2]+h('upperleg01.R')[2])/2;rng=np.random.default_rng(len(Pv)%97+int(o['seed']))
    nu=36;th=np.linspace(0,TAU,nu,endpoint=False);D=np.stack([np.sin(th),-np.cos(th)],-1) # th=0 : devant (-y), th=pi/2 : gauche (+x)
    tr=Pv[(wa<.45)&(wj<.5)&(Pv[:,2]<zc+.05)&(Pv[:,2]>hip-.06)];tz=tr[:,2]
    def section(z):
        d=.018
        while True:
            q=tr[np.abs(tz-z)<d]
            if len(q)>24:break
            d*=1.4
        c=np.array([0,(q[:,1].min()+q[:,1].max())/2]);p=q[:,:2]-c;a=np.arctan2(p[:,0],-p[:,1]);r=np.hypot(*p.T);k=np.cos(a[:,None]-th[None]);R=np.where(k>.72,r[:,None]*k,0).max(0);R=np.maximum(R,.02);F=np.fft.rfft(R);F[7:]=0;return c,np.fft.irfft(F,nu)
    zt=zc+.004;zw=hip+o.get('taille',.13);zb=hip-o['long'];nz=11;Z1=np.linspace(zt,zw,nz);Z2=np.linspace(zw,zb,o.get('n',12))[1:];C=[];R=[]
    S0=[section(z) for z in Z1];rb=None
    for i,(z,(c,r)) in enumerate(zip(Z1,S0)):t=i/(nz-1);C.append(c);R.append(r+.007+.013*np.sin(np.pi*min(1,t*1.15))+(.004 if t>.9 else 0))
    ch,rh=section(hip+.02);cw,rw=S0[-1];ph=rng.uniform(0,TAU,3);L=o['long']+hip*0+(zw-hip)
    for z in Z2:
        d=zw-z;t=d/L;m=min(1,d/max(.05,zw-hip-.02));m=m*m*(3-2*m);c=cw*(1-m)+ch*m;r=(rw+.012)*(1-m)+(rh+.030)*m;r=r+o['evase']*max(0,d-.06)
        pl=(np.sin(th*7+ph[0]+2*t)*.55+np.sin(th*11+ph[1])*.3+np.sin(th*4+ph[2])*.35)*o['plis']*t**1.2;f=1-.10*t*(np.abs(np.sin(th))<.35);C.append(c);R.append(r*f+pl)
    Z=np.r_[Z1,Z2];C=np.array(C);R=np.array(R)
    # creux de tissu au buste
    for i in range(1,nz):t=i/(nz-1);R[i]+=.0045*np.sin(th*5+ph[0]+t*7)*np.sin(np.pi*t)+.006*np.sin(th*9+ph[1])*t**3
    # epaulement : du cou jusqu'a l'arrondi des epaules
    zn=zt+.34*(h('head')[2]-zc);dip=.52*(h('head')[2]-zc)*np.clip(np.cos(th),0,1)**1.6;hz=h('head')[2];wn=WB[:,[i for b,i in IB.items() if b.startswith(('neck','head'))]].sum(1);cn=np.array([0,(h('neck01')[1]+h('head')[1])/2]);Rn=np.full(nu,1.)
    for z in np.linspace(zn,hz+.012,7):
        q=Pv[(np.abs(Pv[:,2]-z)<.011)&(wn>.45)];p=q[:,:2]-cn;a=np.arctan2(p[:,0],-p[:,1]);r=np.hypot(*p.T);k=np.cos(a[:,None]-th[None]);Rn=np.minimum(Rn,np.where(k>.85,r[:,None]*k,0).max(0))
    F=np.fft.rfft(np.maximum(Rn,.02));F[4:]=0;Rn=np.fft.irfft(F,nu)+.013;cd,Rd=section(zn-dip.max());wd=np.clip(np.cos(th),0,1)**1.2;av=(-(cd[1]-Rd[0]))-(-(cn[1]-Rn[0]));Rn=Rn+wd*max(-.004,av+.006)
    s_=np.array([0,.12,.3,.52,.76]);Zy=zn-(zn-zt)*s_**1.35;Z=np.r_[Zy,Z];C=np.r_[[cn*(1-s)+C[0]*s for s in s_],C];R=np.r_[[Rn*(1-s)+R[0]*s for s in s_],R]
    P=np.concatenate([np.stack([C[i,0]+D[:,0]*R[i],C[i,1]+D[:,1]*R[i],np.full(nu,Z[i])-(dip*(1-s_[i]) if i<5 else 0)],-1) for i in range(len(Z))])
    ourlet=np.stack([C[-1,0]+D[:,0]*(R[-1]-.012),C[-1,1]+D[:,1]*(R[-1]-.012),np.full(nu,Z[-1]+.03)],-1);P=np.r_[P,ourlet];n=len(Z)+1
    def tresse(n,nu,o0=0):
        i,j=np.meshgrid(np.arange(n-1),np.arange(nu),indexing='ij');a=o0+i*nu+j;b=o0+i*nu+(j+1)%nu;c=b+nu;d=a+nu;return np.r_[np.c_[a.ravel(),c.ravel(),b.ravel()],np.c_[a.ravel(),d.ravel(),c.ravel()]],np.r_[np.stack([np.c_[j.ravel(),i.ravel()],np.c_[j.ravel()+1,i.ravel()+1],np.c_[j.ravel()+1,i.ravel()]],1),np.stack([np.c_[j.ravel(),i.ravel()],np.c_[j.ravel(),i.ravel()+1],np.c_[j.ravel()+1,i.ravel()+1]],1)].astype(float)
    T,g=tresse(n,nu);v=np.r_[(zn-Z)/(zn-zb),.97];U=np.stack([g[...,0]/nu,1-.5*v[g[...,1].astype(int)]],-1)
    src=np.nonzero((wa<.6)&(Pv[:,2]>hip-.1)&(Pv[:,2]<zc+.1))[0];W=poids_de(P,Pv[src],WB[src],3)
    # la jupe suit les cuisses, puis les genoux
    ku,kl,g0=[[IB[f'{b}.{s}'] for s in'LR'] for b in('upperleg01','lowerleg01','upperleg02')];kn=h('lowerleg01.L')[2];pel=np.zeros(W.shape[1]);pe=W[(np.abs(P[:,2]-(hip+.10))<.03)].mean(0);pe/=pe.sum()
    for i in range(len(P)):
        z=P[i,2]
        if z<zw-.02:
            t=np.clip((zw-.02-z)/max(.10,zw-hip+.02),0,1);s=np.clip(.5+P[i,0]/.13,0,1);s=s*s*(3-2*s);a=.93*t*(1-.30*(np.abs(s-.5)<.15));k=np.clip((kn+.10-z)/.25,0,1)*.62;w=pe*(1-a)
            for q,sh in((0,s),(1,1-s)):w[g0[q]]+=a*sh*(1-k);w[kl[q]]+=a*sh*k
            m=np.clip((zw-.02-z)/.05,0,1);W[i]=W[i]*(1-m)+w*m
    X=[(P,T,U,W,None)]
    def surf(t,z,nrm=1):
        i=np.interp(-z,-Z,np.arange(len(Z)));a=int(min(i,len(Z)-2));f=i-a;r=lambda k:np.interp(t%TAU,np.r_[th,TAU],np.r_[R[k],R[k][0]]);rr=r(a)*(1-f)+r(a+1)*f;c=C[a]*(1-f)+C[a+1]*f;
        if nrm:p=np.array([c[0]+np.sin(t)*rr,c[1]-np.cos(t)*rr,z]);u_=surf(t+.06,z,0)[0]-surf(t-.06,z,0)[0];w_=surf(t,z+.012,0)[0]-surf(t,z-.012,0)[0];m_=np.cross(u_,w_);m_/=np.linalg.norm(m_)+1e-9;m_=m_ if m_@np.array([np.sin(t),-np.cos(t),0])>0 else -m_;m_=m_*.8+np.array([np.sin(t),-np.cos(t),.1])*.2;return p,m_/np.linalg.norm(m_)
        return np.array([c[0]+np.sin(t)*rr,c[1]-np.cos(t)*rr,z]),None
    def ruban(Q,N,l,e,v0,v1,bord=None):
        # bande epaisse le long de Q ; N : vers l'exterieur
        Q=np.array(Q);N=np.array(N);N/=np.linalg.norm(N,axis=1,keepdims=True);d=np.gradient(Q,axis=0);d/=np.linalg.norm(d,axis=1,keepdims=True);b=np.cross(d,N);b/=np.linalg.norm(b,axis=1,keepdims=True);l=np.broadcast_to(l,len(Q))[:,None];q=np.stack([Q-b*l/2-N*.004,Q-b*l/2+N*e,Q+N*e*1.25,Q+b*l/2+N*e,Q+b*l/2-N*.004],1);m=len(Q);i,j=np.meshgrid(np.arange(m-1),np.arange(4),indexing='ij');a=(i*5+j).ravel();T=np.r_[np.c_[a,a+5,a+6],np.c_[a,a+6,a+1]];u=np.stack([np.repeat(np.linspace(0,1,m),5),np.tile(v0+(v1-v0)*np.array([0,.1,.5,.9,1]),m)],-1);V=q.reshape(-1,3)
        n=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]);k=(n*N[T[:,0]//5]).sum(1).sum()<0
        if k:T=T[:,::-1]
        X.append((V,T,u[T],poids_de(V,P[:n_*nu],W[:n_*nu],3),None))
    n_=len(Z)
    # col : une bande passe devant l'autre, puis file vers la hanche
    for k,(s,fin) in enumerate(((-1,.55),(1,1.))):
        tt=np.linspace(0,1,17);tt=tt[tt<=fin+.02];Q=[];N=[]
        for t in tt:a=s*(1.55*(1-t)**1.5)-s*.95*t**1.4;z=zn+.012*(1-t)-(zn-zw-.02)*t**1.15;p,nn=surf(a,min(z,zn));p[2]=z;Q.append(p+nn*(.003+.004*k));N.append(nn)
        ruban(Q,N,o.get('col',.034),.005,.02,.10)
    a=np.linspace(-1.5,-TAU+1.5,15);Q=[];N=[]
    for t in a:p,nn=surf(t,zn);p[2]+=.012+.004*np.cos(t-np.pi);Q.append(p+nn*.001);N.append(nn)
    ruban(Q,N,o.get('col',.034),.005,.02,.10)
    # ceinture et noeud
    lc=o.get('cein',.062);Q=[];N=[]
    for t in np.linspace(0,TAU,29):p,nn=surf(t,zw);nn[2]=0;Q.append(p+nn*.007);N.append(nn)
    ruban(Q,N,lc,.006,.13,.22);an=o.get('noeud',.75);p,nn=surf(an,zw);nn[2]=0;e=np.array([np.cos(an),np.sin(an),0]);p=p+nn*.018
    ruban([p+e*x+nn*(.010*np.cos(x*60)) for x in np.linspace(-.026,.026,5)],[nn]*5,lc*.95,.010,.13,.22)
    for k,(dx,Lt) in enumerate(((-.016,o.get('pan',.24)),(.020,o.get('pan',.24)*.8))):
        Q=[];N=[]
        for t in np.linspace(0,1,8):z=zw-.01-Lt*t;q,n2=surf(an+(dx*.9+.05*(k*2-1)*t)/.14,max(z,zb));q[2]=z;Q.append(q+n2*(.013+.006*np.sin(t*3)));N.append(n2)
        ruban(Q,N,np.linspace(.030,.040,8),.003,.13,.22)
    # tubes : manches et jambes
    def tube(pts,mask,aise,nv,v0,v1,u0,u1,creux,plis,ventre):
        A=np.array(pts);l=np.r_[0,np.cumsum(np.linalg.norm(np.diff(A,axis=0),axis=1))];s=l/l[-1];t=np.linspace(0,1,nv);c=np.stack([np.interp(t,s,A[:,k]) for k in range(3)],-1);c[1:-1]=(c[:-2]+2*c[1:-1]+c[2:])/4;B=Pv[mask];src=np.nonzero(mask)[0];m=18;an=np.linspace(0,TAU,m,endpoint=False);d=np.gradient(c,axis=0);d/=np.linalg.norm(d,axis=1,keepdims=True);V=[];Sk=[];ph=rng.uniform(0,TAU,2)
        for i in range(nv):
            x=np.cross(d[i],[0,1,0]);x/=np.linalg.norm(x);y=np.cross(d[i],x);q=B-c[i];ax=q@d[i];q=q[np.abs(ax)<.028];a=np.arctan2(q@y,q@x);r=np.hypot(q@x,q@y);ok=r<.16;a,r=a[ok],r[ok]
            if len(r)<5:rr=np.full(m,.05)
            else:k=np.cos(a[:,None]-an[None]);rr=np.where(k>.5,r[:,None]*k,0).max(0);F=np.fft.rfft(np.maximum(rr,.012));F[4:]=0;rr=np.fft.irfft(F,m)
            e=np.interp(t[i],creux[0],creux[1])+aise;f=plis*np.sin(t[i]*np.pi)*np.sin(t[i]*31+an*2+ph[0])*.6+plis*np.sin(an*5+ph[1]+t[i]*4)*(.3+t[i]);dr=x[None]*np.cos(an)[:,None]+y[None]*np.sin(an)[:,None];Sk.append(c[i]+dr*rr[:,None]);o_=c[i]+dr*(rr+e+f)[:,None];o_[:,2]-=np.interp(t[i],ventre[0],ventre[1])*np.clip(-dr[:,2],0,1);V.append(o_)
        V.append(c[-1]-d[-1]*.03+(V[-1]-c[-1])*.86);Sk.append(Sk[-1]);V=np.concatenate(V);Sk=np.concatenate(Sk);T,g=tresse(nv+1,m);w=np.r_[t,.96];U=np.stack([u0+(u1-u0)*g[...,0]/m,v1+(v0-v1)*w[g[...,1].astype(int)]],-1);U[...,1]=v1-(v1-v0)*w[g[...,1].astype(int)]
        q=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]);cc=np.repeat(np.r_[c,c[-1:]],m,0)
        if ((V[T[:,0]]-cc[T[:,0]])*q).sum()<0:T=T[:,::-1];U=U[:,::-1]
        X.append((V,T,U,poids_de(Sk,B,WB[src],3),None))
    for s in'LR':
        sg=1 if s=='L' else -1;a=h('upperarm01.'+s);e=h('lowerarm01.'+s);w=h('wrist.'+s);a0=a+(h('clavicle.'+s)-a)*.18;mk=(np.sign(Pv[:,0])==sg)&(wa>.35);fin=o.get('manche',.93);b=e+(w-e)*fin;La=o['ample']
        tube([a0,a+(e-a)*.3,e,b],mk,.007,15,.27,.48,0 if s=='L' else .25,.245 if s=='L' else .495,([0,.2,.55,.85,1],[.004,.010,.012+La*.35,.012+La*.85,.010+La]),.0045,([0,.5,1],[0,La*.5,La*1.5]))
        if o.get('jambes',1):
            u,k,f=h('upperleg01.'+s),h('lowerleg01.'+s),h('foot.'+s);wl=WB[:,[i for q,i in IB.items() if q.endswith('.'+s) and q.startswith(('upperleg','lowerleg','foot'))]].sum(1);b=k+(f-k)*.93;u0=u*np.array([.9,1,1])+[0,0,.02];t0=np.clip((o['long']+.02)/(u[2]-b[2]),.1,.62);dep=u0 if o['long']<.4 else u+(k-u)*.72;t0=t0 if o['long']<.4 else .02;tube([dep,(dep+k)/2,k,b],wl>.35,.003,17,.27,.48,.5 if s=='L' else .75,.745 if s=='L' else .995,([0,t0,t0+.18,.9,1],[.000,.003,.014+o.get('bouf',.0),.019+o.get('bouf',.0),.003]),.0055,([0,1],[0,0]))
    # peau a cacher sous le tissu
    cache=((wa<.5)&(Pv[:,2]<zt-.02)&(Pv[:,2]>hip-.12))|((wa>=.5)&(np.minimum(*[np.linalg.norm(Pv-h('wrist.'+s),axis=1) for s in'LR'])>.09)&(Pv[:,2]>hip-.2)&(np.abs(Pv[:,0])>.05))
    rr=np.hypot(Pv[:,0]-cn[0],Pv[:,1]-cn[1]);an=np.arctan2(Pv[:,0]-cn[0],-(Pv[:,1]-cn[1]))%TAU;cache|=(Pv[:,2]<zn-.004)&(Pv[:,2]>zt-.05)&(wa<.6)&(rr>np.interp(an,np.r_[th,TAU],np.r_[Rn,Rn[0]])-.004)
    zf=h('foot.L')[2];cache|=(wa<.5)&(Pv[:,2]<=hip-.10)&(Pv[:,2]>(zf+.075))
    return X,cache
def etoffe(haut,bas,col,motif,seed=0,T=704):
    """texture : tunique en haut (v .5-1), manches et jambes (.25-.5), col et ceinture (0-.25)"""
    r=np.random.default_rng(seed);y,x=np.mgrid[0:T,0:T]/T;v=1-y
    def bruit(n,s=1):return np.asarray(Image.fromarray((r.random((n,int(n*s)))*255).astype('u1')).resize((T,T),Image.BICUBIC)).astype(float)/255-.5
    tis=(np.sin(x*T*np.pi*.92)*.5+np.sin(y*T*np.pi*.92)*.5)*.045+(r.random((T,T))-.5)*.09;us=bruit(6)*.16+bruit(22)*.12+bruit(80)*.07;pli=(bruit(5,9)+bruit(3,18)*.7)*.20;L=(1+tis+us+pli)[...,None]
    c=np.where(((v<.5)&(x>=.5))[...,None],np.array(bas),np.array(haut))*L;b=(v<.25)[...,None];c=np.where(b,np.array(col)*(1+tis+us*.7)[...,None],c)
    def bande(m,k,f=1.):
        nonlocal c
        c=c*(1-m[...,None]*f)+np.array(k)*(1+tis+us*.5)[...,None]*m[...,None]*f
    # ourlets brodes : vagues d'herbe couchee
    for a0,a1,xm in((.512,.548,(0,1)),(.272,.300,(0,.5))):
        z=(v>a0)&(v<a1)&(x>=xm[0])&(x<xm[1]);bande(z.astype(float),col);t=(v-a0)/(a1-a0);n=30 if xm[1]==1 else 34;w=np.abs(t-.5-.28*np.sin(x*n*TAU))<.09;bande((z&w).astype(float),motif,.85);z2=(np.abs(v-a1)<.0025)&(x>=xm[0])&(x<xm[1]);bande(z2.astype(float),motif,.7)
    z=(v>.02)&(v<.10);bande((z&(np.abs(((x*24)%1)-.5)<.05)).astype(float),motif,.35)
    sale=np.clip((.60-v)/.10,0,1)*(v>.5)*.22*(bruit(30)+.7);c=c*(1-sale[...,None])+np.array([.23,.19,.14])*sale[...,None];z=(np.abs(v-.115)<.012);c=np.where(z[...,None],np.array(col)*.6,c)
    return Image.fromarray((np.dstack([np.clip(c,0,1),np.ones((T,T))])*255).astype('u1'))
