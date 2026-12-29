from essai import *;from poses import *
nom,vue=sys.argv[1:3];nettoie();TMP='/tmp/claude-0/s/444875041843/scratchpad/perso/';v=morpho();z=np.load(TMP+f'sim_{nom}.npz');P=np.load(TMP+'patrons.npz');K,W=poids4(poids());b=peau(vers(v),K,W,z['G']);F=BASE['f'][BASE['nf']==0]
maille('corps',b,F,mat=matiere('p',coul=(.45,.3,.22)));maille('pant',z['pant'],P['pant_f'],mat=matiere('n',coul=(.05,.05,.06),rug=.8));maille('veste',z['veste'],P['veste_f'],mat=matiere('r',coul=(.4,.03,.02),rug=.6))
c=(0,-.05,.1);fond((.3,.3,.32));lampe((-2,-3,2),c,(1,1),130);lampe((2.2,1.6,2),c,(1,2),130);bpy.ops.mesh.primitive_plane_add(size=20,location=(0,0,b[np.unique(F),2].min()))
cam(*{'av':((1.2,-3.6,.5),c,62),'dos':((-1.7,3.2,.5),c,62)}[vue]);rend(f'/tmp/claude-0/s/444875041843/scratchpad/s_{nom}_{vue}.png',640,700,12)
