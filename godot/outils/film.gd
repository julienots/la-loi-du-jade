# Film de controle : joue l'histoire a pas fixe, un robot se deplace et se bat, une photo par plan de camera
extends Node
var J:Jeu;var out:=OS.get_environment("SORTIE");var n:=0;var L:=[];var der=null;var dt_:=0.0;var tf:=0.0;var vus:={};var t0:=0.0;var tb:=0.0;var tw:=0.0;var pmax:=int(OS.get_environment("NMAX")) if OS.has_environment("NMAX") else 40;var duree:=float(OS.get_environment("DUREE")) if OS.has_environment("DUREE") else 120.0;var tour:=0;var pd:=Vector3.ZERO;var tblo:=0.0;var tout:=OS.has_environment("TOUT")
func photo(q:String)->void:
	if n>=pmax:return
	J.hud.maj(.016);for i in 2:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out+"/v%d.png"%n);print("v%d %s t=%.1f etape %d%s %s | %s : %s"%[n,str(J.H.pos().snapped(Vector3.ONE*.1)),J.t-t0,J.hist.etape,J.hist.point if J.hist.occ=="" else "/"+J.hist.occ,q,J.hud.qui,J.hud.dit_.left(60)]);n+=1
func _ready()->void:
	J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.hud.opa=0;J.hud.voile=-1;get_viewport().scaling_3d_scale=1.0;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();if OS.has_environment("FRONTS"):for k in OS.get_environment("FRONTS").split(","):J.sauve_.fronts[k]=1
	if OS.has_environment("GRAINE"):seed(int(OS.get_environment("GRAINE")))
	t0=J.t;J.hist.lance(int(OS.get_environment("ETAPE")),OS.get_environment("POINT"));var ms:=Time.get_ticks_msec();var e0:int=J.hist.etape;var e1:int=int(OS.get_environment("FIN")) if OS.has_environment("FIN") else e0
	while J.t-t0<duree and J.hist.etape<=e1:
		for k in 6:
			robot(1/60.0);J.pas_(1/60.0);tf+=1/60.0
			if J.menus.get_child_count()>0 and J.pause_choix:await photo("CHOIX");J.menus.repond.emit(int(OS.get_environment("CHOIX")));await get_tree().process_frame
			if J.plan_!=der:der=J.plan_;tf=0.0;dt_=clampf(der.d*.45,.5,2.0) if der!=null else 1.0;tb=0
			if tf>dt_ and dt_>0:dt_=0;await photo("plan" if der!=null else "jeu")
		if J.plan_==null:
			tw+=.1;if tw>float(OS.get_environment("PASJ") if OS.has_environment("PASJ") else "9"):tw=0;await photo("jeu")
		if tour%8==0:await get_tree().process_frame
		tour+=1
		if Time.get_ticks_msec()-ms>float(OS.get_environment("MUR") if OS.has_environment("MUR") else "80")*1000:print("ARRET mur");break
	print("FINI t=%.1f etape %d %s occ=%s nc=%.1f"%[J.t-t0,J.hist.etape,J.hist.point,J.hist.occ,J.nc]);get_tree().quit()
var tr_:=0.0
func robot(dt:float)->void:
	var H=J.H;var c:=J.cmd;c.auto=Vector2.ZERO;H.pv=H.pvm;tr_-=dt
	if J.qte:
		tb+=dt;if tb>.8:tb=0;c.f["agir"]=true
		return
	if not J.libre or J.cine:return
	var P:Vector3=H.pos()
	if J.act!=null and not J.act.has("vie"):
		tb+=dt;if tb>.6:tb=0;c.f["agir"]=true
		return
	var b=null;var m:=1e9
	for e in J.E:if e.vivant and e.etat not in["rend","fuite"]and(e.gr.alerte or J.hist.occ!=""):var d:float=e.pos().distance_to(P);if d<m:m=d;b=e
	if b==null:
		for q in J.cibles:
			if q.mort:continue
			var o:Vector3=q.o.position;var d:float=Vector2(o.x-P.x,o.z-P.z).length()
			if d<2.6:
				J.cy=atan2(o.x-P.x,o.z-P.z);H.p.rotation.y=J.cy;if tr_<0:tr_=.45;c.f["frappe"]=true
				return
	var but=null;if b!=null and m<60:but=b.pos()
	else:
		for q in J.marques():if q.has("obj")or(J.hist.etape==3 and J.hist.occ==""and not q.has("p")):but=Vector3(q.x,q.y,q.z);break
		if but==null and J.hist.point=="pre":for a in J.A:if a.nom_=="mei":but=a.position
		if but==null and J.hist.etape==4 and J.nom_lieu=="":but=Vector3(78,41,-232)
	if J.regarde_lan!=null:
		var l=J.regarde_lan;but=l.pos();m=but.distance_to(P)
		if l.phase==1 and m<2.4 and tr_<0:tr_=.7;c.f["frappe"]=true
		if l.phase==2 and l.etat=="attaque" and l.alarme>.72 and H.etat=="libre":c.f["parade"]=true;c.k["parade"]=true
		elif l.phase==2:c.k["parade"]=false
		c.k["guide"]=l.phase==3 and l.etat!="glisse";if l.phase==3 and tr_<0 and c.k["guide"]:tr_=3;c.f["guide"]=true
		if l.phase!=3:c.k["guide"]=false
		if l.phase==0:for k in c.k:c.k[k]=false
		if l.phase==3:J.cy=lerp_angle(J.cy,atan2(but.x-P.x,but.z-P.z),.12);J.cp=lerpf(J.cp,.02,.1)
		if m<2.0 or l.phase==3:return
	if but==null:return
	var v:Vector3=but-P;v.y=0;var d:=v.length()
	if d>30 and b==null:var f:=v.normalized();var z:=P+f*(d-14);H.place(J.libre_la(z.x,z.z,J.C.sol(z.x,z.z,but.y+3,1)),atan2(f.x,f.z));return
	if OS.has_environment("DRAGON")and b!=null and m<14 and not J.dragon.on and J.t-t0>4 and not J.has_meta("dr"):J.set_meta("dr",1);H.rage=100;c.f["dragon"]=true;print("DRAGON t=",J.t-t0);J.cy=atan2(but.x-P.x,but.z-P.z);return
	if J.dragon.on:return
	if b!=null and m<2.3:
		if tr_<0:tr_=.28;c.f["frappe"]=true;if not tout:b.touche(60,v.normalized(),1.0,.6,false)
		return
	if P.distance_to(pd)<.02:tblo+=dt
	else:tblo=0
	pd=P;if tblo>1.2:tblo=0;var f:=v.normalized();var z:=P+f*2.5;H.place(J.libre_la(z.x,z.z,J.C.sol(z.x,z.z,P.y+2,1)),atan2(f.x,f.z))
	J.cy=atan2(v.x,v.z);c.auto=Vector2(0,1);c.maj_=d>4
