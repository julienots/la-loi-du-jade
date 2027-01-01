extends Node
func _ready():
	var J:Jeu=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.hud.opa=0;J.hud.voile=-1;J.hud.tact=true;var o:=OS.get_environment("SORTIE");J.existe=true;J.titre()
	var ph:=func(n:String):
		for i in 2:await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(o+"/"+n+".png")
	for i in 90:J.pas_(1/60.0)
	await ph.call("titre")
	for x in J.menus.find_children("*","Button",true,false):if x.text.begins_with("Partir"):x.pressed.emit();break
	J.hud.tact=true
	for i in 230:
		J.pas_(1/60.0)
		if i%20==0:await get_tree().process_frame
	await ph.call("depart");J.cmd._met("violet",true)
	for i in 6:J.pas_(1/60.0)
	J.cmd._met("violet",false);J.cmd.num=0
	for i in 85:J.pas_(1/60.0)
	await ph.call("sing");get_tree().quit()
