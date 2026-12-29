# Matieres photo CC0 (ambientCG, Poly Haven) -> webp : c = couleur (AO incluse), n = normale xy + rugosite, e = emission, i = pieces a 360, ciel = eclairage de nuit
import sys,os
os.environ['OPENCV_IO_ENABLE_OPENEXR']='0'
import numpy as np,cv2
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
T=sys.argv[1];O=sys.argv[2];S=T+'/src/'
lit=lambda f,g=False:np.asarray(Image.open(f).convert('L' if g else 'RGB').resize((1024,1024),Image.LANCZOS)).astype(np.float32)/255
lin=lambda x:np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4);srgb=lambda x:np.where(x<=.0031308,x*12.92,1.055*np.maximum(x,1e-9)**(1/2.4)-.055)
def sort(a,n,q):Image.fromarray((np.clip(a,0,1)*255+.5).astype(np.uint8)).save(f'{O}/{n}.webp',quality=q,method=5)
def nr(n,r,o):sort(np.dstack([n[...,0],n[...,1],r]),o,93)
M=['MRoad','Msquare_concrete_pavers','Mconcrete_wall_008','Mred_bricks_04','Mbeige_wall_001','MWood','Mcorrugated_iron','Mgrey_roof_tiles','Mfloor_tiles_08','Mdark_wood','Mcontainer_side','Mworn_shutter']
def mat(k):
    i,m=k;c=lin(lit(S+m+'_diff.jpg'))
    if os.path.exists(S+m+'_ao.jpg'):c*=(.35+.65*lit(S+m+'_ao.jpg',1))[...,None]
    l=c.mean(-1,keepdims=True);g=[.35,.5,.5,.8,.6,.5,.35,.5,.6,.3,0,.6][i];c=l+(c-l)*g;c*=.30/c.mean() # moyenne normalisee : la teinte vient du decor
    sort(srgb(np.clip(c,0,1)),f'm{i}_c',86);nr(lit(S+m+'_nor_gl.jpg'),lit(S+m+'_rough.jpg',1),f'm{i}_n')
F=[('018A','018C'),('019A','019C'),('020A','020C'),('017','017'),('021B','021B'),('022B','022B'),('023B','023B'),('024B','024B')]
def fac(k):
    i,(a,e)=k;c=lit(S+f'F{a}_Color.jpg');sort(c,f'f{i}_c',86);nr(lit(S+f'F{a}_NormalGL.jpg'),lit(S+f'F{a}_Roughness.jpg',1),f'f{i}_n');sort(lit(T+f'/f/{e}_Emission.jpg'),f'f{i}_e',86)
I=['warm_restaurant_night','warm_bar','phone_shop','gear_store','witsand_woolshop','comfy_cafe','decor_shop','warm_reception_dinner','hotel_room','lythwood_room','wooden_lounge','newman_cafeteria']
def hdr(n):return cv2.imread(S+n+'.hdr',cv2.IMREAD_UNCHANGED)[...,::-1].astype(np.float32)
def piece(k):
    i,n=k;h=cv2.resize(hdr(n),(1536,768),interpolation=cv2.INTER_AREA);h*=.42/np.exp(np.log(h.mean(-1)+1e-3).mean());h=h*(1+h/9)/(1+h);sort(srgb(h),f'i{i}',84)
def ciel(k):
    n,o=k;h=cv2.resize(hdr(n),(1024,512),interpolation=cv2.INTER_AREA);h*=1/h.mean();h=np.minimum(h,200);sort(np.log2(1+h*16)/12,o,95);print(o,h.max())
with ThreadPoolExecutor(4) as p:
    for f,L in((mat,M),(fac,F),(piece,I)):list(p.map(f,enumerate(L)))
    list(p.map(ciel,[('modern_buildings_night','ciel_ville'),('rooftop_night','ciel_toit'),('billiard_hall','ciel_piece')]))
