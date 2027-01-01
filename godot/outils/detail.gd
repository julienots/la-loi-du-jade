# Gros plans : mains, bras. VUES="os,dx,dy,dz,fov;..."  POSE=pas (marche) ou repos
extends Node
func _ready():
	var J:Jeu=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.hud.opa=0;J.hud.voile=-1;J.hud.visible=false;for e in J.E:e.gr.vue=0
	J.H.place(Vector3(30,J.C.sol(30,4,30),4),PI/2);J.cy=PI/2;J.raz=true;J.H.va("libre")
	J.sauve_.brac=true;J.hist.etape=3;var n:=int(OS.get_environment("N")) if OS.has_environment("N") else 170
	for i in n:
		if OS.get_environment("POSE")!="repos":J.cmd.auto=Vector2(0,.6)
		J.pas_(1/60.0)
	var k:=0
	for v in OS.get_environment("VUES").split(";"):
		var a:=v.split(",");var p:Vector3=J.H.p.os(a[0]);J.cam.position=p+Vector3(float(a[1]),float(a[2]),float(a[3]));J.cam.fov=float(a[4]);J.cam.far=9;J.cam.near=.03;J.cam.look_at(p)
		for q in 2:await get_tree().process_frame
		await RenderingServer.frame_post_draw;get_viewport().get_texture().get_image().save_png(OS.get_environment("SORTIE")+"/d%d.png"%k);k+=1
	get_tree().quit()
