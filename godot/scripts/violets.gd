# Les deux anneaux violets : attaches a personne, ils veillent, frappent seuls, et savent tout aspirer
class_name Violets extends Node3D
const RA:=.072;const EC:=1.3;const COUT:=55.0
class V:
	var x:=Vector3.ZERO;var v:=Vector3.ZERO;var q:=Quaternion.IDENTITY;var spin:=0.0;var h:=PackedVector3Array();var et:="suit";var t:=0.0;var cib=null;var o:=Vector3.ZERO;var w:=Vector3.ZERO;var cd:=0.0;var ech:=1.0;var fl:=0.0;var s:=1.0;var touche:=false
var J;var H;var d:Array[V]=[];var mm:MultiMesh;var mo:MultiMesh;var mat:ShaderMaterial;var tr:MeshInstance3D;var tm:ShaderMaterial;var lum:OmniLight3D;var T:=0.0;var ac:=0.0;var hh:=PackedVector3Array();var ff:=PackedFloat32Array();var jauge:=100.0;var vu:=0.0;var n:="";var t:=0.0;var ph:=0;var C:=Vector3.ZERO;var trou:MeshInstance3D;var ray:MeshInstance3D;var tapp:=-1.0;var pris:=[];var A_:=Vector3.ZERO;var B_:=Vector3.ZERO;var fr:=0.0;var dg:=0.0;var gros:=0.0;var att:=0.0;var tcomb:=0.0;var sonr:=0.0
func _init(j)->void:
	J=j;H=j.H;top_level=true;for i in 2:var a:=V.new();a.s=1.0 if i else -1.0;a.h.resize(20);d.append(a)
	mat=ShaderMaterial.new();mat.shader=load("res://shaders/anneau.gdshader");for z in[["tc","c"],["tn","n"],["td","d"]]:mat.set_shader_parameter(z[0],load("res://tex/anneaux_%s.png"%z[1]))
	mat.set_shader_parameter("e1",Vector3(.34,.05,1.0));mat.set_shader_parameter("e2",Vector3(.78,.50,1.0));mat.set_shader_parameter("e3",Vector3(.80,.42,1.9));mat.set_shader_parameter("teinte",Vector3(.62,.50,.95));mat.set_shader_parameter("en",.95)
	var bo:=AABB(Vector3(-2000,-100,-2000),Vector3(4000,400,4000));mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=H.a._tore();mm.instance_count=2;var mi:=MultiMeshInstance3D.new();mi.multimesh=mm;mi.material_override=mat;mi.custom_aabb=bo;mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(mi)
	mo=MultiMesh.new();mo.transform_format=MultiMesh.TRANSFORM_3D;mo.use_custom_data=true;mo.mesh=H.a._tore(28,4);mo.instance_count=2;var oo:=MultiMeshInstance3D.new();oo.multimesh=mo;oo.material_override=mat;oo.custom_aabb=bo;oo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY;add_child(oo)
	var Q:=PackedVector3Array();var I:=PackedInt32Array()
	for i in 2:for k in 58:
		var o:=(i*58+k)*2;Q.append(Vector3(1,k,i));Q.append(Vector3(-1,k,i))
		if k<57:I.append_array([o,o+1,o+3,o,o+3,o+2])
	var Z:=[];Z.resize(Mesh.ARRAY_MAX);Z[0]=Q;Z[12]=I;var am:=ArrayMesh.new();am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,Z);tr=MeshInstance3D.new();tr.mesh=am;tm=ShaderMaterial.new();tm.shader=load("res://shaders/trainee.gdshader");tm.set_shader_parameter("la",1.45);tm.set_shader_parameter("c1",Vector3(.92,.80,1.0));tm.set_shader_parameter("c2",Vector3(.50,.14,1.0));tm.set_shader_parameter("c3",Vector3(.13,.02,.62));tr.material_override=tm;tr.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;tr.custom_aabb=bo;add_child(tr);hh.resize(200);ff.resize(10)
	lum=OmniLight3D.new();lum.light_color=Color(.60,.34,1);lum.omni_range=8;lum.light_energy=0;add_child(lum)
	var qm:=QuadMesh.new();qm.size=Vector2(2,2);trou=MeshInstance3D.new();trou.mesh=qm;var x:=ShaderMaterial.new();x.shader=load("res://shaders/trou.gdshader");trou.material_override=x;trou.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;trou.visible=false;add_child(trou)
	var qr:=QuadMesh.new();qr.size=Vector2(1,1);qr.subdivide_depth=24;ray=MeshInstance3D.new();ray.mesh=qr;var y:=ShaderMaterial.new();y.shader=load("res://shaders/rayon.gdshader");ray.material_override=y;ray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;ray.custom_aabb=bo;ray.visible=false;add_child(ray)
# avec Lan ils se retirent : c'est une danse, pas un combat
func la()->bool:return not(J.E.size()==1 and J.E[0].type=="lan")and H.arme_ and not J.cine and not J.calme and J.en_jeu and H.etat!="mort" and H.a.d[0].etat!="boite" and not(H.a.fg!=null and H.a.fg.n=="eveil")
func peut()->bool:return la() and J.libre and n=="" and not J.dragon.on and not H.guide and not H.trace and vu>.5
func occupe()->bool:return n!=""
func place()->void:for a in d:a.x=_poste(a);a.v=Vector3.ZERO;a.et="suit";for k in 20:a.h[k]=a.x
func vide()->void:_relache();n="";trou.visible=false;ray.visible=false;tapp=-1;for a in d:a.et="suit";a.cib=null
func _relache()->void:
	for e in pris:if is_instance_valid(e) and e.etat=="tenu":e.lache(Vector3.ZERO,0,0)
	pris=[]
func _poste(a:V)->Vector3:
	# de part et d'autre des epaules, un peu en arriere ; ils respirent, ils ne tremblent pas
	var P:Vector3=H.pos();var Y:float=H.p.rotation.y;var S:=sin(Y);var K:=cos(Y);var g:=T*1.15+a.s*1.4;var l:float=.56+.05*sin(g*.7);var ar:float=-.16+.07*sin(g)-minf(.35,H.vit*.045);return P+Vector3(-K*a.s*l+S*ar,1.90+.07*sin(g*1.3)+.03*sin(T*3.1+a.s),S*a.s*l+K*ar)
func _touches(dt:float)->void:
	var c=J.cmd
	if c.presse("violet"):
		if n=="sing":pass
		elif not peut()or H.etat in["mort","dragon","exec","plonge","franchit","touche","pouvoir","onde"]:tapp=-1
		else:tapp=0.0
	if tapp>=0:
		tapp+=J.dtr
		if not peut():tapp=-1
		elif c.tient("violet"):
			if tapp>.22:
				tapp=-1
				if jauge<12:_faible()
				elif H.sol:_rayon()
		else:
			tapp=-1
			if jauge<COUT:_faible()
			else:_sing()
func _faible()->void:J.message("Les anneaux violets se rechargent")
# ---- singularite
func _sing()->void:
	var P:Vector3=H.pos();var R:Vector3=H.po.regard();var c:Array=H.po.proches(P,16,R,.2).filter(func(e):return J.voit(P,e.pos()));var but:Vector3=P+R*6.0
	if c.size():
		but=Vector3.ZERO;var k:=mini(3,c.size());for i in k:but+=c[i].pos()/k
		if Vector2(but.x-P.x,but.z-P.z).length()<3.2:but=P+R*3.6
	but.y=P.y;var r:Dictionary=J.C.rayon(P+Vector3(0,1.5,0),but+Vector3(0,1.5,0),.3);if r.size():but=r.p-(but-P).normalized()*.8
	but.y=J.C.sol(but.x,but.z,P.y+1.0,1.2);C=but+Vector3(0,minf(2.1,H.po.plafond(but,3.4)-.6),0);jauge-=COUT;n="sing";t=0;ph=0;pris=[];var D:=but-P;H.p.tourne(atan2(D.x,D.z),.08)
	if H.sol:H.va("violet","pousse",.09,{"force":true,"vit":1.25})
	H.inv=maxf(H.inv,.7);J.cadre({"T":2.9,"d":1.6,"y":.15,"p":.07,"f":10.0,"x":.7});for a in d:a.et="sing";a.t=0;a.o=a.x;a.w=a.v
	J.S.ton({"f":44,"f2":30,"v":.6,"d":1.9,"a":.4});J.S.bruit({"f":1600,"f2":120,"q":.7,"v":.45,"a":1.2,"d":.5});J.son("sort",H.pos(),1,.6);J.vibre(40)
func _m_sing(dt:float)->void:
	t+=dt;var T1:=.42;var T2:=2.05
	if ph==0 and t>=T1:ph=1;trou.visible=true;J.son("aspire",C,1,.6);J.pu.bulle(C,3.2,.5,.09,1.0);J.pu.lueur(C,40,.5,1.0);J.secoue(.3);J.ralenti(.5,.25);J.pu.blocs(Vector3(C.x,J.C.sol(C.x,C.z,C.y,.3),C.z),20,2.4,2.0,1.6,.9)
	if ph==1:
		var u:=(t-T1)/(T2-T1);gros=lerpf(gros,(1.05+.35*u+.04*sin(t*31)) if t<T2-.14 else .12,1-exp(-dt*(7.0 if t<T2-.14 else 26.0)))
		for e in J.E:
			if not e.vivant or pris.has(e)or e.etat=="libre":continue
			var v:Vector3=C-e.pos();var l:=Vector2(v.x,v.z).length()
			if l<9.5 and absf(v.y)<5:
				if e.boss:
					# trop lourd pour decoller : il est tire et ralenti
					if l>1.8:e.p.position=J.C.pousse(e.pos()+Vector3(v.x,0,v.z)/l*dt*3.4,.36,1.6)[0]
				elif l<9.5*minf(1,.35+u*1.6):
					var k:=pris.size();var a0:=atan2(-v.z,-v.x);var t0:=t
					if e.etat in["rend","fuite"]:e.etat="touche"
					if e.saisi(func():var w:=t-t0;var r:=maxf(.75+.22*(k%3),l*exp(-w*2.1));var g:=a0+w*(2.2+3.2*minf(1,w));return Vector3(C.x+cos(g)*r,C.y-1.0+((k%3)-1)*.45*minf(1,w),C.z+sin(g)*r),6.5):pris.append(e);J.son("cri",e.pos(),.6,randf_range(.9,1.2))
		fr+=dt
		while fr>.03:
			fr-=.03;var a:=randf()*TAU;var r:=randf_range(3,6.5);var p:=C+Vector3(cos(a)*r,randf_range(-1.6,1.6),sin(a)*r);var v:=C-p;J.fx.un(p,v*2.1+Vector3(-v.z,0,v.x)*1.1,.46,randf_range(.010,.022),0,Vector3(1.3,.42,3.1),0)
			if randf()<.35:var y:float=J.C.sol(p.x,p.z,C.y,.3);J.fx.un(Vector3(p.x,y+.1,p.z),(C-Vector3(p.x,y,p.z))*1.5,.7,randf_range(.12,.26),1,Vector3(.10,.095,.115),-.5)
			if randf()<.22:J.pu.arc(C,C+Vector3(randf_range(-2,2),randf_range(-1.8,1),randf_range(-2,2)),.10,1.2,1.0)
		J.secoue(.10+.12*u);J.herbe_onde(Vector3(C.x,0,C.z),5.0) if fmod(t,.35)<dt else null
		if t>=T2:_eclate()
	if ph==2 and t>T2+.35:n="";for a in d:a.et="suit";a.v=a.v.limit_length(9);a.v.y=4
func _eclate()->void:
	ph=2;trou.visible=false;gros=0;var s:=Vector3(C.x,J.C.sol(C.x,C.z,C.y,.3),C.z);J.pu.bulle(C,9.5,.6,.10,1.0);J.pu.bulle(C,5,.36,.07,1.0);J.fx.bulle(C,5.5,.42,1.0);J.fx.onde(s,9.5,.7,1.0);J.pu.fissure(s,4.6,11,1.0);J.pu.blocs(s,34,1.2,9.5,0,1.2);J.pu.lueur(C,120,.7,1.0);J.souffle(s,10,10);J.herbe_onde(s,15);J.casse(s,6.5,90);J.vie.tourbillon(s,1.4)
	J.fx.gerbe(C,90,Vector3.ZERO,15,Vector3(1.3,.42,3.2));J.fx.gerbe(C,24,Vector3.ZERO,9,Vector3(2.4,1.9,3.2))
	for i in 16:var a:=i/16.0*TAU;J.fx.un(s+Vector3(cos(a)*.9,.2,sin(a)*.9),Vector3(cos(a)*randf_range(8,13),randf_range(.4,2.4),sin(a)*randf_range(8,13)),randf_range(.9,1.7),randf_range(.30,.60),1,Vector3(.11,.10,.125),-.25)
	for i in 10:var a:=randf()*TAU;var r:=randf_range(2,6);J.pu.arc(C,s+Vector3(cos(a)*r,.06,sin(a)*r),randf_range(.2,.45),1.7,1.0)
	J.son("onde",C,1.3,.62);J.son("claque",C,1,.5);J.S.ton({"f":62,"f2":24,"v":.8,"d":1.1});J.S.bruit({"f":420,"f2":40,"q":.6,"v":.9,"d":1.3});J.secoue(.6);J.gel=.11;J.ralenti(.25,.42);J.vibre(120);J.cq.y+=.10
	for e in J.E.duplicate():
		if not e.vivant:continue
		var v:Vector3=e.pos()-s;v.y=0;var l:=v.length()
		if l<8:
			var D:=v.normalized() if l>.15 else Vector3(randf()-.5,0,randf()-.5).normalized();var tenu:bool=e.etat=="tenu";e.touche((120.0 if tenu else 62.0*(1-.45*l/8))*(1.0 if not e.boss else 1.3),D,1.8,2.4,true);if e.etat=="tenu":e.lache(D,9.5,4.6)
			J.compte(1)
		if l<20:e.effraie(.35)
	pris=[]
# ---- rayon
func _rayon()->void:
	if H.guide:H.lache_guide()
	J.trait_coupe();n="rayon";t=0;ph=0;dg=0;H.va("violet","pousse",.10,{"force":true,"vit":1.5});for a in d:a.et="rayon";a.t=0;a.o=a.x
	J.S.ton({"f":70,"f2":420,"v":.35,"d":.35,"a":.1});J.S.bruit({"f":300,"f2":3000,"q":.8,"v":.3,"a":.25,"d":.15})
func _m_rayon(dt:float)->void:
	t+=dt;var c=J.cmd;var fin:bool=not c.tient("violet")and t>.45 or not J.libre or H.etat!="violet" or jauge<=0
	if ph==0 and t>.30:ph=1;J.son("onde",H.pos(),.9,1.5);J.secoue(.35);J.pu.bulle(d[1].x,2.4,.35,.07,1.0);J.pu.lueur(d[1].x,60,.35,1.0);J.cq-=H.po.regard()*.16;J.vibre(60)
	if ph==0 and H.etat=="violet" and t>.24 and H.p.piste.c.nom=="pousse":H.p.joue("rayon",.12)
	if ph==1:
		jauge-=dt*30;H.inv=maxf(H.inv,.05);var z:Vector3=-J.cam.global_basis.z;var o:Vector3=J.cam.global_position+z*2.6;var r:Dictionary=J.C.rayon(o,o+z*34,.03);var lim:float=r.t*34 if r.size() else 34.0;var vise:Vector3=o+z*lim;var b:=.12
		# une aide legere : le faisceau colle a celui qu'on regarde
		for e in J.E:if e.vivant and e.etat!="fuite":
			var v:Vector3=e.pos()+Vector3(0,1.1,0)-J.cam.global_position;var g:=v.angle_to(z);if v.length()<lim+3 and g<b:b=g;vise=e.pos()+Vector3(0,1.1,0)
		A_=d[1].x;var D:=(vise-A_).normalized();var r2:Dictionary=J.C.rayon(A_+D*.4,A_+D*34,.04);var bout:Vector3=r2.p if r2.size() else A_+D*34;B_=bout if t<.34 else B_.lerp(bout,1-exp(-dt*16));D=(B_-A_).normalized();var L:=A_.distance_to(B_);dg+=dt;ray.visible=true
		var tape:=dg>=.10
		if tape:dg-=.10
		for e in J.E.duplicate():
			if not e.vivant:continue
			var P:Vector3=e.pos();var p:=Geometry3D.get_closest_point_to_segment(P+Vector3(0,1.05,0),A_,B_)
			if Vector2(p.x-P.x,p.z-P.z).length()<.62 and p.y>P.y-.2 and p.y<P.y+2.1:
				if tape:
					var f:=Vector3(D.x,0,D.z).normalized();e.touche(9.5*(1.6 if e.boss else 1.0),f,1.25 if e.pv<16 else 0.0,1.2,true);e.effraie(.03);J.fx.gerbe(p,5,-D,5,Vector3(1.4,.5,3.2));J.compte(1)
					if e.vivant and e.etat not in["vole","tenu"]and not e.boss:e.p.position=J.C.pousse(P+f*.13,.36,1.6)[0]
				if randf()<dt*18:J.pu.arc(p,p+Vector3(randf_range(-.8,.8),randf_range(-.9,.9),randf_range(-.8,.8)),.09,1,1.0)
		if tape:
			J.casse(B_,1.2,13);J.fx.gerbe(B_,7,-D*.8,6,Vector3(1.4,.5,3.2));J.fx.un(B_,Vector3(randf_range(-1,1),1.6,randf_range(-1,1)),.9,.24,1,Vector3(.12,.11,.135),-.5);J.pu.lueur(B_-D*.3,26,.16,1.0);J.vibre(12)
			if fmod(t,.5)<.1 and L<33:J.pu.fissure(B_-Vector3(0,maxf(0,B_.y-J.C.sol(B_.x,B_.z,B_.y+.2,.3)),0),.9,5,1.0) if B_.y-J.C.sol(B_.x,B_.z,B_.y+.2,.3)<.35 else null
		if randf()<dt*26:var u:=randf();J.pu.arc(A_.lerp(B_,u*.5),A_.lerp(B_,u*.5+.12)+Vector3(randf()-.5,randf()-.5,randf()-.5)*.5,.07,.9,1.0)
		J.secoue(.13);var m:ShaderMaterial=ray.material_override;m.set_shader_parameter("a",A_);m.set_shader_parameter("b",B_)
		sonr-=dt;if sonr<=0:sonr=.34;J.S.bruit({"f":900,"f2":760,"q":1.6,"v":.26,"a":.08,"d":.42});J.S.ton({"f":88,"f2":84,"v":.30,"a":.08,"d":.42,"ty":1})
	att+=((1.0 if ph==1 and not fin else 0.0)-att)*(1-exp(-dt*(16 if ph==1 else 12)));ray.material_override.set_shader_parameter("f",att)
	if fin:
		if H.etat=="violet":H.va("libre")
		n="";for a in d:a.et="suit";a.v=Vector3(0,3,0)
# ---- d'eux-memes
func _veille(dt:float)->void:
	if not J.libre or J.cine:return
	for a in d:a.cd=maxf(0,a.cd-dt)
	var P:Vector3=H.pos()
	for b in J.fx.bal:
		if b.ami or b.t<.04:continue
		var v:Vector3=b.x-P-Vector3(0,1.1,0)
		if v.length()<3.4 and v.dot(b.d)<0:
			var a:V=d[0] if d[0].x.distance_to(b.x)<d[1].x.distance_to(b.x) else d[1]
			if a.et!="suit"or a.cd>.9 or a.x.distance_to(b.x)>3.8:continue
			b.t=9.0;a.x=b.x;a.v=-b.d*5;a.cd=1.0;a.fl=1;J.pu.bulle(b.x,1.0,.22,.05,1.0);J.pu.lueur(b.x,20,.2,1.0);J.fx.gerbe(b.x,10,-b.d,5,Vector3(1.4,.5,3.2));J.son("parade",b.x,.6,1.5);J.pu.arc(b.x,H.p.os("spine01"),.12,.8,1.0)
	if not J.combat:return
	tcomb-=dt
	if tcomb<=0:
		var c:Array=H.po.proches(P,10).filter(func(e):return e.etat not in["rend","sol","tenu","vole"]and J.voit(P,e.pos()))
		if c.size():
			var a:V=d[0] if d[0].cd<=d[1].cd else d[1]
			if a.et=="suit" and a.cd<=0:tcomb=1.15;a.et="frappe";a.t=0;a.cib=c[randi()%mini(2,c.size())];a.o=a.x;a.touche=false;a.cd=1.7;J.son("sort",a.x,.5,.7)
func _un(a:V,dt:float,i:int)->void:
	var x0:=a.x;a.t+=dt;a.spin+=dt*(7.0 if a.et=="suit" else 22.0);var axe:=Vector3.UP;var ec:=1.0
	match a.et:
		"suit":
			var b:=_poste(a);var l:=b-a.x
			if l.length()>14:a.x=b;a.v=Vector3.ZERO;for k in 20:a.h[k]=b
			else:
				# ressort : ils ont du poids, ils arrivent apres lui
				for k in 2:var h:=dt*.5;a.v+=((b-a.x)*62-a.v*12.5)*h;a.x+=a.v*h
			var P:Vector3=H.pos();var o:=Vector2(a.x.x-P.x,a.x.z-P.z);if o.length()<.42 and a.x.y<P.y+2.0:o=o.normalized()*.42 if o.length()>.01 else Vector2(.42,0);a.x.x=P.x+o.x;a.x.z=P.z+o.y
			axe=Vector3(sin(T*.8+a.s)*.45,1,cos(T*.65+a.s*2)*.45).normalized();var y:=clampf(a.v.length()*.09,0,1);if y>.05:axe=axe.lerp(a.v.normalized(),y).normalized()
		"frappe":
			var e=a.cib
			if e==null or not is_instance_valid(e) or(not e.vivant and not a.touche):a.et="suit"
			else:
				var c:Vector3=e.pos()+Vector3(0,1.2,0);var D:=c-a.o;D.y*=.5;D=D.normalized();var co:=Vector3(-D.z,0,D.x)*a.s
				if a.t<.17:var u:=a.t/.17;a.x=a.o-D*.25*sin(u*PI)+Vector3(0,.18*u,0)+co*.12*u
				elif not a.touche:
					var but:=c;a.v=a.v.lerp((but-a.x).normalized()*30,1-exp(-dt*22));a.x+=a.v*dt
					if a.x.distance_to(but)<.55 or a.t>.7:
						a.touche=true;a.t=0
						if a.x.distance_to(but)<1.4:e.touche(17,Vector3(D.x,0,D.z).normalized(),.95 if e.pv>20 else 1.2,.6,true);J.fx.gerbe(a.x,14,D,6,Vector3(1.4,.5,3.2));J.pu.bulle(a.x,1.3,.24,.05,1.0);J.pu.lueur(a.x,22,.2,1.0);J.son("coup",a.x,.7,1.25);J.pu.arc(a.x,a.x+Vector3(randf()-.5,randf()-.5,randf()-.5)*1.6,.12,1.1,1.0);J.gel=maxf(J.gel,.012);J.compte(1)
				else:
					a.v=a.v.lerp((_poste(a)-a.x).normalized()*15+co*7+Vector3(0,3,0),1-exp(-dt*7));a.x+=a.v*dt;if a.t>.42:a.et="suit"
				axe=a.v.normalized() if a.v.length()>2 else D
		"sing":
			var u:=clampf(a.t/.42,0,1);var g:=a.t*9
			if ph<2:
				var e:=u*u*(3-2*u);var r:=.95+gros*.55;var b:=C;ec=lerpf(1.0,4.6+gros*2.2,e);a.x=a.o.lerp(b,e)+Vector3(0,sin(e*PI)*.9,0)+Vector3(cos(g+i*PI),0,sin(g+i*PI))*(1-e)*.5*r
				# emboites l'un dans l'autre, a angle droit
				axe=Vector3(sin(g*.55+i*PI*.5),.35*cos(g*.4),cos(g*.55+i*PI*.5)).normalized()
			else:var k:=a.t;a.v=a.v.lerp((_poste(a)-a.x)*4,1-exp(-dt*4));a.x+=a.v*dt;ec=lerpf(a.ech,1,1-exp(-dt*6))
			a.v=(a.x-x0)/maxf(dt,.001) if ph<2 else a.v
		"rayon":
			var z:Vector3=-J.cam.global_basis.z;var Y:float=H.p.rotation.y;var f:=Vector3(sin(Y),clampf(z.y,-.6,.6),cos(Y)).normalized();var m:Vector3=(H.p.os("wrist.L")+H.p.os("wrist.R"))*.5;var u:=1-exp(-a.t*11.0);var b:=m+f*(.30+.34*i);if ph==1:f=(B_-m).normalized();b=m+f*(.30+.34*i)
			a.x=a.o.lerp(b,smoothstep(0,.26,a.t)) if a.t<.26 else a.x.lerp(b,1-exp(-dt*40));axe=f;ec=lerpf(1.0,(1.5+.5*i)*(1.0+.06*sin(T*40)),u)
			if dt>0:a.v=(a.x-x0)/dt
	a.ech+=(ec-a.ech)*(1-exp(-dt*14));a.fl=maxf(0,a.fl-dt*2.5);a.q=a.q.slerp(Corps.vers(Vector3.UP,axe),1-exp(-dt*(9 if a.et=="suit" else 24))).normalized()
func maj(dt:float)->void:
	T+=dt;var ici:=la();if ici and vu<.01:place();J.son("sort",H.pos(),.4,.6)
	vu=move_toward(vu,1.0 if ici else 0.0,dt*1.6);jauge=minf(100,jauge+dt*(9.5 if n=="" else 0.0))
	_touches(dt)
	if n!="" and(not ici):vide()
	if n=="sing":_m_sing(dt)
	elif n=="rayon":_m_rayon(dt)
	else:
		if att>.01:att*=exp(-dt*14);ray.material_override.set_shader_parameter("f",att)
		ray.visible=att>.01
		if ici:_veille(dt)
	# premier combat avec eux : une phrase, une seule fois
	if J.combat and ici and J.libre and not J.sauve_.get("violet",false)and J.hud.aide=="":J.sauve_.violet=true;J.aide("[V|Violet] les deux anneaux violets aspirent tout. Maintenu : le rayon");J.apres(7,func():J.aide())
	for i in 2:_un(d[i],dt,i)
	if trou.visible:trou.position=C;trou.scale=Vector3.ONE*maxf(.05,gros*2.1);trou.material_override.set_shader_parameter("f",smoothstep(.05,.5,gros));trou.material_override.set_shader_parameter("k",clampf(t-1.4,0,1))
	var m:=Vector3.ZERO
	for i in 2:
		var a:=d[i];var s:=EC*a.ech*smoothstep(0,1,vu);var W:=Transform3D(Basis(a.q*Quaternion(Vector3.UP,a.spin)).scaled(Vector3.ONE*maxf(.001,s)),a.x);var K:=Color(3+i*4,RA,clampf(.10+a.fl*.6+(.45 if a.et!="suit" else 0.0)+.05*sin(T*2.6+i),0,1),0);mm.set_instance_transform(i,W);mm.set_instance_custom_data(i,K);mo.set_instance_transform(i,W);mo.set_instance_custom_data(i,K);m+=a.x*.5
		ff[i]+=(vu*(clampf(a.v.length()*.16-.12,0,1) if a.et=="suit" else 1.0)-ff[i])*(1-exp(-dt*9))
	ac+=dt
	while ac>=1/60.0:
		ac-=1/60.0
		for a in d:
			for k in range(19,0,-1):a.h[k]=a.h[k-1]
			a.h[0]=a.x
	for i in 2:
		hh[i*20]=d[i].x;for k in range(1,20):hh[i*20+k]=d[i].h[k]
	tr.visible=ff[0]+ff[1]>.02;if tr.visible:tm.set_shader_parameter("h",hh);tm.set_shader_parameter("f",ff)
	visible=vu>.01;lum.position=C if ph==1 and n=="sing" else m;var le:=(3.2*gros if n=="sing" and ph==1 else 2.4 if n=="rayon" and ph==1 else .26+.5*(ff[0]+ff[1])*.5)*vu;lum.light_energy+=(le-lum.light_energy)*(1-exp(-dt*9));lum.visible=lum.light_energy>.03
