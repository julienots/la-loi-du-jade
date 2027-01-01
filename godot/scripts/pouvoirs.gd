# Les pouvoirs des dix anneaux : celui que la roue a choisi, ses gestes, ses coups, son cadrage. Quand un pouvoir violet a besoin du corps, ils partent sans lui
class_name Pouvoirs
const L:=[{"n":"onde","t":"Onde","d":"Le sol se fend tout autour","c":28.0},{"n":"fouet","t":"Fouet","d":"Les dix en chaîne, devant toi","c":18.0},{"n":"rafale","t":"Rafale","d":"Un par un, sur plusieurs cibles","c":22.0},{"n":"etau","t":"Étau","d":"Saisit un homme et l’écrase","c":26.0},{"n":"tornade","t":"Tornade","d":"Elle avance et emporte","c":38.0},{"n":"meteores","t":"Météores","d":"Ils retombent du ciel","c":45.0}]
var J;var H;var i:=0;var n:="";var t:=0.0;var ph:=0;var pris=null;var libre:=true;var vus:={};var P1:=Vector3.ZERO;var dir:=Vector3.FORWARD;var haut:=8.0;var file:=[];var to_:={};var cone:MeshInstance3D;var marge:=0.0
func _init(h)->void:
	H=h;J=h.J;var A:=[];A.resize(Mesh.ARRAY_MAX);var V:=PackedVector3Array();var N:=PackedVector3Array();var U:=PackedVector2Array();var I:=PackedInt32Array()
	for k in 15:for q in 29:
		var y:=k/14.0;var a:=q/28.0*TAU;var r:=.42+y*y*2.3+.25*y;V.append(Vector3(cos(a)*r,y*5.4,sin(a)*r));N.append(Vector3(cos(a),-.55,sin(a)).normalized());U.append(Vector2(q/28.0,y))
		if k<14 and q<28:var o:=k*29+q;I.append_array([o,o+1,o+30,o,o+30,o+29])
	A[0]=V;A[1]=N;A[4]=U;A[12]=I;var m:=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A);cone=MeshInstance3D.new();cone.mesh=m;var x:=ShaderMaterial.new();x.shader=load("res://shaders/tornade.gdshader");cone.material_override=x;cone.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;cone.visible=false;cone.custom_aabb=AABB(Vector3(-5,-1,-5),Vector3(10,8,10));J.add_child(cone)
var corps:=true
func _va(g:String,f:float,o:Dictionary)->void:if corps:H.va("pouvoir",g,f,o)
func _j(g:String,f:float,o:={})->void:if corps:H.p.joue(g,f,o)
func _t(a:float,d:float)->void:if corps:H.p.tourne(a,d)
func _rend()->void:
	finit();if corps:H.va("libre")
func q()->Dictionary:return L[i]
func choisit(k:int)->void:i=posmod(k,L.size());J.sauve_.pouvoir=i
func cout()->float:return float(L[i].c)
func regard()->Vector3:return Vector3(sin(J.cy),0,cos(J.cy))
func plafond(P:Vector3,h:float)->float:var r:Dictionary=J.C.rayon(P+Vector3(0,1.4,0),P+Vector3(0,h,0),.05);return h if r.is_empty()or r.n.y>-.5 else maxf(2.4,1.4+(h-1.4)*r.t-.5)
func proches(P:Vector3,r:float,d:=Vector3.ZERO,k:=-1.0)->Array:
	var R:=[]
	for e in J.E:
		if not e.vivant or e.etat in["fuite","libre"]or absf(e.pos().y-P.y)>3.5:continue
		var v:Vector3=e.pos()-P;v.y=0;var l:=v.length()
		if l<r and(d==Vector3.ZERO or v.dot(d)/maxf(l,.01)>k):R.append([l+(5.0 if e.etat=="rend" else 0.0),e])
	R.sort_custom(func(a,b):return a[0]<b[0]);return R.map(func(z):return z[1])
func lance()->bool:
	if J.dragon.on or not H.arme_ or n!="":return false
	if H.en<cout():J.vide();return false
	if L[i].n=="onde" and corps:H.onde();return true
	if H.guide:H.lache_guide()
	J.trait_coupe();var D:Vector3=H.dirv() if J.cmd.x!=0 or J.cmd.y!=0 else regard();var P:Vector3=H.pos();dir=D;file=[];vus={};pris=null;ph=0
	if L[i].n=="etau":
		var c:=proches(P,15,regard(),.35);c=c.filter(func(e):return J.voit(P,e.pos()));if c.is_empty():c=proches(P,6)
		if c.is_empty():J.message("Personne à saisir");return false
		pris=c[0];var v:Vector3=pris.pos()-P;dir=Vector3(v.x,0,v.z).normalized()
	n=L[i].n;t=0;libre=false;H.en-=cout();H.inv=maxf(H.inv,.6);H.porte=H.porte or corps;_t(atan2(dir.x,dir.z),.07);call("_"+n);return true
func finit()->void:
	if n in["fouet","etau"]:H.a.fin_figure()
	if pris!=null and pris.etat=="tenu":pris.lache(dir,3,1)
	n="";libre=true;pris=null;if corps:H.p.main("R",Vector3.ZERO,0)
# interrompu : esquive, mort, scene
func coupe()->void:
	if n!="":file=[];finit()
	if to_.size() and(J.cine or not J.en_jeu):_to_fin()
# ---- onde sans le corps : la meme, portee par les anneaux seuls
func _onde()->void:
	H.a.figure("onde",{"im":.42,"R":6.5+J.am("onde")*1.8,"T":.92,"ech":1.6});J.cadre({"T":1.3,"d":1.5,"f":9.0});J.pu.charge=.42;J.pu.blocs(H.pos(),22,1.5,7,.42,.8);J.S.ton({"f":46,"f2":150,"v":.5,"d":.42})
func _m_onde(_dt:float)->void:
	if ph==0 and t>=.42:ph=1;H.souffle(6.5,24,1.1)
	if t>.84:_rend()
# ---- fouet
func _ang(x:float)->float:
	# droite, gauche, puis retour : les temps sont ceux du bras capture
	if x<.26:return lerpf(-1.2,-2.15,smoothstep(0,.26,x))
	if x<.58:return lerpf(-2.15,2.0,smoothstep(.26,.58,x))
	if x<.98:return lerpf(2.0,2.35,smoothstep(.58,.98,x))
	return lerpf(2.35,-2.1,smoothstep(.98,1.38,x))
func _ext(x:float)->float:return smoothstep(.10,.34,x)*(1-smoothstep(1.36,1.62,x))
func _fouet()->void:
	_va("fouet",.10,{"force":true});H.a.figure("fouet",{"T":1.62,"an":_ang,"ext":_ext,"ech":1.55});J.cadre({"T":1.5,"d":1.25,"y":.18,"p":.20,"f":7.0});J.S.bruit({"f":380,"f2":1500,"q":.8,"v":.30,"a":.12,"d":.22});J.S.bruit({"t":.30,"f":2600,"f2":420,"q":.7,"v":.62,"a":.02,"d":.30});J.S.bruit({"t":1.05,"f":2300,"f2":380,"q":.7,"v":.62,"a":.02,"d":.32})
func _m_fouet(dt:float)->void:
	var P:Vector3=H.pos();var s:=0 if t<.80 else 1
	if ph<2 and t>(.42 if ph==0 else 1.18):ph+=1;J.son("geste",P,.9,.6);J.secoue(.20);J.cq+=dir*.10
	if(t>.24 and t<.72)or(t>.96 and t<1.52):
		var sens:=1.0 if s==0 else -1.0
		for e in J.E.duplicate():
			if not e.vivant or vus.get(e.id*2+s,false):continue
			var x:Vector3=e.pos()
			for d in H.a.d:
				if d.etat!="orbe":continue
				if Vector2(d.x.x-x.x,d.x.z-x.z).length()<.62 and d.x.y>x.y-.2 and d.x.y<x.y+2.1:
					vus[e.id*2+s]=true;var v:=Vector3(x.x-P.x,0,x.z-P.z).normalized();var ta:=Vector3(v.z,0,-v.x)*sens;var D:=(v*.55+ta*.85).normalized()
					if e.touche(19+J.am("onde")*3,D,1.0 if s==0 else 1.25,.9,true):var c:=x+Vector3(0,1.15,0);J.fx.impact(c,D,.9);J.pu.choc(c,D,.7);J.son("coup",c,.95,.85);J.gel=maxf(J.gel,.035);J.compte(1);J.secoue(.16)
					e.effraie(.10);break
		if randf()<dt*34:var k:int=randi()%9;J.pu.arc(H.a.d[k].x,H.a.d[k+1].x,.07,1.15)
		var bo:Vector3=H.a.d[9].x;J.casse(bo,.7,24*dt*8)
		if J.ville and bo.y-J.C.terre(bo.x,bo.z)<1.6 and randf()<dt*30:J.fx.poussiere(Vector3(bo.x,J.C.terre(bo.x,bo.z),bo.z),1,.4,.11)
	if t>1.40:libre=true
	if t>1.62 or(t>1.48 and J.cmd.x*J.cmd.x+J.cmd.y*J.cmd.y>.1):_rend()
# ---- rafale
const TR:=[[5,.20],[6,.245],[0,.335],[1,.375],[7,.545],[8,.585],[9,.625],[2,.735],[3,.775],[4,.82]]
func _rafale()->void:
	_va("rafale",.08,{"force":true});if corps:H.p.piste.vit=1.05
	for z in TR:file.append(z.duplicate());J.cadre({"T":1.1,"d":-.15,"y":.02,"p":.06,"f":-3.0,"x":.42});J.S.ton({"f":70,"f2":190,"v":.3,"d":.25})
func _m_rafale(_dt:float)->void:
	while file.size() and t>=file[0][1]:
		var z:Array=file.pop_front();var P:Vector3=H.pos();var c:=proches(P,17,dir,.25).filter(func(e):return e.etat!="rend" and J.voit(P,e.pos()));var e=null
		if c.size():e=c[(TR.size()-file.size())%mini(3,c.size())]
		var but:Vector3=P+Vector3(0,1.3,0)+dir*15;var nb:=file.size()
		if e==null:
			var r:Dictionary=J.C.rayon(P+Vector3(0,1.3,0),but,.05)
			if r.size():but=r.p
		else:var v:Vector3=e.pos()-P;var g:=atan2(v.x,v.z);if absf(angle_difference(H.p.rotation.y,g))<.9:_t(g,.09)
		var dec:=Vector3(randf_range(-.16,.16),randf_range(-.28,.32),randf_range(-.16,.16));var su:=func()->Vector3:return e.pos()+Vector3(0,1.15,0)+dec if e!=null else but
		H.a.tire(z[0],{"f":su,"v":44.0,"T":.8,"ech":2.1,"fin":func(a,x:Vector3):_perce(e,x,(x-H.pos()).normalized(),nb)})
		J.son("sort",H.pos(),.8,1.25);J.cq-=dir*.035;J.crv+=randf_range(-.10,.10);H.p.encaisse("L" if z[0]<5 else "R",-.5);var pg:Vector3=H.p.os("wrist.L" if z[0]<5 else "wrist.R");J.pu.lueur(pg,22,.14);J.pu.bulle(pg+dir*.25,.75,.16,.06);J.fx.gerbe(pg,7,dir,7,Vector3(3,1.3,.35))
	if t>.92:libre=true
	if t>1.24 or(t>1.02 and H.J.cmd.x*H.J.cmd.x+H.J.cmd.y*H.J.cmd.y>.1):_rend()
func _perce(e,x:Vector3,D:Vector3,nb:int)->void:
	var f:=Vector3(D.x,0,D.z).normalized();J.pu.bulle(x,1.15,.22,.05);J.pu.lueur(x,16,.16);J.fx.gerbe(x,9,-D,5,Vector3(3,1.3,.35));J.son("ricochet",x,.7,randf_range(.85,1.2));J.secoue(.09)
	if e!=null and e.vivant and x.distance_to(e.pos()+Vector3(0,1.1,0))<1.4:e.touche(12+J.am("guide")*2,f,1.1 if nb in[0,3,6] else .5,.5,true);J.fx.impact(x,f,.4);J.son("coup",x,.7,1.1);J.compte(1);J.gel=maxf(J.gel,.014);e.effraie(.05)
	else:J.casse(x,.6,16)
# ---- etau
func _etau()->void:
	_va("leve",.12,{"force":true,"vit":1.15});var e=pris;H.a.figure("etau",{"T":6.0,"c":func():return e.pos(),"ech":1.7});J.cadre({"T":2.4,"d":1.1,"y":-.10,"p":-.04,"f":5.0,"x":.95});J.S.ton({"f":52,"f2":130,"v":.45,"d":.9});J.S.bruit({"f":300,"f2":1400,"q":.7,"v":.3,"a":.2,"d":.5})
func _m_etau(dt:float)->void:
	var e=pris;var P:Vector3=H.pos();var bon:bool=e!=null and e.vivant
	if bon and ph<4 and corps:var v:Vector3=e.pos()-P;H.pivote(atan2(v.x,v.z),10,dt)
	match ph:
		0:if t>.34:
			ph=1;P1=e.pos() if bon else P+dir*4;haut=minf(2.7,plafond(P1,4.6)-2.0)
			if bon and not e.saisi(func():return P1+Vector3(sin(t*21)*.03,haut*smoothstep(.34,1.05,t)+sin(t*17)*.02,cos(t*19)*.03),10):
				# trop fort pour etre leve : il encaisse le serrage sur place
				e.touche(60,dir,2.0 if not e.boss else 1.0,.5);e.inv=0.0;J.pu.choc(e.pos()+Vector3(0,1.2,0),dir,1.2);J.secoue(.3);ph=5;t=1.6
			else:J.son("aspire",P1,.7,1.3);J.son("cri",P1,.7,.9);J.fx.poussiere(P1,12,.8)
		1:
			if randf()<dt*22 and bon:var c:Vector3=e.pos()+Vector3(0,1,0);J.pu.arc(H.p.os("wrist.R"),c,.09,.8);J.pu.arc(c+Vector3(randf_range(-.6,.6),randf_range(-.9,.9),randf_range(-.6,.6)),c,.1,1)
			if t>1.02 and H.p.piste.c.nom=="leve":_j("tient",.14)
			if t>1.22:ph=2;_j("abat",.09,{"force":true,"vit":1.25});J.S.bruit({"f":900,"f2":90,"q":.7,"v":.6,"a":.05,"d":.35})
			if H.a.fg!=null:H.a.fg.serre=smoothstep(.5,1.2,t)
		2:
			# le bras tombe : l'homme suit le poing
			var u:=clampf((t-1.30)/.26,0,1);if bon and e.etat=="tenu":e.prise=func():return P1+Vector3(0,maxf(0,haut*(1-u*u)),0);e.kt=60.0
			if u>=1:
				ph=3;var c:=P1;c.y=J.C.sol(c.x,c.z,c.y+.4,.6);J.pu.seisme(c,3.4,.8);J.souffle(c,4,7);J.herbe_onde(c,6);J.son("onde",c,.95);J.secoue(.5);J.gel=.09;J.ralenti(.35,.22);J.cq.y-=.10;J.casse(c,2,50)
				if bon:e.prise=Callable();if e.touche(78+J.am("guide")*8,dir,1.0,0,true)and e.etat=="tenu":e.lache(dir,2.0,2.2)
				for o in proches(c,3.6):if o!=e:var v:Vector3=o.pos()-c;o.touche(24,Vector3(v.x,0,v.z).normalized(),1.15,1.2,true)
				for o in proches(c,14):o.effraie(.22)
				J.compte(1);H.a.fin_figure()
		3,5:
			if t>1.85:libre=true
			if ph==5 and t>1.75:H.a.fin_figure()
	if t>2.25 or(ph in[3,5] and t>1.95 and H.J.cmd.x*H.J.cmd.x+H.J.cmd.y*H.J.cmd.y>.1):_rend()
# ---- tornade : il tourne sur lui-meme, les anneaux prennent le mouvement et la colonne part seule
func _tornade()->void:
	_va("tornade",.10,{"force":true,"vit":1.12});H.a.figure("tornade",{"T":9.0,"amp":.42,"ech":1.5,"c":func():return H.pos()});J.cadre({"T":2.6,"d":1.4,"y":.20,"p":.06,"f":8.0,"x":.6});J.S.bruit({"f":140,"f2":620,"q":.6,"v":.55,"a":.9,"d":.7});H.inv=1.2
func _m_tornade(_dt:float)->void:
	if ph==0 and t>.98:
		ph=1;var P:Vector3=H.pos();to_={"p":P+dir*1.7,"d":dir,"t":0.0,"T":3.6+J.am("onde")*.4,"n":0.0,"pr":{},"s":0.0,"h":plafond(P+dir*2,6.4)};if H.a.fg==null or H.a.fg.n!="tornade":H.a.figure("tornade",{"T":9.0,"ech":1.5,"c":Callable()})
		H.a.fg.c=func():return to_.get("p",H.pos());J.son("onde",P,.8,1.3);J.secoue(.35);J.pu.seisme(P+dir*1.4,2.6,.5);J.herbe_onde(P,8)
	if t>1.35:libre=true
	if t>1.85 or(t>1.45 and H.J.cmd.x*H.J.cmd.x+H.J.cmd.y*H.J.cmd.y>.1):_rend()
func _to_fin()->void:
	for id in to_.pr:var e=to_.pr[id][0];if is_instance_valid(e) and e.etat=="tenu":var v:Vector3=e.pos()-to_.p;e.lache(Vector3(v.x,0,v.z).normalized(),8.5,3.4)
	to_={};if H.a.fg!=null and H.a.fg.n=="tornade":H.a.fin_figure()
func _to_maj(dt:float)->void:
	var o:=to_;o.t+=dt;var T:float=o.T;var fin:bool=o.t>T or H.a.fg==null or H.a.fg.n!="tornade";var u:=smoothstep(0,.5,o.t)*(1-smoothstep(T-.45,T,o.t));var k:float=float(o.h)/6.4
	if H.a.fg!=null and H.a.fg.n=="tornade":H.a.fg.amp=maxf(.4,u*k)
	var c:=proches(o.p,13).filter(func(e):return e.etat!="tenu" and not o.pr.has(e.id));if c.size():var v:Vector3=c[0].pos()-o.p;o.d=(o.d as Vector3).slerp(Vector3(v.x,0,v.z).normalized(),1-exp(-dt*2.4)).normalized() if v.length()>.3 else o.d
	var av:Vector3=o.p;var P:Vector3=av+(o.d as Vector3)*dt*3.4*u;var z:Array=J.C.pousse(P,.5,1.2);if z[1]:o.d=(o.d as Vector3).rotated(Vector3.UP,dt*3)
	P=z[0];P.y=lerpf(P.y,J.C.sol(P.x,P.z,P.y+.5,.8),1-exp(-dt*9));o.p=P
	for e in J.E:
		if o.pr.has(e.id)or not e.vivant or e.etat in["fuite","libre","tenu"]:continue
		var v:Vector3=e.pos()-P
		if absf(v.y)<2.5 and Vector2(v.x,v.z).length()<2.15:
			var n_:int=o.pr.size();var a0:=atan2(v.z,v.x);var t0:float=o.t
			if e.boss or e.etat=="rend":o.pr[e.id]=[e,0.0];e.touche(34,-(o.d as Vector3),1.0,.6,true);continue
			var hh:=(1.0+(n_%3)*.75)*k;if e.saisi(func():var w:float=to_.get("t",t0)-t0;var g:=a0+w*7.2;var r:=1.15+.45*minf(1,w)+(n_%2)*.35;var C:Vector3=to_.get("p",P);return C+Vector3(cos(g)*r,hh*smoothstep(0,.9,w)+sin(w*5+n_)*.18,sin(g)*r),7):o.pr[e.id]=[e,0.0];J.son("cri",e.pos(),.7,1.1)
	o.n+=dt
	if o.n>.28:
		o.n=0.0
		for id in o.pr:var e=o.pr[id][0];if is_instance_valid(e) and e.vivant and e.etat=="tenu":e.touche(8+J.am("onde"),Vector3.ZERO,0,0,true);J.fx.gerbe(e.pos()+Vector3(0,1,0),4,Vector3.ZERO,4);J.compte(1)
		J.casse(P,1.8,14);J.son("soufflevol",P,.8,.7);J.herbe_onde(P,4.2);J.secoue(.10)
	if randf()<dt*46*u:
		var a:=randf()*TAU;var r:=randf_range(.6,1.7);J.fx.un(P+Vector3(cos(a)*r,.1,sin(a)*r),Vector3(-sin(a)*5,randf_range(2.5,6),cos(a)*5),randf_range(.7,1.3),randf_range(.16,.34),1,Vector3(.13,.12,.105),-1.2)
	if randf()<dt*30*u:var a:=randf()*TAU;J.fx.un(P+Vector3(cos(a),randf()*3,sin(a)),Vector3(-sin(a)*7,randf_range(1,4),cos(a)*7),randf_range(.4,.9),randf_range(.010,.022),0,Vector3(3,1.3,.3),-1)
	if randf()<dt*3*u:J.pu.blocs(P,2,.8,3.5,.6,.8)
	cone.visible=true;cone.position=P;cone.scale=Vector3(minf(1,.35+u*.65),maxf(.05,u)*k,minf(1,.35+u*.65));cone.material_override.set_shader_parameter("f",u);cone.material_override.set_shader_parameter("s",o.t);cone.material_override.set_shader_parameter("dedans",0.0 if J.ville else 1.0)
	if fin:J.pu.bulle(P+Vector3(0,1.4,0),4.2,.45,.07);J.son("onde",P,.7,1.2);J.secoue(.25);_to_fin()
# ---- meteores
func _meteores()->void:
	var P:Vector3=H.pos();haut=plafond(P,9.5);_va("appel",.12,{"force":true,"vit":1.2});H.a.figure("monte",{"T":4.0,"im":.95,"haut":haut-1.0,"ech":1.9});J.cadre({"T":3.0,"d":1.2,"y":-.30,"p":-.24,"f":10.0,"x":.45});J.S.ton({"f":60,"f2":240,"v":.45,"d":1.1});J.S.bruit({"f":200,"f2":2400,"q":.6,"v":.4,"a":.7,"d":.4});J.pu.charge=.9;J.pu.blocs(P,20,1.4,5,1.0,.8);H.inv=1.6
	var c:=proches(P,15,dir,-.1).filter(func(e):return J.voit(P,e.pos()));var F:=P+dir*6.0;if c.size():F=c[0].pos()
	for k in 10:
		var e=c[k%c.size()] if c.size() else null;var a:=k*2.4;var r:=.55+.42*sqrt(k)*1.5;file.append({"t":1.08+k*.125,"e":e if k<c.size()*2 else null,"x":F+Vector3(cos(a)*r,0,sin(a)*r),"i":9-k,"k":k})
func _m_meteores(dt:float)->void:
	if ph==0 and t>.92:ph=1;_j("abat",.10,{"force":true,"vit":1.0});J.cadre({"T":2.0,"d":1.5,"y":.20,"p":.10,"f":9.0,"x":.75})
	if t<1.0 and randf()<dt*40:var a:=randf()*TAU;J.fx.un(H.pos()+Vector3(cos(a)*1.3,.1,sin(a)*1.3),Vector3(0,randf_range(4,8),0),.8,.012,0,Vector3(3,1.3,.3),-1)
	_chute();if t>1.75:libre=true
	if t>2.35 or(t>1.85 and H.J.cmd.x*H.J.cmd.x+H.J.cmd.y*H.J.cmd.y>.1):
		pluie.append_array(file);dt_=t;file=[];_rend()
var pluie:=[];var dt_:=0.0
func _chute()->void:
	while file.size() and t>=file[0].t:_tombe(file.pop_front())
func _tombe(z:Dictionary)->void:
	var x:Vector3=z.x;if z.e!=null and is_instance_valid(z.e) and z.e.vivant:x=z.e.pos()+Vector3(z.e.vx,0,z.e.vz)*.2
	x.y=J.C.sol(x.x,x.z,x.y+.6,.8);J.fx.cercle(x,1.5,.32);var k:int=z.k;var a=H.a.d[z.i]
	if a.etat in["bras","part","boite","sort"]:a.etat="orbe";a.t=0
	a.x=Vector3(x.x,0,x.z)-dir*2.2+Vector3(0,x.y+haut,0);for q_ in a.h.size():a.h[q_]=a.x
	a.v=(x-a.x).normalized()*36;H.a.tire(z.i,{"f":func():return x+Vector3(0,.15,0),"v":40.0,"T":.7,"ech":2.3,"fin":func(_a,_x):_crat(x,k==9)});J.S.bruit({"f":2600,"f2":260,"q":.7,"v":.28,"a":.02,"d":.26})
func _crat(x:Vector3,gros:bool)->void:
	var k:=1.7 if gros else 1.0;J.pu.cratere(x,k);J.son("onde",x,.95 if gros else .6,.85 if gros else randf_range(1.1,1.35));J.secoue(.5 if gros else .26);J.souffle(x,2.6*k,6);J.herbe_onde(x,3.6*k);J.casse(x,1.8*k,40)
	if gros:J.gel=.07;J.ralenti(.4,.25)
	for e in proches(x,2.1*k):var v:Vector3=e.pos()-x;e.touche(27+J.am("onde")*4,Vector3(v.x,0,v.z).normalized() if v.length()>.2 else dir,1.15,1.6,true);J.compte(1);e.effraie(.18)
# ---- chaque image
func maj(dt:float)->void:
	if to_.size():
		if J.cine or H.etat=="mort":_to_fin()
		else:_to_maj(dt)
	elif cone.visible:cone.visible=false
	if pluie.size():
		dt_+=dt
		while pluie.size() and dt_>=pluie[0].t:_tombe(pluie.pop_front())
	if n!="":
		if corps:
			if H.etat!="pouvoir":coupe()
		elif H.etat=="mort" or J.cine or J.dragon.on:coupe()
		else:t+=dt;call("_m_"+n,dt)
func geste(dt:float)->void:
	t+=dt;H.racine(18,dt,.9 if n!="tornade" else 1.0);var g:=n
	if g!="":call("_m_"+g,dt)
	else:H.va("libre")
func vide()->void:
	file=[];pluie=[];if to_.size():_to_fin()
	n="";libre=true;pris=null;cone.visible=false
