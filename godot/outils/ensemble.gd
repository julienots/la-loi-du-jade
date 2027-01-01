# Les dix et les quatre violets ensemble, par les vrais boutons. CAS=doigt,trace,boucle,coups,seul,sec,paires ; SORTIE=dossier pour des images
extends Node
var J:Jeu;var so:="";var bad:=0;var nan_:=0;var bondm:=0.0;var x0:=Vector3.INF
func photo(n:String)->void:
	if so=="":return
	J.hud.queue_redraw();RenderingServer.render_loop_enabled=true;for i in 3:await get_tree().process_frame
	await RenderingServer.frame_post_draw;get_viewport().get_texture().get_image().save_png(so+"/%s.png"%n);RenderingServer.render_loop_enabled=false
func av(s:float,f:=Callable())->void:
	for i in maxi(1,int(round(s*60))):
		if f.is_valid():f.call(i)
		J.nc=0;J.pas_(1/60.0)
		for a in J.H.vi.d:if not a.x.is_finite()or not a.q.is_finite():nan_+=1
		for a in J.H.a.d:if not a.x.is_finite():nan_+=1
		for e in J.E:if not e.pos().is_finite():nan_+=1
		if not J.cam.position.is_finite()or not J.H.pos().is_finite():nan_+=1
		if i%(10 if so=="" else 120)==0:await get_tree().process_frame
func tape(b:String)->void:J.cmd._met(b,true);await av(.05);J.cmd._met(b,false);await av(.03)
func neuf()->void:
	var H=J.H;J.nettoie();J.cine=false;J.libre=true;J.calme=false;H.va("libre");H.place(Vector3(60,J.C.sol(60,8,30),8),0);H.en=H.enm;H.vi.jauge=100;J.cy=0;J.cp=.10;J.raz=true;H.p.joue("repos",0);J.rl=0;J.gel=0;J.cmd.auto=Vector2.ZERO;J.cmd.look=Vector2.ZERO
	J.groupe([["sbire",59.0,12.5,PI],["lame",61.4,13.2,PI],["colosse",58.2,14.5,PI],["sbire",60.5,15.5,PI],["tireur",62.5,17,PI]],{"alerte":true});await av(.5);for e in J.E:e.ta=J.t
var pv0_:=-1.0
func pvs()->float:return J.E.reduce(func(s,e):return s+maxf(0,e.pv),0.0)
func or_()->int:return J.H.a.d.filter(func(a):return a.etat!="bras").size()
func vi_()->int:return J.H.vi.d.filter(func(a):return a.et!="bras").size()
func dit(nom:String,ok:bool,s:String)->void:
	# tout doit etre revenu : anneaux sur les bras, heros libre et visible, personne suspendu en l'air
	var H=J.H;if so!="":print(nom,"  ",s);return
	for k in 420:
		if or_()==0 and H.vi.n=="" and H.po.n=="" and H.po.to_.is_empty()and not H.guide:break
		await av(1/60.0)
	await av(1.2)
	for k in 300:
		if H.etat!="exec":break
		await av(1/60.0)
	var te:int=J.E.filter(func(e):return e.etat=="tenu").size();var fin:bool=or_()==0 and H.vi.n=="" and H.po.n=="" and H.etat in["libre","coup","touche"]and H.p.visible and te==0 and nan_==0
	if not(ok and fin):bad+=1
	print("%-22s %s  %s | fin : etat %s, or %d, violet '%s', tenus %d, nan %d%s"%[nom,"ok  " if ok and fin else "RATE",s,H.etat,or_(),H.vi.n,te,nan_,"" if pv0_<0 else ", degats %d"%int(pv0_-pvs())]);nan_=0
func _ready()->void:
	so=OS.get_environment("SORTIE");J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1;J.essai=true
	while not J.pret:await get_tree().process_frame
	seed(7);J.fige=true;J.hud.voile=-1;J.hud.opa=0;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.H.pvm=1e5;J.H.pv=1e5;J.hist.etape=3;J.aide();J.hud.chap=[];J.objectif();J.sauve_.brac=true;J.sauve_.duo=true;J.hud.tact=true;J.cmd.tactile=true;J.hist.gi=null
	RenderingServer.render_loop_enabled=false
	if so!="":J.cam.far=90;get_viewport().scaling_3d_scale=.8
	for i in 20:J.pas_(1/60.0)
	var H=J.H;var ec:=get_viewport().get_visible_rect().size;var cas:=OS.get_environment("CAS").split(",") if OS.has_environment("CAS") else "doigt,trace,boucle,coups,seul,sec,paires".split(",")
	for c in cas:
		await neuf()
		match c:
			"doigt":
				J.cmd._met("guide",true);await av(.9);await photo("doigt0");await av(.6,func(i):J.cmd.look=Vector2(sin(i*.12)*.012,0));var a:int=H.a.d.filter(func(z):return z.etat=="vol").size();var b:int=H.vi.d.filter(func(z):return z.et=="vol").size();await photo("doigt1");J.cmd._met("guide",false);await av(.3);await photo("doigt2");await dit(c,a>=8 and b==4,"en vol au doigt : %d normaux et %d violets"%[a,b])
			"trace","boucle":
				await tape("trait");var a:=0;var b:=0
				for i in 40:
					var u:=i/39.0;J.cmd.L.append(Vector2(ec.x*(.25+.5*u),ec.y*(.46+.10*sin(u*9))) if c=="trace" else Vector2(ec.x*(.5+.16*cos(u*TAU)),ec.y*(.46+.16*sin(u*TAU))));await av(1/60.0);if i==36:await photo(c+"0")
				J.cmd.trait_fin=true;await av(.30);a=or_();b=vi_();await photo(c+"1");await av(.5);await photo(c+"2");await dit(c,a>=8 and b==4,"sur le trait : %d normaux et %d violets"%[a,b])
			"coups":
				var m:=0;var n:=0
				for k in 12:J.cmd.f["frappe"]=true;await av(.38);n=vi_();m+=int(n>0)
				await dit(c,m>=3,"violets en frappe sur %d coups de 12"%m)
			"seul":
				H.vi.pv.choisit(0);var e0:float=H.en;await tape("violet");await av(.2);await dit(c,absf(H.en-e0)<8,"bouton Violet : %s, reserve des dix intacte"%H.vi.n)
			"sec":
				# une reserve vide : l'autre jeu part quand meme
				H.en=3;H.po.choisit(1);H.vi.pv.choisit(0);await tape("onde");var a:String=H.po.n;var b:String=H.vi.n;await dit("sec, normaux vides",a=="" and b=="sing","parti : normaux '%s' violets '%s'"%[a,b])
				await neuf();H.vi.jauge=3;await tape("onde");a=H.po.n;b=H.vi.n;await dit("sec, violets vides",a=="fouet" and b=="","parti : normaux '%s' violets '%s'"%[a,b])
			"roues":
				# de vrais doigts : poser sur le bouton, glisser vers une part, lacher
				J.H.po.choisit(0);J.H.vi.pv.choisit(0);J.hud.queue_redraw()
				for q in [["onde",3],["violet",2],["violet",5],["onde",1]]:
					await neuf();J.hud.maj(.016);var b=J.cmd.boutons.filter(func(z):return z.n==q[0])[0];var cy0:float=J.cy
					var e:=InputEventScreenTouch.new();e.index=0;e.position=b.c;e.pressed=true;J._input(e);await av(.9);var ou:bool=J.roue
					var v:=Vector2.from_angle(-PI/2+q[1]*TAU/6)*18
					for k in 8:var g:=InputEventScreenDrag.new();g.index=0;g.relative=v;g.position=b.c+v*(k+1);J._input(g);await av(1/60.0)
					await photo("roue_%s%d"%[q[0],q[1]]);e=InputEventScreenTouch.new();e.index=0;e.position=b.c+v*8;e.pressed=false;J._input(e);await av(.35);var i_:int=J.H.po.i if q[0]=="onde" else J.H.vi.pv.i
					await dit("roue %s -> %d"%[q[0],q[1]],ou and i_==q[1] and J.cy==cy0,"ouverte %s, choisi %d, partis : normaux %s violets '%s', vue tournee de %.3f"%[ou,i_,H.po.n!="" or or_()>0,H.vi.n,absf(J.cy-cy0)])
			"seuls":
				# chaque pouvoir sans l'autre, pour comparer
				for w in 6:
					await neuf();pv0_=pvs();H.vi.jauge=0;H.vi.tcomb=99;H.po.choisit(w);await tape("onde");await av(1.6);await dit(H.po.q().t+" seul",true,"")
				for w in 6:
					await neuf();pv0_=pvs();H.vi.pv.choisit(w);await tape("violet");await av(1.6);await dit(H.vi.pv.q().t+" seul",true,"")
			"paires":
				for o in (OS.get_environment("OR").split(",") if OS.has_environment("OR") else "0,1,2,3,4,5".split(",")):for w in 6:
					if OS.has_environment("VI") and not str(w) in OS.get_environment("VI").split(","):continue
					await neuf();H.po.choisit(int(o));H.vi.pv.choisit(w);pv0_=pvs();var ou0:float=J.cy;await tape("onde");var a:bool=H.po.n!="" or H.etat=="onde";var b:bool=H.vi.n!="";var ens:=0;var nom:String="%s + %s"%[H.po.q().t,H.vi.pv.q().t]
					for k in 4:
						await av(.40);ens=maxi(ens,int(or_()>=1 and vi_()>=3))
						if so!="" and k in[1,3]:await photo("p%s%d_%d"%[o,w,k])
					await dit(nom,a and b and ens==1,"ensemble %s"%["oui" if ens else "non"])
	print("FINI  rates : ",bad);get_tree().quit()
