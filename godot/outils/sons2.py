# Deuxieme lot de sons, synthetises : nature, betes, voix sans mots, dragon, coffre, pas par matiere, musique de combat
import numpy as np,scipy.signal as ss,wave,subprocess,os,sys
from concurrent.futures import ProcessPoolExecutor
D='/home/user/jade-godot/son/';R=44100
class P:
    def __init__(s,d,g=1):s.x=np.zeros(int(d*R));s.r=np.random.default_rng(g)
    def met(s,y,t=0):i=int(t*R);y=y[:max(0,len(s.x)-i)];s.x[i:i+len(y)]+=y;return s
    def env(s,n,a,d):t=np.arange(n)/R;return np.where(t<a,t/max(a,1e-4),np.exp(-np.maximum(0,t-a)/max(d,.01)*7))
    def ton(s,f,f2=None,v=.3,a=.002,d=.2,t=0,ty='s'):
        n=int((a+d+.04)*R);u=np.minimum(1,np.arange(n)/R/(a+d));q=f*(f2/f)**u if f2 else np.full(n,float(f));h=2*np.pi*np.cumsum(q)/R
        y=np.sin(h) if ty=='s' else sum(np.sin(h*k)/k*(1 if ty=='w' else (k%2)) for k in range(1,14))*.6 if ty in'wq' else sum(np.sin(h*k)*(-1)**((k-1)//2)/k**2 for k in(1,3,5,7))
        return s.met(y*s.env(n,a,d)*v,t)
    def bruit(s,f,f2=None,q=.8,v=.4,a=.002,d=.12,t=0,ty='b',r=1):
        n=int((a+d+.04)*R);w=s.r.uniform(-1,1,n);k=max(1,n//256);z=None;y=np.zeros(n)
        for i in range(0,n,256):
            fr=min(18000,f*((f2 or f)/f)**min(1,i/R/(a+d)));w0=2*np.pi*fr/R;al=np.sin(w0)/2/q;c=np.cos(w0)
            b=[al,0,-al] if ty=='b' else[(1-c)/2,1-c,(1-c)/2] if ty=='l' else[(1+c)/2,-1-c,(1+c)/2];A=[1+al,-2*c,1-al]
            if z is None:z=np.zeros(2)
            y[i:i+256],z=ss.lfilter(np.array(b)/A[0],np.array(A)/A[0],w[i:i+256],zi=z)
        return s.met(y*s.env(n,a,d)*v*1.8,t)
    def siffle(s,f,g,t,d,v):n=int(d*R);u=np.linspace(0,1,n);return s.met(np.sin(2*np.pi*np.cumsum(f+(g-f)*u)/R)*np.interp(u,[0,.25,.7,1],[0,1,.7,0])*v,t)
    def sauve(s,n,v=.8):
        x=s.x;x=np.tanh(x/max(1e-6,abs(x).max())*1.2);x=x/abs(x).max()*v;m=min(300,len(x));x[-m:]*=np.linspace(1,0,m)
        with wave.open(D+n+'.wav','wb') as w:w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes((x*32767).astype('<i2').tobytes())
def formants(src,L):
    F=np.fft.rfft(src);q=np.fft.rfftfreq(len(src),1/R);return np.fft.irfft(F*sum(a*np.exp(-((q-c)/w)**2) for c,w,a in L),len(src))
def bruitages():
    p=P(.4,31).bruit(340,180,5,.6,.05,.18).bruit(210,150,6,.4,.03,.12,.12);p.sauve('moulin',.45)
    p=P(2.2);
    for i,f in enumerate((392,523.25,587.33,783.99)):
        n=int(R/f);e=np.zeros(int(1.6*R));e[:n]=p.r.uniform(-1,1,n);p.met(ss.lfilter([1],np.r_[1,np.zeros(n-1),-.4985,-.4985],ss.lfilter([.5,.5],[1],e))*np.exp(-np.arange(len(e))/R*1.6),i*.09)
    p.sauve('objectif',.6)
    P(.1).ton(880,v=.05,d=.05,ty='t').sauve('clic',.35)
    P(.4).bruit(3800,900,1.4,.3,d=.09).ton(1450,v=.08,d=.25).ton(120,50,.32,d=.12).sauve('entaille')
    P(.6).bruit(1800,240,.4,.55,d=.14).ton(170,48,.4,d=.12).bruit(600,None,.4,.12,d=.5,ty='l').sauve('tir')
    p=P(2.3)
    for f,g,v,d in((74,38,.55,1.5),(111,52,.32,1.3),(149,66,.20,1.1)):p.ton(f,g,v,.12,d,ty='w')
    p.bruit(420,150,1.6,.8,.10,1.3).bruit(1500,500,2.2,.38,.16,1.0).bruit(90,40,.8,.9,.05,1.8,ty='l');m=.75+.25*np.sin(2*np.pi*31*np.arange(len(p.x))/R);p.x*=m
    for i,f in enumerate((523,784,1175)):p.ton(f,v=.05,a=.2,d=1.8,t=.1+i*.05)
    p.sauve('rugit',.95)
    p=P(1.9)
    for t,d in((0,.16),(.24,.14),(.44,.12),(.95,.7)):p.bruit(620,360,2.4,.17,d*.45,d,t)
    p.ton(148,112,.05,.06,.5,.95,'t').sauve('sanglot',.55)
    n=int(2.2*R);t=np.arange(n)/R;f=np.interp(t,[0,.22,1.1,2],[128,212,196,92])+15*np.sin(2*np.pi*27*t);h=2*np.pi*np.cumsum(f)/R;src=np.tanh(sum(np.sin(h*k)/k for k in range(1,30))*2.4);p=P(2.2);y=formants(src,((690,110,1),(1120,150,.75),(2550,300,.32),(3300,350,.16)));p.met(y/abs(y).max()*np.interp(t,[0,.10,1.2,2.1,2.2],[0,1,.7,.05,0]));p.bruit(1500,700,.8,.10,.12,1.7).sauve('crie',.85)
    p=P(.4)
    for i in range(4):p.bruit(5200+p.r.random()*2600,None,3,.015+p.r.random()*.035,d=.02+p.r.random()*.04,t=p.r.random()*.2)
    p.bruit(6800,None,.5,.012,.08,.2).sauve('friture',.3)
    p=P(1.7)
    for i in range(3):p.bruit(1100,2600,2.5,.1,.1,.16,.25+i*.42)
    p.sauve('aspire',.6);P(.5).bruit(900,2600,.7,.1,.1,.35).sauve('feuilles',.6);P(.6).bruit(260,620,.8,.2,.12,.3).bruit(2400,1200,1.4,.05,.08,.25).sauve('soufflevol',.5)
    P(.6).ton(1180,1500,.05,.02,.3).sauve('chante',.4)
    P(.25).bruit(3600,2100,.5,.05,.03,.13).bruit(5200,2800,.8,.022,.05,.1,.05).ton(78,50,.045,d=.06).sauve('pas_herbe',.55)
    P(.22).ton(168,96,.12,d=.09).ton(310,240,.03,d=.05).bruit(1300,600,1,.045,.001,.05).sauve('pas_bois',.75)
    p=P(.55)
    for _ in range(3):p.bruit(p.r.uniform(250,900),120,.5,.16,.02,p.r.uniform(.1,.3),p.r.uniform(0,.2))
    p.sauve('feu',.6)
    p=P(1.0);t=0;h=140
    for i in range(5):
        d=p.r.uniform(.07,.17);n=int((d+.06)*R);u=np.arange(n)/R;g=2*np.pi*np.cumsum(np.interp(u,[0,d],[h*p.r.uniform(1,1.25),h*p.r.uniform(.85,1.1)]))/R;y=formants(sum(np.sin(g*k)/k for k in range(1,20)),((p.r.uniform(380,1280),160,1),));p.met(y/abs(y).max()*p.env(n,.02,d)*.4,t);t+=d+p.r.uniform(.03,.1)
    p.sauve('bavarde',.45)
def betes():
    p=P(1.1,3)
    for i in range(4):p.ton(520+p.r.random()*160,760+p.r.random()*200,.018,.01,.05+.04*(i==2),i*.13,'w')
    p.sauve('poule',.5);p=P(1.9);t=0
    for f,g,d in((520,720,.16),(700,760,.14),(640,980,.30),(960,560,.75)):p.ton(f,g,.014,.03,d,t,'w').ton(f*2,g*2,.010,.03,d,t);t+=d+.03
    p.sauve('coq',.5);p=P(.8,4);f=4300
    for i in range(3):
        for k in range(3):p.siffle(f,f*.995,i*.26+k*.045,.03,1)
    p.sauve('grillon',.35);p=P(1.0,5)
    for i in range(4):p.ton(280+p.r.random()*60,420,.01,.015,.07,i*.19,'q').bruit(900,None,4,.03,.01,.06,i*.19)
    p.sauve('grenouille',.5)
    p=P(1.7,6);t=0
    for i in range(6):f=1700+p.r.random()*1500;d=.07+p.r.random()*.16;p.siffle(f,f*(.8+p.r.random()*.45),t,d,1);t+=d+.02+p.r.random()*.07
    for i in range(4):p.siffle(4200+p.r.random()*900,3600+p.r.random()*900,t+i*.05,.04,.5)
    p.sauve('oiseau0',.4);p=P(1.6,7)
    for i in range(4):p.siffle(4100,4040,i*.36,.11,.8).siffle(3240,3200,i*.36+.15,.13,.8)
    p.sauve('oiseau1',.35);p=P(1.0,8)
    for i in range(13):p.siffle(3000+i*70,3500+i*60,i*.055,.035,.6)
    p.sauve('oiseau2',.35);p=P(2.2,9)
    for i in range(2):p.siffle(662,655,i*1.15,.17,.9).siffle(525,520,i*1.15+.3,.26,.9)
    p.sauve('oiseau3',.45)
def ogg(n,y,v):
    y=y/abs(y).max()*v;f='/tmp/claude-0/s/444875041843/scratchpad/_%s.wav'%n
    with wave.open(f,'wb') as w:w.setnchannels(y.shape[1]);w.setsampwidth(2);w.setframerate(R);w.writeframes((y*32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',f,'-c:a','libvorbis','-q:a','3',D+n+'.ogg'],check=True);os.remove(f)
def bande(g,d,L):
    n=int(d*R);r=np.random.default_rng(g);q=np.fft.rfftfreq(n,1/R);y=np.zeros((n,2))
    for c in 0,1:
        F=np.fft.rfft(r.standard_normal(n));y[:,c]=np.fft.irfft(F*sum(a/np.sqrt(np.maximum(1,q/f0)**p_)*np.exp(-(np.log2(np.maximum(q,1)/f)/w)**2) for f,w,a,f0,p_ in L),n)
    return y/abs(y).max()   # une transformee de Fourier est periodique : la boucle est parfaite
def nature():
    n=int(14*R);t=np.arange(n)/n*2*np.pi
    ogg('eau',bande(11,14,((760,.9,1,1e5,0),(1900,.6,.35,1e5,0)))*(1+.25*np.sin(t*5)+.18*np.sin(t*11+1))[:,None],.6);ogg('cascade',bande(12,12,((420,1.7,1,1e5,0),(1500,1.2,.3,1e5,0))),.7)
    n=int(24*R);t=np.arange(n)/n*2*np.pi;ogg('brise',bande(13,24,((230,1.0,1,1e5,0),))*(.55+.3*np.sin(t*2)+.2*np.sin(t*5+1))[:,None]+bande(14,24,((3600,.8,1,1e5,0),))*(.10+.07*np.sin(t*2)+.05*np.sin(t*5+1))[:,None],.6)
def musique(L):
    r=np.random.default_rng(40+L);bpm=118 if L>=2 else 84;D_=60/bpm/4;M=16;T=int(D_*16*M*R);x=np.zeros((T+R*4,2));G=[146.83,174.61,196,220,261.63,293.66,349.23,392,440,523.25];C={}
    def met(y,t,v,pan=.5):i=int(t*R);y=y[:len(x)-i];x[i:i+len(y),0]+=y*v*(1-pan)*1.4;x[i:i+len(y),1]+=y*v*pan*1.4
    def pince(f,d=1.9):
        if f not in C:n=max(2,round(R/f));e=np.zeros(int(d*R));e[:n]=ss.lfilter([.6],[1,-.4],r.uniform(-1,1,n));C[f]=ss.lfilter([1],np.r_[1,np.zeros(n-1),-.4985,-.4985],e)*(1-np.arange(len(e))/len(e))
        return C[f]
    def tamb(f,d):n=int((d+.05)*R);t=np.arange(n)/R;q=f*np.where(t<.05,2.1**(1-t/.05),1);return np.sin(2*np.pi*np.cumsum(q)/R)*np.minimum(1,t/.002)*np.exp(-t/d*6)+ss.lfilter(*ss.butter(2,900/R*2),r.uniform(-1,1,n))*np.exp(-t/.05*6)*.5
    def nappe(f,d):
        n=int(d*1.2*R);t=np.arange(n)/R;y=sum(sum(np.sin(2*np.pi*f*k*h*t+h)/h for h in range(1,9))*(.3 if k==1.498 else .5) for k in(1,1.004,.5,1.498));y=ss.lfilter(*ss.butter(2,(420+L*260)/R*2),y);return y*np.interp(t,[0,d*.35,d*1.15],[0,1,0])
    def basse(f,d):n=int((d+.05)*R);t=np.arange(n)/R;return sum(np.sin(2*np.pi*f*k*t)/k*np.exp(-t*k*3) for k in range(1,14))*np.minimum(1,t/.004)*np.exp(-t/d*3)
    mel=4
    for m in range(M):
        m8=m%8;ba=[73.42,73.42,87.31,65.41,73.42,98,87.31,65.41][m8];met(nappe(ba*2,D_*16),m*16*D_,.035+.012*L)
        for s in range(16):
            t=(m*16+s)*D_
            if L<3 and r.random()<[.7,0,.12,.25,.55,0,.3,.1,.6,0,.2,.35,.5,.1,.3,.15][s]*.75:mel=int(np.clip(mel+r.choice([-2,-1,-1,1,1,2]),0,9));met(pince(G[mel]),t+r.uniform(-.008,.008),.30+.15*(s%8==0),r.uniform(.35,.65))
            if L>=2:
                if s in(0,3,6,10,12):met(tamb(58 if s==0 else 74,.34),t,.55 if s==0 else .34)
                if s in(4,12):met(tamb(150,.12),t,.22,.62)
                if L>=3:
                    if s%2:met(tamb(210,.06),t,.09,.38)
                    b=[73.42,0,73.42,0,0,87.31,0,73.42,73.42,0,65.41,0,73.42,0,98,87.31][s]
                    if b:met(basse(b*(1.189 if m8>=4 and s>8 else 1),D_*1.5),t,.13)
                    if s in(0,7):met(pince(G[[0,2,4,2,0,3,5,4][m8]]*2),t,.39,.6)
    for dl,g in((.047,.28),(.071,.25),(.127,.2),(.23,.15),(.37,.1)):k=int(dl*R);x[k:]+=x[:-k,::-1]*g*.55
    y=x[:T].copy();y[:len(x)-T]+=x[T:];ogg('mus%d'%L,np.tanh(y/abs(y).max()*1.4),.8)
if __name__=='__main__':
    with ProcessPoolExecutor(4) as e:
        for f in[e.submit(bruitages),e.submit(betes),e.submit(nature)]+[e.submit(musique,L) for L in(1,2,3)]:f.result()
    print(len(os.listdir(D)))
