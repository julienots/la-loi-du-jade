# Le reste du jeu : tenues, interieurs, objets, coffre, voix
import struct,json,io,os,sys,base64,shutil
import numpy as np
from PIL import Image
W='/home/user/la-loi-du-jade/web/data/';R='/home/user/jade-godot/';D=R+'tex/';DU=sys.argv[1]
b=open(W+'images.bin','rb').read();l=struct.unpack('<I',b[:4])[0];h=json.loads(b[4:4+l]);o=4+l
im=lambda n:Image.open(io.BytesIO(b[o+h[n][0]:o+h[n][0]+h[n][1]]))
def grille(noms,nx,ny,t,f,mode='RGB'):
    A=Image.new(mode,(nx*t,ny*t))
    for i,n in enumerate(noms):
        q=im(n).convert(mode);A.paste(q if q.size==(t,t) else q.resize((t,t),Image.LANCZOS),((i%nx)*t,(i//nx)*t))
    A.save(D+f+'.png')
for k in('lan','mei','kai','gao','passant','passante','ancien'):Image.open(W+f'atlas_{k}.webp').save(D+f'atlas_{k}.png')
grille([f'm{i}_c' for i in range(12)],4,3,1024,'mat_c');grille([f'm{i}_n' for i in range(12)],4,3,512,'mat_n')
# objets : seulement les couches des modeles poses
B=open(W+'objets.bin','rb').read();l=struct.unpack('<I',B[:4])[0];H=json.loads(B[4:4+l]);O=4+l
us={a[0] for a in json.load(open(DU+'/objets.json'))};cs=set()
for m in H['L']:
    if m['nom'] in us:cs|=set(np.frombuffer(B,'u1',m['n'],O+m['c']).tolist())
cs=sorted(cs);json.dump({str(c):i for i,c in enumerate(cs)},open(DU+'/couches.json','w'))
grille([f'o/{c}_c' for c in cs],6,5,512,'obj_c','RGBA');grille([f'o/{c}_n' for c in cs],6,5,512,'obj_n')
# panorama de nuit des pieces, en vraie lumiere (Radiance)
a=np.asarray(im('ciel_piece').convert('RGB').resize((512,256),Image.BOX)).astype('f8')/255;a=(2**(a*12)-1)/16*.42;mx=np.maximum(a.max(-1),1e-9);e=np.ceil(np.log2(mx));m=a/(2**e)[...,None]*256
open(D+'ciel_piece.hdr','wb').write(b'#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y 256 +X 512\n'+np.dstack([np.clip(m,0,255),e+128]).astype('u1').tobytes())
d=json.load(open(DU+'/dump.json'))
def url(u,n):Image.open(io.BytesIO(base64.b64decode(u.split(',')[1]))).save(D+n+'.png')
for k,v in d['tx'].items():url(v,'coffre_'+k)
for k in('g1','g2','g3','g35','g4'):url(d[k],'grav_'+k)
v=open(W+'voix.bin','rb').read();l=struct.unpack('<I',v[:4])[0];V=json.loads(v[4:4+l]);open(R+'mesh/voix.json','w').write(json.dumps(V,ensure_ascii=False));open(R+'mesh/voix.bin','wb').write(v[4+l:])
print(cs,[Image.open(D+n+'.png').size for n in('coffre_laC','coffre_laR','coffre_br','grav_g1','grav_g4','obj_c')],len(V))
