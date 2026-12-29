"""Animations : transitions en chaine cinetique, pas resolus en IK, souffle, tissu en ressort amorti."""
import bpy
from habillage import *
from scipy.spatial.transform import Rotation as Ro
FPS=30
def prepare():
    v=morpho();H,Q=articulations(v);zc=H[IB['foot.L']][2];P={n:fais(n,H,Q) for n in NOMS}
    PI_={'garde':{'L':((.13,-.35,zc),(.25,-1,.1),(.18,-1,0)),'R':((-.20,.37,zc),(-.55,-.8,.1),(-.75,-.75,0))},'frappe':{'L':((.16,-.40,zc),(.22,-1,.1),(.10,-1,0)),'R':((-.18,.41,zc),(-.45,-.9,.0),(-.60,-.8,0))},'salut':{'L':((.085,.0,zc),(.12,-1,0),(.22,-1,0)),'R':((-.085,.0,zc),(-.12,-1,0),(-.22,-1,0))}};return H,Q,P,PI_
RET={'root':0,'spine05':.02,'spine04':.03,'spine03':.04,'spine02':.05,'spine01':.06,'neck01':-.05,'neck02':-.05,'neck03':-.05,'head':-.06,'clavicle.R':.07,'shoulder01.R':.07,'upperarm01.R':.085,'upperarm02.R':.09,'lowerarm01.R':.115,'lowerarm02.R':.12,'wrist.R':.13,'clavicle.L':.03,'upperarm01.L':.05,'lowerarm01.L':.06,'wrist.L':.07}
def doux(x): x=np.clip(x,0,1);return x*x*x*(x*(6*x-15)+10)
def sec(x):                                                        # depart armé, impact franc, leger depassement
    if x<=0: return 0. if x<-1 else -.085*np.sin(np.pi*(x+1))**2
    return 1-np.exp(-7.5*x)*(np.cos(5.2*x)+1.44*np.sin(5.2*x)) if x<3 else 1.
def clip(nom,duree,dep,TR,saluts=(),boucle=False):
    """TR : (t0,duree,pose,style). Renvoie rotations locales [T,os,3,3], deplacement, poids de morph"""
    H,Q,P,PI_=prepare();N=int(round(duree*FPS));RR=[];DD=[];WW=[];rv={n:Ro.from_matrix(P[n].R) for n in NOMS};poidsm=np.array([1.*(n==dep) for n in NOMS]);vit=np.zeros(3);PAS=[]
    pre=0
    for f in range(-pre,N+1):
        t=f/FPS;R=rv[dep];dp=P[dep].depl.copy();pied={c:[np.array(q,float) for q in PI_[dep][c]] for c in'LR'};cible=np.array([1.*(n==dep) for n in NOMS])
        for t0,du,n,st in TR:
            r=np.array([RET.get(o,RET.get('wrist'+o[-2:],0) if o.startswith(('finger','meta')) else 0) for o in OS])*(1 if st=='sec' else 2.2);x=(t-t0-r)/du;e=np.array([sec(a) for a in x]) if st=='sec' else doux(x)
            rel=(R.inv()*rv[n]).as_rotvec();R=R*Ro.from_rotvec(rel*e[:,None]);e0=sec((t-t0)/du) if st=='sec' else float(doux((t-t0)/du));dp=dp+(P[n].depl-dp)*e0;cible=cible+(np.eye(3)[NOMS.index(n)]-cible)*np.clip(sec((t-t0-.07)/du) if st=='sec' else float(doux((t-t0-.08)/du)),0,1)
            for c,(a,b) in ({'L':(-.05,.75),'R':(.1,.9)} if st=='sec' else {'R':(.0,.58),'L':(.42,1.)}).items():
                u=float(doux(((t-t0)/du-a)/(b-a)));d=np.linalg.norm(np.array(PI_[n][c][0])-pied[c][0]);pied[c]=[q0+(np.array(q1,float)-q0)*u for q0,q1 in zip(pied[c],PI_[n][c])];pied[c][0][2]+=(0 if st=='sec' and c=='R' else min(.055,.4*d))*np.sin(np.pi*u)
        p=Pose(H,Q);p.R=R.as_matrix();sf=np.sin(2*np.pi*t/duree*max(1,round(duree/4.2)));sf2=np.cos(2*np.pi*t/duree*max(1,round(duree/4.2)))
        for b,a in(('spine03',-.35),('spine02',-.55),('spine01',-.55),('neck02',.5),('head',.7)): p.tourne(b,(1,0,0),a*sf)
        for c,s_ in(('L',1),('R',-1)): p.tourne('clavicle.'+c,(0,1,0),-s_*.9*sf);p.tourne('upperarm01.'+c,(1,0,0),.7*sf2-.7);p.tourne('lowerarm01.'+c,(1,0,0),.6*sf)
        for tb,db in saluts:
            k=np.sin(np.pi*np.clip((t-tb)/db,0,1))**1.4
            for b in('spine05','spine04','spine03','spine02','spine01'): p.tourne(b,(1,0,0),3.6*k)
            for b in('neck01','neck02','neck03','head'): p.tourne(b,(1,0,0),2.2*k)
        p.depl=dp+np.array([0,0,-.0025*(1-sf2)/2])
        for b in('upperleg01','upperleg02','lowerleg01','lowerleg02','foot'):
            for c in'LR': p.R[IB[b+'.'+c]]=np.eye(3)
        jambes(p,{c:tuple(tuple(q) for q in pied[c]) for c in'LR'});RR.append(p.R.copy());DD.append(p.depl.copy());PAS.append({c:pied[c][0].copy() for c in'LR'})
        for _ in range(4): dt=1/FPS/4;vit+=((cible-poidsm)*260-vit*17)*dt;poidsm=poidsm+vit*dt
        WW.append(np.clip(poidsm,-.06,1.12).copy())
    if boucle:
        pass
    return dict(nom=nom,t=np.arange(N+1)/FPS,R=np.array(RR),d=np.array(DD),w=np.array(WW),pas=PAS)
CLIPS=[('Garde',4.2,'garde',[],(),True),('Frappe',2.8,'garde',[(.32,.17,'frappe','sec'),(1.45,.85,'garde','doux')],(),False),('Salut',5.0,'garde',[(.1,1.25,'salut','doux'),(3.3,1.25,'garde','doux')],((1.55,1.6),),False),
 ('Kata',12.6,'garde',[(.5,1.3,'salut','doux'),(3.9,1.3,'garde','doux'),(6.0,.17,'frappe','sec'),(7.1,.8,'garde','doux'),(8.7,.17,'frappe','sec'),(10.1,.9,'garde','doux')],((2.0,1.6),),True)]
def fait(i): return clip(*CLIPS[i])
if __name__=='__main__':
    from multiprocessing import Pool
    with Pool(3) as p: A=p.map(fait,range(4),chunksize=1)
    D_=pickle.load(open(TMP+'perso.pkl','rb'));ch=D_['pieces']['semelles'];k=np.unique(ch['f'][ch['f']>=0]);v=ch['v'][k];K,W=poids4(ch['W'][k]);H,Q,P,_=prepare();sol=min(peau(v,K,W,D_['G'][n])[:,2].min() for n in NOMS)
    for a in A:
        m=[];q=Pose(H,Q);g=[]
        for R,d in zip(a['R'],a['d']):
            q.R,q.depl=R,d;G=q.glob();X=peau(v,K,W,G);m.append([X[v[:,0]>0][:,2].min()-sol,X[v[:,0]<0][:,2].min()-sol]);g.append([(G[IB['wrist.R']]@np.r_[H[IB['wrist.R']],1])[:3]])
        m=np.array(m)*1000;g=np.array(g)[:,0];vi=np.linalg.norm(np.diff(g,axis=0),axis=1)*FPS;dR=np.degrees(np.linalg.norm(Ro.from_matrix((np.swapaxes(a['R'][:-1],-1,-2)@a['R'][1:]).reshape(-1,3,3)).as_rotvec(),axis=1).reshape(len(a['R'])-1,-1));i=np.unravel_index(dR.argmax(),dR.shape)
        print(a['nom'],'images',len(a['t']),'pied sous le sol mm',m.min().round(1),'un pied au sol: ecart max mm',m.min(1).max().round(1),'poing max m/s',vi.max().round(1),'saut os max deg/img',dR.max().round(1),OS[i[1]],i[0],'boucle deg',np.degrees(np.abs(Ro.from_matrix(np.swapaxes(a['R'][0],-1,-2)@a['R'][-1]).as_rotvec()).max()).round(2))
    pickle.dump(A,open(TMP+'clips.pkl','wb'))
