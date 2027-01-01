# Duan Kuo : deplacement, combat, anneaux
class_name Heros
const COUPS:=["coup1","coup2","coup1b","coup2b","coup5","coup6","coup7","coup8","coup3","coup4","coup3b","coup4b","coup9","coup10","coup11","coup12","coup13"]
const DEG:=[0,17,17,20,30]
var J:Jeu;var p:Corps;var a:Anneaux;var vx:=0.0;var vz:=0.0;var vy:=0.0;var sx:=0.0;var sz:=0.0;var vit:=0.0;var etat:="libre";var te:=0.0;var sol:=true;var pv:=120.0;var pvm:=120.0;var en:=100.0;var enm:=100.0;var inv:=0.0;var combo:=0;var dernier:=9.0;var guide:=false;var tG:=0.0;var parti:=false;var r:=.34
var cib=null
# un homme qui marche fait 5 km/h, qui trotte 12, un homme qui court fort 20 km/h ; les captures sont a ces allures
const MARCHE:=1.38;const TROT:=3.2;const COURSE:=5.5
var ex=null
var imp:=.2;var por:=1.2;var tou:="wrist.R";var porte:=false;var vus:=[];var saut2:=0;var tl:=0.0;var tS:=0.0;var tE:=0.0;var tO:=0.0;var tamp:=0.0;var tB:=0.0;var roule:=false;var elan_:=0.0;var vs0:=7.6;var planant:=false;var grimpe:=false;var tg:=0.0;var tr:=0.0;var na:=0;var pf:=0;var cp:=1.0;var y0:=0.0;var ux:=0.0;var uz:=0.0;var repos:=0.0;var sang:=0.0;var trace:=false;var arme_:=true;var rage:=0.0;var dit_:=false;var po:Pouvoirs;var vi:Violets;var tV:=0.0;var ft:={}
func _init(j:Jeu)->void:
	J=j;p=Corps.new("duan");J.add_child(p);p.solf=func(x,z,y):return J.C.sol(x,z,y,.34)
	p.joue("repos",0);p.maj(0);a=Anneaux.new(p);J.add_child(a);a.pose(0,Vector3.ZERO)
	for d in a.d:for q in d.h.size():d.h[q]=d.x
	a.mur=func(u,v):return J.C.rayon(u,v,.03)
	a.sur_mur.connect(func(x,d):
		if J.t-d.tm>.12:d.tm=J.t;J.fx.gerbe(x,7,Vector3.ZERO,3.5);J.son("ricochet",x,.5))
	a.depart.connect(func(d):J.son("sort",d.x,.45,1+d.k*.06);p.encaisse(d.c,-.22))
	a.retour.connect(func(d,plein):
		J.son("claque",d.x,.8 if plein else .45,(.92 if plein else 1.1)+d.k*.05);p.encaisse(d.c,1.15 if plein else .62);var x:Vector3=d.x;var ax:Vector3=a.ra[d.c].ax
		for q in(16 if plein else 7):var w:=Vector3(randf()-.5,randf()-.5,randf()-.5).cross(ax).normalized();var v:=1.4+randf()*2.6;J.fx.un(x+w*.045,w*v-Vector3(ax.x*1.2,-.5,ax.z*1.2),.18+randf()*.3,.004+randf()*.005,0,Vector3(3,1.3,.35),6)
		J.pu.lueur(x,5.2 if plein else 3.2,.22 if plein else .176);J.vibre(28 if plein else 9)
		if plein:J.secoue(.05);J.pu.bulle(x,.7,.22,.03);J.pu.arc(x,a.ra[d.c].K,.14,.7))
	a.touche.connect(J.coupe_anneau)
	a.trace_finie.connect(func():J.trait_fini(false))
	po=Pouvoirs.new(self)
func pos()->Vector3:return p.position
# les dix et les quatre violets obeissent ensemble. Chaque jeu a sa reserve : celui qui est a sec rentre, l'autre continue
func violets(x:=0.0)->bool:return vi.peut()and vi.n=="" and vi.jauge>=x
func reserve(x:float)->bool:return en>=x or violets(x)
# rayon, faille, jugement : tant qu'ils durent, son corps leur appartient
func tenu()->bool:return etat=="violet" and vi.n in["rayon","faille","jugement"]
# un seul bouton, deux pouvoirs : le corps va au geste qui en a besoin, l'autre jeu part seul
func pouvoirs()->void:
	var o:bool=po.n=="" and en>=po.cout();var w:bool=violets(vi.pv.cout())
	if not o and not w:
		if po.n=="":J.vide()
		return
	if o:po.corps=not(w and vi.pv.besoin());o=po.lance()
	if w:
		vi.pv.corps=vi.pv.besoin()or not o and etat!="pouvoir"
		if vi.pv.corps and po.n!="":po.corps=false
		vi.pv.lance()
func pouvoir_violet()->void:
	# lance seul, il prend le corps ; les dix finissent sans lui ce qu'ils ont commence
	if vi.n=="":
		vi.pv.corps=etat!="pouvoir" or vi.pv.besoin()
		if vi.pv.corps and etat=="pouvoir" and vi.jauge>=vi.pv.cout():po.corps=false
	vi.pv.lance()
func place_(x:Vector3,ry:float)->void:p.position=x;p.rotation.y=ry;p.pinit=false;y0=ry;vx=0;vz=0;vy=0
func place(x:Vector3,ry:=0.0)->void:
	p.position=x;p.rotation.y=ry;vx=0;vz=0;vy=0;p.pinit=false;y0=ry;p.bras=0;if etat in["franchit","pouvoir","violet"]:va("libre")
	ft={};po.vide();p.main("L",Vector3.ZERO,0);p.main("R",Vector3.ZERO,0);if guide or a.guide or a.tc!=null or vi!=null and vi.tc!=null:guide=false;trace=false;a.tout_bras();p.sur=null
	if vi!=null:vi.vide();vi.place()
func armer(v:bool)->void:arme_=v;a.visible=v
func stop()->void:arret();sx=0;sz=0;vit=0
func colere(q:float)->void:
	if J.dragon.on or not arme_ or etat=="mort":return
	var v:=rage;rage=minf(100,rage+q);if v<100 and rage>=100:
		J.son("charge",pos(),.8);if not dit_:dit_=true;J.aide("[R|Dragon] libère le dragon des dix anneaux");J.apres(6,func():J.aide())
func dragon()->void:
	J.trait_coupe()
	if rage<100 or J.dragon.on or not arme_ or J.calme:return
	if guide:lache_guide()
	rage=0;va("dragon","onde",.1,{"force":true,"vit":.72});inv=1.7;J.ralenti(.45,.55);J.dragon.lance()
func va(e:String,geste:="",fondu:=.18,o:={})->void:
	etat=e;te=0
	if geste!="":p.joue(geste,fondu,o)
static func lis(x:float,y:float,k:float,dt:float)->float:return x+(y-x)*(1-exp(-dt*k))
func dirv()->Vector3:
	var c:=J.cmd
	if c.x==0 and c.y==0:return Vector3(sin(p.rotation.y),0,cos(p.rotation.y))
	var y:float=J.cy;return Vector3(-c.x*cos(y)+c.y*sin(y),0,c.x*sin(y)+c.y*cos(y)).normalized()
func choisit()->String:
	var P:=pos();var e=cib;var d:=Vector2(e.pos().x-P.x,e.pos().z-P.z).length() if e!=null else 1.6;var av:String=Base.clips[vus[-1]].touche if vus.size() and combo>1 else "";var bas:bool=e!=null and(e.etat=="sol" or e.pos().y<P.y-.35);var b:=1e9;var n:="coup1"
	for k in COUPS:
		var c:Dictionary=Base.clips[k];var pied:bool=c.touche[0]=="f";var s:=randf()*.75+absf(minf(d,2.2)-c.portee*(1.12 if pied else .95))*.7
		if vus.has(k):s+=3
		if combo==4 or(combo==1 and(d>2.1 or vit>4.2)):s+=0.0 if pied else 2.0
		elif pied:s+=.55 if combo==3 else 1.5
		if av!="" and av.right(1)==String(c.touche).right(1) and pied==(av[0]=="f"):s+=1.2
		if bas and not pied:s+=1
		if s<b:b=s;n=k
	vus.append(n)
	if vus.size()>4:vus.pop_front()
	return n
func contacte(e)->void:p.contact=null if e==null else {"t":0.0,"im":imp,"os":tou,"cible":func():return e.p.os("spine03" if tou[0]=="f" else "spine01",Vector3(0,.04,.1)) if is_instance_valid(e) and is_instance_valid(e.p) else null}
func coup()->void:
	combo=combo%4+1 if dernier<.75 else 1;cib=J.vise_proche(dirv(),pos(),3.8);var n:=choisit();var c:Dictionary=Base.clips[n];porte=false;va("coup",n,.13,{"force":true,"vit":1.12});vi.tcomb=0;tou=c.touche;imp=c.impact/1.12;por=c.portee;contacte(cib);J.son("geste",pos(),.5,randf_range(.95,1.1))
func lourd()->void:cib=J.vise_proche(dirv(),pos(),6);porte=false;va("lourd","lourd",.22,{"force":true,"vit":1.05});var c:Dictionary=Base.clips.lourd;imp=c.impact/1.05;por=c.portee;tou=c.touche;contacte(cib);a.figure("poing",{"im":imp,"T":imp+.24,"os":"foot.L"});J.son("geste",pos(),.6,.7);combo=0
func execute(e)->void:ex=e;porte=false;var d:Vector3=e.pos()-pos();p.tourne(atan2(d.x,d.z),.08);va("exec","exec",.12,{"force":true,"vit":.9});tou=Base.clips.exec.touche;imp=Base.clips.exec.impact/.9;por=1.45;inv=1.4;J.ralenti(.35,.7);e.etat="touche";contacte(e)
func esquive()->void:
	var d:=dirv();roule=J.cmd.x!=0 or J.cmd.y!=0
	if roule:p.tourne(atan2(d.x,d.z),.05)
	if guide:lache_guide()
	va("esquive","esquive" if roule else "esquive_ar",.13,{"force":true,"vit":1.12 if roule else 1.1});inv=.52 if roule else .42;J.son("geste",pos(),.4,1.3);J.fx.eau(pos(),6)
func onde()->void:
	if J.dragon.on or not arme_:return
	if en<28:J.vide();return
	en-=28;porte=false
	if guide:lache_guide()
	va("onde","onde",.08,{"force":true,"vit":1.15});imp=Base.clips.onde.impact/1.15;inv=.5;a.figure("onde",{"im":imp,"R":6.5+J.am("onde")*1.8,"T":imp+.5,"ech":1.6});J.cadre({"T":1.5,"d":1.5,"y":-.42,"p":-.06,"f":9.0});J.pu.charge=imp;J.pu.blocs(pos(),22,1.5,7,imp,.8);J.S.ton({"f":46,"f2":150,"v":.5,"d":imp})
func souffle(R:float,dg:float,f:=1.0)->void:
	R+=J.am("onde")*1.8;dg+=J.am("onde")*8;var P:=pos()
	if a.fg==null or a.fg.n!="onde":a.figure("onde",{"im":.001,"R":R,"T":.46})
	J.fx.onde(P,R,.6);J.pu.seisme(P,R,minf(1.3,R/6.5));J.souffle(P,R*1.15,8.5);J.herbe_onde(P,R*1.9);J.vie.tourbillon(P,1.2);J.son("onde",P,1);J.S.bruit({"f":240,"f2":46,"q":.6,"v":.8,"d":1.1});J.secoue(.55);J.gel=.09;J.ralenti(.35,.35);J.casse(P,R,40)
	for d in a.d:d.flash=1
	if R>6:
		# seconde secousse, plus lente : un mur de poussiere et des eclats qui montent
		J.apres(.13,func():J.fx.onde(P,R*1.35,.8);J.pu.bulle(P+Vector3(0,.8,0),R*1.5,.6,.05);J.secoue(.32);J.pu.blocs(P,16,R*.45,3.4,.0,.9))
		for i in 12:var g:=i/12.0*TAU;J.pu.arc(P+Vector3(cos(g)*.5,.1,sin(g)*.5),P+Vector3(cos(g)*R*.7,.08,sin(g)*R*.7),randf_range(.22,.5),1.6)
		for i in 22:var g:=randf()*TAU;var q:=randf_range(1,R*.8);J.fx.un(P+Vector3(cos(g)*q,.1,sin(g)*q),Vector3(cos(g)*1.5,randf_range(4,9),sin(g)*1.5),randf_range(.5,1.1),randf_range(.010,.020),0,Vector3(3,1.3,.32),6)
	for e in J.E.duplicate():
		var v:Vector3=e.pos()-P;var l:=Vector2(v.x,v.z).length()
		if e.vivant and l<R and absf(v.y)<3:e.touche(dg*(1-.4*l/R),Vector3(v.x,0,v.z).normalized(),f*(1.25-.5*l/R),1.6);e.effraie(.16)
func debut_guide()->void:
	if not arme_ or J.dragon.on or trace:return
	J.trait_coupe()
	if tenu():return
	if not reserve(8):J.vide();return
	guide=true;tG=0;parti=false;p.couche("doigt_lance",.14)
func lache_guide()->void:
	guide=false;p.tient("")
	if a.guide:a.rappel()
	if vi.guide:vi.rappel()
func blesse(dg:float,dir:Vector3,src)->int:
	if etat=="mort":return 0
	if inv>0:
		if etat=="esquive" and te<.26:J.ralenti(.3,.45);en=minf(enm,en+12);J.message("Esquive parfaite")
		return 0
	if etat=="parade":
		p.tourne(atan2(-dir.x,-dir.z),.035);var x:=pos()-dir*.6+Vector3(0,1.2,0);J.fx.gerbe(x,16,-dir+Vector3(0,.3,0),5);J.pu.bulle(x,1.5,.26,.07);J.pu.lueur(x,24,.25);J.son("parade",x,.8)
		for d in a.d:d.flash=1
		if te<.30:
			colere(12)
			J.ralenti(.25,.4);J.secoue(.15);J.pu.bulle(x,4,.5,.09);J.souffle(pos(),3,5);en=minf(enm,en+18);J.message("Parade parfaite")
			if src!=null and src.vivant and src.pos().distance_to(pos())<3:src.touche(12,-dir,1);src.effraie(.15)
			return 2
		en=maxf(0,en-dg*.6);J.secoue(.08)
		if en<=0:va("libre")
		return 1
	colere(dg*.5);pv-=dg*J.clem*J.dif;sang=1.0 if dg>0 else 0.0;var y:=p.rotation.y;p.choc(dir.x*cos(y)-dir.z*sin(y),dir.x*sin(y)+dir.z*cos(y),3.2+dg*.1);repos=0;J.secoue(.12);J.cq+=dir*.16;J.son("coup",pos(),.8,.9);J.vibre(60)
	if pv<=0:pv=0;arret();va("mort","e_mort",.08,{"force":true});J.defaite();return 0
	if etat not in["lourd","onde","exec","dragon","pouvoir","franchit","violet"]and sol and not guide:va("touche","e_touche1" if randf()<.5 else "e_touche2",.05,{"force":true,"vit":1.3});vx=dir.x*2;vz=dir.z*2
	return 0
func arret()->void:
	if guide:lache_guide()
	vx=0;vz=0
func cote(k:float)->float:
	if not sol:return 0
	var P:=pos();var y:=p.rotation.y;var s:=sin(y)*.45;var c:=cos(y)*.45;return clampf((J.C.sol(P.x+s,P.z+c,P.y+.4,.5)-J.C.sol(P.x-s,P.z-c,P.y+.4,.5))/.9*.26,-.07,.15)*k
func racine(k:float,dt:float,f:=1.0)->void:var v:=p.rm;var y:=p.rotation.y;vx=lis(vx,(v.y*sin(y)+v.x*cos(y))*f,k,dt);vz=lis(vz,(v.y*cos(y)-v.x*sin(y))*f,k,dt)
func pivote(y:float,k:float,dt:float)->void:p.rotation.y+=angle_difference(p.rotation.y,y)*(1-exp(-dt*k))
func foulee(v:float)->void:var P:=pos();J.pas(P,v);cp=-cp;var q:=minf(1.6,v/3.4);J.cq.y-=.011*q;J.crv+=cp*.034*q
func maj(dt:float)->void:
	var c:=J.cmd;var P:=pos()
	if etat=="cine":_cine(dt);return
	te+=dt;dernier+=dt;inv=maxf(0,inv-dt);sang=maxf(0,sang-dt*1.6);repos+=dt
	if repos>4 and etat!="mort":pv=minf(pvm,pv+dt*(4 if J.combat else 16))
	if not guide and not trace:en=minf(enm,en+dt*(7 if J.combat else 16))
	tamp=maxf(0,tamp-dt);tE=maxf(0,tE-dt);tO=maxf(0,tO-dt);tV=maxf(0,tV-dt);tS=maxf(0,tS-dt);tB=maxf(0,tB-dt)
	if not J.libre:tamp=0;tE=0;tO=0;tV=0;tS=0;tB=0
	if J.libre and c.presse("frappe"):tamp=.32
	if J.libre and c.presse("esquive"):tE=.2
	if J.libre and c.presse("saut"):tS=.15
	if J.libre and c.presse("guide"):tB=.7
	if tl>0:tl+=dt
	var D:=dirv();var am:=0.0 if trace else minf(1,Vector2(c.x,c.y).length()) if J.libre else 0.0;var court:bool=am>.1 and c.sprint
	var annul:=etat in["libre","parade"]or(etat=="coup" and te>imp+(.24 if combo>2 else .10))or(etat=="lourd" and te>imp+.18)or(etat=="esquive" and te>(.5 if roule else .3))or(etat=="pouvoir" and po.libre)or(etat=="onde" and te>imp+.26)
	if sol and etat!="mort" and not trace:
		if tE>0 and(annul or etat=="coup" or(etat=="touche" and te>.12))and etat!="esquive":tE=0;esquive()
		elif annul and arme_ and rage>=100 and J.libre and c.presse("dragon"):dragon()
		elif tO>0 and arme_ and etat=="violet" and vi.n!="":tO=0;vi.pv.lance()
		elif annul and tO>0 and arme_ and not guide:tO=0;pouvoirs()
		elif tV>0 and arme_ and not guide and(vi.n!="" or annul or etat=="pouvoir"):tV=0;pouvoir_violet()
		elif annul and tamp>0 and not guide:
			tamp=0
			if J.a_finir!=null:execute(J.a_finir)
			else:coup()
		elif etat=="coup" and te>maxf(.34,imp+.12)and c.tient("frappe")and not guide and J.libre:lourd()
		elif etat=="libre" and J.libre and c.tient("parade")and not guide and en>2:va("parade","bouclier",.07,{"force":true,"vit":1.7})
		if etat in["libre","coup","lourd","parade","esquive"]and tS>0 and annul:
			if guide:lache_guide()
			tS=0;if not franchir(D,true):saute()
		elif etat=="libre" and court and vit>3.0 and not guide:franchir(D,false)
	elif etat=="air":
		if tl>0 and tl<.12 and tS>0 and vy<=0:tS=0;tl=0;bondit()
		elif tamp>0 and te>.12 and P.y-J.C.sol(P.x,P.z,P.y)>1.6:tamp=0;va("plonge","plonge",.08,{"force":true,"vit":.7});vy=-24;a.figure("comete",{"T":2.0});J.S.ton({"f":900,"f2":120,"v":.18,"d":.4})
		elif arme_ and c.presse("saut")and saut2<1+J.am("bond") and en>=10 and te>.08:
			saut2+=1;en-=10;vy=11.5+J.am("bond")*1.5;te=0;vs0=vy;p.joue("saut" if vit>2.5 else "saut0",.12,{"force":true});J.fx.onde(P,2.4,.4);a.figure("pieds",{"p":P,"T":.34});J.pu.bulle(P,2.2,.35,.06);J.pu.lueur(P,26,.35);J.cq.y-=.05;J.son("bond",P,.8);vx+=D.x*am*3;vz+=D.z*am*3
			for i in 14:var u:=i/14.0*TAU;J.fx.un(P+Vector3(cos(u)*.3,0,sin(u)*.3),Vector3(cos(u)*5,-1.2,sin(u)*5),.55,.16,1,Vector3(.24,.25,.28),.4)
			for i in 4:var u:=i*1.6;J.pu.arc(P+Vector3(cos(u)*.3,0,sin(u)*.3),P+Vector3(cos(u)*1.1,-.7,sin(u)*1.1),.2,1)
			for d in a.d:d.flash=1
	if tB>0 and not guide and not trace and not tenu()and(te>0 or etat in["libre","air"])and(etat in["libre","air"]or annul or(etat=="touche" and te>.15))and c.tient("guide"):
		tB=0
		if sol and etat!="libre":va("libre")
		debut_guide()
	if guide and not c.tient("guide")and tG>.22:lache_guide()
	var fn:String=a.fg.n if a.fg!=null else ""
	if etat=="parade":
		if fn!="bouclier":a.figure("bouclier",{"T":1e9})
	elif fn=="bouclier":a.fin_figure()
	match etat:
		"libre":
			var al_:int=0 if guide else 2 if court else 1 if c.pas_==1 or(J.combat and am>.8) else 0;var vmax:float=[MARCHE,TROT,COURSE][al_]
			if P.y<-.08:vmax*=1-.45*minf(1,-P.y/.92)
			var va_:=am>.1;var V:=(vmax*(1.0 if al_ else clampf(.62+(am-.2)*.6,.62,1.0))) if va_ else 0.0
			if va_:
				var t:=J.C.rayon(P+Vector3(0,.95,0),P+Vector3(D.x*1.1,.95,D.z*1.1))
				if t.size()and absf(t.n.y)<.4:
					var f:float=-(t.n.x*D.x+t.n.z*D.z)
					if f>.3:
						var q:=clampf((t.t*1.1*f-.37)/.42,0,1);var g:=sqrt(maxf(0,1-f*f));V*=g+(1-g)*q
						if V<.28:va_=false;V=0
			# la pente se sent : on monte moins vite
			if va_ and P.x<700 and P.y<J.C.terre(P.x,P.z)+.3:var gp:Vector2=J.C.grad(P.x,P.z);V*=1-.55*clampf(gp.x*D.x+gp.y*D.z-.12,0,.7)
			var w:=Vector2(D.x,D.z)*V;var hs:=(.23 if V>4 else .15) if va_ else .22 if vit<2.2 else .17;var ks:=1-exp(-dt*.693/hs);var cap:float=J.trait_cap if trace else J.cy if guide else atan2(D.x,D.z);var hv:=atan2(vx,vz);var dh:=angle_difference(hv,atan2(D.x,D.z));var courbe:=va_ and not guide and vit>2.6 and absf(dh)<2.2
			if courbe:
				# lance, il decrit une courbe : plus il va vite, plus elle est large ; il ralentit un peu dedans
				var lim:=lerpf(7.2,3.5,clampf((vit-TROT)/2.2,0,1));V*=1-.20*minf(1,absf(dh)/1.4)*clampf((vit-2.8)/2.4,0,1);var sp:=Vector2(sx,sz).length();sp+=(V-sp)*ks;var hs_:=atan2(sx,sz);hs_+=clampf(angle_difference(hs_,atan2(D.x,D.z))*(1-exp(-dt*10)),-lim*dt,lim*dt);sx=sin(hs_)*sp;sz=cos(hs_)*sp;var hw:=hv+clampf(dh,-.80,.80);w=Vector2(sin(hw),cos(hw))*V;cap=hv+clampf(dh,-.55,.55)
			else:sx+=(w.x-sx)*ks;sz+=(w.y-sz)*ks
			var acap:=va_ or guide or trace;vit=Vector2(vx,vz).length();var mm=p.piste.mm
			if va_ or(vit>.5 and mm!=null)or(mm!=null and not mm.fin and vit>.22)or(mm==null and vit>1.2):
				var al:=p.en_allure();var Y:=p.rotation.y;var S:=sin(Y);var K:=cos(Y);var q:=.93 if V>3 else 1.0;var dy:=angle_difference(Y,cap) if acap else 0.0
				al.maj(dt,Vector2(vx*K-vz*S,vx*S+vz*K),Vector2(w.x*K-w.y*S,w.x*S+w.y*K)*q,dy,hs,.14 if V>3 else .11)
				var A_:=al.va.length();var s:=Vector2(sx,sz).length();var k:=1.0
				if A_>.6 and s>.6 and va_:k=clampf(s/A_,.88,1.28 if s>A_+1 else 1.14)
				elif not va_ and A_>.3:k=clampf((s+.45)/A_,.55,1)
				al.k+=(k-al.k)*(1-exp(-dt*10));var ax:=(al.va.x*K+al.va.y*S)*al.k;var az:=(al.va.y*K-al.va.x*S)*al.k;var m:=.62 if va_ else .72;var e:=1-exp(-dt*24);var g:=Vector2(sx+(ax-sx)*m-vx,sz+(az-sz)*m-vz)*e;g=g.limit_length((23 if g.x*vx+g.y*vz<0 else 27)*dt);vx+=g.x;vz+=g.y
				var b:=absf(dy);p.rotation.y+=al.w*dt*al.k*(.35 if acap and signf(al.w)!=signf(dy)and b>.12 else 1.0)
				if acap:pivote(cap,14.0 if trace or guide else 2.2 if b>1.9 and vit>2.2 else 6.0 if b>1.2 else 7.5,dt)
				p.mou+=((0.0 if J.combat or vit>2.4 else 1.0)-p.mou)*(1-exp(-dt*5));al.nom="marche" if vit<2.3 else "course" if vit<4.4 else "sprint";var nv:=al.bits&~pf;pf=al.bits
				if nv and vit>.5:foulee(vit)
				tr=0
			else:
				vx=lis(vx,0,14,dt);vz=lis(vz,0,14,dt);sx=0;sz=0
				if acap:pivote(cap,14.0 if trace else 16.0,dt)
				var g:="garde" if J.combat or guide or trace else "repos";var c0:String=p.piste.c.nom
				if c0=="recep" and not p.fini():pass
				elif g=="repos" and c0.begins_with("attend"):
					if p.fini():p.joue("repos",.3);tr=0
				elif c0!=g:p.joue(g,.36);tr=0
				elif g=="repos":
					tr+=dt
					if tr>(11 if na else 5.5):tr=0;na+=1;p.joue("attend2" if na%2 else "attend1",.35,{"force":true})
		"coup","lourd","exec":
			var e=ex if etat=="exec" else cib;var s:=1.35 if etat=="exec" else por*.72
			if e!=null and te<imp:var x:Vector3=e.pos()-P;var d:=maxf(.01,Vector2(x.x,x.z).length());pivote(atan2(x.x,x.z),20,dt);var v:=clampf((d-s)/maxf(.02,imp-te),-2.5,11.0 if etat=="lourd" else 8.5);vx=x.x/d*v;vz=x.z/d*v
			elif te<imp:
				if am>.1:pivote(atan2(D.x,D.z),12,dt)
				racine(12,dt)
			else:racine(20,dt)
			if not porte and te>=imp:
				porte=true;dernier=0;var f:=Vector3(sin(p.rotation.y),0,cos(p.rotation.y));var pt:=p.os(tou);p.choc(0,1,-.9 if etat=="coup" else -1.8);var mn:="L" if p.os("wrist.L").dot(f)>p.os("wrist.R").dot(f) else "R";a.elan(mn)
				if etat!="coup":a.elan("L" if mn=="R" else "R")
				J.frappe(pt,f,por+(.25 if etat=="coup" else .7),DEG[combo] if etat=="coup" else 46,(1.15 if combo==4 else 0.0) if etat=="coup" else 1.5,ex if etat=="exec" else null)
				if etat!="coup" and arme_:
					var q:=pt+f*.8;J.pu.bulle(q,2.6,.34,.075);J.pu.lueur(q,46,.32);J.souffle(P+f*1.6,2.6,6);J.fx.poussiere(P+f,8,.7)
					for i in 5:J.pu.arc(pt,pt+f*2.4+Vector3((randf()-.5)*1.4,(randf()-.5)*1.2,(randf()-.5)*1.4),.16,1.2)
			if p.fini()or(etat=="coup" and te>imp+(.34 if combo>2 else .22)and am>.3):va("libre")
		"esquive":
			racine(26,dt,1.12)
			if p.fini()or(te>(.62 if roule else .40)and am>.3):va("libre")
		"onde":
			vx=lis(vx,0,14,dt);vz=lis(vz,0,14,dt)
			if not porte and te>=imp:porte=true;souffle(6.5,24,1.1)
			if p.fini()or te>imp+.42:va("libre")
		"pouvoir":po.geste(dt)
		"violet":
			vi.pv.geste(dt)
		"dragon":
			vx=lis(vx,0,14,dt);vz=lis(vz,0,14,dt);if p.fini()or te>1.35:va("libre")
		"parade":
			vx=lis(vx,D.x*am*1.2,10,dt);vz=lis(vz,D.z*am*1.2,10,dt);var e=J.vise_proche(D,P,8)
			if e!=null and te<.2:pivote(atan2(e.pos().x-P.x,e.pos().z-P.z),18,dt)
			if(not c.tient("parade")and te>.2)or not J.libre:va("libre")
		"touche":
			var f:=exp(-dt*7);vx*=f;vz*=f
			if p.fini()or te>.42:va("libre")
		"plonge":vx=lis(vx,0,3,dt);vz=lis(vz,0,3,dt)
		"air":
			var vm:=11.0 if planant else clampf(vit,6,12)
			if am>.1:vx=lis(vx,D.x*vm,3.2,dt);vz=lis(vz,D.z*vm,3.2,dt);pivote(atan2(D.x,D.z),6,dt)
			else:vx=lis(vx,0,.8,dt);vz=lis(vz,0,.8,dt)
			vit=Vector2(vx,vz).length()
		"mort":vx=lis(vx,0,6,dt);vz=lis(vz,0,6,dt)
	if etat=="franchit":_franchit(dt)
	else:
		# integration
		var av:=P;P.x+=vx*dt;P.z+=vz*dt;var z:=J.C.pousse(P,r,1.7);P=z[0];var mur:bool=z[1];z=J.C.pente(P,av);P=z[0]
		if etat!="libre":sx=vx;sz=vz
		if(mur or z[1])and dt>0:
			var x:=(P.x-av.x)/dt;var y:=(P.z-av.z)/dt
			if x*x+y*y<vx*vx+vz*vz:vx=x;vz=y;sx=x;sz=y
		for e in J.E:if e.vivant and e.etat not in["vole","sol","libre","tenu"]:
			var x:float=P.x-e.pos().x;var y:float=P.z-e.pos().z;var l:=sqrt(x*x+y*y)
			if l<.72 and l>1e-3 and absf(P.y-e.pos().y)<1.4:var fc:=(.72-l)/l;var cc:=.85 if e.etat in["rend","peur"] else 0.0;P.x+=x*fc*(1-cc);P.z+=y*fc*(1-cc);if cc>0:e.p.position=J.C.pousse(e.pos()-Vector3(x*fc*cc,0,y*fc*cc),.3,1.6)[0]
		p.position=P;grimpe=false
		if arme_ and etat=="air" and mur and c.tient("saut")and te>.1 and am>.1 and en>1:
			var t:=J.C.rayon(P+Vector3(0,.9,0),P+Vector3(D.x*1.1,.9,D.z*1.1))
			if t.size()and absf(t.n.y)<.5:
				grimpe=true;vy=maxf(vy,10);en-=dt*6;saut2=0;pivote(atan2(-t.n.x,-t.n.z),14,dt);tg+=dt
				if tg>.16:tg=0;J.fx.gerbe(P+Vector3(0,.1,0),5,Vector3.ZERO,2.4,Vector3(2.8,1.35,.35));J.son("pas",P,.6,1.2)
		gravite(dt)
	if guide:
		tG+=dt
		if not parti and tG>.15:
			parti=true;var w:=violets(8)
			if en>=8:a.lance()
			if w:vi.lance()
			J.son("bond",P,.4,1.4);J.secoue(.06)
		if tG>.24 and p.nom_sur()!="doigt":p.tient("doigt")
		if a.guide:
			en=maxf(0,en-dt*(11-J.am("guide")*1.5));if en<=0:a.rappel()
		if vi.guide:
			vi.jauge=maxf(0,vi.jauge-dt*9);if vi.jauge<=0:vi.rappel()
		if parti and not a.guide and not vi.guide:lache_guide();J.vide()
		p.bras=lis(p.bras,clampf(J.cp,-1,.8),14,dt)
		if etat=="air":vy=maxf(vy,-2.2)
	else:p.bras=lis(p.bras,J.trait_haut if trace else 0.0,12,dt)
	P=pos();p.regard=Vector2.ZERO
	if not guide and not trace and etat in["libre","air"]:
		var Y:=p.rotation.y;var e=J.proche(P,9) if J.combat else null
		if e!=null:p.regard.x=clampf(angle_difference(Y,atan2(e.pos().x-P.x,e.pos().z-P.z)),-.8,.8)
		elif etat!="libre":pass
		elif am>.1:p.regard.x=clampf(angle_difference(Y,atan2(D.x,D.z))*.7,-.65,.65)
		else:
			# au repos il suit le regard du joueur, ou quelqu'un de proche
			var b:=3.6;var n=null
			for q in J.A:var l:float=q.position.distance_to(P);if l<b and q.visible:b=l;n=q.position
			var q:=angle_difference(Y,atan2(n.x-P.x,n.z-P.z) if n!=null else J.cy)
			if absf(q)<1.9:p.regard=Vector2(clampf(q*.8,-.85,.85),0.0 if n!=null else clampf((J.cp-.12)*.6,-.25,.3))
		var vient:bool=a.d.any(func(d):return d.etat=="retour" and d.t>0)or vi.vient()
		if vient:
			if p.nom_sur()!="recoit":p.tient("recoit")
		elif p.nom_sur()=="recoit" and p.sur.tenu:p.tient("")
	var Y:=p.rotation.y;var w_:=angle_difference(y0,Y)/maxf(dt,.001);y0=Y;var l_:=sol and etat=="libre" and not guide;var ax_:=(vx-ux)/maxf(dt,.001);var az_:=(vz-uz)/maxf(dt,.001);ux=vx;uz=vz
	if elan_<=0:var fr:=maxf(0,-(ax_*vx+az_*vz)/maxf(1,vit)) if l_ else 0.0;p.tass=minf(.12,(fr-7)*.008) if fr>7 else 0.0
	p.penche=Vector2(clampf(-w_*vit*.011,-.24,.24),clampf((ax_*sin(Y)+az_*cos(Y))*.011+cote(minf(1,.4+vit*.2))+.06*clampf((vit-TROT)/2.2,0,1),-.16,.20)) if l_ else Vector2.ZERO;p.ancre=1 if sol and etat not in["mort","plonge","franchit"]and not(etat=="pouvoir" and po.n=="tornade" and po.t<1.05)else 2
	p.maj(dt);a.pose(dt,J.cible);po.maj(dt);vi.maj(dt)
	var vm:=0.0
	for d in a.d:
		if d.etat not in["bras","part"]and d.v.length()>5 and randf()<dt*26:J.fx.un(d.x,d.v*.16+Vector3((randf()-.5)*1.6,randf()*1.2,(randf()-.5)*1.6),.35+randf()*.7,.006+randf()*.008,0,Vector3(2.6,.95,.18),3)
		if d.etat=="vol":vm=maxf(vm,d.v.length())
	if not trace:J.S.guide(guide,vm)
func _cine(dt:float)->void:
	sang=maxf(0,sang-dt*1.6)
	vx=0;vz=0;vit=0;sx=0;sz=0;inv=.3;guide=false;p.penche=Vector2(0,cote(.25)) if J.ville else Vector2.ZERO;p.tass=0;p.ancre=2 if p.piste.c.nom in["e_vole","e_mort"]else 1;if J.ville and p.piste.c.nom!="e_vole":var P:=pos();p.position.y=lis(P.y,J.C.sol(P.x,P.z,P.y+.4,1.2),20,dt)
	p.maj(dt);a.pose(dt,J.cible);po.maj(dt);vi.maj(dt)
# ---- franchir : enjamber en s'appuyant de la main, ou se hisser a la force des bras
func franchir(D:Vector3,voulu:bool)->bool:
	var P:=pos();var po_:=(.95 if voulu else .55)+vit*.12;var t:=J.C.rayon(P+Vector3(0,.5,0),P+Vector3(D.x*po_,.5,D.z*po_),.02)
	if t.is_empty()or absf(t.n.y)>.3:return false
	var N:=Vector3(-t.n.x,0,-t.n.z).normalized()
	if N.dot(D)<(.55 if voulu else .78):return false
	var b:=Vector3(t.p.x,0,t.p.z);var i_:=b+N*.14;var h:=J.C.dessus(i_.x,i_.z,P.y+2.6)-P.y
	if h<.45 or h>(2.5 if voulu else 1.12) or h>90:return false
	var ep:=-1.0
	for k in range(1,9):
		var q:=b+N*(.2*k)
		if J.C.dessus(q.x,q.z,P.y+2.6)-P.y<h-.35:ep=.2*k;break
	if ep>0 and h<=1.32:
		var q:=b+N*(ep+.66);var y1:=J.C.sol(q.x,q.z,P.y+.5,.5);var bon:Array=J.C.pousse(Vector3(q.x,y1,q.z),r,1.7)
		if y1>P.y-1.8 and not bon[1]and J.C.rayon(P+Vector3(0,h+.45,0),Vector3(q.x,P.y+h+.45,q.z),.12).is_empty():
			var L:=Vector2(q.x-P.x,q.z-P.z).length();ft={"n":"franchit","a":P,"b":Vector3(q.x,y1,q.z),"h":h,"e":b+N*minf(.16,ep*.5),"u":clampf((Vector2(b.x-P.x,b.z-P.z).length()+ep*.5)/L,.25,.75),"T":maxf(.44,L/clampf(vit,4.0,7.2)),"N":N,"v":maxf(3.2,vit)};_part_franchir();return true
	if h<1.12:
		# large et bas : il pose la main et prend pied dessus
		var q:=b+N*.62;var y1:=J.C.sol(q.x,q.z,P.y+h+.2,.3)
		if absf(y1-P.y-h)<.3 and not J.C.pousse(Vector3(q.x,y1,q.z),.24,1.65)[1]and J.C.rayon(P+Vector3(0,h+.6,0),Vector3(q.x,P.y+h+.6,q.z),.12).is_empty():
			var L:=Vector2(q.x-P.x,q.z-P.z).length();ft={"n":"franchit","a":P,"b":Vector3(q.x,y1,q.z),"h":h,"e":b+N*.12,"u":.62,"T":maxf(.40,L/clampf(vit,3.0,5.5)),"N":N,"v":maxf(2.8,vit*.85)};_part_franchir();return true
	if voulu and h>=.85:
		var q:=b+N*.46;var y1:=J.C.sol(q.x,q.z,P.y+h+.1,.2)
		if absf(y1-P.y-h)<.25 and not J.C.pousse(Vector3(q.x,y1,q.z),.24,1.65)[1]and J.C.rayon(P+Vector3(0,.6,0),P+Vector3(0,h+1.5,0),.1).is_empty():
			ft={"n":"hisse","a":P,"b":Vector3(q.x,y1,q.z),"h":h,"e":b+N*.07,"u":.3,"T":.62+h*.26,"N":N,"v":1.2,"c":Vector3(b.x,0,b.z)-N*.33};_part_franchir();return true
	return false
func _part_franchir()->void:
	va("franchit",ft.n,.09,{"force":true});p.piste.vit=0.0;p.tourne(atan2(ft.N.x,ft.N.z),.06);J.son("geste",pos(),.5,.9);inv=maxf(inv,.12);sol=true;vy=0;p.tass=0;elan_=0
func _franchit(dt:float)->void:
	var u:=minf(1,te/float(ft.T));var A:Vector3=ft.a;var B:Vector3=ft.b;var P:=A;var y:float=p.rotation.y;var cote_:=Vector3(cos(y),0,-sin(y));var E:=Vector3(ft.e.x,A.y+float(ft.h)+.02,ft.e.z)
	if ft.n=="franchit":
		var uc:float=ft.u;var pk:=maxf(maxf(.10,float(ft.h)-.30),B.y-A.y+.04);P=A.lerp(B,u);P.y=A.y+pk*sin(u/uc*PI*.5) if u<uc else lerpf(B.y,A.y+pk,cos((u-uc)/(1-uc)*PI*.5));p.piste.t=u*p.piste.c.duree;var w:=smoothstep(uc-.34,uc-.14,u)*(1-smoothstep(uc+.10,uc+.26,u));p.main("L",E+cote_*.27,w,26.0)
	else:
		# il saute vers le rebord, s'y suspend, tire, puis passe la hanche
		var h:float=ft.h;var ya:=A.y+maxf(0,h-1.62);var s1:=smoothstep(0,.26,u);var s2:=smoothstep(.30,.78,u);var s3:=smoothstep(.62,1.0,u);var C_:=Vector3(ft.c.x,0,ft.c.z);var pl:=Vector3(A.x,0,A.z).lerp(C_,s1).lerp(Vector3(B.x,0,B.z),s3);P=Vector3(pl.x,lerpf(lerpf(A.y,ya,s1),B.y,s2),pl.z);p.piste.t=clampf((u-.10)/.80,0,1)*p.piste.c.duree;var w:=smoothstep(.06,.22,u)*(1-smoothstep(.70,.86,u));p.main("L",E+cote_*.25,w,24.0);p.main("R",E-cote_*.25,w,24.0)
		if not porte and u>.24:porte=true;J.son("pas_dur",P,.6,.8);J.cq.y-=.05;J.fx.poussiere(E,3,.2)
	var av:=p.position;p.position=P;vx=(P.x-av.x)/maxf(dt,.001);vz=(P.z-av.z)/maxf(dt,.001);vit=Vector2(vx,vz).length()
	if u>=1:
		var N:Vector3=ft.N;var v:float=ft.v;var n:String=ft.n;ft={};p.main("L",Vector3.ZERO,0,14);p.main("R",Vector3.ZERO,0,14);vx=N.x*v;vz=N.z*v;sx=vx;sz=vz;vit=v;sol=true;vy=0;va("libre");p.ecrase(1.5 if n=="franchit" else .5);J.pas(P,6);J.cq.y-=.05
		if n=="hisse":p.joue("recep",.14,{"force":true,"debut":.25})
	porte=porte if u<1 else false
func saute()->void:
	if elan_>0:return
	elan_=.07;p.tass=.17;p.ecrase(1.6)
func bondit()->void:p.tass=0;vs0=7.6;va("air","saut0" if vit<1.4 else "saut3" if pf==1 else "saut2" if vit>4.2 else "saut",.10,{"force":true});p.tas.y=-1.2;J.cq.y-=.045;vy=7.6;sol=false;saut2=0;J.son("geste",pos(),.35,.8);J.fx.eau(pos(),8)
func gravite(dt:float)->void:
	# dans la faille, c'est le passage qui le porte : il ne tombe pas entre deux portails
	if etat=="violet" and vi.n=="faille" and vi.pv.ph==1:sol=true;vy=0;elan_=0;return
	var P:=pos();var s:=J.C.sol(P.x,P.z,P.y,.55 if sol else .3)
	if elan_>0:
		elan_-=dt
		if elan_<=0:
			elan_=0;p.tass=0
			if sol and etat not in["mort","touche","violet","pouvoir","onde"]:bondit();return
	if sol:
		tl=0
		if P.y>s+.35:
			sol=false;tl=.001;vy=0;saut2=0
			if etat!="mort":va("air","air",.2)
		else:p.position.y=minf(s,P.y+dt*5) if P.y<s else lis(P.y,s,26,dt)
		if sol:return
	planant=etat=="air" and vy<0 and J.cmd.tient("saut")and arme_ and not grimpe;vy-=(6 if planant else 19)*dt
	if planant:vy=maxf(vy,-3)
	vy=maxf(vy,-34);var h0:=P.y;P.y+=vy*dt
	if vy>0:var pf_:=J.C.rayon(Vector3(P.x,h0+1.5,P.z),Vector3(P.x,P.y+1.8,P.z));if pf_.size()and pf_.n.y<0:P.y=h0;vy=0
	if etat=="air":
		var n:String=p.piste.c.nom;var g:="plane" if planant else "air"
		if n.begins_with("saut")and not planant and not grimpe and vy>-9.5:var q:=p.piste;var u:=clampf((vs0-vy)/(vs0*2),0,1);var Td:float=q.c.duree;q.vit=0.0;var l:=maxf(0,1-(P.y-J.C.sol(P.x,P.z,P.y,.3))/1.1) if vy<0 else 0.0;q.t=maxf(q.t,minf(Td*.995,Td*(u+(1-u)*l*.7)))
		elif n!=g:p.joue(g,.34)
	var s2:=J.C.sol(P.x,P.z,maxf(h0,P.y),.3)
	if P.y<=s2 and vy<=0:
		var v:=-vy;P.y=s2;sol=true;vy=0;p.position=P
		if etat=="plonge":souffle(5.5,34,1.3);va("touche","reception",.05,{"force":true})
		elif etat!="mort":
			va("libre");J.pas(P,9);J.fx.eau(P,8);p.ecrase(minf(4.2,v*.34));J.cq.y-=minf(.17,v*.011)
			if tS>0:saute()
			elif v>9.4 and vit>3 and Vector2(J.cmd.x,J.cmd.y).length()>.3:
				# chute en mouvement : il roule, l'elan continue
				p.tourne(atan2(vx,vz),.05);va("esquive","esquive",.07,{"force":true,"vit":1.15});roule=true;inv=.35;J.secoue(minf(.22,v*.011));J.son("geste",P,.6,.8);J.fx.poussiere(P,10,.7)
			elif v>9:
				J.secoue(minf(.25,v*.012));p.joue("reception",.06,{"force":true});J.fx.poussiere(P,8,.6)
				if vit<3:etat="touche";te=.1
			elif vit<1.2 and v>4:p.joue("recep",.10,{"force":true})
	else:p.position=P
