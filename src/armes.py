"""Armes tenues : sabre, epee, pistolet, gourdin ferre ; et la prise de main qui va avec (rotations des doigts)"""
import numpy as np
from scipy.spatial.transform import Rotation as Ro
u=lambda v:v/np.linalg.norm(v)
ACIER=(.40,.41,.43);SOMBRE=(.055,.055,.06);LAITON=(.42,.27,.09);BOIS=(.16,.075,.035);CORDE=(.13,.02,.016);TRANCHE=(.72,.73,.74)
def loft(S,col,ferme=True):
    """sections (n,m,3) -> faces a aretes vives"""
    V=[];T=[];C=[];n,m=S.shape[:2];cc=np.array([s.mean(0) for s in S])
    def pose(q,c):
        o=len(V);V.extend(q);C.extend([c]*len(q));return o
    for j in range(m):
        k=(j+1)%m;o=pose(np.concatenate([S[:,j],S[:,k]]),col[j] if isinstance(col,list) else col)
        for i in range(n-1):
            a,b,c,d=o+i,o+n+i,o+n+i+1,o+i+1;nn=np.cross(V[b]-V[a],V[d]-V[a]);nn=nn if np.linalg.norm(nn)>1e-12 else np.cross(V[c]-V[b],V[d]-V[b]);s=nn@((V[a]+V[b])/2-cc[i])>0;T+=[[a,b,c],[a,c,d]] if s else [[a,c,b],[a,d,c]]
    if ferme:
        for i,sg in((0,-1),(n-1,1)):
            o=pose(np.r_[S[i],cc[i:i+1]],col[0] if isinstance(col,list) else col);ax=cc[-1]-cc[0]
            for j in range(m):
                a,b,c=o+j,o+(j+1)%m,o+m;s=np.cross(V[b]-V[a],V[c]-V[a])@ax*sg>0;T.append([a,b,c] if s else [b,a,c])
    return np.array(V),np.array(T),np.array(C)
def rond(P,R,col,m=10):
    P=np.array(P,float);d=np.gradient(P,axis=0);S=[];x=None
    for p,t,r in zip(P,d,np.broadcast_to(R,len(P))):
        t=u(t);x=u(np.cross(t,[.31,.2,.93])) if x is None else u(x-t*(x@t));y=np.cross(t,x);a=np.arange(m)/m*2*np.pi;S.append(p+r*(np.cos(a)[:,None]*x+np.sin(a)[:,None]*y))
    return loft(np.array(S),col)
def arme(genre,H,IB,nos,gl,s='R'):
    h=lambda b:H[IB[b+'.'+s]];M=np.array([h(f'finger{i}-1') for i in(2,3,4,5)]);w=h('wrist');K=u(M[3]-M[0]);F=M.mean(0)-w;F=u(F-K*(F@K));tip=np.mean([h(f'finger{i}-3')-h(f'finger{i}-1') for i in(2,3,4,5)],0);N=np.cross(F,K);N=N*np.sign(N@(tip-F*(tip@F))) # N : cote paume
    ph=np.linalg.norm(h('finger3-2')-h('finger3-1'));O=M.mean(0)+N*.028*ph/.045+F*.012;X=[];A=lambda *g:X.append(g)
    sg=1 if np.cross(K,F)@N>0 else -1 # tourner F vers N autour de K
    r=lambda a,ax:Ro.from_rotvec(ax*np.deg2rad(a));poing=[]
    def q(b,R):Q=R.as_quat();g=gl(Q[None,:3])[0];poing.append([IB[b+'.'+s],*np.round([*g,Q[3]],4).tolist()])
    ang=(58,82,46);s0=np.sign(np.cross(K,F)@N)
    for i in(2,3,4,5):
        for j,a in enumerate(ang):
            if genre=='pistolet' and i==2:a=(20,30,18)[j]
            q(f'finger{i}-{j+1}',r(a*s0,K))
    # le pouce vient fermer devant
    t1,t2,t3=(h(f'finger1-{j}') for j in(1,2,3));T=u(t3-t1);but=u(O+F*.018-K*.012+N*.012-t1) if genre!='pistolet' else u(F*.9-K*.35+N*.3);ax=np.cross(T,but);an=np.degrees(np.arcsin(min(1,np.linalg.norm(ax))));ax=u(ax);q('finger1-1',r(an*.62,ax));q('finger1-2',r(an*.35,ax));q('finger1-3',r(an*.3+8,ax))
    if genre in('sabre','epee'):
        B=u(-K+.42*F);D=u(np.cross(B,N));D=D*np.sign(D@F) # D : tranchant vers l'avant
        A(*rond([O-B*.075,O-B*.03,O+B*.03,O+B*.072],[.0135,.0145,.0135,.0125],CORDE));A(*rond([O-B*.098,O-B*.092,O-B*.080,O-B*.074],[.008,.017,.018,.012],LAITON))
        g=O+B*.074;e=np.arange(14)/14*2*np.pi;wd,wn=(.040,.030) if genre=='sabre' else (.048,.013);A(*loft(np.array([g+b*B+np.cos(e)[:,None]*D*wd*f+np.sin(e)[:,None]*N*wn*f for b,f in((0,.86),(.002,1),(.008,1),(.010,.86))]),LAITON))
        L=.66 if genre=='sabre' else .74;S=[]
        for t in np.linspace(0,1,14):
            c=O+B*(.082+L*t)
            if genre=='sabre':dc=-.050*t*t;wv=.0165+.0075*np.sin(min(t,.86)/.86*np.pi*.5);dos=wv if t<.80 else wv*(1-((t-.8)/.2)**1.3*1.75);S.append([c+D*(dc+wv),c+D*(dc+wv*.35)+N*.0030,c+D*(dc-dos)+N*.0026,c+D*(dc-dos)-N*.0026,c+D*(dc+wv*.35)-N*.0030]) if t<1 else S.append([c+D*(dc+wv*.8)]*5)
            else:wv=.0155*(1-.25*t) if t<.93 else .0155*.77*(1-t)/.07+.0002;S.append([c+D*wv,c+N*.0036,c-D*wv,c-N*.0036])
        A(*loft(np.array(S),[TRANCHE,ACIER,(.30,.31,.33),ACIER,TRANCHE] if genre=='sabre' else [ACIER,ACIER,ACIER,ACIER],True))
        # ruban de tissu au pommeau
        p=O-B*.095
        for k in(-1,1):A(*loft(np.array([[p-B*x+D*(k*.010*x/.15-.006+.004*np.sin(x*40))+N*(k*.004+.006*np.sin(x*30)),p-B*x+D*(k*.010*x/.15+.010+.004*np.sin(x*40))+N*(k*.004+.006*np.sin(x*30)),p-B*x+D*(k*.010*x/.15+.002)+N*(k*.006+.0015+.006*np.sin(x*30))] for x in np.linspace(0,.17,7)]),(.30,.02,.016)))
    elif genre=='gourdin':
        B=u(-K+.30*F);P=[O+B*x for x in(-.10,-.06,0,.10,.30,.50,.62,.66)];A(*rond(P,[.017,.016,.0165,.018,.028,.039,.041,.030],BOIS,12));A(*rond([O-B*.055,O,O+B*.055],[.0185]*3,SOMBRE,12))
        for x,rr in((.34,.034),(.46,.040),(.58,.044)):A(*rond([O+B*(x-.012),O+B*(x-.010),O+B*(x+.010),O+B*(x+.012)],[rr-.003,rr,rr,rr-.003],(.20,.20,.21),12))
        x0=u(np.cross(B,N))
        for i,x in enumerate((.40,.40,.40,.40,.52,.52,.52,.52)):a=i*np.pi/2+(x>.5)*.78;d=np.cos(a)*x0+np.sin(a)*N;A(*rond([O+B*x+d*.03,O+B*x+d*.046,O+B*x+d*.060],[.009,.007,.001],(.24,.24,.25),6))
    else:
        U=-K;G=O+F*.004;bl=lambda c,a,b,l,h_,e,col:A(*loft(np.array([[c+a*t+b*(h_*y)+N*(e*z) for y,z in((-1,-.7),(-.7,-1),(.7,-1),(1,-.7),(1,.7),(.7,1),(-.7,1),(-1,.7))] for t in(0,l)]),col))
        I=u(U+.22*F);bl(G-I*.045,I,F,.090,.0155,.0125,BOIS);t=G+U*.056-F*.030;bl(t+U*.003,F,U,.175,.0125,.0125,SOMBRE);bl(t-U*.011+F*.02,F,U,.125,.007,.0105,(.075,.075,.08));A(*rond([t+U*.004+F*.17,t+U*.004+F*.181],[.0068]*2,(.02,.02,.02),10));bl(t+U*.017+F*.006,F,U,.010,.004,.006,SOMBRE);bl(t+U*.017+F*.160,F,U,.006,.004,.0025,SOMBRE)
        a=np.linspace(0,np.pi,7);A(*rond([G+U*(.036-.020*np.sin(x))+F*(.034-.018*np.cos(x)) for x in a],[.0028]*7,SOMBRE,6))
    W=np.zeros((1,nos));W[0,IB['wrist.'+s]]=1;return [(v,t,np.zeros((len(t),3,2)),np.repeat(W,len(v),0),np.array(c),dict(sans=1)) for v,t,c in X],poing
