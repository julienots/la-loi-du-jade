# Tournee photo du monde libre : SITES="x,z,lacet[,inclinaison];..."
extends Node
func _ready():
	var J:Jeu=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.hud.voile=-1;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.fige=true;J.hist.lance(5,"");for i in 20:J.pas_(1/60.0)
	if OS.has_environment("HEURE"):J.V.heure(OS.get_environment("HEURE"))
	if OS.has_environment("NUE"):J.hud.visible=false
	var i:=0
	for q in OS.get_environment("SITES").split(";"):
		var a:=q.split_floats(",");J.H.place(Vector3(a[0],J.C.sol(a[0],a[1],J.C.terre(a[0],a[1])+.6),a[1]),a[2]);J.cy=a[2];J.cp=a[3] if a.size()>3 else .06;J.raz=true
		for k in 90:J.pas_(1/60.0);if k%30==0:await get_tree().process_frame
		J.cy=a[2];for k in 3:J.pas_(1/60.0);await get_tree().process_frame
		await RenderingServer.frame_post_draw;get_viewport().get_texture().get_image().save_png(OS.get_environment("SORTIE")+"/v%d.png"%i);i+=1
		var R:=RenderingServer;print("v%d %s : %d appels %dk triangles"%[i-1,q,R.get_rendering_info(R.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)/1000])
	if OS.has_environment("DETAIL"):
		var R:=RenderingServer;var f:=func()->int:return R.get_rendering_info(R.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
		var g:=func()->int:return R.get_rendering_info(R.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		await RenderingServer.frame_post_draw;var b0:int=f.call();var c0:int=g.call();var L:=[]
		for p in [J.V,J]:
			for n in p.get_children():
				if n is Node3D and n.visible:
					n.visible=false;await get_tree().process_frame;await RenderingServer.frame_post_draw;L.append([b0-f.call(),c0-g.call(),n.name,n.get_class(),n.get_script().resource_path if n.get_script() else ""]);n.visible=true;if absi(L[-1][0])>9000:print("D ",L[-1])
	get_tree().quit()
