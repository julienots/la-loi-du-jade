"""Manches de Duan : le tissu suit le haut du bras (et non le coude), la peau cachee dessous est affinee.
Lit origine/duan_avant_manches.bin, ecrit web/data/duan.bin"""
import json,struct,numpy as np,sys
R='/home/user/la-loi-du-jade/';PART=float(sys.argv[1]) if len(sys.argv)>1 else .65;MIN=float(sys.argv[2]) if len(sys.argv)>2 else .80
lit=lambda f:open(f,'rb').read();tete=lambda b:(json.loads(b[4:4+struct.unpack('<I',b[:4])[0]]),4+struct.unpack('<I',b[:4])[0])
b=bytearray(lit(R+'src/origine/duan_avant_manches.bin'));h,o=tete(b);OS=tete(lit(R+'web/data/gestes.bin'))[0]['os'];ib={k:i for i,k in enumerate(OS)};H=np.array(h['H']).reshape(-1,3)
V=lambda m,k,t,n:np.frombuffer(b,t,m[k][1],o+m[k][0]).reshape(-1,n)
for m in h['mailles']:
    if m['nom'] not in('peau','veste','bord','metal'): continue
    p=V(m,'p','<f4',3)
    for c in'LR':
        A,E=H[ib['upperarm01.'+c]],H[ib['lowerarm01.'+c]];l=np.linalg.norm(E-A);u=(E-A)/l;d=p-A;t=d@u;q=d-t[:,None]*u;r=np.linalg.norm(q,axis=1);s=(r<.10)&(t>.10)&(t<.275)&(abs(p[:,0])>.15)
        if m['nom']=='peau':
            x=np.clip((t-.205)/.055,0,1);x=x*x*(3-2*x);f=MIN+(1-MIN)*x;p[s]=(p-q*(1-f)[:,None])[s];print('peau',c,s.sum())
        else:
            J=[(V(m,j,'u1',4),V(m,w,'u1',4)) for j,w in(('j','w'),('j2','w2')) if j in m];n=0
            for i in np.flatnonzero(s):
                a=[(W,k) for G,W in J for k in range(4) if G[i,k]==ib['lowerarm01.'+c] and W[i,k]];z=[(W,k) for G,W in J for k in range(4) if G[i,k]==ib['upperarm02.'+c] and W[i,k]]
                if a and z:
                    v=int(round(int(a[0][0][i,a[0][1]])*PART));v=min(v,255-int(z[0][0][i,z[0][1]]));a[0][0][i,a[0][1]]-=v;z[0][0][i,z[0][1]]+=v;n+=1
            print(m['nom'],c,s.sum(),'rattaches',n)
open(R+'web/data/duan.bin','wb').write(b)
