import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as G
import sys;S=sys.argv[1]+'/';A=np.zeros((1536,2048,4))
for e in range(6):
    for i in range(8):
        a=np.asarray(Image.open(S+f's_{e}_{i}.png').convert('RGBA')).astype(float)/255;l=a[...,:3]**2.2*a[...,3:];w=a[...,3:]
        l=l.reshape(256,4,256,4,3).mean((1,3));w=w.reshape(256,4,256,4,1).mean((1,3));A[e*256:e*256+256,i*256:i*256+256,:3]=(l/np.maximum(w,1e-4))**(1/2.2);A[e*256:e*256+256,i*256:i*256+256,3:]=np.minimum(1,w*1.25)
w=(A[...,3]>.02).astype(float)
for s in(2,8,30):
    k=G(w,s);f=np.stack([G(A[...,c]*w,s)/np.maximum(k,1e-5) for c in range(3)],-1);z=(w<.5)&(k>1e-3);A[z,:3]=f[z];w[z]=1
Image.fromarray((np.clip(A,0,1)*255).astype('uint8')).save('/home/user/jade-godot/tex/silhouettes.png')
