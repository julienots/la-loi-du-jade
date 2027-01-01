# Les quatre anneaux violets : deux par avant-bras, juste au-dessus des cinq autres. Seuls, ils frappent et parent ; quand Duan les prend en main, ils obeissent au doigt
class_name Violets extends Node3D
const TUB:=.84
# centre et rayon de la peau releves sur le corps, un cran puis deux au-dessus du cinquieme anneau
const AX:=Vector3(-.01082,.009,-.01493);const PO:=[Vector3(.0002,.0015,.0007),Vector3(-.0010,.0032,.0026)];const RB:=[.0445,.0469]
class V:
	var i:=0;var j:=0;var k:=0;var rb:=.0445;var c:="L";var s:=-1.0;var x:=Vector3.ZERO;var v:=Vector3.ZERO;var q:=Quaternion.IDENTITY;var spin:=0.0;var h:=PackedVector3Array();var et:="bras";var t:=0.0;var cib=null;var o:=Vector3.ZERO;var cd:=0.0;var fl:=0.0;var touche:=false
	# taille : ech epaissit le tube, r est le rayon en metres ; X, axe, R_, E_ sont les buts donnes par un pouvoir
	var ech:=TUB;var r:=.0445;var X:=Vector3.ZERO;var axe:=Vector3.UP;var R_:=.0445;var E_:=TUB;var dur:=.3;var haut:=.5;var roule:=0.0;var att:=0.0;var apres:="";var av:=0.0;var lu:=0.0;var lc:=0.0;var ro:=0.0;var b:=0.0;var bv:=0.0;var col:=0;var tg:=Vector3.FORWARD;var f:=0.0;var m:=0.0;var P:=Vector3.ZERO;var A:=Vector3.UP;var p1:=Vector3.ZERO;var p2:=Vector3.ZERO;var ax:=Vector3.UP;var W:=Vector3.ZERO;var K:=Vector3.ZERO;var qb:=Quaternion.IDENTITY
var J;var H;var d:Array[V]=[];var mm:MultiMesh;var mo:MultiMesh;var mat:ShaderMaterial;var tr:MeshInstance3D;var tm:ShaderMaterial;var lum:OmniLight3D;var T:=0.0;var ac:=0.0;var hh:=PackedVector3Array();var ff:=PackedFloat32Array();var jauge:=100.0;var vu:=0.0;var trou:MeshInstance3D;var ray:MeshInstance3D;var tcomb:=0.0;var mi:MeshInstance3D;var mi_:MultiMeshInstance3D;var dome:MeshInstance3D;var por:=[];var pv:PouvoirsV
# la meme prise que les dix : guide, lance, rappel, trace_*, tc, coupe
var guide:=false;var tc=null;var gx:=Vector3.ZERO;var gv:=Vector3.ZERO;var touches:={};var arr:=-1.0;var tarc:=0.0;var en_:=.5
var n:String:
	get:return pv.n
var t:float:
	get:return pv.t
func _mi(m:Mesh,s:String)->MeshInstance3D:
	var o:=MeshInstance3D.new();o.mesh=m;var x:=ShaderMaterial.new();x.shader=load("res://shaders/%s.gdshader"%s);o.material_override=x;o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;o.visible=false;add_child(o);return o
func _init(j)->void:
	J=j;H=j.H;top_level=true;for i in 4:
		# 0 et 1 contre les dix, 2 et 3 au-dessus ; pair a gauche
		var a:=V.new();a.i=i;a.j=i%2;a.k=i/2;a.s=1.0 if a.j else -1.0;a.c="R" if a.j else "L";a.rb=RB[a.k];a.r=a.rb;a.h.resize(20);d.append(a);var mr:=Vector3(-a.s,1,1);a.ax=AX.normalized()*mr;a.p2=(AnnPose.P[4]+AX.normalized()*(.0207+.0206*a.k)+PO[a.k])*mr;a.p1=a.p2+H.p.sq.get_bone_global_rest(H.p.I["lowerarm02."+a.c]).origin-H.p.sq.get_bone_global_rest(H.p.I["lowerarm01."+a.c]).origin
	mat=ShaderMaterial.new();mat.shader=load("res://shaders/anneau.gdshader");for z in[["tc","c"],["tn","n"],["td","d"]]:mat.set_shader_parameter(z[0],load("res://tex/anneaux_%s.png"%z[1]))
	mat.set_shader_parameter("e1",Vector3(.34,.05,1.0));mat.set_shader_parameter("e2",Vector3(.78,.50,1.0));mat.set_shader_parameter("e3",Vector3(.80,.42,1.9));mat.set_shader_parameter("teinte",Vector3(.62,.50,.95));mat.set_shader_parameter("en",.95)
	var bo:=AABB(Vector3(-2000,-100,-2000),Vector3(4000,400,4000));mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=H.a._tore();mm.instance_count=4;mi_=MultiMeshInstance3D.new();mi_.multimesh=mm;mi_.material_override=mat;mi_.custom_aabb=bo;mi_.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;mi_.layers=2;add_child(mi_)
	mo=MultiMesh.new();mo.transform_format=MultiMesh.TRANSFORM_3D;mo.use_custom_data=true;mo.mesh=H.a._tore(28,4);mo.instance_count=4;var oo:=MultiMeshInstance3D.new();oo.multimesh=mo;oo.material_override=mat;oo.custom_aabb=bo;oo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY;add_child(oo)
	var Q:=PackedVector3Array();var I:=PackedInt32Array()
	for i in 4:for k in 58:
		var o:=(i*58+k)*2;Q.append(Vector3(1,k,i));Q.append(Vector3(-1,k,i))
		if k<57:I.append_array([o,o+1,o+3,o,o+3,o+2])
	var Z:=[];Z.resize(Mesh.ARRAY_MAX);Z[0]=Q;Z[12]=I;var am:=ArrayMesh.new();am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,Z);tr=MeshInstance3D.new();tr.mesh=am;tm=ShaderMaterial.new();tm.shader=load("res://shaders/trainee.gdshader");tm.set_shader_parameter("la",1.45);tm.set_shader_parameter("c1",Vector3(.92,.80,1.0));tm.set_shader_parameter("c2",Vector3(.50,.14,1.0));tm.set_shader_parameter("c3",Vector3(.13,.02,.62));tr.material_override=tm;tr.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;tr.custom_aabb=bo;add_child(tr);hh.resize(200);ff.resize(10)
	lum=OmniLight3D.new();lum.light_color=Color(.60,.34,1);lum.omni_range=8;lum.light_energy=0;add_child(lum)
	var qm:=QuadMesh.new();qm.size=Vector2(2,2);trou=_mi(qm,"trou");for i in 2:por.append(_mi(qm,"portail"))
	var qr:=QuadMesh.new();qr.size=Vector2(1,1);qr.subdivide_depth=24;ray=_mi(qr,"rayon");ray.custom_aabb=bo;var sp:=SphereMesh.new();sp.radius=1;sp.height=2;sp.radial_segments=64;sp.rings=32;dome=_mi(sp,"dome")
	pv=PouvoirsV.new(self)
# ---- presence
func _peut_etre()->bool:return H.arme_ and not(J.E.size()==1 and J.E[0].type=="lan")and H.a.d[0].etat!="boite" and not(H.a.fg!=null and H.a.fg.n=="eveil")and(J.essai or J.hist.etape>0 or(not J.en_jeu and int(J.sauve_.get("etape",0))>1))
func ici()->bool:return _peut_etre()and J.sauve_.has("brac")
func peut()->bool:return ici()and arr<0 and J.en_jeu and J.libre and not J.cine and H.etat!="mort" and not J.dragon.on
func occupe()->bool:return n!="" and pv.pris_
func dehors()->bool:return d.any(func(a):return a.et!="bras")
func vient()->bool:return d.any(func(a):return a.et=="arrive" or a.et=="retour" and a.t>0)
func place()->void:
	_rails();for a in d:a.et="bras";a.b=0;a.bv=0;a.ro=0;_bras(a);a.v=Vector3.ZERO;a.r=a.rb;a.ech=TUB;for k in 20:a.h[k]=a.x
func vide()->void:pv.coupe();guide=false;tc=null;arr=-1;place()
# ---- le bras : poignet et main viennent des dix
func _rails()->void:
	var G:Transform3D=H.p.sq.global_transform
	for a in d:
		# entre les deux os de l'avant-bras : la peau y suit un peu l'un, un peu l'autre quand le poignet tourne
		var B2:Transform3D=G*H.p.sq.get_bone_global_pose(H.p.I["lowerarm02."+a.c]);var B1:Transform3D=G*H.p.sq.get_bone_global_pose(H.p.I["lowerarm01."+a.c]);var w:=.35+.4*a.k;var r:Dictionary=H.a.ra[a.c];a.W=r.W;a.K=r.K
		a.A=(B2.basis*a.ax).normalized().lerp((B1.basis*a.ax).normalized(),w).normalized();a.P=(B2*a.p2).lerp(B1*a.p1,w)+r.ax*r.j*(.35-.13*a.k);a.qb=B2.basis.get_rotation_quaternion().slerp(B1.basis.get_rotation_quaternion(),w)*Corps.vers(Vector3.UP,-a.ax)
func _long(a:V)->float:return a.P.distance_to(a.W)+a.W.distance_to(a.K)
func _rail(a:V,s:float)->Vector3:
	if s<=0:return a.P
	var p:=a.P
	for q in[a.W,a.K]:
		var l:=p.distance_to(q)
		if s<=l:return p.lerp(q,s/maxf(l,1e-4))
		s-=l;p=q
	var r:Dictionary=H.a.ra[a.c];return p+r.o*s+r.b*s*s
func _glisse(a:V,s:float)->void:
	var h:=minf(.05,maxf(0,s)*.5);a.x=(_rail(a,s-h)+_rail(a,s)+_rail(a,s+h))/3;var t:=(_rail(a,s+.05)-_rail(a,maxf(0,s-.05))).normalized();a.tg=t;var y:=a.qb*Vector3.UP
	if y.dot(t)<0:t=-t
	a.q=Corps.vers(y,y.lerp(t,clampf(s*6,0,1)).normalized())*a.qb
	# il s'ouvre aussitot pour passer par-dessus les autres, puis le poing
	a.r=a.rb+.021*smoothstep(0,.014,s)+.03*smoothstep(.16,.32,s);a.ech=TUB+.50*smoothstep(.12,.32,s)
func _bras(a:V)->void:a.x=a.P+a.A*a.b;a.q=a.qb
func part(a:V,ap:String,att:=0.0)->void:
	a.apres=ap
	if a.et=="bras":a.et="part";a.att=att
	elif a.et in["part","sort"]:pass
	else:_entre(a)
func _entre(a:V)->void:a.et=a.apres;a.t=0;a.o=a.x;a.m=0;a.touche=false
func rentre(a:V,t_:=0.0)->void:
	if a.et in["bras","part"]:a.et="bras"
	else:a.et="retour";a.t=t_;a.col=0;a.touche=false
func prend()->void:guide=false;tc=null;for a in d:part(a,"orbe",.03*a.i)
func rend()->void:for a in d:if a.et!="bras":rentre(a,-.06*((a.i+2)%4))
# ---- au doigt
func lance()->void:
	if guide:return
	guide=true;tc=null;touches.clear();gx=(d[0].K+d[1].K)*.5;gv=Vector3(sin(J.cy),.1,cos(J.cy))*16;for a in d:part(a,"vol",.035*a.i)
	J.son("sort",gx,.9,.6);J.S.ton({"f":70,"f2":190,"v":.3,"d":.35})
func rappel()->void:
	if not guide:return
	guide=false;rend()
func trace_debut()->void:
	guide=false;touches.clear();tc={"P":PackedVector3Array(),"A":PackedFloat32Array(),"S":0.0,"L":0.0,"t":0.0,"fin":false,"tours":0,"V":24.0,"Lt":0.0,"m":Vector3.ZERO}
	for a in d:part(a,"trace",.03*a.i)
func trace_point(x:Vector3)->void:
	if tc==null:return
	var k:int=tc.P.size();tc.L=tc.A[k-1]+x.distance_to(tc.P[k-1]) if k else 0.0;tc.P.append(x);tc.A.append(tc.L)
func trace_fin(tours:=0)->void:
	if tc==null:return
	if tc.P.size()<2:coupe();return
	tc.fin=true;tc.tours=tours;tc.Lt=tc.L*(1+tours);tc.V=maxf(28,tc.Lt/1.2) if tours else maxf(26,tc.L/.75)
	if tours:
		for x in tc.P:tc.m+=x
		tc.m/=tc.P.size()
func coupe()->void:tc=null;guide=false;rend()
# tout ce que le couple traverse est coupe : plus large et plus lourd que les dix
func _tranche(p:Vector3,q:Vector3,ra:float,dg:float)->void:
	for e in J.E.duplicate():
		if not e.vivant or J.t-float(touches.get(e.id,-9.0))<.40:continue
		var P:Vector3=e.pos()
		if absf(P.x-q.x)>4 or absf(P.z-q.z)>4:continue
		var c:=Geometry3D.get_closest_point_to_segment(Vector3(P.x,clampf(q.y,P.y,P.y+1.9),P.z),p,q)
		if Vector2(c.x-P.x,c.z-P.z).length()>ra+.3 or c.y<P.y-.3 or c.y>P.y+2.3:continue
		touches[e.id]=J.t;var D:=q-p;D.y=0;D=D.normalized() if D.length()>.01 else (P-H.pos()).normalized();var z:=P+Vector3(0,1.1,0)
		if e.touche(dg,D,1.15 if e.pv<dg*1.6 else .6,1.0,true):J.fx.gerbe(z,16,D,7,Vector3(1.4,.5,3.2));J.pu.bulle(z,1.5,.26,.06,1.0);J.pu.lueur(z,26,.2,1.0);J.son("entaille",z,.9,.75);J.son("coup",z,.6,.8);H.colere(4);J.gel=maxf(J.gel,.03);J.secoue(.11);J.vibre(20);J.compte(1)
		for a in d:J.pu.arc(a.x,z,.14,1.3,1.0)
	J.casse(q,ra,dg*.5) if randf()<.25 else null
# ---- d'eux-memes, tant que Duan ne les a pas en main
func _touches()->void:
	if not J.cmd.presse("violet")or not J.libre or J.cine:return
	if not peut():return
	if H.guide or H.trace or J.trait_ in["pret","dessin"]:return
	H.viol=not H.viol;J.S.bref("clic",.5,.8 if H.viol else 1.2);J.vibre(25)
	for a in d:
		a.fl=1.0 if H.viol else .3
		if H.viol and a.et=="bras":J.pu.bulle(a.x,.9,.25,.04,1.0);J.pu.lueur(a.x,8,.3,1.0);a.bv=.2;J.pu.arc(a.P,a.K,.16,.8,1.0)
	if H.viol:J.S.ton({"f":96,"f2":54,"v":.35,"d":.6})
	if H.viol and not J.sauve_.get("violet",false):J.sauve_.violet=true;J.aide("[Clic droit|Doigt], [T|Tracé] et [A|Pouvoir] commandent les quatre violets. [V|Violet] pour reprendre les dix.");J.apres(8,func():J.aide())
func _veille(dt:float)->void:
	for a in d:a.cd=maxf(0,a.cd-dt)
	if not peut()or n!="":return
	var P:Vector3=H.pos()
	for b in J.fx.bal:
		if b.ami or b.t<.04:continue
		var v:Vector3=b.x-P-Vector3(0,1.1,0)
		if v.length()<3.4 and v.dot(b.d)<0:
			var a:V=null
			for z in d:if z.et=="bras" and z.cd<=.9 and(a==null or z.x.distance_to(b.x)<a.x.distance_to(b.x)):a=z
			if a==null:continue
			b.t=9.0;a.x=b.x;a.v=-b.d*5;a.cd=1.2;a.fl=1;a.et="retour";a.t=-.12;a.col=0;a.touche=false;J.pu.arc(a.P,b.x,.14,1.2,1.0);J.pu.bulle(b.x,1.0,.22,.05,1.0);J.pu.lueur(b.x,20,.2,1.0);J.fx.gerbe(b.x,10,-b.d,5,Vector3(1.4,.5,3.2));J.son("parade",b.x,.6,1.5)
	if not J.combat or H.viol or J.calme:return
	tcomb-=dt
	if tcomb<=0:
		var c:Array=H.po.proches(P,10).filter(func(e):return e.etat not in["rend","sol","tenu","vole"]and J.voit(P,e.pos()))
		if c.size():
			var a:V=d[0];for z in d:if z.cd<a.cd or z.et=="bras" and a.et!="bras":a=z
			if a.et=="bras" and a.cd<=0:tcomb=1.1;a.cib=c[randi()%mini(2,c.size())];a.cd=3.0;part(a,"frappe");J.son("sort",a.x,.5,.7)
# celui qui claque pousse son voisin du dessus
func _pousse(a:V)->void:
	if a.k==0:var z:=d[a.i+2];if z.et=="bras":z.bv=.24;z.fl=maxf(z.fl,.5)
func _un(a:V,dt:float)->void:
	var x0:=a.x;a.t+=dt;var i:=a.i;var axe:=a.q*Vector3.UP;var R1:=.15;var E1:=1.65;var kq:=24.0
	if a.et not in["bras","part"]:a.spin+=dt*a.roule if a.et=="orbe" and a.roule!=0 else dt*18.0
	match a.et:
		"bras":
			if a.b or a.bv:
				for k in 3:var h:=minf(dt,.06)/3;a.bv+=(-1900*a.b-34*a.bv)*h;a.b+=a.bv*h
				if absf(a.b)+absf(a.bv)*.01<1e-4:a.b=0;a.bv=0
			if absf(a.ro)>.01:a.spin+=a.ro*dt;a.ro*=exp(-dt*7)
			_bras(a);a.v=(a.x-x0)/maxf(dt,.001);a.r+=(a.rb-a.r)*(1-exp(-dt*40));a.ech+=(TUB-a.ech)*(1-exp(-dt*40));return
		"part":
			_bras(a);a.att-=dt;if a.att<=0:a.et="sort";a.t=0;a.v=Vector3.ZERO;J.son("sort",a.x,.6,.62);H.p.encaisse(a.c,-.5)
			return
		"sort":
			var L:=_long(a)+.14;var u:=minf(1,a.t/.13);_glisse(a,L*u*u);if dt>0:a.v=(a.x-x0)/dt
			if u>=1:a.v=a.tg*18;J.pu.lueur(a.x,12,.14,1.0);J.fx.gerbe(a.x,8,a.tg,7,Vector3(1.4,.5,3.2));_entre(a) if a.apres!="" else rentre(a)
			return
		"vol","trace":
			# quadruple helice autour d'un point : celui du doigt, ou celui qui court sur le trait
			var c:Vector3=gx;var f:Vector3=gv.normalized() if gv.length()>1.5 else -J.cam.global_basis.z;var lo:float=c.distance_to(J.cam.global_position);var ra:=.30+.012*lo;var om:=15.0
			if a.et=="trace":
				if tc==null:rentre(a);return
				c=tc.c if tc.has("c") else a.x;f=tc.get("f",f);ra=.26+.010*lo;om=19.0
			elif not guide:rentre(a);return
			var u:=Vector3.UP.cross(f);u=u.normalized() if u.length_squared()>.01 else Vector3.RIGHT;var w:=f.cross(u);var g:=T*om+a.j*PI+a.k*PI*.5;ra*=1.12+.16*a.k;var b:Vector3=c+(u*cos(g)+w*sin(g))*ra;a.m=minf(1,a.m+dt/.16);var e:=smoothstep(0,1,a.m);a.x=a.o.lerp(b,e) if e<1 else b;if dt>0:a.v=(a.x-x0)/dt
			axe=(f*.55+(w*cos(g)-u*sin(g))*.9).normalized();R1=(.18+.011*lo)*(1-.14*a.k);E1=1.8+.08*lo
		"frappe":
			var e=a.cib
			if e==null or not is_instance_valid(e)or(not e.vivant and not a.touche)or a.t>1.2:rentre(a);return
			var c:Vector3=e.pos()+Vector3(0,1.2,0)
			a.v=a.v.lerp((c-a.x).normalized()*30,1-exp(-dt*(10+a.t*40)));a.x+=a.v*dt
			if a.x.distance_to(c)<.55:
				var D:=a.v;D.y=0;D=D.normalized();a.touche=true;e.touche(17,D,.95 if e.pv>20 else 1.2,.6,true);J.fx.gerbe(a.x,14,D,6,Vector3(1.4,.5,3.2));J.pu.bulle(a.x,1.3,.24,.05,1.0);J.pu.lueur(a.x,22,.2,1.0);J.son("coup",a.x,.7,1.25);J.pu.arc(a.x,a.x+Vector3(randf()-.5,randf()-.5,randf()-.5)*1.6,.12,1.1,1.0);J.gel=maxf(J.gel,.012);J.compte(1)
				a.v=a.v*.35+Vector3(-D.z,0,D.x)*a.s*9+Vector3(0,5,0);a.et="retour";a.t=-.16;a.col=0;a.touche=false;return
			axe=a.v.normalized() if a.v.length()>2 else axe
		"orbe":
			var u:=smoothstep(0,1,clampf(a.t/maxf(a.dur,.001),0,1));a.x=a.o.lerp(a.X,u)+Vector3(0,sin(u*PI)*a.haut,0);if dt>0:a.v=(a.x-x0)/dt
			axe=a.axe;R1=a.R_;E1=a.E_;kq=30.0
		"arrive":
			var u:=clampf(a.t/1.7,0,1);var e:=u*u*(3-2*u);var P:Vector3=H.pos();var g:=e*9.5+a.j*PI+a.k*PI*.5;var ra:=lerpf(3.4,.85,e);a.x=P+Vector3(cos(g)*ra,lerpf(13,1.15,e)+.3*a.k,sin(g)*ra);if dt>0:a.v=(a.x-x0)/dt
			axe=Vector3(cos(g)*.5,1,sin(g)*.5).normalized();R1=lerpf(1.2,.2,e);E1=lerpf(5,1.7,e)
			if u>=1:rentre(a,0.0);a.v=a.v.limit_length(9)
		"retour":
			if a.col==0:
				var r:Dictionary=H.a.ra[a.c];var F:Vector3=a.K+r.o*.30
				if a.t<0:a.v*=exp(-dt*5);a.x+=a.v*dt
				else:
					var l:=F-a.x;var D:=l.length();var vt:=l/maxf(D,.01)*minf(26,7+D*6)
					# il vise l'axe du poing : plus il approche, plus il s'aligne
					a.v=a.v.lerp(vt,1-exp(-dt*(6+a.t*30)));a.x+=a.v*dt;H.p.encaisse(a.c,-.02)
					if D<maxf(.16,a.v.length()*dt*1.1)or a.t>1.1:a.col=1;a.t=0;a.o=a.x;a.m=_long(a)+.30
				axe=a.v.normalized() if a.v.length()>1 else axe;if a.x.distance_to(F)<1.0:axe=axe.slerp(r.o,.75) if axe.dot(r.o)>-.95 else r.o
			else:
				var u:=minf(1,a.t/.24);var s:float=a.m*pow(1-u,1.55);_glisse(a,s);a.x=a.o.lerp(a.x,smoothstep(0,.28,u));if dt>0:a.v=(a.x-x0)/dt
				if randf()<dt*50:J.pu.arc(a.x,a.K,.06,.5,1.0)
				if u>=1:
					a.et="bras";a.touche=true;a.bv=.26;a.ro=22;a.fl=1;a.r=a.rb*1.04;_pousse(a);J.son("claque",a.x,.95,.72);J.S.ton({"f":150,"f2":70,"v":.16,"d":.22});H.p.encaisse(a.c,1.4);J.pu.bulle(a.x,.8,.24,.035,1.0);J.pu.lueur(a.x,8,.25,1.0);J.vibre(30);J.secoue(.04);var ax:=a.qb*Vector3.UP
					for k in 14:var w:=Vector3(randf()-.5,randf()-.5,randf()-.5).cross(ax).normalized();J.fx.un(a.x+w*.09,w*randf_range(1.2,3.2),.18+randf()*.3,.004+randf()*.005,0,Vector3(1.5,.6,3.2),5)
				return
	a.r+=(R1-a.r)*(1-exp(-dt*12));a.ech+=(E1-a.ech)*(1-exp(-dt*12));a.q=a.q.slerp(Corps.vers(Vector3.UP,axe),1-exp(-dt*kq)).normalized()
func _tete(dt:float)->void:
	# le point que les quatre entourent
	if guide and d.any(func(a):return a.et=="vol"):
		var p:=gx;var u:Vector3=J.cible-gx;var l:=u.length()
		if l>1e-4:u*=minf(30,6+l*8)/l
		gv=gv.lerp(u,1-exp(-dt*11));gx+=gv*dt;var r:Dictionary=J.C.rayon(p,gx,.05);if r.size():gx=r.p+r.n*.12;gv=gv.bounce(r.n)*.5
		_tranche(p,gx,.62,24+J.am("guide")*4)
	elif guide:gx=(d[0].x+d[1].x)*.5
	if tc!=null:
		tc.t+=dt;tc.S+=dt*(tc.V if tc.fin else 62.0);if not tc.fin:tc.S=minf(tc.S,tc.L+.4*minf(1,tc.L))
		if tc.fin and tc.S>=tc.Lt:tc=null;rend();J.trait_fini();return
		if tc.P.size()>1:
			var z:Array=Anneaux.sur_(tc,tc.S,d[1].K);var c:Vector3=z[0]
			if tc.tours:c=tc.m+(c-tc.m)*(1-.6*pow(minf(1,maxf(0,tc.S/tc.L-.8)/(tc.tours+.2)),1.6))
			if tc.has("c"):_tranche(tc.c,c,.55,26+J.am("guide")*4)
			tc.c=c;tc.f=z[1]
	if(guide or tc!=null)and d.all(func(a):return a.et in["vol","trace"]):
		tarc-=dt;if tarc<=0:tarc=.03;var z:int=randi()%4;const TO:=[0,2,1,3];J.pu.arc(d[TO[z]].x,d[TO[(z+1)%4]].x,.07,1.0,1.0);J.fx.un(d[z].x,Vector3(randf()-.5,randf()-.5,randf()-.5)*2.4,.5,randf_range(.008,.018),0,Vector3(1.3,.42,3.1),1)
func maj(dt:float)->void:
	T+=dt;_rails();var la_:=ici()
	if not J.sauve_.has("brac")and _peut_etre()and J.en_jeu and J.libre and not J.cine and not J.calme and H.sol:
		# premiere fois : ils tombent du ciel et se referment sur ses bras
		J.sauve_.brac=true;J.sauve();la_=true;vu=.02;arr=0.0
		for a in d:a.et="arrive";a.t=-.12*a.i;a.x=H.pos()+Vector3(0,13,0);for k in 20:a.h[k]=a.x
		J.son("charge",H.pos(),.9,.7);J.S.ton({"f":48,"f2":120,"v":.45,"d":1.6,"a":.3});J.cadre({"T":2.3,"d":1.3,"y":-.25,"p":-.22,"f":8.0,"x":.3});H.p.tient("recoit")
	if arr>=0:
		arr+=dt
		if d.all(func(a):return a.et=="bras")or arr>6:arr=-1;J.pu.fissure(H.pos(),2.4,9,1.0);J.pu.blocs(H.pos(),16,1.0,6,0,.8);J.pu.lueur(H.pos()+Vector3(0,1.4,0),50,.5,1.0);J.fx.gerbe(H.pos()+Vector3(0,.3,0),40,Vector3(0,.6,0),9,Vector3(1.4,.5,3.2));J.herbe_onde(H.pos(),8);J.fx.onde(H.pos(),4.5,.6,1.0);J.son("onde",H.pos(),.8,.8);J.secoue(.3);J.vibre(80);J.aide("[V|Violet] prends les quatre violets en main. Sinon ils se battent seuls.");J.apres(8,func():J.aide())
	if la_ and vu<.01 and arr<0:place()
	vu=move_toward(vu,1.0 if la_ else 0.0,dt*2.5);if not la_ and H.viol:H.viol=false
	if not la_ and(n!="" or guide or tc!=null):pv.coupe();guide=false;tc=null;place()
	elif(J.cine or H.etat=="mort")and(n!="" or guide or tc!=null):pv.coupe();guide=false;tc=null;rend()
	if not guide and tc==null and n=="":jauge=minf(100,jauge+dt*(9.5 if J.combat else 20.0))
	_touches();_tete(dt);pv.maj(dt);_veille(dt)
	for a in d:_un(a,dt)
	var eb:=.95 if dehors() else .66 if H.viol else .40;var fm:=0.0;for a in d:fm=maxf(fm,a.fl)
	en_+=(eb+.5*fm-en_)*(1-exp(-dt*6));mat.set_shader_parameter("en",en_)
	var m:=Vector3.ZERO;var de:=0.0
	for a in d:
		var s:=a.ech*smoothstep(0,1,vu);var W:=Transform3D(Basis(a.q*Quaternion(Vector3.UP,a.spin)).scaled(Vector3.ONE*maxf(.001,s)),a.x);var bz:=a.et in["bras","part"];a.fl=maxf(0,a.fl-dt*1.8);a.lc+=((a.lu if a.et=="orbe" else 0.0)-a.lc)*(1-exp(-dt*8))
		var re:=maxf(1,roundf(a.r/maxf(a.ech,.01)/.075));var K_:=Color([3,7,1,5][a.i],a.r/maxf(a.ech,.01),clampf((.05+.04*sin(T*2.4+a.i)+(.20 if H.viol else 0.0) if bz else .55)+a.fl*.6,0,1)+a.lc,re);mm.set_instance_transform(a.i,W);mm.set_instance_custom_data(a.i,K_);mo.set_instance_transform(a.i,W);mo.set_instance_custom_data(a.i,K_);m+=a.x*.25;if not bz:de+=.25
		a.f+=((0.0 if bz or a.et=="retour" and a.col==1 else a.av if a.et=="orbe" else 1.0)*vu-a.f)*(1-exp(-dt*9));ff[a.i]=a.f
	ac+=dt
	while ac>=1/60.0:
		ac-=1/60.0
		for a in d:
			for k in range(19,0,-1):a.h[k]=a.h[k-1]
			a.h[0]=a.x
	for i in 4:
		hh[i*20]=d[i].x;for k in range(1,20):hh[i*20+k]=d[i].h[k]
	tr.visible=ff[0]+ff[1]+ff[2]+ff[3]>.02;if tr.visible:tm.set_shader_parameter("h",hh);tm.set_shader_parameter("f",ff)
	visible=vu>.01;mi_.visible=H.p.visible or dehors();var lp:Vector3=pv.lp if pv.le>0 else m;lum.position=lp;var le:float=(pv.le if pv.le>0 else .9*de+.36*fm)*vu;lum.light_energy+=(le-lum.light_energy)*(1-exp(-dt*9));lum.visible=lum.light_energy>.03
