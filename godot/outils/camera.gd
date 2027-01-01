# Ce que fait la camera sans qu'on la touche : place de Duan a l'ecran, tours spontanes, a-coups
extends Node
var J:Jeu;var R:={};var so:="";var nb:=0
func photo(n:String)->void:
	if so=="":return
	J.hud.queue_redraw();RenderingServer.render_loop_enabled=true;for i in 3:await get_tree().process_frame
	await RenderingServer.frame_post_draw;get_viewport().get_texture().get_image().save_png(so+"/%s.png"%n);RenderingServer.render_loop_enabled=false
func mesure(nom:String,s:float,f:=Callable(),ph:=-1.0)->void:
	var X:=[];var tour:=0.0;var pit:=0.0;var saut:=0.0;var zoom:=0.0;var cy0:float=J.cy;var cp0:float=J.cp;var d0:=-1.0;var ec:=get_viewport().get_visible_rect().size;var x0:=-1.0
	for i in int(s*60):
		if f.is_valid():f.call(i)
		J.nc=0;J.pas_(1/60.0);tour+=absf(angle_difference(cy0,J.cy));pit+=absf(J.cp-cp0);cy0=J.cy;cp0=J.cp
		var P:Vector3=J.H.pos()+Vector3(0,1.2,0)
		if not J.cam.is_position_behind(P):
			var x:float=J.cam.unproject_position(P).x/ec.x-.5;var d:float=J.cam.position.distance_to(P);X.append(absf(x))
			if x0>-1:saut=maxf(saut,absf(x-x0))
			if d0>0:zoom=maxf(zoom,absf(d-d0))
			x0=x;d0=d
		if ph>=0 and i==int(ph*60):await photo(nom)
		if i%10==0:await get_tree().process_frame
	X.sort();print("%-12s ecart au centre : median %4.1f %%, pire %4.1f %% | tour tout seul %6.1f deg | bascule %5.1f deg | plus gros saut lateral %.2f %% , en profondeur %.2f m"%[nom,X[X.size()/2]*100,X[-1]*100,rad_to_deg(tour),rad_to_deg(pit),saut*100,zoom])
func met(x:float,z:float,r:float)->void:
	J.nettoie();J.cine=false;J.libre=true;J.calme=false;J.H.va("libre");J.H.place(Vector3(x,J.C.sol(x,z,J.C.terre(x,z)+.5),z),r);J.cy=r;J.cp=.10;J.raz=true;J.H.en=J.H.enm;J.H.vi.jauge=100;J.cmd.auto=Vector2.ZERO;J.cmd.maj_=false;for i in 40:J.nc=0;J.pas_(1/60.0)
func va(x:float,y:float,s:=false)->void:J.cmd.auto=Vector2(x,y);J.cmd.maj_=s
func _ready()->void:
	so=OS.get_environment("SORTIE");J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1;J.essai=true
	while not J.pret:await get_tree().process_frame
	seed(4);J.fige=true;J.hud.voile=-1;J.hud.opa=0;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.H.pvm=1e5;J.H.pv=1e5;J.hist.etape=3;J.aide();J.hud.chap=[];J.objectif();J.sauve_.brac=true;J.hud.tact=true;J.cmd.tactile=true;J.hist.gi=null
	RenderingServer.render_loop_enabled=false
	if so!="":J.cam.far=90;get_viewport().scaling_3d_scale=.8
	var cas:=OS.get_environment("CAS").split(",") if OS.has_environment("CAS") else "base,rues,combat,pouvoirs".split(",")
	if "base" in cas:
		met(30,4,PI/2);await mesure("repos",3,Callable(),2.0)
		met(30,4,PI/2);va(0,.9);await mesure("trot",4,Callable(),3.0)
		met(30,4,PI/2);va(.9,0);await mesure("cote",4,Callable(),2.0)
		met(30,4,PI/2);va(.7,.7,true);await mesure("course",5,Callable(),2.5)
	# dans les rues et entre les arbres, en zigzag
	if "rues" in cas:for q in [[60,5],[-35,3],[45,15],[-118,-10]]:
		met(q[0],q[1],0);await mesure("zig %d"%q[0],8,func(i):J.cmd.auto=Vector2(sin(i*.021),cos(i*.013)),4.0)
	if "combat" in cas:met(60,8,0);J.groupe([["sbire",58,12,PI],["lame",62,13,PI],["colosse",55,10,PI],["sbire",65,7,PI]],{"alerte":true});await mesure("combat",7,func(i):
		if i%40==0:J.cmd.f["frappe"]=true
		J.cmd.auto=Vector2(sin(i*.03),0)*.6,3.0)
	if "pouvoirs" in cas:for k in 6:
		met(60,8,0);J.groupe([["sbire",58,13,PI],["colosse",62,14,PI]],{"alerte":true});J.H.po.choisit(k);J.H.vi.pv.choisit(k);await mesure("paire %d"%k,4.5,func(i):
			if i==20:J.cmd._met("onde",true)
			if i==24:J.cmd._met("onde",false),1.3)
	if "angles" in cas:
		# dos au mur, dans les coins et sous les toits : elle doit glisser, pas sauter
		for q in [[-35,3],[-118,-10],[78,-196],[45,15],[20,-2],[60,5]]:
			for k in 2:met(q[0],q[1],k*2.1);await mesure("mur %d/%d"%[q[0],k],5,func(i):J.cmd.auto=Vector2(sin(i*.05),cos(i*.031));J.cmd.look=Vector2(.012,0) if i%120<60 else Vector2.ZERO)
	print("FINI");get_tree().quit()
