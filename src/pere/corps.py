"""Corps parametrique (base MakeHuman, CC0) : cibles, accessoires, squelette, poses. Sortie en metres, Z vers le haut, face vers -Y."""
import warnings;warnings.filterwarnings('ignore')
import numpy as np,json,gzip,os
S='/tmp/claude-0/s/444875041843/scratchpad/dl/';D=S+'mhd/usr/share/makehuman/data/';T=S+'mpfb/src/mpfb/data/targets/'
def npz(f):
    z=np.load(f);return dict(v=z['coord'].astype(float),f=z['fvert'].astype(int),uv=z['texco'].astype(float),fuv=z['fuvs'].astype(int),nf=z.get('group'))
_b=np.load(D+'3dobjs/base.npz');BASE=npz(D+'3dobjs/base.npz')
_s=b''.join(_b['fgstr'].tolist()).decode();_i=list(_b['fgidx'])+[len(_s)];GROUPES=[_s[a:b] for a,b in zip(_i[:-1],_i[1:])]
def cible(p):
    a=np.loadtxt(gzip.open(T+p+'.target.gz','rt'),comments='#');d=np.zeros_like(BASE['v']);
    if a.size: a=a.reshape(-1,4);d[a[:,0].astype(int)]=a[:,1:]
    return d
def morpho_corps():
    v=BASE['v'].copy()
    def ap(p,w):
        nonlocal v
        if w: v=v+cible(p)*w
    A=.50                                                      # part d'age mur : la quarantaine
    m=1.0                                                      # muscle au dela de la moyenne
    ap('macrodetails/asian-male-young',1-A);ap('macrodetails/asian-male-old',A)
    for age,q in(('young',1-A*.45),('old',A*.45)):
        for n,w in(('maxmuscle',m),('averagemuscle',1-m)):
            ap(f'macrodetails/universal-male-{age}-{n}-averageweight',w*.80*q);ap(f'macrodetails/universal-male-{age}-{n}-maxweight',w*.20*q)
            ap(f'macrodetails/height/male-{age}-{n}-averageweight-maxheight',w*.26*q)
            ap(f'macrodetails/proportions/male-{age}-{n}-averageweight-idealproportions',w*.80*q)
    ap('torso/torso-vshape-incr',.35);ap('torso/torso-muscle-pectoral-incr',.5);ap('torso/torso-muscle-dorsi-incr',.5)
    for c in'lr':
        ap(f'arms/{c}-lowerarm-muscle-incr',.6);ap(f'arms/{c}-lowerarm-fat-decr',.10);ap(f'arms/{c}-upperarm-shoulder-muscle-incr',.62);ap(f'arms/{c}-upperarm-muscle-incr',.55)
    # visage original
    V={'head/head-rectangular':.42,'head/head-square':.22,'head/head-fat-decr':.38,'head/head-age-incr':.20,'chin/chin-jaw-drop-incr':.0,'chin/chin-width-incr':.42,'chin/chin-prominent-incr':.34,'chin/chin-height-incr':.26,'chin/chin-bones-incr':.75,
       'nose/nose-width1-decr':.15,'nose/nose-hump-incr':.12,'nose/nose-width3-decr':.28,'nose/nose-scale-depth-incr':.18,'nose/nose-greek-incr':.18,
       'mouth/mouth-scale-horiz-incr':.12,'mouth/mouth-lowerlip-volume-incr':.12,'mouth/mouth-upperlip-volume-decr':.1,'mouth/mouth-angles-down':.12,
       'eyebrows/eyebrows-trans-down':.55,'eyebrows/eyebrows-angle-down':.38,'eyebrows/eyebrows-trans-forward':.35,'forehead/forehead-scale-vert-incr':.0,'neck/neck-scale-horiz-incr':.42,'neck/neck-scale-depth-incr':.28}
    for k,w in V.items(): ap(k,w)
    for c in'lr':
        for k,w in{'cheek-bones-incr':.5,'cheek-volume-decr':.35,'eye-scale-incr':.12,'eye-height2-decr':.1,'eye-corner2-up':.15}.items(): ap(f"{k.split('-')[0]+'s' if k[0]=='e' else 'cheek'}/{c}-{k}",w)
        ap(f'ears/{c}-ear-wing-decr',.3)
    return v
_mc=None
def morpho():
    """corps large du pere + tete d'origine du premier personnage, raccordees dans le cou"""
    global _mc
    if _mc is not None: return _mc.copy()
    import importlib.util;sp=importlib.util.spec_from_file_location('corps_origine','/home/user/maitre-des-anneaux/src/corps.py');m=importlib.util.module_from_spec(sp);sp.loader.exec_module(m)
    n=morpho_corps();o=m.morpho();J=lambda v,b:v[_r['joints'][_r['bones'][b]['head']]].mean(0);o=o+J(n,'neck02')-J(o,'neck02')
    y0,y1=J(n,'neck01')[1],J(n,'head')[1];w=np.clip((n[:,1]-y0-.10)/(y1-y0),0,1);w=w*w*(3-2*w)*np.clip((1.9-np.abs(n[:,0]))/.5,0,1);_mc=n*(1-w[:,None])+o*w[:,None];return _mc.copy()
def vers(v): v=np.asarray(v);return np.stack([v[...,0],-v[...,2],v[...,1]],-1)*.1
def accessoire(d,n,v):
    """ajuste un proxy .mhclo sur le corps v (unites MH)"""
    L=open(f'{D}{d}/{n}.mhclo').read().split('\n');k=next(i for i,l in enumerate(L) if l.startswith('verts'));sc=np.ones(3);dele=[]
    for l in L[:k]:
        p=l.split()
        if p and p[0] in('x_scale','y_scale','z_scale'):
            a='xyz'.index(p[0][0]);sc[a]=abs(v[int(p[1]),a]-v[int(p[2]),a])/float(p[3])
    o=npz(f'{D}{d}/{n}.npz');N=len(o['v']);R=[]
    idx=np.zeros((N,3),int);w=np.zeros((N,3));of=np.zeros((N,3))
    for i,l in enumerate([l for l in L[k+1:] if l.split() and l.split()[0].isdigit() and (len(l.split())==1 or len(l.split())==9)][:N]):
        p=l.split()
        if len(p)==1: idx[i]=int(p[0]);w[i]=[1,0,0]
        else: idx[i]=[int(x) for x in p[:3]];w[i]=[float(x) for x in p[3:6]];of[i]=[float(x) for x in p[6:9]]
    o['v']=(v[idx]*w[...,None]).sum(1)+of*sc;o['idx']=idx;o['w']=w;return o
# ---------- squelette ----------
_r=json.load(open(D+'rigs/default.mhskel'));_w=json.load(open(D+'rigs/default_weights.mhw'))['weights']
def _garde(b): return b=='root' or b.split('0')[0].split('.')[0] in('spine','neck','head','clavicle','shoulder','upperarm','lowerarm','wrist','pelvis','upperleg','lowerleg','foot','eye') or b.startswith(('finger','metacarpal'))
OS=[];
def _pile(b):
    p=_r['bones'][b]['parent']
    while p and not _garde(p): p=_r['bones'][p]['parent']
    return p
_f={}
for b in _r['bones']:
    if _garde(b): _f.setdefault(_pile(b),[]).append(b)
_q=['root']
while _q: b=_q.pop(0);OS.append(b);_q+=_f.get(b,[])
PAR=[OS.index(_pile(b)) if _pile(b) else -1 for b in OS];IB={b:i for i,b in enumerate(OS)}
def articulations(v):
    J=lambda n:vers(v[_r['joints'][n]].mean(0));return np.array([J(_r['bones'][b]['head']) for b in OS]),np.array([J(_r['bones'][b]['tail']) for b in OS])
def poids():
    W=np.zeros((len(BASE['v']),len(OS)))
    for b,l in _w.items():
        k=b
        while not _garde(k): k=_r['bones'][k]['parent']
        if not l: continue
        a=np.array(l);W[a[:,0].astype(int),IB[k]]+=a[:,1]
    s=W.sum(1,keepdims=True);W[s[:,0]==0,0]=1;return W/W.sum(1,keepdims=True)
def poids4(W):
    k=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,k,1);return k,w/w.sum(1,keepdims=True)
# ---------- pose ----------
def rot(axe,deg):
    a=np.asarray(axe,float);a=a/np.linalg.norm(a);t=np.radians(deg);K=np.array([[0,-a[2],a[1]],[a[2],0,-a[0]],[-a[1],a[0],0]]);return np.eye(3)+np.sin(t)*K+(1-np.cos(t))*K@K
def vise(a,b):
    a=a/np.linalg.norm(a);b=np.asarray(b,float);b=b/np.linalg.norm(b);c=np.cross(a,b);s=np.linalg.norm(c);d=a@b
    return np.eye(3) if s<1e-8 else rot(c,np.degrees(np.arctan2(s,d)))
class Pose:
    """rotations locales R[b] exprimees dans les axes du repos ; G = transformations globales 4x4"""
    def __init__(s,H,Q): s.H,s.Q=H,Q;s.R=np.tile(np.eye(3),(len(OS),1,1));s.depl=np.zeros(3)
    def glob(s):
        G=np.zeros((len(OS),4,4))
        for i,p in enumerate(PAR):
            M=np.eye(4);M[:3,:3]=s.R[i];M[:3,3]=s.H[i]-s.R[i]@s.H[i]
            if p<0: M[:3,3]+=s.depl;G[i]=M
            else: G[i]=G[p]@M
        return G
    def parent(s,b): p=PAR[IB[b]];return s.glob()[p][:3,:3] if p>=0 else np.eye(3)
    def tourne(s,b,axe,deg): s.R[IB[b]]=rot(axe,deg)@s.R[IB[b]]
    def oriente(s,b,Rm):    # rotation monde voulue pour l'os b
        s.R[IB[b]]=s.parent(b).T@Rm
    def aligne(s,b,dirn,fin=None):
        """pointe l'os (jusqu'a la tete de fin) vers dirn (monde), en gardant le roulis du parent"""
        P=s.parent(b);i=IB[b];d0=(s.H[IB[fin]] if fin else s.Q[i])-s.H[i];s.R[i]=vise(d0,P.T@np.asarray(dirn,float))
    def roule(s,b,deg,fin=None):
        i=IB[b];d=(s.H[IB[fin]] if fin else s.Q[i])-s.H[i];s.R[i]=s.R[i]@rot(d,deg)
def peau(v,K,W,G): return np.einsum('nk,nkij,nj->ni',W,G[K][:,:,:3,:3],v)+np.einsum('nk,nki->ni',W,G[K][:,:,:3,3])
if __name__=='__main__':
    v=morpho();b=vers(v[np.unique(BASE['f'][BASE['nf']==0])]);print('taille',b.min(0),b.max(0));print([g for g in GROUPES if not g.startswith('joint')]);print(len(OS),OS)
    H,Q=articulations(v)
    for n in('shoulder01.L','upperarm01.L','lowerarm01.L','wrist.L','finger3-1.L','upperleg01.L','lowerleg01.L','foot.L','head','neck01','eye.L'): print(n,H[IB[n]].round(3),Q[IB[n]].round(3))
    p=vers(v);W=poids();e,w=H[IB['lowerarm01.L']],H[IB['wrist.L']];a=(w-e)/np.linalg.norm(w-e);k=np.unique(BASE['f'][BASE['nf']==0]);q=p[k]-e;t=q@a;r=np.linalg.norm(q-t[:,None]*a,axis=1);L=np.linalg.norm(w-e);print('avant-bras',L)
    m=W[k][:,[IB['lowerarm01.L'],IB['lowerarm02.L'],IB['wrist.L']]].sum(1)>.6
    for x in np.arange(.1,1.01,.1): s=m&(abs(t-x*L)<.012);print(round(x,1),'rayon max mm',(r[s].max()*1000).round(1),'moy',(r[s].mean()*1000).round(1))
