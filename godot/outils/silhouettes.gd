# Photographie les six essences sous huit angles -> tex/silhouettes.png
extends Node
const ESP:=["vert","erable","bambou","saule","pin","chene"]
func _ready()->void:
	var dim:Dictionary=Base.lire("res://mesh/arbres.json");var vp:=SubViewport.new();vp.size=Vector2i(1024,1024);vp.transparent_bg=true;vp.own_world_3d=true;vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;vp.msaa_3d=Viewport.MSAA_DISABLED;add_child(vp);var c:=Camera3D.new();c.projection=Camera3D.PROJECTION_ORTHOGONAL;c.far=100;vp.add_child(c)
	var sh:=Shader.new();sh.code="shader_type spatial;render_mode cull_disabled,unshaded;uniform sampler2DArray tc:source_color,repeat_enable,filter_linear_mipmap;uniform sampler2D tf:source_color,filter_linear_mipmap;varying flat float mt;varying vec3 ti;void vertex(){mt=UV2.x;ti=COLOR.rgb*COLOR.rgb;}void fragment(){vec3 c=ti;float ao=COLOR.a;if(mt>30.5){vec4 q=texture(tf,UV);if(q.a<.40)discard;c*=q.rgb;c=max(mix(vec3(dot(c,vec3(.3,.6,.1))),c,.94),0.)*2.;}else if(mt<15.5)c*=texture(tc,vec3(UV*.7,floor(mt+.5))).rgb/.30;ALBEDO=c*(ao*ao*.55+ao*.45);}"
	var m:=ShaderMaterial.new();m.shader=sh;m.set_shader_parameter("tc",load("res://tex/val_c.png"));m.set_shader_parameter("tf",load("res://tex/feuillage.png"));var mi:=MeshInstance3D.new();mi.material_override=m;vp.add_child(mi)
	var T:=[]
	for e in 6:
		var a:Array=dim[ESP[e]][0];var b:Array=dim[ESP[e]][1];var cy:float=(a[1]+b[1])/2;mi.mesh=load("res://mesh/arbre_%s_0.res"%ESP[e]);var R:float=(b[1]-a[1])/2*1.02
		for f in mi.mesh.get_surface_count():
			for v in mi.mesh.surface_get_arrays(f)[0]:R=maxf(R,Vector2(v.x,v.z).length()*1.02)
		T.append([R,cy]);c.size=2*R;print(ESP[e]," R ",R," cy ",cy)
		for i in 8:
			var g:=i*TAU/8;c.look_at_from_position(Vector3(sin(g)*50,cy,cos(g)*50),Vector3(0,cy,0))
			for k in 2:await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_png(OS.get_environment("SORTIE")+"/s_%d_%d.png"%[e,i])
	var j:=FileAccess.open("res://mesh/silh.json",FileAccess.WRITE);j.store_string(JSON.stringify(T));j.close();get_tree().quit()
