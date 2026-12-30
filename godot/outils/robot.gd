# Robot : joue des scenarios a pas fixe, mesure les pieds, photographie des instants choisis
extends Node
var J:Jeu;var out:=OS.get_environment("SORTIE");var n:=0;var gl:=[];var P_:={};var gmax:=0.0
func photo()->void:
	for i in 2:await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out+"/v%d.png"%n);print("  photo v%d t=%.2f etat=%s geste=%s pos=%s vit=%.2f"%[n,J.t,J.H.etat,J.H.p.piste.c.nom,J.H.pos(),J.H.vit]);n+=1
func pas(d:float,f:=Callable())->void:
	var k:=int(d*60)
	for i in k:
		if f.is_valid():f.call(i)
		J.pas_(1/60.0);mesure()
func mesure()->void:
	# glissement : vitesse horizontale du bout de pied quand il est au sol
	for s in["L","R"]:
		var b:Vector3=J.H.p.os("foot."+s);var l:=b.y-J.C.sol(J.H.pos().x,J.H.pos().z,J.H.pos().y+.3);var x=P_.get(s)
		if x!=null and J.H.etat=="libre" and l<.105 and x.y-J.H.pos().y<.105+0*l:
			var v:float=Vector2(b.x-x.x,b.z-x.z).length()*60;gl.append(v)
		P_[s]=b
func bilan(t:String)->void:
	gl.sort();if gl.size():print("%-10s pieds : median %.3f m/s, p90 %.3f (%d mesures)"%[t,gl[gl.size()/2],gl[int(gl.size()*.9)],gl.size()])
	gl.clear()
func _ready()->void:
	J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.hud.opa=0;get_viewport().scaling_3d_scale=1.0;await call(OS.get_environment("SCENE"));print("FINI");get_tree().quit()
func va(x:float,y:float,s:=false)->void:J.cmd.auto=Vector2(x,y);J.cmd.maj_=s
func tape(b:String)->void:J.cmd.f[b]=true
func met(x:float,z:float,r:float)->void:J.H.place(Vector3(x,J.C.sol(x,z,J.C.terre(x,z)+.5),z),r);J.cy=r;J.raz=true
func paix()->void:
	for e in J.E:e.gr.vue=0
func marche()->void:
	paix();met(30,4,PI/2);pas(1);await photo();va(0,.45);pas(1.2);await photo();pas(.3);await photo();pas(2);bilan("marche");va(0,.8);pas(1.0);await photo();pas(1.5);bilan("trot");va(0,1,true);pas(.8);await photo();pas(.12);await photo();pas(.8);bilan("sprint");va(0,0);pas(.25);await photo();pas(1.5);bilan("arret");await photo()
func virages()->void:
	paix();met(40,3,PI/2);va(0,.8);pas(1.2);va(0,-.8);pas(.2);await photo();pas(.25);await photo();pas(1);va(1,.0);pas(.4);await photo();pas(1);va(0,0);tape("saut");pas(.35);await photo();pas(.4);va(0,.9,true);pas(1);tape("saut");pas(.45);await photo();tape("saut");pas(.35);await photo();pas(1.6);va(0,1);tape("esquive");pas(.25);await photo();pas(.8);await photo()
func combat()->void:
	met(50,1,PI);J.E[0].gr.alerte=true;pas(1.6);await photo();var np:=0
	for i in 22:
		tape("frappe");pas(.12)
		if i in[1,5,9,14] :await photo()
		pas(.28);np+=1
	print("ennemis vivants ",J.E.filter(func(e):return e.vivant and e.gr==J.groupes[0]).size()," pv ",J.H.pv);await photo();J.H.en=100;tape("onde");pas(.55);await photo();pas(.15);await photo()
func anneaux()->void:
	met(9,-1.5,PI);J.H.pv=1e5;J.H.pvm=1e5;J.E[3].gr.alerte=true;J.cp=.05;pas(.5);tape("guide");J.cmd.k["guide"]=true;pas(.22);await photo();pas(.35);await photo();pas(1.0,func(i):J.cmd.look=Vector2(sin(i*.12)*.02,0));await photo();J.cmd.k["guide"]=false;pas(.3);await photo();pas(1.2);await photo();print("ann ",J.H.a.d.map(func(a):return a.etat))
	J.H.en=100;tape("trait");pas(.1);await photo();var ec:=get_viewport().get_visible_rect().size
	for i in 40:J.cmd.L.append(ec*Vector2(.35+.3*i/40.0,.45+.13*sin(i*.2)));pas(.018)
	await photo();J.cmd.trait_fin=true;pas(.4);await photo();pas(.5);await photo();pas(2.0);await photo();print("ann ",J.H.a.d.map(func(a):return a.etat))
func foule()->void:
	met(78,-196,PI);J.E[-1].gr.alerte=true;J.H.pv=1e5;pas(2.5);await photo()
	for i in 16:
		tape("frappe");J.cmd.k["frappe"]=i%4==3;pas(.45);J.cmd.k["frappe"]=false
		if i%4==3:await photo()
	J.cmd.k["parade"]=true;pas(.8);await photo();J.cmd.k["parade"]=false;pas(.3)
	tape("saut");pas(.4);tape("saut");pas(.35);tape("frappe");pas(.3);await photo();pas(.5);await photo();print("vivants ",J.E.filter(func(e):return e.vivant).size())
func portrait()->void:
	paix();var P:=[[50,8,0.0],[50,8,PI*.75],[50,8,PI*.5]]
	for q in P:
		met(q[0],q[1],-PI/3);pas(.8);J.cam.position=J.H.pos()+Vector3(sin(q[2]-PI/3)*1.25,1.62,cos(q[2]-PI/3)*1.25);J.cam.fov=40;J.cam.look_at(J.H.pos()+Vector3(0,1.42,0));await photo()
	J.E[0].p.position=Vector3(50,J.C.sol(50,8,9,.5),8);J.H.p.position.x+=9;J.E[0].p.rotation.y=-PI/3;J.E[8].p.position=J.E[0].p.position+Vector3(1,0,.8);J.E[8].p.rotation.y=-PI/3;J.E[3].p.position=J.E[0].p.position+Vector3(-.6,0,-1.0);J.E[3].p.rotation.y=-PI/3
	var o:Vector3=J.E[0].p.position;J.cam.position=o+Vector3(-2.6,1.5,1.6);J.cam.look_at(o+Vector3(0,1.0,0));await photo()
func cout()->void:
	met(78,-196,PI);J.H.pv=1e6;J.H.pvm=1e6;for e in J.E:e.pv=1e6;e.gr.alerte=true;e.p.position=Vector3(78+randf()*9-4,41,-203+randf()*4)
	var T:={"heros":0.0,"ennemis":0.0,"camera":0.0,"vallee+herbe":0.0,"total":0.0,"pire":0.0};var N:=600;va(0,.8)
	for i in N:
		J.cmd.auto=Vector2(sin(i*.02),cos(i*.013));if i%70==0:tape("frappe")
		var dt:=1/60.0;var a:=Time.get_ticks_usec();var l:=J.cmd.lit(dt);J.t+=dt;J.H.maj(dt);var b:=Time.get_ticks_usec()
		for e in J.E:e.maj(dt)
		var c:=Time.get_ticks_usec();J.vise(dt);J.camera(dt,l);J.fx.maj(dt);var d:=Time.get_ticks_usec();J.V.maj(dt,J.H.pos());J._herbe(dt);J.cmd.fin();var e_:=Time.get_ticks_usec();T.heros+=b-a;T.ennemis+=c-b;T.camera+=d-c;T["vallee+herbe"]+=e_-d;T.total+=e_-a;T.pire=maxf(T.pire,e_-a)
	for k in T:print("  %-14s %.3f ms"%[k,T[k]/1000/(1 if k=="pire" else N)])
	print("  ennemis : ",J.E.size())
func ecran()->void:
	J.cmd.tactile=true;J.fige=true;pas(.6);await photo();met(50,6,PI);J.E[0].gr.alerte=true;pas(1.2);await photo();J.H.en=80;J.cmd.k["guide"]=true;tape("guide");pas(.7);await photo();J.cmd.k["guide"]=false;pas(1.5);tape("trait");pas(.05);var ec:=get_viewport().get_visible_rect().size
	for i in 40:J.cmd.L.append(ec*Vector2(.35+.3*i/40.0,.42+.13*sin(i*.2)));pas(.018)
	await photo()
func hasard()->void:
	seed(int(OS.get_environment("GRAINE")));var L:=[[45,15],[-35,3],[-118,-10],[78,-214],[60,5],[-42,160]];J.H.pvm=300;var st:={};var bas:=0;var nan_:=0;var saut:=0;var morts:=0
	for tour in 6:
		met(L[tour][0],L[tour][1],randf()*6);J.H.pv=300;J.H.etat="libre"
		for i in 3000:
			if i%45==0:J.cmd.auto=Vector2.ZERO if randf()<.2 else Vector2.from_angle(randf()*TAU)*randf_range(.4,1);J.cmd.maj_=randf()<.5
			if randf()<.05:tape(["frappe","frappe","frappe","saut","esquive","onde","trait"].pick_random())
			if randf()<.01:J.cmd.k[["frappe","parade","guide","saut"].pick_random()]=true;tape("guide")
			if randf()<.03:J.cmd.k={}
			if J.trait_ in["pret","dessin"]:
				J.cmd.L.append(get_viewport().get_visible_rect().size*Vector2(.3+.4*randf(),.3+.4*randf()))
				if randf()<.1:J.cmd.trait_fin=true
			if J.H.en<20 and randf()<.02:J.H.en=100
			var a:=J.H.pos();var et:String=J.H.etat;J.pas_(1/60.0);var b:=J.H.pos();st[J.H.etat]=st.get(J.H.etat,0)+1
			if not b.is_finite()or not J.cam.position.is_finite():nan_+=1
			if a.distance_to(b)>1.2 and et!="mort":saut+=1;print("  bond ",et," ",a," ",b)
			if b.y<J.C.terre(b.x,b.z)-1:bas+=1
	print("GRAINE ",OS.get_environment("GRAINE")," etats ",st," nan ",nan_," sauts ",saut," sous terre ",bas," vivants ",J.E.filter(func(e):return e.vivant).size()," anneaux ",J.H.a.d.map(func(a):return a.etat))
