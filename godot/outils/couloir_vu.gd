# Trois vues du passage hall -> couloir, en marchant pour de vrai
extends Node
func _ready()->void:
	var J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1;J.essai=true
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.hud.voile=-1;J.menus.ferme();J.hist.etape=2;J.heure("nuit");J.hist.dedans(1000.0,-3.0);J.libre=true;J.cine=false;J.nc=0;J.noir=0;J.H.armer(true);J.lieux.auberge.portes[1].cib=1;J.cy=PI;RenderingServer.render_loop_enabled=false
	var vus:=0
	for k in 200:
		J.cmd.auto=Vector2(0,1);J.pas_(1/30.0);J.noir=0
		if J.H.pos().z<[-3.6,-6.0,-9.5][vus]:
			RenderingServer.render_loop_enabled=true;for i in 3:await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(OS.get_environment("SORTIE")+"/v%d.png"%vus);RenderingServer.render_loop_enabled=false;print("vue ",vus," heros ",J.H.pos());vus+=1
			if vus==3:break
	get_tree().quit()
