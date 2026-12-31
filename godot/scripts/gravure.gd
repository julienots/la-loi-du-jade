# Le nom grave dans la stele, lettre apres lettre, puis la fissure
class_name Gravure extends MeshInstance3D
var n:=0;var m:=StandardMaterial3D.new()
func _init()->void:
	var K:Array=Lieu.donnees().grav;var q:=QuadMesh.new();q.size=Vector2(.84,.56);mesh=q;position=Vector3(K[0][0],K[0][1],K[0][2]-.002);rotation.y=K[1];m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;m.roughness=.95;m.render_priority=1;material_override=m;cast_shadow=SHADOW_CASTING_SETTING_OFF;pose(0,0)
func pose(k:int,f:=0.0)->void:n=k;visible=k>0;if k>0:m.albedo_texture=load("res://tex/grav_%s.png"%("g4" if f>.75 else "g35" if f>0 else "g%d"%k))
