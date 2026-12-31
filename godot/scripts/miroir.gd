# Le miroir de l'eau : une seconde vue, prise de dessous la surface, en demi-taille, une image sur deux et seulement si l'eau se voit
class_name Miroir extends Node
const CACHE:=2 # couche de rendu que le miroir ne regarde pas : herbe, fleurs, petites plantes, eau, feuilles
var J;var me:ShaderMaterial;var vp:SubViewport;var c2:Camera3D;var L:PackedVector3Array;var n:=0;var actif:=true;var vu:=false;var env:Environment;var hn:=""
func _init(j,m:ShaderMaterial,cases:PackedVector3Array)->void:
	J=j;me=m;L=cases;process_priority=1000;vp=SubViewport.new();vp.use_hdr_2d=true;vp.render_target_update_mode=SubViewport.UPDATE_DISABLED;vp.msaa_3d=Viewport.MSAA_DISABLED;vp.positional_shadow_atlas_size=0;vp.mesh_lod_threshold=16;vp.size=Vector2i(64,64);add_child(vp)
	c2=Camera3D.new();c2.cull_mask=0xFFFFF&~CACHE;vp.add_child(c2);c2.current=true;me.set_shader_parameter("refl",vp.get_texture())
func heure()->void:
	env=J.V.env.duplicate();env.tonemap_mode=Environment.TONE_MAPPER_LINEAR;env.tonemap_exposure=1;env.glow_enabled=false;env.adjustment_enabled=false;c2.environment=env
func voit(c:Camera3D)->bool:
	var P:=c.global_position
	if P.y<.12 or not J.V.ville:return false
	var F:=c.get_frustum()
	for q in L:
		if absf(q.x-P.x)>170 or absf(q.z-P.z)>170:continue
		var d:=true
		for f in F:
			if f.distance_to(q)>11.5:d=false;break
		if d:return true
	return false
func _process(_d:float)->void:
	var c:=get_viewport().get_camera_3d();n+=1
	if n%8==1 or not vu:vu=actif and c!=null and voit(c)
	me.set_shader_parameter("ref_on",1.0 if vu else 0.0)
	if not vu:vp.render_target_update_mode=SubViewport.UPDATE_DISABLED;return
	if n%2:return
	if hn!=J.V.hn:hn=J.V.hn;heure()
	var v:=get_viewport();var t:=Vector2(v.get_visible_rect().size)*v.scaling_3d_scale*.5;var e:=v.get_visible_rect().size.y
	if v is Window:t=Vector2(v.size)*v.scaling_3d_scale*.5
	var s:=Vector2i(maxi(64,int(t.x/16)*16),maxi(32,int(t.x/16*16*e/v.get_visible_rect().size.x)))
	if vp.size!=s:vp.size=s
	var B:=c.global_basis;var P:=c.global_position;var f:=-B.z;var u:=B.y;var f2:=Vector3(f.x,-f.y,f.z);var u2:=Vector3(-u.x,u.y,-u.z)
	c2.keep_aspect=c.keep_aspect;c2.fov=c.fov;c2.near=.15;c2.far=minf(c.far,460);c2.global_transform=Transform3D(Basis.IDENTITY,Vector3(P.x,-P.y,P.z)).looking_at(Vector3(P.x,-P.y,P.z)+f2,u2)
	me.set_shader_parameter("refm",c2.get_camera_projection()*Projection(c2.global_transform.affine_inverse()));vp.render_target_update_mode=SubViewport.UPDATE_ONCE
