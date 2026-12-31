# Meme scenario que la version web, memes instants, pour comparer image contre image
extends Node
func dedans(J:Jeu,a:PackedStringArray)->void:
	if a.size()>3 and a[3][0]=="@":J.nettoie();J.heure("nuit");J.lieu(a[3].substr(1));J.H.place(Vector3(float(a[0]),0,float(a[1])),float(a[2]));J.cy=float(a[2]);J.cp=.08;J.raz=true;J.libre=true
	else:J.hist.dehors(float(a[0]),float(a[1]),float(a[2]),a[3] if a.size()>3 else "jour")
func _ready():
	var J:Jeu=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	get_viewport().msaa_3d=Viewport.MSAA_2X;J.hud.voile=-1;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.fige=true;get_viewport().scaling_3d_scale=1.0;var a:=OS.get_environment("POS").split(",");J.H.armer(true);await dedans(J,a);J.nc=0;J.cine=false;J.hud.visible=OS.has_environment("HUD");J.sauve_.violet=not OS.has_environment("AIDE")
	var E:=[];for q in OS.get_environment("SCN").split(";",false):var z:=q.split(":");E.append([float(z[0]),z[1],z[2]=="1"])
	for k in 60:
		J.V.tci=60.0+k*4;J.V.maj(2.0,J.H.pos())
		if J.V.nuh>.99:break
	var t:=0.0;var i:=0;var tz:=0
	for q in OS.get_environment("PHO").split(";"):
		var z:=q.split(":")
		while t<float(z[0]):
			while E.size() and E[0][0]<=t:
				var e:Array=E.pop_front()
				if e[1]=="trace":tz=1
				elif e[1]=="gang":J.groupe([["sbire",51.5,2.6,-1.6],["lame",52.4,4.2,-1.6],["sbire",51.6,5.6,-1.6]],{"vue":0})
				elif e[1]=="neuf":neuf(J,a)
				elif e[1][0]=="P":J.H.po.choisit(int(e[1].substr(1)));J.H.tO=.25
				elif e[1][0]=="S":
					var c:PackedFloat64Array=e[1].substr(1).split_floats(",");J.nettoie();J.H.armer(true);J.H.place(Vector3(c[0],J.C.terre(c[0],c[1]),c[1]),c[2]);J.cy=c[2]+c[3];J.cp=.12;J.raz=true;J.libre=true;J.cmd.auto=Vector2(sin(c[3]),cos(c[3]));var D:=Vector3(sin(c[2]),0,cos(c[2]))*c[4];J.H.vx=D.x;J.H.vz=D.z;J.H.sx=D.x;J.H.sz=D.z;J.H.vit=c[4]
				elif e[1]=="saute":J.H.tS=.6
				elif e[1]=="maj":J.cmd.maj_=true
				elif e[1]=="avance":J.cmd.auto=Vector2(0,1) if e[2] else Vector2.ZERO
				else:J.cmd._met(e[1],e[2])
			if tz>0:
				var ec:=get_viewport().get_visible_rect().size
				if tz==1:J.cmd._met("trait",true)
				elif tz>=20 and tz<=70:var an:=(tz-20)/50.0*6.2832-1.57;J.cmd.L.append(Vector2(ec.x*.5+cos(an)*ec.x*.17,ec.y*.52+sin(an)*ec.y*.2))
				elif tz==71:J.cmd.trait_fin=true
				tz+=1
			J.H.pv=J.H.pvm;J.H.rage=100;J.nc=0;J.pas_(1/60.0);t+=1/60.0
			if randf()<.10:var q0:=Time.get_ticks_msec();await get_tree().process_frame;print("image ",Time.get_ticks_msec()-q0," ms")
		if z.size()>1:
			var g:=z[1]
			if g[0]=="#":
				var v=J.vie;var n:=g.substr(1);var hp:Vector3=J.H.pos();var pr:=func(b0,b1):return Vector2(b0.x-hp.x,b0.z-hp.z).length()<Vector2(b1.x-hp.x,b1.z-hp.z).length()
				var P0=v.po.duplicate();P0.sort_custom(pr);P0=P0[0];var C0=v.ca.duplicate();C0.sort_custom(pr);C0=C0[0]
				var Q:Array=[P0.x,.2,P0.z,1.1] if n=="poule" else [C0.x,.15,C0.z,1.6] if n=="canard" else [v.pa[0].p.x,0,v.pa[0].p.z,.9] if n=="pap" else [v.vo[33].get("p",Vector3.ZERO).x,0,v.vo[33].get("p",Vector3.ZERO).z,1.5] if n=="vol" else [v.pt[0].position.x,1.1,v.pt[0].position.z,2.2]
				var y:float=0.0 if n=="canard" else v.pa[0].p.y if n=="pap" else v.vo[33].get("p",Vector3.ZERO).y if n=="vol" else J.C.sol(Q[0],Q[2],99)
				J.cam.position=Vector3(Q[0]+Q[3]*.75,y+Q[1]+.35*Q[3],Q[2]+Q[3]*.75);J.cam.look_at(Vector3(Q[0],y+Q[1],Q[2]));J.cam.fov=45
			else:
				var w:Vector3=J.H.p.os("wrist."+g[0]);var Y:float=J.H.p.rotation.y;var s:=1.0 if g[0]=="L" else -1.0;var d:=float(g.substr(1)) if g.length()>1 else .55
				J.cam.position=Vector3(w.x+cos(Y)*s*d+sin(Y)*d*.6,w.y+.12,w.z-sin(Y)*s*d+cos(Y)*d*.6);J.cam.look_at(w+Vector3(0,.05,0));J.cam.fov=40
		if OS.has_environment("LUNE"):J.V.soleil.light_energy*=float(OS.get_environment("LUNE"));print("soleil ",J.V.soleil.visible," ",J.V.soleil.light_color," ",J.V.soleil.global_basis.z," ",J.V.soleil.shadow_enabled," ombre ",J.V.ombre," h ",J.V.hn)
		if OS.has_environment("NOIR"):J.V.soleil.visible=false
		if OS.has_environment("SANSCLE"):J.cle.visible=false
		if OS.has_environment("NU"):J.V.env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;J.V.env.ambient_light_color=Color.BLACK;J.V.env.fog_enabled=false
		print("nuage ",J.V.nuh," soleil ",J.V.soleil.light_energy)
		if OS.has_environment("DUMP"):
			print(t," cible ",J.cible," lent ",J.H.a.lent," tG ",J.H.tG)
			for u in J.H.a.d:print(u.i," ",u.etat," ",u.x.snappedf(.1)," ",snappedf(u.v.length(),.1)," ",snappedf(u.f,.01)," ",snappedf(u.x.distance_to(u.h[10]),.1))
		for k in 2:await get_tree().process_frame
		await RenderingServer.frame_post_draw;get_viewport().get_texture().get_image().save_png(OS.get_environment("SORTIE")+"/v%d.png"%i);i+=1
	get_tree().quit()
func neuf(J:Jeu,a:PackedStringArray)->void:
	J.nettoie();J.rl=1.0;J.H.en=J.H.enm;J.H.vi.jauge=100;J.H.place(Vector3(float(a[0]),J.H.pos().y,float(a[1])),float(a[2]));J.cy=float(a[2]);J.cp=.10;J.raz=true;J.cine=false;J.libre=true;var X:Vector3=J.H.pos();var f:=Vector3(sin(J.cy),0,cos(J.cy));var g:=Vector3(-f.z,0,f.x);var G:=[]
	for w in [[4.5,-.8,"sbire"],[5.6,1.0,"lame"],[6.4,-1.6,"sbire"],[7.4,.4,"sbire"]]:var o:Vector3=X+f*w[0]+g*w[1];G.append([w[2],o.x,o.z,J.cy+PI])
	J.groupe(G,{"vue":0})
