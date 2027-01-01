# Le couloir de l'auberge : combats repetes, tous les pouvoirs, plusieurs fluidites. Un ennemi hors des murs ou un heros bloque = porte fermee pour toujours
extends Node
var J:Jeu;var X:=1000.0
func dehors_(P:Vector3)->bool:return absf(P.x-X)>2.75 or P.z>-5.9 or P.z<-30.1 or P.y<-.5 or P.y>3.6
func _ready()->void:
	J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1;J.essai=true
	while not J.pret:await get_tree().process_frame
	RenderingServer.render_loop_enabled=false;var im:=float(OS.get_environment("IMG")) if OS.has_environment("IMG") else 30.0;seed(int(OS.get_environment("GRAINE")));J.fige=true;J.hud.voile=-1;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.hist.etape=2;J.H.pvm=1e6;J.sauve_.brac=true;J.sauve_.duo=true;J.cmd.tactile=true;J.hist.gi=null
	var H=J.H;var fuites:={};var hf:=0;var blo:=0;var sauts:=0;var N:=int(OS.get_environment("N")) if OS.has_environment("N") else 18
	for tour in N:
		J.hist.dedans(X,-8);J.cine=false;J.libre=true;J.calme=false;J.nc=0;H.armer(true);H.va("libre");H.pv=1e6
		var g:Dictionary=J.groupe([["sbire",X-.8,-13,0.0],["tireur",X+1.1,-18,0.0],["sbire",X-.9,-20.5,0.0],["lame",X+.6,-22,0.0],["tireur",X-.8,-26.5,0.0]],{"alerte":true});var vu:={};var o:=tour%6;var w:=(tour/2+randi())%6;var t:=0.0;var hd:=false
		while t<45 and J.reste(g)>0:
			var P:Vector3=H.pos();var b=null;var m:=1e9
			for e in g.m:if is_instance_valid(e) and e.vivant and e.etat not in["rend","fuite"]:var d:float=e.pos().distance_to(P);if d<m:m=d;b=e
			if b!=null:var v:Vector3=b.pos()-P;J.cy=atan2(v.x,v.z);J.cp=.1;J.cmd.auto=Vector2(0,1) if m>1.9 else Vector2.ZERO
			if randf()<.10:J.cmd.f["frappe"]=true
			if fmod(t,3.2)<1/im:H.en=100;H.vi.jauge=100;H.vi.pv.choisit(w);w=(w+1)%6;J.cmd.num=o;o=(o+1)%6
			if randf()<.01:J.cmd.f["esquive"]=true
			var av:={};for e in J.E:av[e.id]=e.pos()
			J.pas_(1/im);t+=1/im
			for e in J.E:if av.has(e.id)and e.vivant and e.pos().distance_to(av[e.id])>40/im+.4:sauts+=1;print("  SAUT ",e.type," ",e.etat," ",(av[e.id]-Vector3(X,0,0)).snappedf(.1)," -> ",(e.pos()-Vector3(X,0,0)).snappedf(.1)," ",H.po.n," ",H.vi.n)
			if dehors_(H.pos()) and not hd:hd=true;hf+=1;print("  heros dehors ",(H.pos()-Vector3(X,0,0)).snappedf(.1)," ",H.etat," ",H.po.n," ",H.vi.n)
			for e in g.m:if is_instance_valid(e) and e.vivant and not vu.has(e.id) and dehors_(e.pos()):vu[e.id]=true;var k:="%s/%s/%s"%[e.etat,H.po.n,H.vi.n];fuites[k]=fuites.get(k,0)+1;print("  ennemi dehors ",(e.pos()-Vector3(X,0,0)).snappedf(.1)," ",k)
			if int(t*im)%20==0:await get_tree().process_frame
		if J.reste(g)>0:blo+=1;print("  PORTE FERMEE tour ",tour," : ",g.m.filter(func(e):return is_instance_valid(e) and e.vivant).map(func(e):return[e.type,e.etat,(e.pos()-Vector3(X,0,0)).snappedf(.1)])," heros ",(H.pos()-Vector3(X,0,0)).snappedf(.1)," ",H.etat)
	print("IMG %d  combats %d  ennemis sortis %s  heros sorti %d  portes jamais ouvertes %d  sauts %d"%[im,N,fuites,hf,blo,sauts]);get_tree().quit()
