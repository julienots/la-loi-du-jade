# Les six pouvoirs des quatre violets : trou noir, rayon, roues, temps fige, faille, jugement
class_name PouvoirsV
const L:=[{"n":"sing","ic":"trou","t":"Trou noir","d":"Tout est aspiré, puis rejeté","c":40.0},{"n":"rayon","ic":"rayon","t":"Rayon","d":"Dirige-le du pouce, il brûle tout","c":35.0},{"n":"roues","ic":"roues","t":"Roues","d":"Quatre roues géantes qui broient et s’écrasent","c":35.0},{"n":"temps","ic":"temps","t":"Temps figé","d":"Tout s’arrête, tes coups tombent d’un bloc","c":45.0},{"n":"faille","ic":"faille","t":"Faille","d":"Tu frappes de portail en portail","c":38.0},{"n":"jugement","ic":"jugement","t":"Jugement","d":"Le ciel s’ouvre, guide la colonne du pouce","c":60.0}]
const VI:=Vector3(1.4,.5,3.2)
var v;var J;var H;var d:Array;var i:=0;var n:="";var t:=0.0;var ph:=0;var pris_:=false;var C:=Vector3.ZERO;var dir:=Vector3.FORWARD;var pris:=[];var gros:=0.0;var fr:=0.0;var dg:=0.0;var att:=0.0;var sonr:=0.0;var B_:=Vector3.ZERO;var le:=0.0;var lp:=Vector3.ZERO;var tl:=.8;var som:=0.0;var soc:=0.0
# roues, temps, faille
var pouce:=Vector2.ZERO;var ro_:=[];var gel_:={};var R:=0.0;var file:=[];var k_:=0;var glisse:=false;var g0:=Vector3.ZERO;var g1:=Vector3.ZERO;var cib=null;var frap:=false;var tt:=0.0;var po_:=[0.0,0.0];var poc:=[0.0,0.0]
# corps : Duan fait le geste ; sinon les dix le prennent et les violets partent seuls
var corps:=true
func besoin()->bool:return L[i].n in["rayon","faille","jugement"]
func _init(w)->void:v=w;J=w.J;H=w.H;d=w.d;i=clampi(int(J.sauve_.get("pouvoirv",0)),0,L.size()-1)
func q()->Dictionary:return L[i]
func choisit(k:int)->void:i=posmod(k,L.size());J.sauve_.pouvoirv=i
func cout()->float:return float(L[i].c)
func sol(x:Vector3,h:=1.0)->Vector3:return Vector3(x.x,J.C.sol(x.x,x.z,x.y+h,.5),x.z)
# un point vise que les murs ne cachent pas ; face a une facade, le pouvoir s'ouvre du cote degage le plus proche
func devant(P:Vector3,X:Vector3,marge:float,mini_:float)->Vector3:
	var D:=X-P;D.y=0;var l:=maxf(D.length(),mini_);var a0:=atan2(D.x,D.z);var o:=P+Vector3(0,1.6,0);var mieux:=P;var ml:=-1.0
	for k in 13:
		var a:float=a0+ceilf(k/2.0)*(1 if k%2 else -1)*PI/12;var u:=Vector3(sin(a),0,cos(a));var h:Dictionary=J.C.rayon(o,o+u*(l+marge),.25);var z:float=l if h.is_empty() else Vector2(h.p.x-P.x,h.p.z-P.z).length()-marge
		if z>=mini_:return P+u*z
		if z>ml:ml=z;mieux=P+u*maxf(z,.6)
	return mieux
func lance()->bool:
	if not v.peut():return false
	# le meme bouton arrete ce qui dure
	if n!="":
		if n=="rayon" and t>.6:t=99.0
		elif n=="temps" and ph==1 and t>.9:t=99.0
		elif n=="jugement" and ph==1 and t>1.6:t=99.0
		return false
	if v.jauge<cout():J.message("Les violets se rechargent");J.vibre(15);return false
	if H.guide:H.lache_guide()
	J.trait_coupe();var P:Vector3=H.pos();dir=H.dirv() if J.cmd.x!=0 or J.cmd.y!=0 else H.po.regard()
	n=L[i].n;t=0;ph=0;pris_=corps;tl=.8;fr=0;dg=0;v.jauge-=cout();H.inv=maxf(H.inv,.7);if corps:H.porte=true;H.p.tourne(atan2(dir.x,dir.z),.07)
	v.prend();for a in d:a.haut=.5;a.roule=0;a.av=1.0;a.lu=.15;a.dur=.3;a.X=P+dir*1.5+Vector3(0,1.3,0)
	call("_"+n);return true
func _geste(g:String,vit:=1.0,fondu:=.09)->void:if corps:H.va("violet",g,fondu,{"force":true,"vit":vit})
# le heros, pendant le geste
func geste(dt:float)->void:
	H.vx=H.lis(H.vx,0,12,dt);H.vz=H.lis(H.vz,0,12,dt)
	if n=="rayon":H.pivote(J.cy,11,dt)
	elif n=="jugement" and ph<2:var D:Vector3=C-H.pos();H.pivote(atan2(D.x,D.z),8,dt)
	if n=="" or not pris_ and H.te>.3 or(n not in["rayon","jugement","faille"]and(t>tl or(t>tl*.75 and Vector2(J.cmd.x,J.cmd.y).length()>.3))):
		if H.etat=="violet":H.va("libre")
		pris_=false
func fini_()->void:
	n="";pris_=false;glisse=false;H.p.visible=true;v.rend();for a in d:a.roule=0
func coupe()->void:
	for e in pris:if is_instance_valid(e) and e.etat=="tenu":e.lache(Vector3.ZERO,0,0)
	pris=[];gel_.clear();_degel()
	R=0;v.trou.visible=false;v.dome.visible=false;soc=0;poc=[0.0,0.0];if n!="":
		n="";pris_=false;glisse=false;H.p.visible=true;for a in d:a.roule=0
		if H.etat=="violet":H.va("libre")
func _blesse(c:Vector3,ra:float,q_:float,fort:float,h:float,f:=0.0)->int:
	var nb:=0
	for e in J.E.duplicate():
		if not e.vivant:continue
		var w:Vector3=e.pos()-c;var y:=w.y;w.y=0;var l:=w.length()
		if l<ra and absf(y)<3.2:nb+=1;e.touche(q_*(1-.4*l/ra)*(1.25 if e.boss else 1.0),w.normalized() if l>.12 else dir,fort,h,true);J.compte(1)
		if l<ra*2.6 and f>0 and e.vivant:e.effraie(f)
	return nb
func _souffle(c:Vector3,k:float,bruit:=1.0)->void:
	# la meme signature pour tous leurs grands chocs : air tordu, onde violette, sol fendu, blocs, arcs
	var s:=sol(c,1.0);J.pu.bulle(c,8.5*k,.55,.09,1.0);J.pu.bulle(c,4.5*k,.34,.07,1.0);J.fx.bulle(c,4.8*k,.40,1.0);J.fx.onde(s,8.5*k,.65,1.0);J.pu.fissure(s,4.2*k,11,1.0);J.pu.blocs(s,int(26*k),1.1,8.5*k,0,1.1);J.pu.lueur(c+Vector3(0,.6,0),100*k,.6,1.0);J.souffle(s,9*k,9);J.herbe_onde(s,13*k);J.fx.gerbe(c,int(70*k),Vector3(0,.3,0),13*k,VI);J.fx.gerbe(c,int(18*k),Vector3.ZERO,8,Vector3(2.4,1.9,3.2));J.vie.tourbillon(s,1.2*k)
	for m in int(14*k):var a:=randf()*TAU;J.fx.un(s+Vector3(cos(a)*.8,.2,sin(a)*.8),Vector3(cos(a)*randf_range(7,12)*k,randf_range(.4,2.4),sin(a)*randf_range(7,12)*k),randf_range(.9,1.6),randf_range(.28,.55),1,Vector3(.11,.10,.125),-.25)
	for m in int(8*k):var a:=randf()*TAU;var r:=randf_range(1.5,5.5)*k;J.pu.arc(c,s+Vector3(cos(a)*r,.06,sin(a)*r),randf_range(.18,.42),1.7,1.0)
	J.son("onde",c,1.2*bruit,.62);J.son("claque",c,.9*bruit,.5);J.S.ton({"f":62,"f2":24,"v":.75*bruit,"d":1.0});J.S.bruit({"f":420,"f2":40,"q":.6,"v":.8*bruit,"d":1.2});J.secoue(.55*k);J.gel=maxf(J.gel,.09*k);J.ralenti(.28,.35*k);J.vibre(int(110*k));J.cq.y+=.08*k
# ---- trou noir
func _sing()->void:
	var P:Vector3=H.pos();var D0:Vector3=H.po.regard();var c:Array=H.po.proches(P,16,D0,.2).filter(func(e):return J.voit(P,e.pos()));var but:Vector3=P+D0*6.0
	if c.size():
		but=Vector3.ZERO;var k:=mini(3,c.size());for m in k:but+=c[m].pos()/k
		if Vector2(but.x-P.x,but.z-P.z).length()<3.2:but=P+D0*3.6
	but=devant(P,Vector3(but.x,P.y,but.z),1.3,3.0)
	but.y=J.C.sol(but.x,but.z,P.y+1.0,1.2);C=but+Vector3(0,minf(2.1,H.po.plafond(but,3.4)-.6),0);pris=[];gros=0;var D:=but-P
	if corps:H.p.tourne(atan2(D.x,D.z),.08)
	_geste("pousse",1.25);tl=.85;J.cadre({"T":2.9,"d":1.6,"y":.15,"p":.07,"f":10.0,"x":.7});for a in d:a.dur=.30;a.haut=.9
	J.S.ton({"f":44,"f2":30,"v":.6,"d":1.9,"a":.4});J.S.bruit({"f":1600,"f2":120,"q":.7,"v":.45,"a":1.2,"d":.5});J.son("sort",P,1,.6);J.vibre(40)
func _m_sing(dt:float)->void:
	var T1:=.46;var T2:=2.10
	for a in d:var g:=t*9.0*(1 if a.j else -1);a.X=C;a.axe=Vector3(sin(g*.55+a.i*PI*.5),.35*cos(g*.4+a.i)+.3*a.k,cos(g*.55+a.i*PI*.5)).normalized();a.R_=(.62+gros*.62)*(1.0+.15*a.i);a.E_=3.6+gros*2.0-.35*a.i
	if ph==0 and t>=T1:ph=1;v.trou.visible=true;J.son("aspire",C,1,.6);J.pu.bulle(C,3.2,.5,.09,1.0);J.pu.lueur(C,40,.5,1.0);J.secoue(.3);J.ralenti(.5,.25);J.pu.blocs(sol(C,.3),20,2.4,2.0,1.6,.9)
	if ph==1:
		var u:=(t-T1)/(T2-T1);gros=lerpf(gros,(1.05+.35*u+.04*sin(t*31)) if t<T2-.14 else .12,1-exp(-dt*(7.0 if t<T2-.14 else 26.0)));le=3.2*gros;lp=C
		for e in J.E:
			if not e.vivant or pris.has(e)or e.etat in["libre","tenu"]:continue
			var w:Vector3=C-e.pos();var l:=Vector2(w.x,w.z).length()
			if l<9.5 and absf(w.y)<5:
				if e.boss:
					# trop lourd pour decoller : il est tire et ralenti
					if l>1.8:e.p.position=J.C.pousse(e.pos()+Vector3(w.x,0,w.z)/l*dt*3.4,.36,1.6)[0]
				elif l<9.5*minf(1,.35+u*1.6):
					var k:=pris.size();var a0:=atan2(-w.z,-w.x);var t0:=t;var C0:=C
					if e.etat in["rend","fuite"]:e.etat="touche"
					if e.saisi(func():var z:=maxf(0,t-t0);var r:=maxf(.75+.22*(k%3),l*exp(-z*2.1));var g:=a0+z*(2.2+3.2*minf(1,z));return Vector3(C0.x+cos(g)*r,C0.y-1.0+((k%3)-1)*.45*minf(1,z),C0.z+sin(g)*r),6.5):pris.append(e);J.son("cri",e.pos(),.6,randf_range(.9,1.2))
		fr+=dt
		while fr>.03:
			fr-=.03;var a:=randf()*TAU;var r:=randf_range(3,6.5);var p:=C+Vector3(cos(a)*r,randf_range(-1.6,1.6),sin(a)*r);var w:=C-p;J.fx.un(p,w*2.1+Vector3(-w.z,0,w.x)*1.1,.46,randf_range(.010,.022),0,Vector3(1.3,.42,3.1),0)
			if randf()<.35:var y:float=J.C.sol(p.x,p.z,C.y,.3);J.fx.un(Vector3(p.x,y+.1,p.z),(C-Vector3(p.x,y,p.z))*1.5,.7,randf_range(.12,.26),1,Vector3(.10,.095,.115),-.5)
			if randf()<.22:J.pu.arc(C,C+Vector3(randf_range(-2,2),randf_range(-1.8,1),randf_range(-2,2)),.10,1.2,1.0)
		J.secoue(.10+.12*u);if fmod(t,.35)<dt:J.herbe_onde(Vector3(C.x,0,C.z),5.0)
		if t>=T2:
			ph=2;v.trou.visible=false;gros=0;var s:=sol(C,.3);_souffle(C,1.1);J.casse(s,6.5,90)
			for e in J.E.duplicate():
				if not e.vivant:continue
				var w:Vector3=e.pos()-s;w.y=0;var l:=w.length()
				if l<8:
					var D:=w.normalized() if l>.15 else Vector3(randf()-.5,0,randf()-.5).normalized();var tenu:bool=e.etat=="tenu";e.touche((120.0 if tenu else 62.0*(1-.45*l/8))*(1.0 if not e.boss else 1.3),D,1.8,2.4,true);if e.etat=="tenu":e.lache(D,9.5,4.6)
					J.compte(1)
				if l<20:e.effraie(.35)
			# personne ne reste accroche : le chrono repart avec le pouvoir suivant
			for e in pris:if is_instance_valid(e) and e.etat=="tenu":e.lache(Vector3.ZERO,0,0)
			pris=[]
	if ph==2 and t>T2+.30:fini_()
# ---- rayon : il suit le pouce
func _rayon()->void:
	_geste("pousse",1.5,.10);tl=99;v.ray.material_override.set_shader_parameter("l",.34);for a in d:a.dur=.16;a.haut=0;a.R_=.13+.045*a.i;a.E_=1.7+.15*a.i
	J.S.ton({"f":70,"f2":420,"v":.35,"d":.35,"a":.1});J.S.bruit({"f":300,"f2":3000,"q":.8,"v":.3,"a":.25,"d":.15})
func _m_rayon(dt:float)->void:
	var fin:bool=t>2.9 or H.etat!="violet";var z:Vector3=-J.cam.global_basis.z;var Y:float=H.p.rotation.y;var f:=Vector3(sin(Y),clampf(z.y,-.6,.6),cos(Y)).normalized();var m:Vector3=(H.p.os("wrist.L")+H.p.os("wrist.R"))*.5;if ph==1:f=(B_-m).normalized()
	for a in d:a.X=m+f*(.26+.22*a.i);a.axe=f;a.R_=(.13+.045*a.i)*(1+.07*sin(t*40-a.i*1.3));a.roule=14.0 if a.j else -14.0
	if ph==0 and t>.34:ph=1;B_=m+f*4;J.son("onde",H.pos(),.9,1.5);J.secoue(.35);J.pu.bulle(d[3].x,2.4,.35,.07,1.0);J.pu.lueur(d[3].x,60,.35,1.0);J.cq-=H.po.regard()*.16;J.vibre(60)
	if ph==0 and t>.26 and H.p.piste.c.nom=="pousse":H.p.joue("rayon",.12)
	if ph==1:
		H.inv=maxf(H.inv,.05);if H.p.fini():H.p.joue("rayon",.2,{"force":true})
		var o:Vector3=J.cam.global_position+z*2.6;var r:Dictionary=J.C.rayon(o,o+z*34,.03);var lim:float=r.t*34 if r.size() else 34.0;var vise:Vector3=o+z*lim;var b:=.12
		# une aide legere : le faisceau colle a celui qu'on regarde
		for e in J.E:if e.vivant and e.etat!="fuite":
			var w:Vector3=e.pos()+Vector3(0,1.1,0)-J.cam.global_position;var g:=w.angle_to(z);if w.length()<lim+3 and g<b:b=g;vise=e.pos()+Vector3(0,1.1,0)
		var A_:Vector3=d[3].x;var D:=(vise-A_).normalized();var r2:Dictionary=J.C.rayon(A_+D*.4,A_+D*34,.04);var bout:Vector3=r2.p if r2.size() else A_+D*34;B_=bout if t<.38 else B_.lerp(bout,1-exp(-dt*16));D=(B_-A_).normalized();var lg:=A_.distance_to(B_);dg+=dt;v.ray.visible=true;le=2.6;lp=A_
		var tape:=dg>=.10
		if tape:dg-=.10
		for e in J.E.duplicate():
			if not e.vivant:continue
			var P:Vector3=e.pos();var p:=Geometry3D.get_closest_point_to_segment(P+Vector3(0,1.05,0),m,B_)
			if Vector2(p.x-P.x,p.z-P.z).length()<.66 and p.y>P.y-.2 and p.y<P.y+2.1:
				if tape:
					var h:=Vector3(D.x,0,D.z).normalized();e.touche(10.5*(1.6 if e.boss else 1.0),h,1.25 if e.pv<16 else 0.0,1.2,true);e.effraie(.03);J.fx.gerbe(p,5,-D,5,VI);J.compte(1)
					if e.vivant and e.etat not in["vole","tenu"]and not e.boss:e.p.position=J.C.pousse(P+h*.13,.36,1.6)[0]
				if randf()<dt*18:J.pu.arc(p,p+Vector3(randf_range(-.8,.8),randf_range(-.9,.9),randf_range(-.8,.8)),.09,1,1.0)
		if tape:
			J.casse(B_,1.2,13);J.fx.gerbe(B_,7,-D*.8,6,VI);J.fx.un(B_,Vector3(randf_range(-1,1),1.6,randf_range(-1,1)),.9,.24,1,Vector3(.12,.11,.135),-.5);J.pu.lueur(B_-D*.3,26,.16,1.0);J.vibre(12)
			if fmod(t,.5)<.1 and lg<33 and B_.y-J.C.sol(B_.x,B_.z,B_.y+.2,.3)<.35:J.pu.fissure(B_-Vector3(0,maxf(0,B_.y-J.C.sol(B_.x,B_.z,B_.y+.2,.3)),0),.9,5,1.0)
		if randf()<dt*26:var u:=randf();J.pu.arc(A_.lerp(B_,u*.5),A_.lerp(B_,u*.5+.12)+Vector3(randf()-.5,randf()-.5,randf()-.5)*.5,.07,.9,1.0)
		J.secoue(.13);var mt:ShaderMaterial=v.ray.material_override;mt.set_shader_parameter("a",A_);mt.set_shader_parameter("b",B_);_ronfle(900,88)
	att+=((1.0 if ph==1 and not fin else 0.0)-att)*(1-exp(-dt*16))
	if fin:
		if H.etat=="violet":H.va("libre")
		fini_()
func _ronfle(f:float,g:float)->void:
	sonr-=1/60.0;if sonr<=0:sonr=.34;J.S.bruit({"f":f,"f2":f*.84,"q":1.6,"v":.26,"a":.08,"d":.42});J.S.ton({"f":g,"f2":g*.95,"v":.30,"a":.08,"d":.42,"ty":1})
# ---- roues : elles labourent, elles mordent, elles reviennent se fracasser l'une contre l'autre
func _roues()->void:
	_geste("abat",1.35);tl=.95;var P:Vector3=H.pos();var c:=dir.cross(Vector3.UP);ro_=[]
	for a in d:a.dur=.34;a.lu=.45;a.haut=1.1;a.R_=.92;a.E_=6.5;var o_:Vector3=P+dir*(1.7-.7*a.k)+c*a.s*(.9+1.15*a.k);a.X=o_+Vector3(0,1.05,0);a.axe=c;ro_.append({"p":o_,"d":(dir+c*a.s*(.14+.22*a.k)).normalized(),"v":0.0,"vus":{},"y":0.0,"cib":-1})
	J.cadre({"T":2.6,"d":1.3,"y":-.20,"p":-.02,"f":9.0,"x":.6});J.S.ton({"f":50,"f2":120,"v":.45,"d":.6});J.son("sort",P,1,.55)
func _m_roues(dt:float)->void:
	if ph==0:
		if t>.52:
			ph=1;for a in d:var s:=sol(a.x,.6);J.pu.fissure(s,1.6,8,1.0);J.pu.blocs(s,9,.5,5,0,.9);J.pu.lueur(s,40,.3,1.0);J.fx.poussiere(s,10,.8)
			J.son("onde",H.pos(),.9,.9);J.secoue(.38);J.vibre(70)
		return
	var M:=Vector3.ZERO;var nb:=0
	for e in J.E:if e.vivant and e.etat not in["fuite","rend"]and e.pos().distance_to(H.pos())<17:M+=e.pos();nb+=1
	if ph==1 and t>2.15:
		ph=2;tt=0;C=M/nb if nb else (ro_[0].p+ro_[1].p)*.5;var b=null;for e in J.E:if e.vivant and(b==null or e.pos().distance_to(C)<b.pos().distance_to(C)):b=e
		if b!=null and b.pos().distance_to(C)<9:C=b.pos()
		C=sol(C);var w:Vector3=ro_[1].p-ro_[0].p;w.y=0;w=w.normalized() if w.length()>.4 else dir.cross(Vector3.UP);g0=w;for m in 4:ro_[m].vus.clear();J.son("geste",ro_[m].p,.8,.5)
	if ph==2:tt+=dt
	for m in 4:
		var a=d[m];var o:Dictionary=ro_[m];o.v=minf(13.0,o.v+dt*(26 if ph==1 else 34));var but=null
		if ph==1:
			var bs:=1e9;o.cib=-1
			for e in J.E:if e.vivant and e.etat not in["fuite","rend"]and float(o.vus.get(e.id,-9))+.9<t:
				var w:Vector3=e.pos()-o.p;w.y=0;var l:=w.length();var sc:=l-w.normalized().dot(o.d)*3;for z in 4:if z!=m and ro_[z].cib==e.id:sc+=5
				if l<15 and sc<bs and J.voit(o.p,e.pos()):bs=sc;but=w;o.cib=e.id
			if but==null and t>1.0:but=(H.pos() as Vector3)+Vector3(cos(t*1.6+m*PI*.5),0,sin(t*1.6+m*PI*.5))*5-o.p
		else:
			# elles s'ecartent en croix, puis foncent toutes au centre
			var cote:Vector3=C+(g0 if m<2 else g0.cross(Vector3.UP))*(4.6 if m%2 else -4.6);but=(cote if tt<.42 else C)-o.p
		if but!=null:but.y=0;if but.length()>.05:o.d=(o.d as Vector3).slerp((but as Vector3).normalized(),1-exp(-dt*(5.5 if ph==1 else 11.0))).normalized() if (o.d as Vector3).dot(but.normalized())>-.98 else (o.d as Vector3).rotated(Vector3.UP,.2)
		o.d.y=0;o.d=(o.d as Vector3).normalized();var pas:float=o.v*dt*(1.25 if ph==2 and tt>.42 else 1.0);var z:Array=J.C.pousse(o.p+o.d*pas,.5,1.2);if z[1]:o.d=(o.d as Vector3).rotated(Vector3.UP,dt*7*(1 if m%2 else -1));J.casse(o.p,1.4,60*dt)
		var np:Vector3=z[0];np.y=J.C.sol(np.x,np.z,o.p.y+1.0,.6);np.y=lerpf(o.p.y,np.y,1-exp(-dt*16));o.p=np;var ax:=(o.d as Vector3).cross(Vector3.UP).normalized();var pen:=ax.rotated(o.d,(.12+.05*sin(t*9))*a.s);a.dur=.10;a.haut=0;a.X=o.p+Vector3(0,a.r+a.ech*.016-.06,0);a.axe=pen;a.roule=-o.v/maxf(.3,a.r)
		if randf()<dt*28:J.fx.un(o.p-o.d*.5+Vector3(0,.1,0),-o.d*randf_range(3,7)+Vector3(randf()-.5,randf_range(2,5),randf()-.5)*1.4,.6,randf_range(.010,.022),0,VI,7)
		if randf()<dt*15:J.fx.un(o.p-o.d*.6+Vector3(0,.15,0),-o.d*2+Vector3(0,randf_range(.8,2.2),0),randf_range(.7,1.2),randf_range(.18,.36),1,Vector3(.115,.108,.11),-.4)
		if randf()<dt*9:J.pu.arc(o.p+Vector3(0,.05,0),o.p+Vector3(randf()-.5,.05,randf()-.5)*2.6,.14,1.3,1.0)
		o.y+=pas;if o.y>2.3:o.y=0.0;J.pu.fissure(o.p,.95,6,1.0);J.pu.blocs(o.p,2,.3,4,0,.7);J.herbe_onde(o.p,2.2)
		for e in J.E.duplicate():
			if not e.vivant or float(o.vus.get(e.id,-9))+.9>t:continue
			var w:Vector3=e.pos()-o.p;if absf(w.y)>2:continue
			w.y=0;if w.length()<1.05:
				o.vus[e.id]=t;var D:=((o.d as Vector3)*.7+w.normalized()*.5).normalized();e.touche(24+J.am("onde")*3,D,1.3,1.7,true);e.effraie(.15);var c:Vector3=e.pos()+Vector3(0,1,0);J.fx.gerbe(c,16,D,8,VI);J.pu.bulle(c,1.8,.28,.06,1.0);J.pu.lueur(c,34,.24,1.0);J.son("coup",c,1,.7);J.son("ricochet",c,.6,.6);J.gel=maxf(J.gel,.04);J.secoue(.2);J.vibre(35);J.compte(1)
	J.secoue(.045);le=1.6;lp=(d[0].x+d[1].x+d[2].x+d[3].x)*.25;_ronfle(240,58)
	if ph==2 and tt>.42 and((ro_[0].p as Vector3).distance_to(ro_[1].p)<1.3 or tt>1.5):
		var c:Vector3=((ro_[0].p+ro_[1].p)*.5 as Vector3)+Vector3(0,1,0);_souffle(c,.95);J.casse(c,4,80);_blesse(c-Vector3(0,1,0),4.8,86+J.am("onde")*8,1.7,2.3,.3);J.son("ricochet",c,1.2,.45);fini_();for a in d:a.v=Vector3(randf()-.5,1.4,randf()-.5)*9
# ---- temps fige : rien ne bouge sauf lui ; les coups s'accumulent et tombent ensemble
func _temps()->void:
	_geste("appel",1.5,.10);tl=.95;C=H.pos();gel_.clear();R=0
	for a in d:a.dur=.45;a.haut=.4;a.X=C+Vector3(0,2.3,0);a.axe=Vector3.UP;a.R_=.45;a.E_=2.6
	J.cadre({"T":1.5,"d":1.7,"y":-.10,"p":.05,"f":10.0,"x":.3});J.S.ton({"f":220,"f2":40,"v":.5,"d":1.1,"a":.05});J.S.bruit({"f":3200,"f2":90,"q":.8,"v":.4,"a":.5,"d":.5})
func dans(x:Vector3)->bool:return R>.5 and(x-C).length_squared()<R*R
# 0 : arrete, 1 : libre ; un chef resiste
func fige(e)->float:
	if R<.5 or not dans(e.pos()):return 1.0
	return .28 if e.boss else 0.0
func garde(e,q_:float,D:Vector3,fo:float,h:float)->bool:
	if R<.5 or ph!=1 or e.boss or not dans(e.pos()):return false
	var g:Dictionary=gel_.get(e.id,{"e":e,"q":0.0,"d":D,"f":0.0,"h":0.0,"n":0});g.q+=q_;g.d=D;g.f=maxf(g.f,fo);g.h=maxf(g.h,h);g.n+=1;gel_[e.id]=g;e.vu=3;var c:Vector3=e.pos()+Vector3(0,1.1,0);J.pu.bulle(c,.8+.1*g.n,.3,.045,1.0);J.pu.lueur(c,14,.2,1.0);for k in 2:J.pu.arc(c,c+Vector3(randf()-.5,randf()-.5,randf()-.5)*1.5,.3,1.1,1.0)
	J.S.ton({"f":300+60*mini(12,g.n),"f2":280+60*mini(12,g.n),"v":.2,"d":.25});return true
# une peau de lumiere sur ceux qui sont arretes ; elle se fend a chaque coup recu
var glace:={}
func _gel(e)->void:
	if not glace.has(e.id):
		var m:=ShaderMaterial.new();m.shader=load("res://shaders/fige.gdshader");glace[e.id]={"e":e,"m":m};for k in e.p.mail:if k!="cheveux" and k!="poils" and k!="yeux":e.p.mail[k].material_overlay=m
	glace[e.id].m.set_shader_parameter("coups",minf(1.0,gel_[e.id].n*.16) if gel_.has(e.id)else 0.0)
func _degel(un_=null)->void:
	for id in glace.keys():
		if un_!=null and id!=un_.id:continue
		var e=glace[id].e;if is_instance_valid(e)and e.la_():for k in e.p.mail:e.p.mail[k].material_overlay=null
		glace.erase(id)
func _m_temps(dt:float)->void:
	if ph==0:
		if t>.58:
			ph=1;pris_=corps;soc=.72;v.dome.visible=true;v.dome.position=C;J.pu.bulle(C+Vector3(0,1.2,0),11,.7,.11,1.0);J.fx.onde(C,10,.8,1.0);J.pu.lueur(C+Vector3(0,2,0),80,.6,1.0);J.son("onde",C,1,.5);J.son("aspire",C,.9,.5);J.secoue(.3);J.vibre(90);if int(J.sauve_.get("tps",0))<3:J.sauve_.tps=int(J.sauve_.get("tps",0))+1;J.message("Frappe : tout tombera d’un bloc")
		return
	if ph==1:
		R=lerpf(R,9.0,1-exp(-dt*7));tt+=dt;le=.9;lp=C+Vector3(0,3.2,0)
		for a in d:
			var g:float=t*[-.48,.62,-.34,.40][a.i]+a.k*PI*.5;a.dur=.5 if t<1.2 else .01;a.haut=0;a.X=C+Vector3(0,.3+.05*a.i,0);a.R_=R*(.925+.02*a.i);a.E_=3.0;a.lu=1.15;a.axe=Vector3(sin(g)*.9,.42+.5*a.k,cos(g)*.9).normalized();a.av=.0;a.roule=1.4
		if fmod(t,.5)<dt:J.S.ton({"f":1180 if fmod(t,1.0)<.5 else 880,"f2":700,"v":.10,"d":.07})
		if randf()<dt*16:var a:=randf()*TAU;var r:=randf()*R;J.fx.un(C+Vector3(cos(a)*r,randf_range(.2,3),sin(a)*r),Vector3.ZERO,1.4,randf_range(.010,.020),0,VI,0)
		for e in J.E:if e.vivant and not e.boss and e.la_()and dans(e.pos()):_gel(e)
		for g in gel_.values():if is_instance_valid(g.e)and g.e.la_()and randf()<dt*(3+g.n*2):var c:Vector3=g.e.pos()+Vector3(0,randf_range(.4,1.7),0);J.pu.arc(c,c+Vector3(randf()-.5,randf()-.5,randf()-.5)*.9,.10,.8,1.0)
		if t>5.6 or H.etat=="mort":
			ph=2;tt=0;soc=0;file=gel_.values();var z:=Vector2(H.pos().x-C.x,H.pos().z-C.z)
			for b in J.fx.bal:if not b.ami and dans(b.x):var s:Vector3=(b.src.pos()+Vector3(0,1.1,0)-b.x) if b.src!=null and is_instance_valid(b.src)else -b.d;b.d=s.normalized();b.ami=true;b.t=0.0;b.v*=1.3
			J.S.bruit({"f":200,"f2":4200,"q":.7,"v":.4,"a":.25,"d":.1});J.ralenti(.35,.3)
	if ph==2:
		tt+=dt;R=lerpf(R,0,1-exp(-dt*9));le=1.5;lp=C+Vector3(0,2,0)
		for a in d:a.dur=.01;a.R_=maxf(.3,R);a.E_=3;a.X=C+Vector3(0,1.4,0)
		while file.size() and tt>.10:
			# la note : un par un, tres vite
			tt-=.07;var g:Dictionary=file.pop_front();var e=g.e
			if is_instance_valid(e)and e.vivant:
				var c:Vector3=e.pos()+Vector3(0,1.1,0);gel_.erase(e.id);_degel(e);var k:=minf(1.6,1.1+g.n*.08);e.touche(g.q*1.3+22,g.d,maxf(k,g.f),maxf(1.2,g.h),true);J.pu.bulle(c,2.4,.32,.08,1.0);J.pu.lueur(c,60,.3,1.0);J.fx.gerbe(c,26,g.d,9,VI);J.fx.impact(c,g.d,1.0);J.son("coup",c,1,.7);J.son("claque",c,.8,.6);J.secoue(.28);J.gel=maxf(J.gel,.05);J.vibre(40);J.compte(g.n)
				for m in 4:J.pu.arc(c,c+Vector3(randf()-.5,randf()-.5,randf()-.5)*3,.2,1.5,1.0)
		if file.is_empty()and R<.6:R=0;v.dome.visible=false;gel_.clear();_degel();J.pu.bulle(C+Vector3(0,1.2,0),5,.4,.06,1.0);fini_()
	v.dome.scale=Vector3.ONE*maxf(.05,R);v.dome.material_override.set_shader_parameter("f",smoothstep(.5,6,R))
# ---- faille : un anneau pour entrer, l'autre pour sortir
func _faille()->void:
	var P:Vector3=H.pos();file=[];k_=0;var c:Array=H.po.proches(P,17,H.po.regard(),-.25).filter(func(e):return e.etat!="rend" and J.voit(P,e.pos()));if c.is_empty():c=H.po.proches(P,8)
	var N:=mini(5,maxi(c.size(),3 if c.size() else 0));if c.size() and c[0].boss:N=4
	for k in N:file.append(c[k%c.size()])
	_geste("pousse",1.6,.08);tl=99;glisse=true;H.inv=1.0;tt=-.34;cib=null;poc=[1.0,0.0];var a=d[0];a.X=P+dir*1.0+Vector3(0,1.08,0);a.axe=dir;a.R_=1.02;a.E_=4.4;a.dur=.20;a.haut=0;var b=d[1];b.X=P+dir*1.2+Vector3(0,1.2,0);b.dur=.2;b.haut=0;b.R_=.3;b.E_=2;b.axe=dir
	_sortie(P);J.cadre({"T":.5+N*.55,"d":1.5,"y":.15,"p":.10,"f":9.0,"x":.3});J.S.ton({"f":160,"f2":52,"v":.4,"d":.5});J.S.bruit({"f":700,"f2":2600,"q":.8,"v":.3,"a":.1,"d":.3})
# choisit ou ressortir pour le coup suivant, et y ouvre l'autre portail
func _sortie(P:Vector3)->void:
	while file.size()and not(is_instance_valid(file[0])and file[0].vivant):file.pop_front()
	if file.is_empty():
		cib=null
		if k_==0:
			# personne : il traverse simplement la distance
			var o:=P+Vector3(0,1,0);var r:Dictionary=J.C.rayon(o,o+dir*9,.3);var x:=P+dir*(maxf(0,9*r.t-.7) if r.size()else 9.0);g1=sol(Vector3(x.x,P.y,x.z),1.6);_ouvre(g1,dir)
		return
	cib=file.pop_front();var e:Vector3=cib.pos();var Y:float=J.cy;var mieux:=-1e9;var D:=dir
	for a in[.9,-.9,.35,-.35,1.9,-1.9,2.9]:
		var z:float=a*(1 if k_%2 else -1);var w:=Vector3(sin(Y+z),0,cos(Y+z));var x:=e-w*1.45;var p:Vector3=J.C.pousse(x,.36,1.7)[0];var s:float=-absf(a)*.25-p.distance_to(x)*4-(0.0 if J.voit(x,e) else 5.0)-absf(J.C.sol(x.x,x.z,e.y+1,.5)-e.y)*2
		if s>mieux:mieux=s;D=w
	var x:Vector3=J.C.pousse(e-D*1.45,.36,1.7)[0];g1=sol(Vector3(x.x,e.y,x.z),1.2);dir=D;_ouvre(g1,D)
func _ouvre(x:Vector3,D:Vector3)->void:var b=d[1-k_%2];_saute(b,x-D*.35+Vector3(0,1.08,0),D,.16);poc[1-k_%2]=1.0
func _saute(a,X:Vector3,D:Vector3,du:float)->void:
	a.X=X;a.axe=D;a.dur=du;a.haut=.0;a.R_=1.02;a.E_=4.4;if a.et=="orbe":a.o=a.x;a.t=0
func _m_faille(dt:float)->void:
	tt+=dt;H.inv=maxf(H.inv,.3);if tt<0:return
	var P:Vector3=H.pos();var TD:=.12;var TF:=.56
	if ph==0:
		# il entre
		if cib==null and k_>0:
			ph=3;tt=0;return
		ph=1;tt=0;frap=false;g0=P;H.p.visible=false;J.son("geste",P,1,.5);J.pu.bulle(P+Vector3(0,1.1,0),2,.3,.08,1.0);J.pu.lueur(P+Vector3(0,1.1,0),36,.25,1.0);J.fx.gerbe(P+Vector3(0,1.1,0),22,Vector3.ZERO,6,VI);J.vibre(25)
		if cib!=null and is_instance_valid(cib)and cib.vivant:
			var e:Vector3=cib.pos();if e.distance_to(g1)>2.2 or e.distance_to(g1)<.8:g1=sol(J.C.pousse(Vector3(e.x,e.y,e.z)-dir*1.45,.36,1.7)[0],1.2);_ouvre(g1,dir)
	if ph==1:
		var u:=minf(1,tt/TD);var x:=g0.lerp(g1,u*u*(3-2*u));H.p.position=x;H.vx=0;H.vz=0
		for m in 2:J.fx.un(x+Vector3(randf()-.5,randf_range(.4,1.8),randf()-.5)*.6,(g1-g0)*.6,.35,randf_range(.012,.026),0,VI,0)
		if u>=1:
			poc[k_%2]=0.0;d[k_%2].R_=.22;d[k_%2].E_=1.8;ph=2;H.p.visible=true;H.place_(g1,atan2(dir.x,dir.z));J.pu.bulle(g1+Vector3(0,1.1,0)-dir*.3,2.4,.3,.09,1.0);J.pu.lueur(g1+Vector3(0,1.1,0),44,.25,1.0);J.son("sort",g1,1,.5);J.fx.poussiere(g1,6,.5)
			if cib!=null and is_instance_valid(cib):
				var der:=file.is_empty();var g:String="lourd" if der else ["coup9","coup4b","coup13","coup3"][k_%4];var c:Dictionary=Base.clips[g];var vi:=1.55 if not der else 1.9;H.imp=c.impact/vi;H.tou=c.touche;H.cib=cib;H.p.joue(g,.03,{"force":true,"vit":vi});H.p.piste.t=.04;H.contacte(cib);TF=.56
			else:H.p.joue("recep",.05,{"force":true});H.imp=9
	elif ph==2:
		H.p.visible=true;H.vx=dir.x*1.9*maxf(0,1-tt*3);H.vz=dir.z*1.9*maxf(0,1-tt*3)
		if cib==null or not is_instance_valid(cib):
			if tt>.30:ph=3;tt=0
			return
		if not frap and tt>=TD+H.imp:
			frap=true;var der:=file.is_empty();var c:Vector3=cib.pos()+Vector3(0,1.15,0);var f:=dir;cib.touche((92.0 if der else 46.0)+J.am("guide")*5,f,1.7 if der else 1.05,2.0 if der else 1.1,true);J.fx.impact(c,f,1.2);J.pu.choc(c,f,1.0);J.pu.bulle(c,2.2,.3,.08,1.0);J.pu.lueur(c,50,.25,1.0);J.fx.gerbe(c,24,f,9,VI);J.son("coup",c,1,.8);J.gel=maxf(J.gel,.06);J.secoue(.26);J.vibre(40);J.cq+=f*.10;J.compte(1);H.colere(5)
			poc[k_%2]=0.0
			if der:
				for a in d:_saute(a,c,f,.07);a.R_=.5
				poc=[0.0,0.0];J.apres(.06,func():_souffle(c,.7,.9);_blesse(c-Vector3(0,1.1,0),3.4,40,1.3,1.6,.2))
				ph=3;tt=0;return
			# le portail d'arrivee devient celui du depart suivant : il pivote devant lui
			k_+=1;_sortie(H.pos());if cib!=null:_saute(d[k_%2],H.pos()+dir*.0+Vector3(0,1.08,0)+(g1-H.pos()).normalized()*.9,(g1-H.pos()).normalized(),.10);poc[k_%2]=1.0;g0=H.pos()
		if frap and tt>TF:ph=0;if cib==null:ph=3;tt=0
	elif ph==3:
		glisse=false;poc=[0.0,0.0]
		if tt>.34:
			if H.etat=="violet":H.va("libre")
			fini_()
# ---- jugement : deux couronnes dans le ciel, une colonne que le pouce promene
func _jugement()->void:
	var P:Vector3=H.pos();_geste("appel",1.15,.12);tl=99;H.inv=5.0;C=P+H.po.regard()*6.0;C=sol(C,1.4);var c:Array=H.po.proches(P,15,H.po.regard(),.3).filter(func(e):return J.voit(P,e.pos()));if c.size():C=sol(c[0].pos(),.6)
	C=sol(devant(P,C,1.0,2.4),1.5)
	R=0;fr=0;g0=Vector3(0,H.po.plafond(C,8.6)-.5,0);soc=1.25 if g0.y>7 else .7;for a in d:a.dur=.85;a.haut=1.0;a.X=C+g0;a.axe=Vector3.UP;a.av=.6;a.lu=1.0
	J.cadre({"T":4.6,"d":3.0,"y":.10,"p":-.17,"f":16.0,"x":.5});J.S.ton({"f":38,"f2":76,"v":.6,"d":1.3,"a":.4});J.S.bruit({"f":90,"f2":900,"q":.6,"v":.5,"a":1.0,"d":.4});J.son("charge",P,1,.6);J.pu.blocs(P,18,1.4,5,1.0,.8);J.pu.bulle(P+Vector3(0,1,0),3.5,.6,.07,1.0);v.ray.material_override.set_shader_parameter("l",2.7)
func _m_jugement(dt:float)->void:
	if H.etat!="violet" and ph<2:ph=2;tt=0
	if ph<2:
		# le pouce (ou le manche) pousse la colonne sur le sol, et la vue suit la colonne s'il la pousse hors champ ; au repos, elle glisse vers l'homme le plus proche sans faire tourner la vue
		var P:Vector3=H.pos();var fo:=Vector3(sin(J.cy),0,cos(J.cy));var dr:=Vector3(-fo.z,0,fo.x);var w:Vector3=dr*(pouce.x*9.0+J.cmd.x*7.0*dt)+fo*(-pouce.y*11.0+J.cmd.y*7.0*dt);pouce=pouce*exp(-dt*22)
		var main_:=w.length()>=.012
		if not main_:
			var b=null;var bm:=4.5
			for e in J.E:if e.vivant and e.etat!="rend" and absf(angle_difference(J.cy,atan2(e.pos().x-P.x,e.pos().z-P.z)))<.5:var l_:float=e.pos().distance_to(C);if l_<bm:bm=l_;b=e
			if b!=null:var z:Vector3=b.pos()-C;z.y=0;w=z.limit_length(dt*3.4)
		var x:Vector3=C+w.limit_length(dt*16);var v_:Vector3=x-P;v_.y=0;var l:=v_.length();x=P+v_.normalized()*clampf(l,2.4,17) if l>.1 else P+fo*2.4
		var mur:Dictionary=J.C.rayon(P+Vector3(0,1.6,0),Vector3(x.x,P.y+1.6,x.z),.25)
		if mur.size():var u_:Vector3=(x-P);u_.y=0;u_=u_.normalized();var z_:float=Vector2(mur.p.x-P.x,mur.p.z-P.z).length()-1.0;x=P+u_*z_ if z_>2.0 else C
		C=sol(Vector3(x.x,C.y,x.z),1.5);g0.y=lerpf(g0.y,H.po.plafond(C,8.6)-.5,1-exp(-dt*6));var oc:=angle_difference(J.cy,atan2(C.x-P.x,C.z-P.z));if main_ and absf(oc)>.50:J.cy+=(oc-signf(oc)*.50)*(1-exp(-dt*2.6))
	var ht:Vector3=C+g0
	for a in d:
		var rg:int=[1,2,0,3][a.i];var g:float=t*[1.1,-2.2,1.5,-3.0][rg]+rg;a.X=ht+Vector3(0,-.46*rg,0);a.R_=[4.1,3.0,1.95,1.1][rg]*smoothstep(.2+.08*rg,1.0,t);a.E_=[9.5,8.5,7.0,5.0][rg];a.axe=Vector3(sin(g)*.10,1,cos(g)*.10).normalized();a.roule=[1.6,-2.2,3.2,-4.6][rg]
		if t>.9:a.dur=.01
	le=1.2*smoothstep(.3,1,t)+(3.4 if ph==1 else 0.0);lp=C+Vector3(0,2.2,0)
	if ph==0:
		if randf()<dt*30:J.pu.arc(ht+Vector3(randf_range(-2.2,2.2),0,randf_range(-2.2,2.2)),ht+Vector3(randf_range(-2.2,2.2),randf_range(-1.5,.5),randf_range(-2.2,2.2)),.12,1.6,1.0)
		if randf()<dt*50:var a:=randf()*TAU;var r:=randf_range(.5,3);J.fx.un(C+Vector3(cos(a)*r,.1,sin(a)*r),Vector3(0,randf_range(5,10),0),.9,.014,0,VI,-1)
		if fmod(t,.45)<dt:J.fx.onde(C,2.2,.4,1.0)
		if t>1.15:ph=1;dg=0;v.ray.visible=true;H.p.joue("tient",.16);J.son("onde",C,1.2,.55);J.pu.fissure(C,2.6,9,1.0);J.pu.blocs(C,24,.9,8,0,1.1);J.fx.onde(C,7,.6,1.0);J.pu.bulle(C+Vector3(0,1,0),6,.5,.10,1.0);J.pu.lueur(C+Vector3(0,1.5,0),110,.5,1.0);J.secoue(.5);J.gel=.07;J.vibre(120);J.herbe_onde(C,12)
	elif ph==1:
		if H.p.fini():H.p.joue("tient",.2,{"force":true})
		att+=(1.0-att)*(1-exp(-dt*18));var m:ShaderMaterial=v.ray.material_override;m.set_shader_parameter("a",ht);m.set_shader_parameter("b",C-Vector3(0,.15,0));H.inv=maxf(H.inv,.4);dg+=dt;fr+=dt;J.secoue(.17);_ronfle(520,44)
		if dg>.10:
			dg-=.10;J.casse(C,1.7,22);J.vibre(14);J.pu.lueur(C+Vector3(0,.8,0),52,.16,1.0);J.fx.gerbe(C+Vector3(0,.2,0),9,Vector3(0,.8,0),9,VI)
			for e in J.E.duplicate():
				if not e.vivant:continue
				var w:Vector3=e.pos()-C;var y:=w.y;w.y=0;var l:=w.length()
				if l<2.1 and absf(y)<4:e.touche(13*(1.5 if e.boss else 1.0),w.normalized() if l>.1 else dir,1.5 if e.pv<20 else 0.0,2.6,true);J.compte(1);J.fx.gerbe(e.pos()+Vector3(0,1,0),5,Vector3.UP,6,VI)
				elif l<4.2 and not e.boss and e.etat not in["vole","tenu"]:e.p.position=J.C.pousse(e.pos()-w/l*.10,.36,1.6)[0]
				if l<9:e.effraie(.035)
		if fr>.34:fr=0;J.pu.fissure(C,1.7,8,1.0);J.pu.blocs(C,6,1.2,6,0,.9);J.herbe_onde(C,5);J.fx.onde(C,3.4,.4,1.0)
		if randf()<dt*40:var a:=randf()*TAU;J.fx.un(C+Vector3(cos(a),.1,sin(a))*1.2,Vector3(cos(a)*3,randf_range(1,3),sin(a)*3),randf_range(.7,1.2),randf_range(.22,.42),1,Vector3(.12,.11,.135),-.6)
		if randf()<dt*16:var a:=randf()*TAU;J.pu.arc(C+Vector3(0,randf_range(.5,4),0),C+Vector3(cos(a)*3,.05,sin(a)*3),.14,1.6,1.0)
		if t>4.3:
			ph=2;tt=0;v.ray.visible=true;H.p.joue("abat",.08,{"force":true,"vit":1.5});for a in d:a.o=a.x;a.t=0
	if ph==2:
		# les couronnes tombent
		tt+=dt;att*=exp(-dt*10);var u:=clampf(tt/.34,0,1);for a in d:a.dur=.34;a.haut=0;a.X=C+Vector3(0,.5,0);a.R_=lerpf(3.0,1.1,u)+.28*a.i
		if u>=1:
			_souffle(C+Vector3(0,.8,0),1.15,1.1);_blesse(C,6.2,96+J.am("onde")*8,1.8,2.6,.45);J.casse(C,5,120);soc=0;ph=3;tt=0
	elif ph==3:
		tt+=dt;if tt>.25:
			if H.etat=="violet":H.va("libre")
			fini_()
# ---- chaque image
func maj(dt:float)->void:
	le=0;if n!="":t+=dt;call("_m_"+n,dt)
	if n not in["rayon","jugement"]:att*=exp(-dt*14)
	v.ray.visible=att>.01;if v.ray.visible:v.ray.material_override.set_shader_parameter("f",att)
	var tr:MeshInstance3D=v.trou
	if tr.visible:tr.position=C;tr.scale=Vector3.ONE*maxf(.05,gros*2.1);tr.material_override.set_shader_parameter("f",smoothstep(.05,.5,gros));tr.material_override.set_shader_parameter("k",clampf(t-1.4,0,1))
	som+=(soc-som)*(1-exp(-dt*(4.0 if soc>som else 6.0)))
	if n=="faille":
		for m in 2:var a=d[m];var b=d[m+2];b.X=a.x;b.dur=.22;b.haut=0;b.axe=(a.axe+Vector3(sin(t*5+m),cos(t*4),cos(t*5+m))*.07).normalized();b.R_=a.R_*1.16+.02;b.E_=a.E_*.72;b.roule=-11
	for m in 2:
		po_[m]+=(float(poc[m])-po_[m])*(1-exp(-dt*16));var p:MeshInstance3D=v.por[m];p.visible=po_[m]>.02
		if p.visible:var a=d[m];p.transform=Transform3D(Basis(Corps.vers(Vector3.BACK,a.q*Vector3.UP)).scaled(Vector3.ONE*maxf(.01,a.r*1.02*po_[m])),a.x);p.material_override.set_shader_parameter("f",po_[m])
