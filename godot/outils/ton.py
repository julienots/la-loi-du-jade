# Table de couleurs 33x33x33 : la courbe exacte de l'image finale du jeu web, derriere le Reinhard du moteur (blanc 12)
import numpy as np,sys
from PIL import Image
N=33;W=12.
def lut(nl):
    x=np.linspace(0,1,N);y=np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4);c=W*W/2*(-(1-y)+np.sqrt((1-y)**2+4*y/W/W))
    B,G,R=np.meshgrid(c,c,c,indexing='ij');C=np.stack([R,G,B],-1)
    m=lambda *a:np.array(a).reshape(3,3).T
    A=m(.6274,.0691,.0164,.3293,.9195,.0880,.0433,.0113,.8956);Bm=m(1.6605,-.1246,-.0182,-.5876,1.1329,-.1006,-.0728,-.0083,1.1187)
    I=m(.856627153,.137318973,.111898213,.095121241,.761241991,.076799419,.048251606,.101439036,.811302368);S=m(1.127100582,-.141329763,-.141329763,-.110606643,1.157823702,-.110606643,-.016493939,-.016493939,1.251936407)
    L=np.array([.2126,.7152,.0722]);C=C@A.T@I.T;C=np.clip((np.log2(np.maximum(C,1e-10))+12.47393)/16.5,0,1);X=C*C;Y=X*X;C=15.5*Y*X-40.14*Y*C+31.96*Y-6.868*X*C+.4298*X+.1191*C-.00232
    l=(C@L)[...,None];C=np.maximum(C,0)**1.42;C=l+(C-l)*1.34;C=np.maximum(C@S.T,0)**2.2;C=np.clip(C@Bm.T,0,1)
    l=(C@L)[...,None];C=l+(C-l)*1.06;C[...,1]-=np.maximum(0,C[...,1]-np.maximum(C[...,0],C[...,2]))*.55*nl
    C=C+(C*[.93,1,1.08]-C)*(1-l)*.35;C=C+(C*[1.04,1,.95]-C)*l*.5;C=np.maximum(C,0)**(1/2.2);C=np.maximum(C-.028,0)*1.03;C=C+(C*C*(3-2*C)-C)*.22;return np.clip(C,0,1)
if __name__=='__main__':
    for n,nl in(('ton',0),('ton_nuit',1)):
        a=lut(nl);im=np.concatenate(list(a),1);Image.fromarray((im*255+.5).astype('u1')).save(f'/home/user/jade-godot/tex/{n}.png')
        open(f'/home/user/jade-godot/tex/{n}.png.import','w').write('''[remap]
importer="3d_texture"
type="CompressedTexture3D"
[params]
compress/mode=0
compress/high_quality=false
compress/lossy_quality=0.7
compress/hdr_compression=1
compress/channel_pack=0
mipmaps/generate=false
mipmaps/limit=-1
slices/horizontal=33
slices/vertical=1
''')
