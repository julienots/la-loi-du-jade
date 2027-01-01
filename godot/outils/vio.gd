# Les deux violets essayes par les vrais boutons. CAS=arrive,doigt,trace,boucle,p0..p5,seuls,bras  SORTIE=dossier (images) ou rien (mesure)
extends Node
var J:Jeu;var so:="";var inst:=[];var k:=0;var cas:="";var X0:=Vector3.ZERO
func photo():
	J.hud.queue_redraw();for i in 2:await get_tree().process_frame
	await RenderingServer.frame_post_draw;get_viewport().get_texture().get_image().save_png(so+"/%s_%d.png"%[cas,k]);k+=1
func av(s:float,f:=Callable()):
	for i in int(round(s*60)):
		if f.is_valid():f.call(J.t)
		J.nc=0;J.pas_(1/60.0);tt+=1/60.0
		for a in J.H.vi.d:
			if not a.x.is_finite()or not a.q.is_finite():nan_+=1
		if so=="" and i%10==0:await get_tree().process_frame
		while so!="" and inst.size() and tt>=inst[0]:inst.pop_front();await photo()
var nan_:=0;var tt:=0.0
func neuf(n:=4,x:=60.0,z:=8.0,ry:=0.0,y0:=30.0):
	J.nettoie();J.cine=false;J.libre=true;J.calme=false;J.H.va("libre");J.H.viol=false;J.H.place(Vector3(x,J.C.sol(x,z,y0),z),ry);J.H.en=J.H.enm;J.H.vi.jauge=100;J.cy=ry;J.cp=.10;J.raz=true;J.H.p.joue("repos",0);J.rl=0;J.gel=0;J.cmd.auto=Vector2.ZERO
	var L:=[["sbire",-.8,4.5],["lame",1.0,5.6],["colosse",-1.6,6.6],["sbire",.6,7.6],["tireur",2.0,10.0]].slice(0,n);J.groupe(L.map(func(q):var wx:float=x+q[2]*sin(ry)-q[1]*cos(ry);var wz:float=z+q[2]*cos(ry)+q[1]*sin(ry);return[q[0],wx,wz,ry+PI,J.C.sol(wx,wz,y0)]),{"alerte":true})
	for i in 30:J.nc=0;J.pas_(1/60.0)
	for e in J.E:e.ta=J.t
func tape(b:String,d:=.10):J.cmd._met(b,true);await av(d);J.cmd._met(b,false);await av(.02)
func bilan(ex:=""):
	var H=J.H;var v:=J.E.filter(func(e):return e.vivant).size();var s:=0.0;for e in J.E:s+=maxf(0,e.pv)/e.pvm
	print("%-8s %s etat %s n='%s' bras %s jauge %d  ennemis vivants %d, vie restante %.2f  visible %s nan %d %s"%[cas,"OK  " if H.vi.n=="" and not H.vi.dehors() and nan_==0 and H.p.visible and H.etat in["libre","coup","touche"] else "RATE",H.etat,H.vi.n,H.vi.d.map(func(a):return a.et),H.vi.jauge,v,s,H.p.visible,nan_,ex]);nan_=0
func _ready():
	so=OS.get_environment("SORTIE");J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.hud.voile=-1;J.hud.opa=0;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.H.pvm=1e5;J.H.pv=1e5;J.hist.etape=3;J.aide();J.hud.chap=[];J.objectif();J.sauve_.brac=true;J.sauve_.violet=true;J.hud.tact=true;J.cmd.tactile=true;J.hud.mode="jeu"
	if so=="":RenderingServer.render_loop_enabled=false
	else:get_viewport().msaa_3d=Viewport.MSAA_2X;get_viewport().scaling_3d_scale=1.0
	for i in 20:J.pas_(1/60.0)
	J.hist.gi=null;if so!="":J.cam.far=60
	var fo:=OS.get_environment("LIEU").split_floats(",") if OS.has_environment("LIEU") else PackedFloat64Array([30,4,1.57])
	if OS.get_environment("CAS")=="plafonds":
		for x in range(-260,261,3):
			for z in range(-260,261,3):
				var y:float=J.C.sol(x,z,60);for y1 in [J.C.sol(x,z,y-2.2),J.C.sol(x,z,y-4.0)]:
					var P:=Vector3(x,y1,z);var h:float=J.H.po.plafond(P,9.0)
					if h<7 and h>2.4:
						var libre_:=0;for a in 8:var r:Dictionary=J.C.rayon(P+Vector3(0,1,0),P+Vector3(sin(a*PI/4)*5,1,cos(a*PI/4)*5),.05);if r.is_empty():libre_+=1
						if libre_>=5:print("PLAF %d %d sol %.1f haut %.1f libre %d"%[x,z,y1,h,libre_])
		print("FINI");get_tree().quit();return
	for c in OS.get_environment("CAS").split(","):
		cas=c;k=0;J.H.vi.jauge=100;neuf(5 if c[0]=="p" or c=="seuls" else 4,fo[0],fo[1],fo[2],fo[3] if fo.size()>3 else 30.0);tt=0;inst=Array(OS.get_environment("T").split_floats(",")) if OS.has_environment("T") else [.2,.6,1.0,1.6,2.2,3.0];var ec:=get_viewport().get_visible_rect().size;var H=J.H
		if c=="arrive":
			J.sauve_.erase("brac");H.vi.vu=0;J.nettoie();await av(4.5);bilan("brac %s"%J.sauve_.has("brac"));continue
		if c=="bras":
			J.nettoie();await av(3.2);bilan();continue
		if c=="seuls":
			var p0:float=J.E.reduce(func(a,e):return a+e.pv,0.0);await av(7);var q0:=0;while q0<300 and H.vi.dehors():q0+=1;await av(1/60.0)
			bilan("bouton eteint, viol %s, retour en %.1f s"%[H.viol,q0/60.0]);continue
		await tape("violet");if not H.viol:print("RATE : pas en main")
		match c:
			"doigt":
				J.cmd._met("guide",true);await av(3.0,func(_t):J.cmd.look=Vector2(cos(J.t*2.6)*.012,0));var g:Array=H.vi.d.map(func(a):return a.et);J.cmd._met("guide",false);await av(2.0);bilan("en vol %s, ecart au but %.2f"%[g,H.vi.gx.distance_to(J.cible)])
			"roue":
				J.cmd._met("onde",true);await av(1.2);J.cmd._met("onde",false);await av(5.0);bilan()
			"trace","boucle":
				J.cmd._met("trait",true);await av(.08);J.cmd._met("trait",false)
				var n:=40
				for i in n:
					var u:=i/float(n-1);J.cmd.L.append(Vector2(ec.x*(.25+.5*u),ec.y*(.50+.12*sin(u*9))) if c=="trace" else Vector2(ec.x*(.5+.16*cos(u*TAU)),ec.y*(.50+.16*sin(u*TAU))));await av(1/60.0)
				var g:Array=H.vi.d.map(func(a):return a.et);J.cmd.trait_fin=true;await av(3.5);bilan("trait %s %s"%[g,J.boucle])
			_:
				H.pou().choisit(int(c[1]));J.cmd._met("onde",true);await av(.05);J.cmd._met("onde",false);var nn:=""
				var dd:=7.5 if c=="p3" else(9.5 if c=="p5" else 6.0)
				if c=="p3":await av(1.1);nn=H.vi.n;for q in 4:await tape("frappe");await av(.45)
				else:await av(.3);nn=H.vi.n
				await av(dd-(3.3 if c=="p3" else .5),func(_t):if c in["p1","p5"]:J.cmd.look=Vector2(cos(J.t*1.7)*.006,0));bilan("pouvoir %s"%nn)
	print("FINI");get_tree().quit()
