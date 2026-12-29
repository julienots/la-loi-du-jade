from habillage import *
D_=pickle.load(open(TMP+'perso.pkl','rb'));v=morpho();H,Q=articulations(v)
for n in NOMS:
    p=fais(n,H,Q);z=dict(np.load(TMP+f'sim_{n}.npz'));e=np.abs(p.R-z['R']).max((1,2));print(n,'os changes:',[OS[i] for i in np.where(e>1e-6)[0]],'depl',np.abs(p.depl-z['depl']).max());z['R'],z['G']=p.R,p.glob();np.savez(TMP+f'sim_{n}.npz',**z);D_['G'][n],D_['R'][n]=z['G'],z['R']
pickle.dump(D_,open(TMP+'perso.pkl','wb'))
