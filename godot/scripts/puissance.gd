# Puissance des anneaux : air qui se tord, sol qui se fend et refroidit, blocs arraches, arcs
class_name Puissance extends Node3D
const NA:=30;const SG:=13;const ND:=96
var J;var b:=[];var dome:MeshInstance3D;var fd:=0.0;var ch:MultiMeshInstance3D;var f:=[];var dg:MultiMesh;var dgo:MultiMeshInstance3D;var d:=[];var kd:=0;var ac:=[];var ka:=0;var im:=ImmediateMesh.new();var charge:=0.0;var ta:=0.0;var tord:=true
func _mat(n:String,m:=0)->ShaderMaterial:
	var x:=ShaderMaterial.new();x.shader=load("res://shaders/%s.gdshader"%n);if n=="air":x.set_shader_parameter("mode",m);x.render_priority=-20 # il recopie l'image : il passe avant les effets, sinon il les efface
	return x
func _mi(m:Mesh,mt:Material)->MeshInstance3D:var o:=MeshInstance3D.new();o.mesh=m;o.material_override=mt;o.visible=false;o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(o);return o
func _init(j)->void:
	J=j;var sp:=SphereMesh.new();sp.radius=1;sp.height=2;sp.radial_segments=40;sp.rings=20
	for i in 5:b.append({"o":_mi(sp,_mat("air")),"t":9.0,"T":1.0,"R":1.0})
	dome=_mi(sp,_mat("air",1));dome.scale=Vector3.ONE*1.05;var q:=QuadMesh.new();var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.mesh=q;mm.instance_count=20;mm.visible_instance_count=0;ch=MultiMeshInstance3D.new();ch.multimesh=mm;ch.material_override=_mat("air",2);ch.custom_aabb=AABB(Vector3(-2000,-100,-2000),Vector3(4000,400,4000));ch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(ch)
	var pl:=PlaneMesh.new();pl.size=Vector2(1,1)
	for i in 5:f.append({"o":_mi(pl,_mat("fissure")),"t":99.0,"T":1.0})
	var s:=SphereMesh.new();s.radial_segments=8;s.rings=4;s.radius=1;s.height=2;var A:=s.get_mesh_arrays();var P:PackedVector3Array=A[0];var me:={};var rg:=RandomNumberGenerator.new();rg.seed=7
	for i in P.size():
		var k:=P[i].snapped(Vector3.ONE*.01)
		if not me.has(k):me[k]=rg.randf_range(.55,1.25)
		var z:float=me[k];P[i]=Vector3(clampf(P[i].x*z*1.35,-.72,.8),clampf(P[i].y*z*.8,-.34,.38),clampf(P[i].z*z,-.6,.62))
	A[0]=P;var am:=ArrayMesh.new();am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A);dg=MultiMesh.new();dg.transform_format=MultiMesh.TRANSFORM_3D;dg.use_custom_data=true;dg.mesh=am;dg.instance_count=ND;dg.visible_instance_count=0;dgo=MultiMeshInstance3D.new();dgo.multimesh=dg;dgo.material_override=_mat("bloc");dgo.custom_aabb=ch.custom_aabb;add_child(dgo)
	for i in ND:d.append({"t":9.0,"T":1.0,"p":Vector3.ZERO,"v":Vector3.ZERO,"q":Quaternion.IDENTITY,"w":Vector3.ZERO,"s":.1,"y":0.0,"lev":0.0,"a":0.0,"f":1.0})
	for i in NA:ac.append({"t":1.0,"T":0.0,"a":Vector3.ZERO,"b":Vector3.ZERO,"k":1.0,"r":0.0,"vi":0.0,"p":PackedVector3Array()})
	var o:=_mi(im,_mat("arc"));o.visible=true;o.custom_aabb=ch.custom_aabb
func lueur(p:Vector3,i:=30.0,T:=.4,vi:=0.0)->void:J.fx.lueur(p,i/(1+i*.074)*.118,T,vi) # eclat du web, borne de pres
func bulle(p:Vector3,R:=4.0,T:=.45,k:=.06,vi:=0.0)->void:
	if not tord:J.fx.bulle(p,R,T,vi);return
	var z:Dictionary=b[0]
	for q in b:if q.t/q.T>z.t/z.T:z=q
	z.t=0.0;z.T=T;z.R=R;z.o.position=p;z.o.visible=true;z.o.scale=Vector3.ONE*.1;z.o.material_override.set_shader_parameter("f",k)
func fissure(p:Vector3,R:=3.0,T:=9.0,vi:=0.0)->void:
	var z:Dictionary=f[0]
	for q in f:if q.t>z.t:z=q
	z.t=0.0;z.T=T;z.o.position=p+Vector3(0,.03,0);z.o.rotation.y=randf()*6;z.o.scale=Vector3(R*2,1,R*2);z.o.visible=true;var m:ShaderMaterial=z.o.material_override;m.set_shader_parameter("g",float(randi()%90));m.set_shader_parameter("R",R);m.set_shader_parameter("vi",vi)
	if J.ville:var y:=Vector3(J.C.terre(p.x-1,p.z)-J.C.terre(p.x+1,p.z),2,J.C.terre(p.x,p.z-1)-J.C.terre(p.x,p.z+1)).normalized();if absf(p.y-J.C.terre(p.x,p.z))<.3:z.o.basis=Basis(Corps.vers(Vector3.UP,y))*z.o.basis
func blocs(p:Vector3,n:=16,R:=1.0,fo:=6.0,h:=0.0,s:=1.0)->void:
	for i in n:
		var q:Dictionary=d[kd%ND];kd+=1;var a:=i/float(n)*TAU+randf_range(-.2,.2);var r:=R*randf_range(.6,1.15);q.p=Vector3(p.x+cos(a)*r,p.y+.04,p.z+sin(a)*r);q.y=p.y;q.lev=h;q.f=fo;q.a=a;q.v=Vector3(0,randf_range(1.2,3) if h>0 else 0.0,0);if h<=0:_part(q)
		q.w=Vector3(randf_range(-9,9),randf_range(-9,9),randf_range(-9,9));q.q=Quaternion(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1),1).normalized();q.s=randf_range(.035,.12)*s*(1.7 if randf()<.2 else 1.0);q.t=0.0;q.T=randf_range(4.5,7)
func _part(q:Dictionary)->void:var k:float=q.f*randf_range(.55,1.25);q.v=Vector3(cos(q.a)*k,randf_range(.35,.95)*q.f*.8,sin(q.a)*k)
func arc(a:Vector3,c:Vector3,T:=.12,k:=1.0,vi:=0.0)->void:var z:Dictionary=ac[ka%NA];ka+=1;z.vi=vi;z.a=a;z.b=c;z.t=0.0;z.T=T;z.k=k;z.r=0.0
func seisme(p:Vector3,R:=6.0,k:=1.0)->void:
	bulle(p+Vector3(0,.6,0),R*1.15,.55,.062*k);bulle(p+Vector3(0,.4,0),R*.6,.32,.035*k);fissure(p,R*.62,10);blocs(p,roundi(30*k),.9,7.5*k,0,1.15);lueur(p+Vector3(0,1.7,0),30*k,.6)
	for i in 18:var a:=i/18.0*TAU;J.fx.un(p+Vector3(cos(a)*.7,.2,sin(a)*.7),Vector3(cos(a)*randf_range(6,10)*k,randf_range(.4,2),sin(a)*randf_range(6,10)*k),randf_range(.9,1.7),randf_range(.30,.55),1,Vector3(.115,.108,.10),-.25)
	for i in 8:var a:=randf()*TAU;var r:=randf_range(1.4,maxf(1.5,R*.6));arc(p+Vector3(cos(a)*.4,.1,sin(a)*.4),p+Vector3(cos(a)*r,.06,sin(a)*r),randf_range(.18,.42),1.5)
	J.fx.gerbe(p+Vector3(0,.25,0),46,Vector3(0,.55,0),10,Vector3(2.8,1.15,.28));J.fx.eau(p,30)
# un impact de meteore : court, dense, sans vider les reserves
func cratere(p:Vector3,k:=1.0)->void:
	bulle(p+Vector3(0,.5,0),2.6*k,.38,.06);fissure(p,1.5*k,7);blocs(p,roundi(9*k),.5,6.5*k,0,.95);lueur(p+Vector3(0,1.2,0),34*k,.35);J.fx.gerbe(p+Vector3(0,.2,0),int(20*k),Vector3(0,.7,0),9,Vector3(3.0,1.2,.28))
	for i in 7:var a:=i/7.0*TAU+randf();J.fx.un(p+Vector3(cos(a)*.4,.2,sin(a)*.4),Vector3(cos(a)*randf_range(3,6)*k,randf_range(.8,2.6),sin(a)*randf_range(3,6)*k),randf_range(.8,1.4),randf_range(.22,.42),1,Vector3(.115,.108,.10),-.25)
	for i in 4:J.fx.flamme(p+Vector3(randf_range(-.4,.4),.2,randf_range(-.4,.4)),1.5)
	for i in 3:var a:=randf()*TAU;arc(p+Vector3(0,.1,0),p+Vector3(cos(a)*1.6*k,.06,sin(a)*1.6*k),.2,1.3)
func choc(p:Vector3,_d:Vector3,k:=1.0)->void:
	bulle(p,.9+k*.9,.24+.08*k,.035+.02*k);lueur(p,9+k*16,.20+.08*k)
	for i in int(1+k*2):arc(p,p+Vector3(randf_range(-.6,.6),randf_range(-.7,.6),randf_range(-.6,.6)),.12,.7)
func vide()->void:
	for z in b:z.o.visible=false;z.t=9.0
	for z in f:z.o.visible=false;z.t=99.0
	for q in d:q.t=9.0;q.T=1.0
	for z in ac:z.T=0.0
	charge=0.0
func maj(dt:float)->void:
	for z in b:if z.o.visible:
		z.t+=dt;var u:float=minf(1,z.t/z.T);z.o.material_override.set_shader_parameter("u",u);z.o.scale=Vector3.ONE*(z.R*(1-pow(1-u,2.6))+.05);if u>=1:z.o.visible=false
	for z in f:if z.o.visible:
		z.t+=dt;z.o.material_override.set_shader_parameter("u",minf(1,z.t/z.T));if z.t>z.T:z.o.visible=false
	var n:=0
	for q in d:
		if q.t>=q.T:continue
		q.t+=dt
		if q.lev>0:
			q.lev-=dt;q.v.y*=exp(-dt*3.4);if q.lev<=0:q.lev=0.0;_part(q)
		else:q.v.y-=15*dt
		q.p+=q.v*dt;var s:float=q.s
		if q.lev<=0 and q.p.y<q.y+s*.55 and q.v.y<0:
			q.p.y=q.y+s*.55;q.v=Vector3(q.v.x*.55,-q.v.y*.3,q.v.z*.55);q.w*=.45;if absf(q.v.y)<.6:q.v=Vector3.ZERO;q.w=Vector3.ZERO
		var w:float=q.w.length();if w>.05:q.q=Quaternion(q.w/w,w*dt)*q.q
		dg.set_instance_transform(n,Transform3D(Basis(q.q).scaled(Vector3.ONE*minf(1,(q.T-q.t)*1.6)*s),q.p));dg.set_instance_custom_data(n,Color(maxf(0,1-q.t/1.6)*.8,0,0));n+=1
	dg.visible_instance_count=n;dgo.visible=n>0
	var H=J.H;var nc:=0;var F:=[]
	if H.arme_ and not J.dragon.on:
		for q in H.a.d:if q.etat not in["bras","part","boite"]:F.append(q)
	if tord:for q in F:for k in[0,5]:if nc<20:ch.multimesh.set_instance_transform(nc,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*(.42+k*.03)),q.h[k] if k and q.h.size()>k else q.x));ch.multimesh.set_instance_color(nc,Color(1,1,1,1-k/16.0));nc+=1
	ch.multimesh.visible_instance_count=nc;ch.visible=nc>0
	fd+=((1.0 if H.etat=="parade" else 0.0)-fd)*minf(1,dt*12);dome.visible=fd>.03 and tord
	if dome.visible:dome.material_override.set_shader_parameter("f",fd);dome.position=H.pos()+Vector3(sin(H.p.rotation.y)*.55,1.2,cos(H.p.rotation.y)*.55)
	if F.size()>1:
		ta-=dt
		if ta<0:
			ta=randf_range(.02,.07);var c=F.pick_random();var o=null;var bd:=3.0
			for q in F:if q!=c:var l:float=q.x.distance_to(c.x);if l<bd and l>.12:bd=l;o=q
			if o!=null:arc(c.x,o.x,.10,.75)
	if charge>0:
		charge-=dt;if randf()<dt*40:var a:=randf()*TAU;var r:=randf_range(.6,1.5);arc(H.p.os("wrist.L" if randf()<.5 else "wrist.R"),H.pos()+Vector3(cos(a)*r,.05,sin(a)*r),.10,1)
	im.clear_surfaces();var on:=false
	for c in ac:
		if c.t>=c.T:continue
		c.t+=dt;c.r-=dt;if c.r<=0:c.r=.035;c.p=_brise(c.a,c.b)
		if not on:on=true;im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		var L:PackedVector3Array=c.p;var vi:float=maxf(0,1-c.t/c.T)
		for k in SG-1:for e in[[0,1],[0,-1],[1,-1],[0,1],[1,-1],[1,1]]:var i:int=k+e[0];im.surface_set_normal(L[mini(SG-1,i+1)]-L[maxi(0,i-1)]);im.surface_set_uv(Vector2(e[1],vi));im.surface_set_uv2(Vector2(c.k*pow(sin(PI*(i+.6)/(SG+.2)),.4),c.vi));im.surface_add_vertex(L[i])
	if on:im.surface_end()
func _brise(a:Vector3,c:Vector3)->PackedVector3Array:var r:=PackedVector3Array();r.resize(SG);r[0]=a;r[SG-1]=c;_mil(r,0,SG-1,a.distance_to(c)*.42);return r
func _mil(r:PackedVector3Array,i:int,j:int,k:float)->void:
	# les tableaux compacts passent par reference dans la recursion : on ecrit sur place
	var P:=[[i,j,k]]
	while P.size():
		var q:Array=P.pop_back();if q[1]-q[0]<2:continue
		var m:int=(q[0]+q[1])>>1;r[m]=(r[q[0]]+r[q[1]])*.5+Vector3(randf()-.5,randf()-.5,randf()-.5)*q[2];P.append([q[0],m,q[2]*.52]);P.append([m,q[1],q[2]*.52])
