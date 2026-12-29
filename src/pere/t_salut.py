from essai import *;from poses import *
nettoie();v=morpho();fb=BASE['nf']==0;H,Q=articulations(v);p=fais(sys.argv[1],H,Q);K,W=poids4(poids());G=p.glob();b=peau(vers(v),K,W,G);o,_=maille('c',b,BASE['f'][fb],mat=matiere('g',coul=(.5,.35,.28)));o.modifiers.new('s','SUBSURF').render_levels=1
X=lambda n:(G[IB[n]]@np.r_[H[IB[n]],1])[:3]
c=(X('finger3-1.L')+X('finger3-1.R'))/2 if sys.argv[1]=='salut' else X('finger3-1.'+(sys.argv[3] if len(sys.argv)>3 else 'L'));print(X('finger3-1.R')-X('finger3-1.L'))
vu={'0':(.0,-.75,.12),'1':(.55,-.45,.25),'2':(-.55,-.4,.1)}[sys.argv[2]];fond((.35,.35,.38));lampe(tuple(c+np.array([-.6,-.9,.9])),tuple(c),(.5,.5),18);cam(tuple(c+vu),tuple(c),48);rend(f'/tmp/claude-0/s/444875041843/scratchpad/h{sys.argv[2]}.png',480,440,10)
