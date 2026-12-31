# Teinte de l'herbe, cuite une fois pour toutes avec le bruit exact du jeu web : rgb = racine de la couleur x2, a = hauteur des touffes
import numpy as np
from PIL import Image
g=12345;D=np.zeros(65536)
for i in range(65536):g=(g*16807)%2147483647;D[i]=g/2147483647
D=D.reshape(256,256)
def n2(x,y):
    i=np.floor(x);j=np.floor(y);f=x-i;h=y-j;f=f*f*(3-2*f);h=h*h*(3-2*h);i=i.astype(int);j=j.astype(int);q=lambda a,b:D[b%256,a%256]
    return (q(i,j)*(1-f)+q(i+1,j)*f)*(1-h)+(q(i,j+1)*(1-f)+q(i+1,j+1)*f)*h
fb=lambda x,y:n2(x,y)*.5+n2(x*2.1+7,y*2.1+7)*.27+n2(x*4.6+3,y*4.6+3)*.23
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
N=1024;u=(np.arange(N)+.5)/N*641-320.5;X,Y=np.meshgrid(u,u)
a=fb(X*.021,Y*.021);b=n2(X*.11+9,Y*.11+9);c=n2(X*.45,Y*.45)
m=lambda p,q,t:np.array(p)*(1-t[...,None])+np.array(q)*t[...,None]
k=m((.098,.134,.040),(.205,.196,.076),ss(.34,.66,a));t=ss(.55,.85,b)*.6;k=k*(1-t[...,None])+np.array((.058,.100,.034))*t[...,None];k*=(.82+.36*c)[...,None]
gd=n2(X*.12+3,Y*.12+3);o=np.concatenate([np.sqrt(k*2),gd[...,None]],-1);print(o.min((0,1)),o.max((0,1)));Image.fromarray((np.clip(o,0,1)*255+.5).astype('u1'),'RGBA').save('/home/user/jade-godot/tex/teinte.png')
# zones de fleurs (r) et leur couleur (g)
Image.fromarray((np.stack([n2(X*.05+31,Y*.05+31),n2(X*.021+77,Y*.021+77),n2(X*.17+9,Y*.17+9)],-1)*255+.5).astype('u1')).save('/home/user/jade-godot/tex/zones.png')
