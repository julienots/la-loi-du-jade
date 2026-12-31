extends Node
func _ready():
	var J:Jeu=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.hud.opa=0;J.hud.voile=-1;J.titre_=false;J.en_jeu=true;J.menus.ferme();J.hud.visible=false;get_viewport().scaling_3d_scale=1;var t0:float=J.t;J.hist.lance(int(OS.get_environment("ETAPE")),OS.get_environment("POINT"))
	var o:=OS.get_environment("SORTIE");var n:=0
	for T in OS.get_environment("TEMPS").split_floats(","):
		while J.t-t0<T:J.pas_(1/60.0)
		var L:Array=J.lampes.l.map(func(q):return q.o.light_energy)
		for r in OS.get_environment("REG").split(";"):
			var q:=r.split_floats(",");var e:Environment=J.V.we.environment;e.ambient_light_sky_contribution=q[0];e.ambient_light_energy=q[1];e.ambient_light_color=Color(.30,.46,.85)
			for i in L.size():J.lampes.l[i].o.light_energy=L[i]*q[2]
			for i in 3:await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(o+"/v%d.png"%n);n+=1
	get_tree().quit()
