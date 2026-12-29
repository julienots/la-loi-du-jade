from essai import *
nettoie();v=morpho();fb=BASE['nf']==0;SK=D+'skins/textures/middleage_lightskinned_male_diffuse2.png'
o,_=maille('corps',vers(v),BASE['f'][fb],BASE['uv'],BASE['fuv'][fb],matiere('peau',SK,rug=.45,sss=.25,teinte=(.93,.82,.70)));o.modifiers.new('s','SUBSURF').render_levels=1
for d,n,t,al in(('eyes/high-poly','high-poly',D+'eyes/materials/brown_eye.png',True),('eyebrows/eyebrow001','eyebrow001',D+'eyebrows/eyebrow001/eyebrow001.png',True),('eyelashes/eyelashes01','eyelashes01',D+'eyelashes/eyelashes01/eyelashes01.png',True),('hair/short01','short01',D+'hair/short01/short01_diffuse.png',True)):
    a=accessoire(d,n,v);maille(n,vers(a['v']),a['f'],a['uv'],a['fuv'],matiere(n,t,rug=.3 if 'eye'==d[:3] else .5,alpha=al))
fond((.25,.25,.27));Z=.80
if sys.argv[1]=='face':
    lampe((-.7,-1,1.4),(0,0,Z),(.5,.5),14,(1,.95,.9));lampe((.9,.3,1.1),(0,0,Z),(.3,.6),14,(.8,.88,1));cam((.0,-1.1,.80),(0,0,.795),85);rend('/tmp/claude-0/s/444875041843/scratchpad/f1.png',560,640,24)
elif sys.argv[1]=='trois':
    lampe((-.7,-1,1.4),(0,0,Z),(.5,.5),14,(1,.95,.9));lampe((.9,.3,1.1),(0,0,Z),(.3,.6),14,(.8,.88,1));cam((.75,-.85,.82),(0,-.02,.795),85);rend('/tmp/claude-0/s/444875041843/scratchpad/f2.png',560,640,24)
else:
    lampe((-2,-3,2),(0,0,0),(1.5,1.5),160);lampe((2,1.5,2),(0,0,0),(1,2),120);cam((1.6,-4.4,.1),(0,0,.02),60);rend('/tmp/claude-0/s/444875041843/scratchpad/f3.png',620,640,20)
