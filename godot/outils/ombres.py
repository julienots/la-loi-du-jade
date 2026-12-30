# Hauteur sous laquelle un point de la vallee est a l'ombre, pour un soleil donne ; et le sens du courant
import struct,json,math,sys
import numpy as np
from scipy.ndimage import map_coordinates,gaussian_filter
from PIL import Image,ImageDraw
W='/home/user/la-loi-du-jade/web/data/';D='/home/user/jade-godot/'
az,al=math.radians(float(sys.argv[1])),math.radians(float(sys.argv[2]))
b=open(W+'vallee.bin','rb').read();l=struct.unpack('<I',b[:4])[0];h=json.loads(b[4:4+l]);n=641
H=np.frombuffer(b,'<u2',n*n,4+l).reshape(n,n)/65535*h['ec']+h['mi']
Z=2;m=(n-1)*Z+1;g=np.arange(m)/Z;G=map_coordinates(H,np.meshgrid(g,g,indexing='ij'),order=1)
K=json.load(open(D+'mesh/murs.json'));T=G.copy()
def poly(P,y):
    q=Image.new('L',(m,m));ImageDraw.Draw(q).polygon([((x+320)*Z,(z+320)*Z) for x,z in P],fill=1);np.maximum(T,np.where(np.array(q)>0,y,-99),out=T)
for nom,x,z,ry,y,lo,p in h['B']:
    c,s=math.cos(ry),math.sin(ry)
    for k in K[nom]:
        P=[(x+a*c+q*s,z-a*s+q*c) for a,q in k['p']];poly(P,y+k['y1']-(k['y1']-k['y0'])*(.45 if k.get('toit') else 0))
A=json.load(open(D+'mesh/arbres.json'));noms=['vert','erable','bambou','saule','pin','chene'];yy,xx=np.mgrid[0:m,0:m]
for e,x,z,s,ry in h['T']:
    mi,ma=A[noms[e]];r=max(ma[0]-mi[0],ma[2]-mi[2])/2*s*.62;top=ma[1]*s;cx,cz=(x+320)*Z,(z+320)*Z;R=int(r*Z)+2;i0,i1,j0,j1=max(0,int(cz)-R),min(m,int(cz)+R+1),max(0,int(cx)-R),min(m,int(cx)+R+1)
    if i1<=i0 or j1<=j0:continue
    d=np.hypot(xx[i0:i1,j0:j1]-cx,yy[i0:i1,j0:j1]-cz)/(r*Z);y0=G[min(m-1,max(0,int(cz))),min(m-1,max(0,int(cx)))];T[i0:i1,j0:j1]=np.maximum(T[i0:i1,j0:j1],np.where(d<1,y0+top*(.55+.42*np.sqrt(np.maximum(0,1-d*d))),-99))
# balayage vers le soleil, en doublant le pas : O(log n)
ux,uz,tg=math.sin(az),math.cos(az),math.tan(al);S=T.copy();d=1.0
while d<900:
    q=map_coordinates(S,[yy+uz*d,xx+ux*d],order=1,cval=-99);S=np.maximum(S,q-tg*d/Z);d*=2
# un point ne se met pas lui-meme a l'ombre
S=map_coordinates(S,[yy+uz*2.2,xx+ux*2.2],order=1,cval=-99)-tg*2.2/Z
S=gaussian_filter(np.maximum(S,-20),.7)[::1,::1].astype('<f2');open(D+"mesh/ombre.raw" if len(sys.argv)<4 else "/dev/null","wb").write(S.tobytes());print(sys.argv[1:],"tout",round(float((S>G+.5).mean()),2),"coeur",round(float((S>G+.5)[340:940,340:940].mean()),2))
Hr=h['riv'];C=np.zeros((160,160,3),'uint8')
R=np.array([p[:2] for p in Hr],float)
for j in range(160):
    for i in range(160):
        x,z=i*4-318,j*4-318;q=np.hypot(R[:,0]-x,R[:,1]-z);k=q.argmin();a,c=R[max(0,k-1)],R[min(len(R)-1,k+1)];v=c-a;v/=np.hypot(*v)+1e-6;f=math.exp(-max(0,q[k]-6)/9);C[j,i]=[128+v[0]*127*f,128+v[1]*127*f,255*f]
Image.fromarray(C).save(D+'tex/courant.png')
