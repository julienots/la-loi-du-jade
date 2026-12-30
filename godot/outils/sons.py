# Sons synthetises (aucun fichier tiers) + ambiance et musique en boucle
import numpy as np,wave,subprocess,os
D='/home/user/jade-godot/son/';R=44100;rng=np.random.default_rng(3)
def T(d):return np.arange(int(d*R))/R
def bruit(d,f0,f1,q=1.0):
    n=int(d*R);F=np.fft.rfft(rng.standard_normal(n));f=np.fft.rfftfreq(n,1/R);F*=np.exp(-(np.log2(np.maximum(f,1)/np.sqrt(f0*f1))/np.log2(f1/f0)*2)**2*q);x=np.fft.irfft(F,n);return x/abs(x).max()
def env(t,a,k):return np.minimum(1,t/a)*np.exp(-t*k)
def modes(d,L,k):t=T(d);return sum(a*np.sin(2*np.pi*f*t+p)*np.exp(-t*k*(1+f/3000)) for f,a,p in L)
def sauve(n,x,v=.85):
    x=np.asarray(x);x=np.tanh(x/abs(x).max()*1.3);x=x/abs(x).max()*v;m=min(400,len(x));x[-m:]*=np.linspace(1,0,m)
    with wave.open(D+n+'.wav','wb') as w:w.setnchannels(1);w.setsampwidth(2);w.setframerate(R);w.writeframes((x*32767).astype('<i2').tobytes())
t=T(.7);sauve('claque',modes(.7,[(1130,1,0),(1874,.7,1),(2710,.55,2),(4020,.4,0),(5630,.25,1)],9)+bruit(.7,1800,7000)*env(t,.0005,70)*1.6+np.sin(2*np.pi*120*t)*env(t,.001,38)*1.3)
t=T(.5);sauve('ricochet',modes(.5,[(2230,1,0),(3410,.8,1),(4870,.6,2),(7120,.3,0)],13)+bruit(.5,3000,10000)*env(t,.0005,90))
t=T(.42);sauve('coup',np.sin(2*np.pi*(62+90*np.exp(-t*38))*t)*env(t,.001,16)*1.5+bruit(.42,250,1600)*env(t,.001,34)+bruit(.42,1500,5000)*env(t,.0005,120)*.7)
t=T(.34);sauve('geste',bruit(.34,500,2600)*np.sin(np.pi*np.minimum(1,t/.26))**3)
for n,a,b,k in(('pas',180,1300,34),('pas_dur',350,2600,55)):t=T(.2);sauve(n,bruit(.2,a,b)*env(t,.002,k)+np.sin(2*np.pi*78*t)*env(t,.002,45)*.7+bruit(.2,2500,7000)*env(np.maximum(0,t-.03),.004,60)*.25)
t=T(.45);sauve('pas_eau',bruit(.45,500,4500)*env(t,.006,13)+sum(np.sin(2*np.pi*(f+900*t)*np.maximum(0,t-o))*env(np.maximum(0,t-o),.004,45)*.35 for f,o in((620,.03),(940,.09),(760,.16))))
t=T(.35);sauve('sort',modes(.35,[(1480,1,0),(2230,.6,1),(3350,.4,2)],12)*np.minimum(1,t/.02)+bruit(.35,1500,8000)*np.sin(np.pi*np.minimum(1,t/.2))**2*.8)
t=T(1.5);sauve('onde',np.sin(2*np.pi*(34+85*np.exp(-t*7))*t)*env(t,.003,3.2)*1.7+bruit(1.5,60,500)*env(t,.004,4)*1.2+bruit(1.5,1000,6000)*env(t,.002,11)*.6+modes(1.5,[(560,.3,0),(841,.25,1),(1267,.2,2)],4))
t=T(.8);sauve('parade',modes(.8,[(890,1,0),(1420,.8,1),(2310,.6,2),(3580,.4,0)],6)+bruit(.8,1500,8000)*env(t,.0005,60)+np.sin(2*np.pi*95*t)*env(t,.001,20))
t=T(.6);sauve('bond',np.sin(2*np.pi*(70+240*t)*t)*env(t,.01,7)+bruit(.6,200,2500)*env(t,.01,9))
t=T(.75);sauve('charge',np.sin(2*np.pi*(48+130*t*t)*t)*(t/.75)**1.5+bruit(.75,300,3000)*(t/.75)**2*.5+modes(.75,[(420,.3,0),(633,.3,1)],.5)*(t/.75)**2)
t=T(.6);f=165+40*np.sin(np.pi*t/.5)-50*t;ph=np.cumsum(f)/R*2*np.pi;src=sum(np.sin(ph*k+k)/k for k in range(1,26));F=np.fft.rfft(src);q=np.fft.rfftfreq(len(src),1/R);g=sum(a*np.exp(-((q-c)/w)**2) for c,w,a in((700,140,1),(1180,170,.7),(2600,300,.3)));sauve('cri',np.fft.irfft(F*g,len(src))*np.sin(np.pi*np.minimum(1,t/.5))**.6+bruit(.6,800,3500)*np.sin(np.pi*np.minimum(1,t/.5))**2*.06*abs(np.fft.irfft(F*g,len(src))).max())
t=T(.9);sauve('trait',np.sin(2*np.pi*(120-45*t)*t)*env(t,.02,4)+modes(.9,[(740,.35,0),(1108,.3,1),(1480,.2,2)],4)*np.minimum(1,t/.05))
def boucle(n,x,v):
    m=int(.8*R);y=x[:-m].copy();r=np.linspace(0,1,m)[:,None];y[:m]=x[:m]*np.sqrt(r)+x[-m:]*np.sqrt(1-r);y=y/abs(y).max()*v
    with wave.open('/tmp/b.wav','wb') as w:w.setnchannels(2);w.setsampwidth(2);w.setframerate(R);w.writeframes((y*32767).astype('<i2').tobytes())
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/b.wav','-c:a','libvorbis','-q:a','3',D+n+'.ogg'],check=True)
d=32.8;t=T(d);v=np.zeros((len(t),2))
for c in 0,1:
    v[:,c]=bruit(d,90,700)*(.5+.3*np.sin(2*np.pi*t/16+c)+.15*np.sin(2*np.pi*t/5.33+2*c))+bruit(d,900,5000)*(.10+.06*np.sin(2*np.pi*t/10.67+c))
for _ in range(26):
    o=rng.uniform(1,d-2);f=rng.uniform(2300,4600);pan=rng.uniform(.2,.8);a=rng.uniform(.03,.09)
    for k in range(rng.integers(2,6)):
        z=T(.09);s=np.sin(2*np.pi*(f*z+rng.uniform(-6000,6000)*z*z))*np.sin(np.pi*z/.09)**2*a;i=int((o+k*.14)*R)
        if i+len(s)<len(v):v[i:i+len(s),0]+=s*(1-pan);v[i:i+len(s),1]+=s*pan
boucle('vent',v,.6)
# musique : cordes pincees sur gamme pentatonique, bourdon et flute
bp=54;B=60/bp;n=32;d=n*B+.8;m=np.zeros((int(d*R)+R*4,2));la=146.83;G=[0,3,5,7,10,12,15,17,19,22]
def pince(f,d_=3.2,a=1):
    N=int(R/f);b=rng.uniform(-1,1,N);b=(b+np.roll(b,1)+np.roll(b,2))/3;L=int(d_*R);y=np.zeros(L);y[:N]=b
    import scipy.signal as ss
    e=np.zeros(L);e[:N]=b;return ss.lfilter([1],np.concatenate([[1],np.zeros(N-1),[-.4975,-.4975]]),e)*a*np.exp(-T(d_)*.6)[:L]
def met(x,o,p,v_):i=int(o*R);x=x[:max(0,len(m)-i)];m[i:i+len(x),0]+=x*(1-p)*v_;m[i:i+len(x),1]+=x*p*v_
mel=[(0,5),(1.5,6),(2,7),(4,5),(5.5,4),(6,3),(8,2),(9.5,3),(10,5),(12,4),(14,2),(16,5),(17.5,7),(18,8),(20,7),(21.5,6),(22,5),(24,3),(25,4),(26,5),(28,2),(30,0)]
for o,g in mel:
    met(pince(la*2**(G[g]/12)),o*B+rng.uniform(-.015,.015),.42,.75)
    if rng.random()<.4:met(pince(la*2**(G[g]/12)*2),(o+.25)*B,.6,.22)
for o,g in((0,0),(4,0),(8,2),(12,3),(16,0),(20,0),(24,2),(28,3)):
    z=T(4.6*B);f=la/2*2**(G[g]/12);e=np.sin(np.pi*np.minimum(1,z/(4.6*B)))**.8;met(sum(np.sin(2*np.pi*f*k*z*(1+.0006*q)+q)/k**1.7 for k in range(1,7) for q in(-1,1))*e,o*B,.5,.13);met(np.sin(2*np.pi*(46+30*np.exp(-z*20))*z)*np.exp(-z*5),o*B,.5,.45)
for o,L in((6,((7,2),(8,1),(7,3))),(22,((8,1.5),(7,1.5),(5,3)))):
    for g,l in L:
        z=T(l*B);f=la*2*2**(G[g]/12);ph=2*np.pi*np.cumsum(f*(1+.006*np.sin(2*np.pi*5*z)*np.minimum(1,z/.6)))/R;e=np.minimum(1,z/.12)*np.minimum(1,(l*B-z)/.18);met((np.sin(ph)+.25*np.sin(2*ph)+.08*bruit(l*B,f*.9,f*3)[:len(z)])*e,o*B,.56,.15);o+=l
for dl,g in((.041,.35),(.067,.3),(.113,.25),(.21,.18),(.33,.13)):k=int(dl*R);m[k:]+=m[:-k,::-1]*g*.6
c=int(d*R);y=m[:c].copy();y[:len(m)-c]+=m[c:];boucle('musique',y,.75)
print(sorted(os.listdir(D)))
