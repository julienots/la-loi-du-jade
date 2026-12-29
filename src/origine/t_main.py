from essai import *;from poses import *
nettoie();v=morpho();fb=BASE['nf']==0;H,Q=articulations(v);p=Pose(H,Q);print(poing(p,'R'));doigts(p,'L',**(PLAT if sys.argv[1]=='1' else OUVERT));K,W=poids4(poids());b=peau(vers(v),K,W,p.glob())
SK=D+'skins/textures/young_lightskinned_male_diffuse3.png';o,_=maille('corps',b,BASE['f'][fb],BASE['uv'],BASE['fuv'][fb],matiere('peau',SK,rug=.45,sss=.2,teinte=(.93,.82,.70)));o.modifiers.new('s','SUBSURF').render_levels=2
fond((.35,.35,.38));S='/tmp/claude-0/s/444875041843/scratchpad/'
j=int(sys.argv[1]);c='R' if j<3 else 'L';w=H[IB['finger3-1.'+c]];n=normale_paume(p,c);d=n_(w-H[IB['wrist.'+c]]);l=np.cross(n,d);vue=[n*.4+d*.12,l*.4+n*.15,-l*.4+n*.15,n*.4][j] if j else n*.45
lampe(tuple(w+vue*2+np.array([.3,-.3,.8])),tuple(w),(.4,.4),12);cam(tuple(w+vue),tuple(w-d*.02),60);rend(S+f'h{j}.png',430,430,12)
