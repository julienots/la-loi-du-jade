extends Node
func _ready():
	var J:Jeu=load("res://jeu.tscn").instantiate();add_child(J)
	while not J.pret:await get_tree().process_frame
	J.hud.opa=0;J.hud.voile=-1;var o:=OS.get_environment("SORTIE");var n:=0
	for k in int(OS.get_environment("NK")) if OS.has_environment("NK") else 8:
		if k==1:J.existe=true;J.menus.titre()
		if k==2:J.menus._reglages()
		if k==3:J.sauve_.echos=95;J.sauve_.am.vie=2;J.sauve_.pages=[0,1,4];J.en_jeu=true;J.titre_=false;J.hud.mode="jeu";J.lieu("");J.H.place(Vector3(45,J.C.sol(45,15,99),15),PI);J.libre=true;J.met_pause(true)
		if k==4:J.met_pause(false);J.menus.mort()
		if k==5:J.menus.ferme();J.pause_choix=false;J.H.armer(true);J.H.rage=100;J.H.dragon()
		for i in (int(OS.get_environment("IM")) if OS.has_environment("IM") else 90 if k==0 else 14):await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(o+"/v%d.png"%n);n+=1
	get_tree().quit()
