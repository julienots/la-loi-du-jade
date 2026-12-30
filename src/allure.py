"""Base de deplacements pour le motion matching -> web/data/allure.bin
Chaque image : pose locale, trajectoire de la racine (vitesse, rotation), appuis. Le jeu y cherche, plusieurs fois par seconde, l'image qui colle a l'intention du joueur et a la pose actuelle."""
from capture import *
import pickle
from concurrent.futures import ProcessPoolExecutor
CA='/tmp/claude-0/s/444875041843/scratchpad/mv/clips.pkl'
OSA=[i for i in range(NO) if i not in DOI and not OS[i].startswith('eye')]
W_=dict(serre=(9.,9.,6.),ballant=(.68,.62),releve=.6,tete=2);R_=dict(serre=(9.,4.),tete=1)
# prise, debut, fin (30 images/s), vitesse de lecture, style
S=[('16_32',34,140,1.15,W_),('104_19',30,215,1.2,W_),('69_02',3,86,1.35,W_),('69_23',2,140,1.35,W_),('69_26',2,106,1.3,W_),('69_31',2,92,1.3,W_),('143_32',4,190,1.,W_),('16_11',3,131,1.1,W_),('16_12',3,107,1.1,W_),('16_17',3,125,1.2,W_),('16_18',3,125,1.2,W_),('16_27',2,58,1.,W_),('16_28',2,66,1.,W_),('16_33',3,68,1.35,W_),('16_34',3,84,1.4,W_),('104_19',150,215,1.4,W_),('69_01',75,116,1.3,W_),('143_38',172,324,1.,W_),('143_29',10,262,1.05,W_),('69_17',20,240,2.,W_),('69_16',2,240,2.,W_),
 ('143_03',16,57,1.,R_),('104_53',8,72,1.1,R_),('104_54',6,60,1.1,R_),('104_55',36,112,1.1,R_),('127_04',34,108,1.1,R_),('127_03',22,80,1.1,R_),('143_02',2,48,1.,R_),('104_56',2,66,1.05,R_),('104_57',2,66,1.05,R_),('127_05',2,92,1.1,R_),('16_08',2,58,1.,R_),('16_57',2,62,1.,R_),('127_17',2,92,1.1,R_),('127_18',2,94,1.1,R_),
 ('143_04',22,262,1.,R_),('143_42',18,128,1.,R_),('127_09',2,48,1.,R_),('127_10',2,39,1.,R_),('127_11',2,48,1.,R_),('127_12',2,42,1.,R_),('127_15',2,40,1.,R_),('127_16',2,62,1.,R_),('16_48',2,31,1.,R_),('16_49',2,31,1.,R_),('16_51',2,42,1.,R_),('16_52',2,42,1.,R_),('16_37',2,42,1.,R_),('16_38',2,40,1.,R_),('16_41',2,38,1.,R_),('16_42',2,48,1.,R_)]
Ry=lambda a:Ro.from_euler('y',np.asarray(a).reshape(-1,1)).as_matrix()
def releve2(L,d,K,part,haut_=.993):
    W,P=chaine(L,d);n=len(L);m=np.full(n,1.)
    for k,s in enumerate('LR'):
        A=P[:,IB['upperleg01.'+s]];F=P[:,IB['foot.'+s]];hz=np.linalg.norm((A-F)[:,[0,2]],axis=1);y=np.sqrt(np.maximum(0,(LJ*haut_)**2-hz**2))-(A-F)[:,1];m=np.where(K[:,k],np.minimum(m,y),m)
    m=np.where(m>.5,np.nan,m);i=np.arange(n);ok=~np.isnan(m)
    if ok.sum()<4: return L,d
    m=gau(np.maximum(np.interp(i,i[ok],m[ok]),0),2.5,mode='nearest');d=d.copy();d[:,1]+=m*part;return jambes(L,d,{s:P[:,IB['foot.'+s]] for s in'LR'}),d
def racine(L,d,K,fps=30,boucle_=False,v=None):
    """separe la trajectoire (position au sol, cap) de la pose"""
    n=len(L);W,P=chaine(L,d)
    if boucle_: T=np.outer(np.arange(n)/fps,[v[0],0,v[1]]);y=np.zeros(n);dl=d.copy();Ll=L
    else:
        f=W[:,0]@np.array([0,0,1.])+.7*(W[:,IB['spine01']]@np.array([0,0,1.]));y=gau(np.unwrap(np.arctan2(f[:,0],f[:,2])),4.5,mode='nearest');R=Ry(-y);h=H[0]*[1,0,1];p=(d+H[0])*[1,0,1]-np.einsum('nji,j->ni',R,h);T=gau(p,4.,axis=0,mode='nearest')
        Ll=L.copy();Ll[:,0]=R@L[:,0];dl=np.einsum('nij,nj->ni',R,d+H[0]-T)-H[0]
    vt=np.gradient(T,axis=0)*fps;w=np.gradient(y)*fps;vl=np.einsum('nij,nj->ni',Ry(-y),vt);return Ll,dl,vl[:,[0,2]],w,T,y
def brut(s):
    nom,a,b,vit,st=s;L,d=transfert(nom,a,b,main=('poing','poing'));L=nettoie_q(L)
    if vit!=1:
        n=len(L);N=int(round((n-1)/vit))+1;x=np.linspace(0,n-1.001,N);i=x.astype(int);f=x-i;L=mel(L[i].reshape(-1,3,3),L[i+1].reshape(-1,3,3),np.repeat(f,NO)).reshape(N,NO,3,3);d=d[i]*(1-f)[:,None]+d[i+1]*f[:,None]
    L,d,K=pieds(L,d,30,seuil=.55)
    L=serre(L,*st['serre'])
    if 'ballant' in st: L=ballant(L,*st['ballant'])
    if 'releve' in st: L,d=releve2(L,d,K,st['releve'])
    if st['tete']:
        R=Ro.from_euler('x',-st['tete'],degrees=True).as_matrix()
        for o in('neck02','head'): L[:,IB[o]]=R@L[:,IB[o]]
    return (nom,)+racine(nettoie_q(L),d,K)[:4]+(K,0 if st is W_ else 1)
def nettoie_q(L):
    """marqueurs perdus : les images ou un os saute sont refaites entre leurs voisines saines, puis tout est a peine lisse"""
    from scipy.ndimage import median_filter
    q=q_(L);n=len(q);t=np.arange(n)
    for j in OSA:
        x=q[:,j].copy()
        for i in range(1,n):
            if (x[i]*x[i-1]).sum()<0: x[i]*=-1
        m=median_filter(x,size=(13,1),mode='nearest');m/=np.linalg.norm(m,axis=1)[:,None];pied=OS[j].startswith('foot');e=2*np.degrees(np.arccos(np.minimum(1,np.abs((x*m).sum(1)))));bad=e>(55 if pied else 60)
        v=np.r_[0,2*np.degrees(np.arccos(np.minimum(1,np.abs((x[1:]*x[:-1]).sum(1)))))]*30;bad|=v>1500
        if bad.any() and (~bad).sum()>4:
            b=bad.copy();b[1:]|=bad[:-1];b[:-1]|=bad[1:];ok=~b
            for i in np.flatnonzero(ok)[1:]:
                p=np.flatnonzero(ok[:i])[-1]
                if (x[i]*x[p]).sum()<0: x[i]*=-1
            for c in range(4): x[:,c]=np.interp(t,t[ok],x[ok,c])
        for i in range(1,n):
            if (x[i]*x[i-1]).sum()<0: x[i]*=-1
        x=gau(x,1.5 if pied else .75,axis=0,mode='nearest');q[:,j]=x/np.linalg.norm(x,axis=1)[:,None]
    return Ro.from_quat(q.reshape(-1,4)).as_matrix().reshape(n,NO,3,3)
def redos(L,cible,nb=None):
    """meme port du buste que les allures validees : inclinaison moyenne avant-arriere et laterale ramenee a la cible"""
    W,_=chaine(L,np.zeros((len(L),3)));u=W[:,IB['spine01']]@np.array([0,1.,0]);m=u.mean(0);return np.degrees(np.arctan2(m[2],m[1])),np.degrees(np.arctan2(m[0],m[1]))
if __name__=='__main__':
    D=pickle.load(open(CA,'rb'));B=[]
    for n,rep in(('marche',1),('course',1),('sprint',1),('recul',1),('cote_g',1),('cote_d',1),('p_marche3',1)):
        c=D[n];L,d,K=c['L'][:-1],np.asarray(c['d'])[:-1],c['K'][:-1];v=c['v'];V={'cote_g':(v,0),'cote_d':(-v,0)}.get(n,(0,v));k=len(L)*rep;j=np.arange(k)%len(L);B.append((n,)+racine(L[j],d[j],K[j],30,True,V)[:4]+(K[j],{'course':1,'sprint':1}.get(n,0)));print(n,len(L),V,'buste',np.round(redos(L,0),1))
    with ProcessPoolExecutor(4) as X: B+=list(X.map(brut,S))
    ref={'w':redos(D['marche']['L'],0)[0],'r':redos(D['course']['L'],0)[0]};O=[];F=0
    q_a=bytearray();meta=[]
    for n,L,d,v,w,K,sty in B:
        sp=np.hypot(*v.T);boucle_=n in D
        if not boucle_:
            a,l=redos(L,0);x=np.clip((np.median(sp)-1.5)/2.,0,1);c=ref['w']*(1-x)+ref['r']*x;e=np.clip(c-a,-14,14)
            for o,k in(('spine04',.4),('spine02',.6)): L[:,IB[o]]=Ro.from_euler('xz',[e*k,l*k],degrees=True).as_matrix()@L[:,IB[o]]
            print(f"{n:7s} {len(L):4d} v {sp.min():.1f}-{sp.max():.1f} lacet {np.degrees(w.sum()/30):5.0f} buste {a:5.1f}->{redos(L,0)[0]:5.1f} lat {l:4.1f} bassin {d[:,1].min():.2f}..{d[:,1].max():.2f} appuis {K.any(1).mean():.2f}")
        q=q_(L)[:,OSA]
        dq=2*np.degrees(np.arccos(np.minimum(1,np.abs((q[1:]*q[:-1]).sum(-1)))))*30;j=dq.max(0);o=np.argsort(-j)[:3]
        if j.max()>1300: print('   vif',n,[(OS[OSA[k]],int(j[k]),int(dq[:,k].argmax())) for k in o])
        for t in range(1,len(q)): s=(q[t]*q[t-1]).sum(1)<0;q[t][s]*=-1
        q_a+=np.round(q*32767).astype('<i2').tobytes();O.append(np.concatenate([d,v,w[:,None],(K[:,0]+2*K[:,1])[:,None]],1));meta.append([n,F,len(q),1 if boucle_ else 0,sty]);F+=len(q)
    r=np.concatenate(O).astype('<f4').tobytes();h=json.dumps(dict(n=F,os=[OS[i] for i in OSA],seg=meta,r=len(q_a)),separators=(',',':')).encode();h+=b' '*(-len(h)%4);open('/home/user/la-loi-du-jade/web/data/allure.bin','wb').write(struct.pack('<I',len(h))+h+bytes(q_a)+r);print(F,'images',round(F/30),'s',round((len(q_a)+len(r))/1e6,2),'Mo',len(OSA),'os')
