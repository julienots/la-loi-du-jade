"""Lecture des captures de mouvement CMU (BVH). Donnees : mocap.cs.cmu.edu, financees par NSF EIA-0196217.
Repere : Y haut, +Z avant, +X gauche du personnage. Sortie a 30 images/s."""
import numpy as np
from scipy.spatial.transform import Rotation as Ro
D='/tmp/claude-0/s/444875041843/scratchpad/cmu/bvh/'
def lis(nom,pas=4):
    L=open(D+nom+'.bvh').read();h,m=L.split('MOTION');J=[];pile=[];fin=False
    for l in h.split('\n'):
        p=l.split()
        if not p: continue
        if p[0] in('ROOT','JOINT'): J.append(dict(n=p[1],p=pile[-1] if pile else -1));pile.append(len(J)-1);fin=False
        elif p[0]=='End': pile.append(-9);fin=True
        elif p[0]=='}': pile.pop();fin=False
        elif p[0]=='OFFSET':
            if fin: J[pile[-2]]['e']=np.array([float(x) for x in p[1:4]])
            else: J[pile[-1]]['o']=np.array([float(x) for x in p[1:4]])
    M=np.array(m.split('\n',3)[3].split(),float).reshape(-1,3+3*len(J));t0=M[:1];M=np.concatenate([t0,M[1::pas]]);n=len(M);W=np.zeros((n,len(J),3,3));P=np.zeros((n,len(J),3))
    for i,j in enumerate(J):
        R=Ro.from_euler('ZYX',M[:,3+3*i:6+3*i],degrees=True).as_matrix()
        if j['p']<0: W[:,i]=R;P[:,i]=M[:,:3]+j['o']
        else: q=j['p'];W[:,i]=W[:,q]@R;P[:,i]=P[:,q]+W[:,q]@j['o']
    N={j['n']:i for i,j in enumerate(J)};return dict(nom=nom,J=J,N=N,W0=W[0],P0=P[0],W=W[1:],P=P[1:],bout={j['n']:j['e'] for j in J if 'e' in j})
LIENS=[('Hips','LeftUpLeg'),('LeftUpLeg','LeftLeg'),('LeftLeg','LeftFoot'),('LeftFoot','LeftToeBase'),('Hips','RightUpLeg'),('RightUpLeg','RightLeg'),('RightLeg','RightFoot'),('RightFoot','RightToeBase'),('Hips','Spine1'),('Spine1','Neck1'),('Neck1','Head'),('Neck1','LeftArm'),('LeftArm','LeftForeArm'),('LeftForeArm','LeftHand'),('Neck1','RightArm'),('RightArm','RightForeArm'),('RightForeArm','RightHand')]
def cap(c):
    """lacet du bassin, lisse"""
    f=c['W'][:,c['N']['Hips']]@c['W0'][c['N']['Hips']].T@np.array([0,0,1.]);return np.arctan2(f[:,0],f[:,2])
