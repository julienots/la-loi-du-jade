# Banc d'essai : lance le jeu, place, attend, photographie. Arguments : liste "x,z,lacet,hauteur_cam;..." 
extends Node
var J:Jeu;var out:=OS.get_environment("SORTIE");var N:=0
func photo(n:String)->void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out+"/"+n+".png")
func _ready()->void:
	var t0:=Time.get_ticks_msec();J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	print("pret ",Time.get_ticks_msec()-t0," ms");J.fige=true;J.hud.opa=0
	get_viewport().scaling_3d_scale=float(OS.get_environment("ECH")) if OS.has_environment("ECH") else 1.0
	for e in J.E:e.gr.vue=0
	var L:=OS.get_environment("VUES").split(";",false)
	for v in L:
		var q:=v.split_floats(",");J.H.place(Vector3(q[0],J.C.sol(q[0],q[1],J.C.terre(q[0],q[1])+.5),q[1]),q[2] if q.size()<5 else q[4]);J.cy=q[2];J.cp=q[3];J.raz=true
		for i in 40:J.pas_(1/60.0)
		for i in 3:await get_tree().process_frame
		await photo("v%d"%N);var R:=RenderingServer;print("v%d prim %d appels %d objets %d"%[N,R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),R.get_rendering_info(R.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),R.get_rendering_info(R.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)]);N+=1
		if OS.has_environment("COMPTE"):
			var base_:=R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME);var ba:=R.get_rendering_info(R.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME);var F:={}
			for f in J.V.fam:F[f]=J.V.fam[f].map(func(r):return[0,r])
			F.herbe=J.V.tuiles.filter(func(m):return m.visible).map(func(m):return[1,m]);F.sol=J.V.get_children().filter(func(m):return m is MeshInstance3D and m.mesh!=null and m.mesh.resource_path.contains("sol_")).map(func(m):return[1,m]);F.silh=J.V.get_children().filter(func(m):return m is MultiMeshInstance3D).map(func(m):return[1,m]);F.duan=[[1,J.H.p]];F.anneaux=[[1,J.H.a]];F.ennemis=J.E.map(func(e):return[1,e.p]);F.ombres=[[2,J.V.soleil]]
			for f in F:
				for o in F[f]:
					if o[0]==0:R.instance_set_visible(o[1],false)
					elif o[0]==1:o[1].visible=false
					else:o[1].shadow_enabled=false
				for i in 3:await get_tree().process_frame
				print("   %-9s %7d tri %4d appels"%[f,base_-R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),ba-R.get_rendering_info(R.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
				for o in F[f]:
					if o[0]==0:R.instance_set_visible(o[1],true)
					elif o[0]==1:o[1].visible=true
					else:o[1].shadow_enabled=true
	get_tree().quit()
