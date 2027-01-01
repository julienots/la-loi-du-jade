# Les ennemis disparaissent au milieu de chaque geste, comme quand une scene coupe le combat
extends Node
func _ready():
	var J:Jeu=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	RenderingServer.render_loop_enabled=false;J.fige=true;J.hud.voile=-1;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.H.pv=1e6;J.H.pvm=1e6;var n:=0;J.hist.lance(3,"");for i in 90:J.pas_(1/60.0)
	for g in ["frappe","lourd","exec","guide","trait","parade","dragon","v0","v1","v2","v3","v4","v5","vguide","vtrait","p0","p1","p2","p3","p4","p5"]:
		for quand in [2,6,10,15,22,30,45,70,110]:
			J.nettoie();J.cine=false;J.libre=true;J.calme=false;J.H.va("libre");J.H.place(Vector3(60,J.C.sol(60,8,30),8),0.0);J.H.en=J.H.enm;J.H.rage=100;J.H.vi.jauge=100;J.H.vi.vu=1.0;J.hist.gi=null;J.sauve_.brac=true;J.H.viol=g[0]=="v"
			var G:Dictionary=J.groupe([["sbire",60,9.3,PI],["lame",61,9.8,PI],["colosse",59,10.2,PI],["tireur",60,15,PI]].map(func(z):return[z[0],z[1],z[2],z[3],J.C.sol(z[1],z[2],30)]),{"alerte":true});for i in 8:J.pas_(1/60.0)
			var b:String={"frappe":"frappe","lourd":"","exec":"","vguide":"guide","vtrait":"trait"}.get(g,g)
			if g=="lourd":J.H.lourd()
			elif g=="exec":J.H.execute(G.m[0])
			elif g[0]in["p","v"] and g.length()==2:J.cmd.num=int(g[1]);J.pas_(1/60.0);J.cmd._met("onde",true)
			else:J.cmd._met(b,true)
			for i in quand:
				if i==4 and g!="guide" and g!="vguide" and g!="parade":for q in["frappe","violet","onde","dragon","trait"]:J.cmd._met(q,false)
				J.pas_(1/60.0)
			for e in J.E:e.retire()
			J.E.clear()
			await get_tree().process_frame;await get_tree().process_frame
			for i in 100:
				if i==40:for q in["frappe","violet","onde","dragon","trait","guide","parade"]:J.cmd._met(q,false)
				J.pas_(1/60.0)
				if i%25==0:await get_tree().process_frame
			n+=1
		print("  ",g," tient, etat ",J.H.etat)
	print("DISPARITIONS OK ",n);get_tree().quit()
