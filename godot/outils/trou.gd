# Trou noir, avec des hommes qui entrent au bord juste avant la fin, puis un autre pouvoir violet des qu'il rend la main, puis tous les ecarts de temps : personne ne doit etre ejecte
extends Node
func _ready()->void:
	var J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1;J.essai=true
	while not J.pret:await get_tree().process_frame
	RenderingServer.render_loop_enabled=false;seed(5);J.fige=true;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.hist.etape=2;J.sauve_.brac=true;J.sauve_.duo=true;J.H.pvm=1e6
	var H=J.H;var trou:=-1;var v=H.vi
	for i in 6:if v.pv.L[i].n=="sing":trou=i
	var pire:=0.0;var tenus:=0;var n:=0
	for suite in 6:for tard in [2.1,2.6,3.4]:
		if suite==trou:continue
		n+=1;J.hist.dedans(1000.0,-10);J.cine=false;J.libre=true;J.nc=0;H.armer(true);H.va("libre");H.pv=1e6;v.jauge=100
		var g:Dictionary=J.groupe([["sbire",1000,-13.5,0.0]]+range(7).map(func(k):return["sbire",999.0+(k%3),-21.5-k*.8,0.0]),{"alerte":true});for e in g.m:e.pv=1e5
		J.cy=PI;v.pv.choisit(trou);v.pv.lance();var t:=0.0;var fait:=false
		while t<8:
			if t>tard and not fait:v.jauge=100;v.pv.choisit(suite);fait=v.pv.lance()
			# le cas rare, force : un homme arrive au bord juste avant la fin, il est pris la et pas encore aspire
			if v.n=="sing" and v.pv.t>2.0 and v.pv.t<2.07 and g.m.size()>3:var e=g.m[3];if is_instance_valid(e) and e.vivant:e.p.position=Vector3(1000,0,v.pv.C.z-9.2);e.prise=Callable();v.pv.pris.erase(e);e.etat="approche"
			J.pas_(1/30.0);t+=1/30.0
			for e in g.m:
				if is_instance_valid(e):pire=maxf(pire,Vector2(e.pos().x-1000,e.pos().z+14).length())
		tenus+=g.m.filter(func(e):return is_instance_valid(e) and e.etat=="tenu").size()
	print("TROU essais %d  ennemi le plus loin %.1f m  encore tenus %d"%[n,pire,tenus]);get_tree().quit()
