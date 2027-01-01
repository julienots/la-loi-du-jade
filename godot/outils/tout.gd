# Partie entiere sans image, de la legende aux villageois de la fin ; deux graines, deux fins, coups reels
extends Node
var J:Jeu;var F;var pv:={}
func _ready():
	J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	RenderingServer.render_loop_enabled=false;Engine.max_fps=0;J.vie.process_mode=PROCESS_MODE_INHERIT;J.sauve_={"etape":0,"fronts":{},"pages":[],"echos":0,"am":{"vie":0,"energie":0,"guide":0,"onde":0,"bond":0},"fin":null,"forme":0,"dbt":1};J.fige=true;J.hud.voile=-1;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();seed(int(OS.get_environment("GRAINE")))
	F=load("res://outils/film.gd").new();F.set_script(load("res://outils/film.gd"));F.J=J;F.tout=OS.has_environment("TOUT");F.t0=J.t;var der:="";var tp:=J.t;var ms:=Time.get_ticks_msec();var mx:=0.0;var im:=0;var som:=0.0
	J.hist.lance(int(OS.get_environment("ETAPE")),"")
	while J.t-tp<220 and Time.get_ticks_msec()-ms<float(OS.get_environment("MUR"))*1000:
		var c:="%d%s/%s"%[J.hist.etape,J.hist.point,J.hist.occ]
		if c!=der:print("%7.1f  %s  fronts %d pages %d echos %d"%[J.t-F.t0,c,J.sauve_.fronts.size(),J.sauve_.pages.size(),J.sauve_.echos]);der=c;tp=J.t
		if J.hist.etape==5 and J.t-tp>30:print("HISTOIRE FINIE");break
		if J.combat and J.libre and im%200==0:J.H.en=maxf(J.H.en,60);J.cmd.num=(im/200)%6;pv[J.cmd.num]=pv.get(J.cmd.num,0)+1
		# une fois sur deux il prend les violets en main : doigt, trait ou un des six pouvoirs
		if J.combat and im%500==100 and not J.H.viol:J.cmd._met("violet",true)
		if im%500==110:J.cmd._met("violet",false)
		if J.combat and J.H.viol and im%500 in[130,330]:J.H.vi.jauge=100;J.cmd.num=(im/250)%6;pv["v%d"%J.cmd.num]=pv.get("v%d"%J.cmd.num,0)+1
		if im%500==480 and J.H.viol:J.cmd._met("violet",true)
		if im%500==490:J.cmd._met("violet",false)
		F.robot(1/60.0);var a:=Time.get_ticks_usec();J.pas_(1/60.0);var d:=(Time.get_ticks_usec()-a)/1000.0;mx=maxf(mx,d);som+=d;im+=1
		if J.menus.get_child_count()>0 and J.pause_choix:J.menus.repond.emit(int(OS.get_environment("CHOIX")));await get_tree().process_frame
		if im%8==0:await get_tree().process_frame
	print("ARRET a %.1f s de jeu, %s, pos %s, obj '%s', calcul moyen %.2f pire %.1f ms, ennemis %d"%[J.t-F.t0,der,J.H.pos(),J.hud.obj,som/im,mx,J.E.size()]);print("pouvoirs lances ",pv);F.free();get_tree().quit()
