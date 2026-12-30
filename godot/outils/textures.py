# Textures du jeu -> fichiers sources Godot (compressees ensuite en ASTC par le moteur)
import struct,json,io,os,sys
import numpy as np
from PIL import Image
W='/home/user/la-loi-du-jade/web/data/';D='/home/user/jade-godot/tex/'
b=open(W+'images.bin','rb').read();l=struct.unpack('<I',b[:4])[0];h=json.loads(b[4:4+l]);o=4+l
im=lambda n:Image.open(io.BytesIO(b[o+h[n][0]:o+h[n][0]+h[n][1]]))
if len(sys.argv)>1:
    print({k:im(k).size for k in h if k[0]=='v' or k in('feuillage','ciel_piece')});sys.exit()
for q in 'cn':
    A=Image.new('RGB',(4096,4096))
    for i in range(16):A.paste(im(f'v{i}_{q}').convert('RGB').resize((1024,1024),Image.LANCZOS),((i%4)*1024,(i//4)*1024))
    A.save(D+f'val_{q}.png')
im('feuillage').convert('RGBA').save(D+'feuillage.png')
for n in['duan_peau','peau_n','brocart','brocart_n','brocart_r','dragon','toile','toile_n','oeil','poils','anneaux_c','anneaux_n','anneaux_d','plan']+[f'atlas_{k}' for k in('sbire','lame','colosse','tireur')]+[f[:-5] for f in os.listdir(W) if f.startswith('peau_') and f.endswith('.webp') and f!='peau_n.webp']:
    i=Image.open(W+n+'.webp');i.save(D+n+'.png')
for n in('val_a','val_b'):Image.open(W+n+'.png').convert('RGBA').save(D+n[:3]+'_'+n[4]+'.png')
# bruit repetable : R doux, G fin, B tres fin, A relief d'eau
rng=np.random.default_rng(5);N=512
def f(lo,hi):
    F=np.fft.fft2(rng.standard_normal((N,N)));k=np.hypot(*np.meshgrid(np.fft.fftfreq(N)*N,np.fft.fftfreq(N)*N));r=np.real(np.fft.ifft2(F*np.where((k>=lo)&(k<=hi),1/np.maximum(k,1)**1.1,0)));r=(r-r.mean())/r.std();return np.clip(.5+r*.19,0,1)
Image.fromarray((np.dstack([f(2,24),f(12,90),f(50,220),f(6,60)])*255).astype('uint8')).save(D+'bruit.png')
