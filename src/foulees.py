"""Foulees humaines : deux marches, un trot a 3,3 m/s et une course a 5,5 m/s, ajoutes a la base des deplacements (sans refaire le reste)
trot : footing capte ; course : melange en phase entre la course a 4,2 m/s et le sprint a 7,2 m/s."""
import pickle
from allure import *
D='/home/user/jade-godot/mesh/'
def phase(c,n):
    """boucle reechantillonnee sur n images, calee sur l'ecart des pieds : pied gauche devant a l'image 0"""
    L,d=c['L'][:-1],np.asarray(c['d'])[:-1];m=len(L);_,P=chaine(L,d);z=P[:,IB['foot.L'],2]-P[:,IB['foot.R'],2];h=np.angle((z*np.exp(-2j*np.pi*np.arange(m)/m)).sum());x=(np.arange(n)*m/n-h*m/(2*np.pi))%m;i=x.astype(int)%m;f=x-x.astype(int);j=(i+1)%m
    return mel(L[i].reshape(-1,3,3),L[j].reshape(-1,3,3),np.repeat(f,NO)).reshape(n,NO,3,3),d[i]*(1-f)[:,None]+d[j]*f[:,None]
def finit(L,d,v,main=None):
    n=len(L);M,Md,K=pieds(np.concatenate([L]*3+[L[:1]]),np.concatenate([d]*3+[d[:1]]),30,v=(0,v));return M[n:2*n],Md[n:2*n],K[n:2*n]
if __name__=='__main__':
    G=pickle.load(open(CA,'rb'));t=boucle('35_18',0,44,19,26,fond=6,vit='av',main=('poing','poing'));L=serre(t['L'],9.,4.);R=Ro.from_euler('x',-1,degrees=True).as_matrix()
    for o in('neck02','head'): L[:,IB[o]]=R@L[:,IB[o]]
    T=(L[:-1],t['d'][:-1],t['K'][:-1],t['v'])
    a,b=G['course'],G['sprint'];w=.44;v=a['v']*(1-w)+b['v']*w;na,nb_=len(a['L'])-1,len(b['L'])-1;n=int(round(na*(1-w)+nb_*w));La,da=phase(a,n);Lb,db=phase(b,n);L=mel(La.reshape(-1,3,3),Lb.reshape(-1,3,3),np.full(n*NO,w)).reshape(n,NO,3,3);C=finit(L,da*(1-w)+db*w,v)+(v,)
    B=[]
    # marche : un homme detendu, pieds a largeur de hanches, bras qui pendent (la prise 07_01 marchait au pas)
    for nom,pr,a,b in(('marche_h','16_47',2,112),('flane_h','16_15',2,112)):
        t=releve(boucle(pr,a,b,24,44,fond=6,vit='av',main=('souple','souple')),.6);L=serre(t['L'],9.,9.,6.);B0=(L[:-1],np.asarray(t['d'])[:-1],t['K'][:-1],t['v'])
        L,d,K,v=B0;e=redos(G['marche']['L'],0)[0]-redos(L,0)[0];L=L.copy()
        for o,k in(('spine04',.4),('spine02',.6)): L[:,IB[o]]=Ro.from_euler('x',e*k,degrees=True).as_matrix()@L[:,IB[o]]
        print(f"{nom} {len(L)} images, {v:.2f} m/s, {60/len(L):.2f} pas/s, appuis {K.mean(0)}");B.append((nom,)+racine(L,d,K,30,True,(0,v))[:4]+(K,0))
    for nom,(L,d,K,v) in(('trot_h',T),('course_h',C)):
        print(f"{nom} {len(L)} images, {v:.2f} m/s, {60/len(L):.2f} pas/s, foulee {v*len(L)/60:.2f} m, appuis {K.mean(0)}, bassin {d[:,1].min():.3f}..{d[:,1].max():.3f}");B.append((nom,)+racine(L,d,K,30,True,(0,v))[:4]+(K,1))
    ref=redos(G['course']['L'],0)[0]
    for s in[('35_17',2,40,1.,R_),('35_22',2,36,1.,R_),('35_25',2,40,1.,R_)]:
        x=list(brut(s));q,l=redos(x[1],0);e=np.clip(ref-q,-14,14)
        for o,k in(('spine04',.4),('spine02',.6)): x[1][:,IB[o]]=Ro.from_euler('xz',[e*k,l*k],degrees=True).as_matrix()@x[1][:,IB[o]]
        sp=np.hypot(*x[3].T);print(s[0],len(x[1]),round(sp.min(),2),round(sp.max(),2));B.append(tuple(x))
    import os,shutil
    for f in('allure.bin','allure.json'):
        if not os.path.exists(D+'../.captures/'+f): shutil.copy(D+f,D+'../.captures/'+f)
    h=json.load(open(D+'../.captures/allure.json'));N=int(h['n']);z=open(D+'../.captures/allure.bin','rb').read();r0=int(h['r']);q0=z[:r0];ra=z[r0:r0+N*28];F=N
    for nom,L,d,v,w,K,sty in B:
        q=q_(L)[:,OSA]
        for t in range(1,len(q)): s=(q[t]*q[t-1]).sum(1)<0;q[t][s]*=-1
        q0+=np.round(q*32767).astype('<i2').tobytes();ra+=np.concatenate([d,v,w[:,None],(K[:,0]+2*K[:,1])[:,None]],1).astype('<f4').tobytes();h['seg'].append([nom,F,len(q),1 if nom.endswith('_h') else 0,sty]);F+=len(q)
    h['n']=F;h['r']=len(q0);open(D+'allure.bin','wb').write(q0+ra);json.dump(h,open(D+'allure.json','w'),separators=(',',':'));print('base',N,'->',F)
