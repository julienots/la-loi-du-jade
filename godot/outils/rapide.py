# Depaquette les gestes en flottants prets a l'emploi : chargement instantane sur telephone
import numpy as np,json
D='/home/user/jade-godot/mesh/';j=json.load(open(D+'gestes.json'));n=len(j['os']);b=np.fromfile(D+'gestes.bin','<i2');L=[];o=0
for k,c in j['clips'].items():
    if k.startswith('e_') and k not in('e_touche1','e_touche2','e_mort'):continue
    f=int(c['f']);q=b[int(c['o']):int(c['o'])+f*n*4].reshape(f,n,4).astype('f4')/32767
    s=np.sign((q[1:]*q[:-1]).sum(-1));s[s==0]=1;q[1:]*=np.cumprod(s,0)[...,None];c['r']=o;o+=q.nbytes;L.append(q.tobytes())
open(D+'gestes_f.bin','wb').write(b''.join(L));json.dump(j,open(D+'gestes.json','w'),separators=(',',':'))
h=json.load(open(D+'allure.json'));N=int(h['n']);no=len(h['os']);q=np.fromfile(D+'allure.bin','<i2',N*no*4).reshape(N,no,4).astype('f4')/32767;q.transpose(1,0,2).tofile(D+'allure_f.bin');print(o,q.nbytes)
