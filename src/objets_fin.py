# Assemble les objets reduits : objets.bin + une image par couche (couleur+alpha, normale+rugosite/metal)
import sys,json,struct,glob,pickle,os
import numpy as np
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
T,O=sys.argv[1:3];SANS={'tree_small_02'};R=[]
for f in sorted(glob.glob(T+'/part*.pkl')):R+=pickle.load(open(f,'rb'))
R=sorted({r['nom']:r for r in R if r['nom'] not in SANS}.values(),key=lambda r:r['nom']);os.makedirs(O+'/mat/o',exist_ok=True)
for f in glob.glob(O+'/mat/o/*'):os.remove(f)
C=[];buf=bytearray();H=[]
def met(a):
    global buf
    while len(buf)%4:buf+=b'\0'
    o=len(buf);buf+=a.tobytes();return o
for r in R:
    n=len(r['P']);r['M']=np.minimum(r['M'],len(r['C'])-1);use=np.unique(r['M']);mp={int(m):len(C)+i for i,m in enumerate(use)};al=[bool(r['C'][m][2]) for m in use]
    C+=[r['C'][m][:2] for m in use];cl=np.array([mp[int(m)] for m in r['M']],np.uint8)
    F=r['I'].reshape(-1,3);fn=np.cross(r['P'][F[:,1]]-r['P'][F[:,0]],r['P'][F[:,2]]-r['P'][F[:,0]]);r['N']=np.nan_to_num(np.array(r['N'],np.float64));ln=np.linalg.norm(r['N'],axis=1);mv=ln<.3
    if mv.any():
        acc=np.zeros((n,3));[np.add.at(acc,F[:,k],fn) for k in range(3)];acc=np.where(np.linalg.norm(acc,axis=1)[:,None]<1e-12,[0,1,0],acc);r['N'][mv]=acc[mv];ln=np.linalg.norm(r['N'],axis=1)
    r['N']/=ln[:,None]
    lo,hi=r['P'].min(0),r['P'].max(0);H.append(dict(nom=r['nom'],n=n,ni=len(r['I']),dim=[round(float(x),3) for x in hi-lo],al=any(al),p=met(r['P'].astype(np.float32)),no=met(np.dstack([np.clip(np.round(r['N']*127),-127,127)[None].astype(np.int8),np.zeros((1,n,1),np.int8)])),u=met(r['U'].astype(np.float32)),c=met(cl),i=met(r['I'].astype(np.uint16 if n<65536 else np.uint32))))
def s(k):
    i,(c,n)=k;q=lambda a:(np.clip(a,0,1)*255+.5).astype(np.uint8);a=q(c);a=a if a[...,3].min()<250 else a[...,:3];Image.fromarray(a).save(f'{O}/mat/o/{i}_c.webp',quality=84,method=5,exact=True);Image.fromarray(q(n)).save(f'{O}/mat/o/{i}_n.webp',quality=90,method=5)
with ThreadPoolExecutor(4) as p:list(p.map(s,enumerate(C)))
j=json.dumps(dict(couches=len(C),L=H)).encode();j+=b' '*(-len(j)%4);open(O+'/data/objets.bin','wb').write(struct.pack('<I',len(j))+j+buf);print(len(R),'objets',len(C),'couches',len(buf)//1024,'ko')
