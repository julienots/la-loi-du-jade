# Lieux clos : atelier, auberge, salle de Gao. Murs en paves, mobilier, portes, coffre, objets que le souffle emporte.
class_name Lieu extends Node3D
static var D:Dictionary
static var OB:Dictionary
static var MT:={}
const LEGERS:=["wooden_stool_01","wooden_bucket_01","potted_plant_02","ceramic_vase_01","ceramic_vase_02","ceramic_vase_03","tea_set_01","stone_01"]
const PASSE:={"auberge":[1,2]}
var nom:="";var X:=0.0;var L:=[];var feux:=[];var portes:=[];var spawn:=Vector3.ZERO;var J;var objets:=[];var dy:=[];var coffre:Coffre;var grav:Gravure;var stele:=Vector3.ZERO;var tf:=0.0;var pret:=false;var attend_:=[]
static func donnees()->Dictionary:
	if D.is_empty():D=Base.lire("res://mesh/lieux.json");OB=Base.lire("res://mesh/objets.json")
	return D
static func mat(n:String)->ShaderMaterial:
	if MT.has(n):return MT[n]
	var m:=ShaderMaterial.new();m.shader=load("res://shaders/"+n+".gdshader");var t:={"bati_dedans":"val","meuble":"mat","objet":"obj","objet_a":"obj"}
	if t.has(n):m.set_shader_parameter("tc",load("res://tex/%s_c.png"%t[n]));m.set_shader_parameter("tn",load("res://tex/%s_n.png"%t[n]))
	MT[n]=m;return m
func _init(j,n:String)->void:
	J=j;nom=n;donnees();var d:Dictionary=D.lieux[n];X=d.X;L=d.L;feux=d.feux;spawn=Vector3(d.spawn[0],d.spawn[1],d.spawn[2]);visible=false
	if d.has("stele"):stele=Vector3(d.stele[0],d.stele[1],d.stele[2])
	for p in d.portes:portes.append({"o":0.0,"cib":0.0,"sens":1.0,"P":p,"f":[],"c":null})
static func collisions(C:Collisions)->void:
	# une porte entre deux pieces a son propre mur, qui s'efface quand elle s'ouvre : celui de la carte la boucherait pour toujours.
	# Les portes de sortie le gardent, derriere il n'y a rien : on y sort par l'action
	var portes_:=[];for l in PASSE:for i in PASSE[l]:portes_.append(donnees().lieux[l].portes[i].P)
	for c in donnees().col:
		if portes_.has(c.P):continue
		var P:=PackedVector2Array()
		for p in c.P:P.append(Vector2(p[0],p[1]))
		var o:=C.ajoute(P,c.y0,c.y1);o.fin=c.fin>0
func fichiers()->Array:
	var F:=[]
	for p in Base.lire("res://mesh/paves.json")[nom]:for l in 2:F.append("res://mesh/lieu_%s_%d_%d_%d.res"%[nom,l,p[0],p[1]])
	for p in D.meubles[nom]:F.append("res://mesh/meuble_%s_%d_%d.res"%[nom,p[0],p[1]])
	for o in D.objets:if absf(o[1]-X)<90 and not F.has("res://mesh/objet_%s_0.res"%o[0]):
		F.append("res://mesh/objet_%s_0.res"%o[0])
		if OB[o[0]][2]:F.append("res://mesh/objet_%s_1.res"%o[0])
	return F
func precharge()->void:
	for f in fichiers():ResourceLoader.load_threaded_request(f)
func _met(m:Mesh,mt:Material,p:Vector3,a:=0.0,b:=0.0,omb:=false)->MeshInstance3D:
	var i:=MeshInstance3D.new();i.mesh=m;i.material_override=mt;i.position=p;i.visibility_range_begin=a;i.visibility_range_end=b;i.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if omb else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(i);return i
func construit()->void:
	if pret:return
	pret=true;var mb:=mat("bati_dedans");var mm:=mat("meuble")
	for p in Base.lire("res://mesh/paves.json")[nom]:
		# les deux finesses partagent la meme boite : sinon leurs distances different et un pan entier peut manquer
		var A:Mesh=load("res://mesh/lieu_%s_0_%d_%d.res"%[nom,p[0],p[1]]);var B:Mesh=load("res://mesh/lieu_%s_1_%d_%d.res"%[nom,p[0],p[1]]);var bb:=A.get_aabb().merge(B.get_aabb());_met(A,mb,Vector3(X,0,0),0,15).custom_aabb=bb;_met(B,mb,Vector3(X,0,0),15,0).custom_aabb=bb
	for p in D.meubles[nom]:var m:=_met(load("res://mesh/meuble_%s_%d_%d.res"%[nom,p[0],p[1]]),mm,Vector3.ZERO,0,0,true);if m.mesh.get_aabb().get_center().x<500:m.position.x=X
	for s in D.lieux[nom].salles:if s[0]=="lampion":var m:=_met(load("res://mesh/lieu_lampion.res"),mb,Vector3(s[1][0],s[1][1],s[1][2]),0,34);m.rotation.y=s[2]
	for p in portes:
		var P:=PackedVector2Array();for q in p.P.P:P.append(Vector2(q[0],q[1]))
		p.c=J.C.ajoute(P,0,2.7)
		for f in p.P.f:
			var g:=Node3D.new();g.position=Vector3(f.p[0],f.p[1],f.p[2]);g.rotation.y=f.r;add_child(g);var m:=MeshInstance3D.new();m.mesh=load("res://mesh/lieu_vantail.res");m.material_override=mb;m.position.x=f.mx;m.scale.x=f.sx;g.add_child(m);p.f.append([g,f.r,f.s])
	for o in D.objets:
		if absf(o[1]-X)>90:continue
		var i:Array=OB[o[0]];var n:=Node3D.new();n.position=Vector3(o[1],o[2],o[3]);n.basis=Basis(Quaternion(Vector3.UP,o[4])*Quaternion(Vector3.RIGHT,o[7])).scaled(Vector3.ONE*o[5]);add_child(n);var r:float=maxf(i[0][0],maxf(i[0][1],i[0][2]))*o[5];var mt:=mat("objet_a" if i[1] else "objet")
		var bb:=AABB()
		for l in(2 if i[2] else 1):
			var m:=MeshInstance3D.new();m.mesh=load("res://mesh/objet_%s_%d.res"%[o[0],l]);bb=m.mesh.get_aabb() if l==0 else bb;m.custom_aabb=bb;m.material_override=mt;m.set_instance_shader_parameter("ie",o[6]);var c:=(1.6+r*2.4) if i[2] else 0.0;m.visibility_range_begin=c if l else 0.0;m.visibility_range_end=minf(60,14+r*34) if(l or not i[2])else c;m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if l==(1 if i[2] else 0)and r>.35 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;n.add_child(m)
		objets.append({"n":n,"l":LEGERS.has(o[0]),"s":o[5],"t0":n.transform})
	var mh:=MultiMesh.new();mh.transform_format=MultiMesh.TRANSFORM_3D;mh.use_colors=true;var qm:=QuadMesh.new();qm.size=Vector2(1,1);mh.mesh=qm;mh.instance_count=L.size()
	for i in L.size():var l:Array=L[i];mh.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*(1.5+l[4]*.10)),Vector3(l[0],l[1]+.42,l[2])));mh.set_instance_color(i,Color(l[3][0],l[3][1],l[3][2])*(.16+l[4]*.022))
	var h:=MultiMeshInstance3D.new();h.multimesh=mh;h.material_override=mat("halo");h.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(h)
	if nom=="atelier":neuf()
func neuf()->void:
	if coffre!=null:coffre.queue_free()
	coffre=Coffre.new(Vector3(X+5.35,0,1.2),PI);add_child(coffre)
	if grav==null:grav=Gravure.new();add_child(grav)
	grav.pose(0,0)
func ferme_()->void:
	for p in portes:p.o=0.0;p.cib=0.0;p.sens=1.0
	for o in objets:o.n.transform=o.t0
	dy.clear()
func souffle(p:Vector3,R:float,F:float)->void:
	for o in objets:
		if not o.l:continue
		var v:Vector3=o.n.position-p;var y:=v.y;v.y=0;var d:=v.length()
		if d>R or absf(y)>2.8:continue
		var f:=F*(1.15-d/R)*randf_range(.7,1.3);v=v/maxf(d,.01)*f;v.y=f*randf_range(.35,.75);o.v=v;o.w=Vector3(randf_range(-7,7),randf_range(-4,4),randf_range(-7,7));o.tr=0.0
		if not dy.has(o):dy.append(o)
func maj(dt:float)->void:
	if coffre!=null:coffre.maj(dt)
	for p in portes:
		var v:float=p.o;p.o+=(p.cib-p.o)*(1-exp(-dt*11))
		if p.c!=null:p.c.off=p.cib>0
		if absf(p.o-v)>1e-5 or p.o==0:for f in p.f:f[0].rotation.y=f[1]+f[2]*p.o*1.9*p.sens
	for i in range(dy.size()-1,-1,-1):
		var o:Dictionary=dy[i];var n:Node3D=o.n;o.tr+=dt;o.v.y-=14*dt;var z:Array=J.C.pousse(n.position+Vector3(o.v.x*dt,.05,o.v.z*dt),.22,.5);var P:Vector3=z[0]
		if z[1]:o.v.x*=-.3;o.v.z*=-.3
		P.y=n.position.y+o.v.y*dt;var s:float=J.C.sol(P.x,P.z,P.y+.5,.3)
		if P.y<s and o.v.y<0:P.y=s;o.v.y*=-.32 if absf(o.v.y)>1.8 else 0.0;o.v.x*=.6;o.v.z*=.6;o.w*=.5
		n.position=P;var w:float=o.w.length()
		if w>.05:n.basis=Basis(o.w/w,w*dt)*n.basis
		if(o.tr>.6 and o.v.length()<.35)or o.tr>6:dy.remove_at(i)
	tf-=dt
	if feux.size()and tf<0:
		tf=.035;var H:Vector3=J.H.pos()
		for f in feux:if Vector2(f[0]-H.x,f[2]-H.z).length()<19:
			var a:=randf()*TAU;var r:float=randf()*.2*f[3];J.fx.flamme(Vector3(f[0]+cos(a)*r,f[1],f[2]+sin(a)*r),f[3])
			if randf()<.07:J.fx.braise(Vector3(f[0],f[1]+.2,f[2]))
