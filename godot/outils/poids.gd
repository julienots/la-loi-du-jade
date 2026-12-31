# D'ou viennent les triangles : on cache chaque famille tour a tour
extends Node
func _ready():
	var J:Jeu=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	get_viewport().scaling_3d_scale=.3;J.hud.voile=-1;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.fige=true;var R:=RenderingServer
	var f:=func()->Array:
		for k in 2:await get_tree().process_frame
		var a0:=0;var b0:=0
		for k in 2:await R.frame_post_draw;a0=maxi(a0,R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)/1000);b0=maxi(b0,R.get_rendering_info(R.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		return [a0,b0]
	for q in OS.get_environment("SITES").split(";"):
		var a:=q.split_floats(",");J.hist.dehors(a[0],a[1],a[2],"jour");J.cine=false;J.plan_=null
		for k in 40:J.pas_(1/60.0);if k%10==0:await get_tree().process_frame
		var b:Array=await f.call();var L:="%s total %dk %d appels :"%[q,b[0],b[1]]
		for k in J.V.fam:
			for r in J.V.fam[k]:R.instance_set_visible(r,false)
			var c:Array=await f.call();L+=" %s %dk/%d"%[k,b[0]-c[0],b[1]-c[1]]
			for r in J.V.fam[k]:R.instance_set_visible(r,true)
		var G:={"heros":[J.H.p],"anneaux":[J.H.a],"herbe":J.V.tuiles,"loins":J.V.loins,"fleurs":J.V.fleurs,"ombre":[J.V.soleil],"vie":[J.vie]}
		for k in G:
			var vu:=[]
			for n in G[k]:if n is Node3D and n.visible:vu.append(n);n.visible=false
			var c:Array=await f.call();L+=" %s %dk/%d"%[k,b[0]-c[0],b[1]-c[1]]
			for n in vu:n.visible=true
		J.V.miroir.actif=false;J.V.miroir.vu=false;var cm:Array=await f.call();L+=" miroir %dk/%d"%[b[0]-cm[0],b[1]-cm[1]];J.V.miroir.actif=true
		var so:=J.V.get_children().filter(func(q):return q is MeshInstance3D and is_equal_approx(q.lod_bias,1.1))
		for n in so:n.cast_shadow=0
		var cs:Array=await f.call();L+=" sol_ombre %dk"%(b[0]-cs[0])
		for n in so:n.visible=false;n.cast_shadow=1
		cs=await f.call();L+=" sol %dk/%d"%[b[0]-cs[0],b[1]-cs[1]]
		for n in so:n.visible=true
		if OS.has_environment("FIN"):for n in J.H.p.find_children("*","GeometryInstance3D",true,false):
			if not n.visible:continue
			n.visible=false;var c:Array=await f.call();L+=" [%s %dk]"%[n.name,b[0]-c[0]];n.visible=true
		print(L)
	get_tree().quit()
