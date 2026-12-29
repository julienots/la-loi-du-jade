from essai import *;from poses import *
nom=sys.argv[1];vue=sys.argv[2];nettoie();v=morpho();fb=BASE['nf']==0;H,Q=articulations(v);p=fais(nom,H,Q);G=p.glob();K,W=poids4(poids());b=peau(vers(v),K,W,G);k=np.unique(BASE['f'][fb]);z=b[k,2].min()
print(nom,'sol',{c:round(b[k][(W[k]*np.isin(K[k],[IB['foot.'+c]])).sum(1)>.5][:,2].min()-H[IB['foot.L']][2]+.0,3) for c in'LR'},'min',z.round(3))
o,_=maille('corps',b,BASE['f'][fb],mat=matiere('g',coul=(.45,.33,.27),rug=.55));o.modifiers.new('s','SUBSURF').render_levels=1
bpy.ops.mesh.primitive_plane_add(size=20,location=(0,0,z));fond((.35,.35,.38));c=(0,-.1,.08)
lampe((-2,-3,2.4),c,(1.5,1.5),130);lampe((2.4,1,2),c,(1,2),110)
L={'av':((.9,-4.3,.45),c,58),'cote':((4.2,-1.4,.4),c,58),'main':((.5,-1.55,.75),tuple(G[IB['wrist.L']][:3,:3]@H[IB['wrist.L']]+G[IB['wrist.L']][:3,3]),70)}[vue];cam(*L)
rend(f'/tmp/claude-0/s/444875041843/scratchpad/p_{nom}_{vue}.png',430,470,10)
