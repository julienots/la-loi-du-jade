# Gros plans des visages : QUI="kai,lan" MINE="0,0,0,0,0;..." (bouche clin triste colere sourire)
extends Node3D
func _ready():
	var J:Jeu=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.hud.voile=-1;J.titre_=false;J.en_jeu=true;J.menus.ferme();J.fige=true;J.hist.lance(5,"");for i in 20:J.pas_(1/60.0)
	J.hud.visible=false;J.V.heure(OS.get_environment("HEURE") if OS.has_environment("HEURE") else "matin");var i:=0;var c:=Camera3D.new();add_child(c);c.fov=22;c.near=.05;c.make_current();J.H.p.visible=false
	for q in OS.get_environment("QUI").split(","):
		var P:=Vector3(-50,0,40+i*3);P.y=J.C.terre(P.x,P.z);var p:=Corps.new(q);add_child(p);p.position=P;p.joue("calme" if Base.clips.has("calme") else "repos",.01);p.rotation.y=.35
		for k in 40:p.maj(1/60.0)
		for m in OS.get_environment("MINE").split(";"):
			var v:=m.split_floats(",")
			for mi in p.vis:for k in 5:mi.set_blend_shape_value(k,v[k])
			var t:=p.os("head")+Vector3(0,.02,0) if p.I.has("head") else P+Vector3(0,1.5,0)
			c.position=t+Vector3(0,.02,1.75);c.look_at(t-Vector3(0,.12,0))
			for k in 3:await get_tree().process_frame
			await RenderingServer.frame_post_draw;get_viewport().get_texture().get_image().save_png(OS.get_environment("SORTIE")+"/v%d.png"%i);i+=1
	get_tree().quit()
