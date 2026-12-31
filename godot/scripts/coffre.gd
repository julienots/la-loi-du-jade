# La boite ou Duan a enferme ses anneaux : laque noire, bronze, soie rouge, sceau de cire. Couvercle a ressort.
class_name Coffre extends Node3D
var g:={};var ouv:=0.0;var but:=0.0;var vit:=0.0;var loq:=[0.0,0.0];var lb:=[0.0,0.0];var et:=0;var dec:=[];var nids:Array;var c0:Vector3
static var MT:={}
static func mat(n:String)->Material:
	if MT.has(n):return MT[n]
	var m:=StandardMaterial3D.new();var t:=func(x):return load("res://tex/"+x+".png")
	match n:
		"laque":m.albedo_color=Color(2.7,2.2,2.0);m.metallic_specular=.8;m.albedo_texture=t.call("coffre_laC");m.roughness_texture=t.call("coffre_laR");m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN;m.clearcoat_enabled=true;m.clearcoat=.5;m.clearcoat_roughness=.25
		"bronze":m.albedo_texture=t.call("coffre_br");m.roughness=.46;m.metallic=.92
		"soie":m.albedo_texture=t.call("brocart");m.normal_enabled=true;m.normal_texture=t.call("brocart_n");m.albedo_color=Color(.72,.20,.165);m.uv1_scale=Vector3(2.2,1.5,1);m.cull_mode=BaseMaterial3D.CULL_DISABLED;m.roughness=.7
		"or":m.albedo_texture=t.call("dragon");m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR;m.alpha_scissor_threshold=.5;m.roughness=.42;m.metallic=.25;m.albedo_color=Color(1.7,1.5,1.2);m.cull_mode=BaseMaterial3D.CULL_DISABLED
		"trou":m.albedo_color=Color(.02,.016,.012);m.roughness=.9
		"cordon":m.albedo_color=Color(.56,.08,.07);m.roughness=.82
		"cire":m.albedo_color=Color(.49,.06,.05);m.roughness=.38;m.cull_mode=BaseMaterial3D.CULL_DISABLED
	MT[n]=m;return m
func _init(p:Vector3,ry:float)->void:
	position=p;rotation.y=ry;var K:Dictionary=Lieu.donnees().coffre;nids=K.nids;c0=Vector3(K.c[0],K.c[1],K.c[2]);var P:={"corps":Vector3.ZERO,"couv":c0,"loq0":K.loq[0],"loq1":K.loq[1],"cord0":Vector3.ZERO,"cord1":Vector3.ZERO,"sceau0":K.sceau[0],"sceau1":K.sceau[1]}
	for q in K.part:
		if not g.has(q[0]):var n:=Node3D.new();var a=P[q[0]];n.position=a if a is Vector3 else Vector3(a[0],a[1],a[2]);add_child(n);g[q[0]]=n
		var m:=MeshInstance3D.new();m.mesh=load("res://mesh/coffre_%s_%s.res"%q);m.position=-g[q[0]].position;m.material_override=mat(q[1]);m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q[1]=="laque" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;g[q[0]].add_child(m)
func nid(i:int)->Transform3D:return transform*Transform3D(Basis.from_euler(Vector3(.10*sin(i*2.3),i*1.7,.10*cos(i*1.9)),EULER_ORDER_XYZ),Vector3(nids[i][0]*.985,.166,nids[i][1]*.97))
func bord(s:float)->Vector3:return transform*(c0+Vector3(.17*s,.030,.404).rotated(Vector3.RIGHT,-ouv))
func loquet(k:int)->Vector3:return transform*(g["loq%d"%k].position+Vector3(0,-.045,.03))
func leve(k:int)->void:lb[k]=1.0
func brise()->void:
	if et:return
	et=1
	for i in 2:
		var s:=-1.0 if i else 1.0;dec.append({"q":g["sceau%d"%i],"v":Vector3(.55*s,.7,.6),"w":Vector3(5,3*s,7*s),"t":0.0,"c":false,"fin":false});dec.append({"q":g["cord%d"%i],"v":Vector3((1 if i else -1)*.45,.15,.10),"w":Vector3(.2,0,(-1 if i else 1)*.8),"t":0.0,"c":true,"fin":false})
func maj(dt:float)->void:
	var n:=maxi(1,ceili(dt/.02));var h:=dt/n
	for i in n:vit+=((but-ouv)*26-vit*7.5)*h;ouv+=vit*h
	if ouv<0:ouv=0;vit=0
	g.couv.rotation.x=-ouv
	for k in 2:loq[k]+=(lb[k]-loq[k])*(1-exp(-dt*16));g["loq%d"%k].rotation.x=-loq[k]*2.5
	for p in dec:
		if p.fin:continue
		p.t+=dt;p.v.y-=9.8*dt;var q:Node3D=p.q;q.position+=p.v*dt;q.rotation+=p.w*dt
		if p.c:
			q.scale.y=maxf(.12,1-p.t*1.6)
			if p.t>.55:q.scale.y=.12;q.position.y=maxf(q.position.y,-.02);p.fin=true
		elif q.position.y<.008:
			q.position.y=.008;p.v=Vector3(p.v.x*.3,-p.v.y*.25,p.v.z*.3);p.w*=.3
			if p.t>1.2:p.fin=true
