# Corps d'ennemi : lecteur d'animation du moteur, plus la reaction aux coups et les pieds au sol
class_name CorpsE extends Node3D
static var lib:AnimationLibrary
var sq:Skeleton3D;var ap:AnimationPlayer;var nom:="";var k:=1.0;var vit:=1.0;var ech:=1.0;var mail:={};var res_:=Vector4.ZERO;var lac:=0.0;var acc:=0.0;var I:={};var pente:=Vector3.UP;var pq:=Quaternion.IDENTITY
func _init(nm:String,e:float)->void:
	var info:=Corps.info_de(nm);var H:PackedFloat32Array=PackedFloat32Array(info.H);k=float(info.han)/Base.han;I=Base.ib;if lib==null:lib=load("res://mesh/gestes_ennemis.res")
	sq=Skeleton3D.new();sq.name="Sq";add_child(sq);ech=e;sq.scale=Vector3.ONE*e;sq.position.y=-float(info.bas)*e;var n:=Base.os_.size();var skin:=Skin.new()
	for j in n:sq.add_bone(String(Base.os_[j]).replace(".","_"))
	sq.add_bone("base")
	for j in n:var q:=Base.par[j];var h:=Vector3(H[j*3],H[j*3+1],H[j*3+2]);sq.set_bone_parent(j,n if q<0 else q);sq.set_bone_rest(j,Transform3D(Basis.IDENTITY,Vector3.ZERO if q<0 else h-Vector3(H[q*3],H[q*3+1],H[q*3+2])));skin.add_bind(j,Transform3D(Basis.IDENTITY,-h))
	sq.set_bone_rest(n,Transform3D(Basis.IDENTITY,Vector3(H[0],H[1],H[2])));sq.reset_bone_poses()
	for m in info.mailles:
		var mi:=MeshInstance3D.new();mi.mesh=load("res://mesh/%s_%s.res"%[nm,m[0]]);mi.skin=skin;sq.add_child(mi);mi.skeleton=NodePath("..");mi.material_override=Matieres.de(m[1]);mail[m[0]]=mi;mi.custom_aabb=AABB(Vector3(-1.4,-.5,-1.4),Vector3(2.8,3,2.8));mi.lod_bias=.7;mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var om:=MeshInstance3D.new();om.mesh=load("res://mesh/%s_ombre.res"%nm);om.skin=skin;sq.add_child(om);om.skeleton=NodePath("..");om.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY;om.custom_aabb=AABB(Vector3(-1.4,-.5,-1.4),Vector3(2.8,3,2.8))
	ap=AnimationPlayer.new();add_child(ap);ap.root_node=NodePath("..");ap.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL;ap.add_animation_library("",lib)
func arme(v:bool)->void:
	if mail.has("arme"):mail.arme.visible=v
func joue(n:String,fondu:=.18,force:=false,v:=1.0)->void:
	if n==nom and not force:return
	nom=n;vit=v;ap.speed_scale=v
	if force:ap.stop(true)
	ap.play(n,fondu)
func fini()->bool:return not ap.is_playing()
func choc(x:float,z:float,f:float)->void:res_.z+=x*f;res_.w+=z*f
func tourne(y:float)->void:lac=clampf(lac-angle_difference(rotation.y,y),-3.1,3.1);rotation.y=y
func os(n:String,l:=Vector3.ZERO)->Vector3:return sq.global_transform*(sq.get_bone_global_pose(I[n])*l)
func maj(dt:float,d:float,_C:Collisions)->void:
	# au loin, les corps sont animes moins souvent
	acc+=dt;var pas:=0.0 if d<16 else 1/31.0 if d<35 else 1/16.0
	if acc<pas:return
	dt=acc;acc=0;ap.advance(dt);lac*=exp(-dt*11);var loc:=(global_basis.inverse()*pente).normalized();pq=pq.slerp(Quaternion(Vector3.UP,loc),1-exp(-dt*9));sq.basis=Basis(pq*Quaternion(Vector3.UP,lac)).scaled(Vector3.ONE*ech)
	if res_!=Vector4.ZERO:
		var s:=maxi(1,ceili(dt/.012));var h:=minf(dt,.1)/s
		for q in s:res_.z+=(-170*res_.x-15*res_.z)*h;res_.w+=(-170*res_.y-15*res_.w)*h;res_.x+=res_.z*h;res_.y+=res_.w*h
		var a:=clampf(res_.y,-.7,.7);var b:=clampf(res_.x,-.6,.6)
		for o in[["spine05",.10],["spine03",.22],["spine01",.26],["neck01",.18],["head",.34]]:var j:int=I[o[0]];sq.set_bone_pose_rotation(j,Quaternion(Vector3.BACK,-b*o[1])*Quaternion(Vector3.RIGHT,a*o[1])*sq.get_bone_pose_rotation(j))
		if absf(res_.x)+absf(res_.y)+absf(res_.z)+absf(res_.w)<.004:res_=Vector4.ZERO
