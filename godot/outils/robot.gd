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
	seed(int(OS.get_environment("GRAINE")));var L:=[[45,15],[-35,3],[-118,-10],[78,-214],[60,5],[-42,160]];J.H.pvm=300;var st:={};var bas:=0;var nan_:=0;var saut:=0;var morts:=0;var cb:=0;var eb:=0;var eh:=0;var lg:=0;J.sauve_.violet=true
	for tour in 6:
		met(L[tour][0],L[tour][1],randf()*6);J.H.pv=300;J.H.etat="libre"
		for i in 3000:
			if i%45==0:J.cmd.auto=Vector2.ZERO if randf()<.2 else Vector2.from_angle(randf()*TAU)*randf_range(.4,1);J.cmd.maj_=randf()<.5
			if randf()<.05:tape(["frappe","frappe","frappe","saut","esquive","onde","trait","violet"].pick_random())
			if randf()<.02:J.cmd.num=randi()%6
			if randf()<.012:J.cmd._met(["onde","violet"].pick_random(),true)
			if randf()<.05:J.cmd.rv+=Vector2.from_angle(randf()*TAU)*40
			if J.H.vi.jauge<20 and randf()<.02:J.H.vi.jauge=100
			if randf()<.01:J.cmd.k[["frappe","parade","guide","saut"].pick_random()]=true;tape("guide")
			if randf()<.03:J.cmd.k={}
			if J.trait_ in["pret","dessin"]:
				J.cmd.L.append(get_viewport().get_visible_rect().size*Vector2(.3+.4*randf(),.3+.4*randf()))
				if randf()<.1:J.cmd.trait_fin=true
			if J.H.en<20 and randf()<.02:J.H.en=100
			var a:=J.H.pos();var et:String=J.H.etat;J.pas_(1/60.0);var b:=J.H.pos();st[J.H.etat]=st.get(J.H.etat,0)+1
			if not b.is_finite()or not J.cam.position.is_finite():nan_+=1
			if a.distance_to(b)>1.2 and et!="mort":saut+=1;print("  bond ",et," ",a," ",b)
			if b.x<700 and b.y<J.C.terre(b.x,b.z)-1:bas+=1
			if b.x<700 and J.cam.position.y<J.C.terre(J.cam.position.x,J.cam.position.z)+.02:cb+=1
			var ee:String=J.H.etat;lg=lg+1 if ee==et and ee!="libre" else 0
			if lg==600:print("  coince dans ",ee," ",J.H.po.n," ",J.H.vi.n)
			for d in J.H.vi.d:if not d.x.is_finite():nan_+=1
			for e in J.E:
				if not e.pos().is_finite():nan_+=1
				elif e.vivant and e.pos().x<700 and e.pos().y<J.C.terre(e.pos().x,e.pos().z)-1:
					eb+=1
					if eb%10==1:print("  dessous ",e.etat," ",e.pos().snappedf(.1)," sol ",snappedf(J.C.terre(e.pos().x,e.pos().z),.1)," heros ",J.H.etat," ",J.H.po.n," ",J.H.vi.n," h ",J.H.pos().snappedf(.1))
				if e.vivant and e.pos().y>J.C.sol(e.pos().x,e.pos().z,e.pos().y)+6:eh+=1
	print("GRAINE ",OS.get_environment("GRAINE")," etats ",st," nan ",nan_," sauts ",saut," sous terre ",bas," cam sous terre ",cb," ennemis sous terre ",eb," trop hauts ",eh," vivants ",J.E.filter(func(e):return e.vivant).size()," anneaux ",J.H.a.d.map(func(a):return a.etat))
# calibrage : temps et distances mesures, sans image
var OU_:=Vector2(30,4)
func degage()->void:
	# un pre sans mur ni pente a trente metres a la ronde
	var b:=1e9
	for x in range(-280,281,8):for z in range(-280,281,8):
		var h:=J.C.terre(x,z);var pi:=0.0;var ok:=h>.2
		if not ok:continue
		for k in 24:
			var a:=k*TAU/24;for r:float in[5.0,9.0,13.0,16.0]:
				var u:=x+cos(a)*r;var v:=z+sin(a)*r;pi+=absf(J.C.terre(u,v)-h)*(1.0 if J.C.terre(u,v)>-.1 else 9.0)
				if J.C.pousse(Vector3(u,J.C.terre(u,v),v),.8,1.7)[1]:ok=false
		if ok and pi<b:b=pi;OU_=Vector2(x,z)
	print("degage ",OU_," ecart ",b/96)
func calibre()->void:
	J.reg.suit=false;paix();OU_=Vector2(-72,-32);var Q:=[[.45,false,"marche"],[.8,false,"trot"],[1.0,true,"sprint"]]
	for q in Q:
		met(OU_.x,OU_.y,PI/2);va(0,0);pas(1);gl.clear();va(0,q[0],q[2]=="sprint");var p0:=J.H.pos();var t90:=-1.0;var fin:=0.0
		for i in 150:
			J.pas_(1/60.0);mesure();if t90<0:
				var v9:float={"marche":1.1,"trot":4.0,"sprint":6.8}[q[2]]
				if J.H.vit>v9:t90=i/60.0
			fin=J.H.vit
		var a:=J.H.pos();va(0,0);var ts:=0.0
		for i in 120:J.pas_(1/60.0);mesure();if J.H.vit>.25:ts=i/60.0
		print("%-7s v %.2f  90%% en %.2f s  arret %.2f s sur %.2f m"%[q[2],fin,t90,ts,J.H.pos().distance_to(a)]);bilan(q[2])
	for q in[[.8,false,"trot"],[1.0,true,"sprint"]]:
		for an in[90,180]:
			met(OU_.x,OU_.y,PI/2);va(0,0);pas(1);va(0,q[0],q[1]);pas(1.4);gl.clear();var cy0:float=J.cy;var p0:=J.H.pos();var d0:=Vector3(sin(J.H.p.rotation.y),0,cos(J.H.p.rotation.y));var tt:=0.0;var mn:=99.0;var dep:=0.0;var y0:float=J.H.p.rotation.y
			J.cy=cy0+deg_to_rad(an)
			for i in 120:
				J.pas_(1/60.0);mesure();mn=minf(mn,J.H.vit);dep=maxf(dep,(J.H.pos()-p0).dot(d0))
				if tt==0 and absf(angle_difference(J.H.p.rotation.y,y0+deg_to_rad(an)))<.15:tt=i/60.0
			print("virage %s %d : tourne en %.2f s, vitesse mini %.2f, depasse de %.2f m"%[q[2],an,tt,mn,dep]);bilan("  ")
func vire()->void:
	paix();OU_=Vector2(-72,-32);met(OU_.x,OU_.y,PI/2);pas(1);va(0,1,true);pas(1.4);J.cy+=PI/2;var y0:float=J.H.p.rotation.y
	for i in 20:pas(.1);print("%.1f dir %.0f corps %.0f vit %.2f s %.2f mm %s w %.2f clib %.2f cy %.0f"%[(i+1)*.1,rad_to_deg(angle_difference(y0,atan2(J.H.vx,J.H.vz))),rad_to_deg(angle_difference(y0,J.H.p.rotation.y)),J.H.vit,Vector2(J.H.sx,J.H.sz).length(),J.H.p.piste.mm!=null,J.H.p.al.w,J.clibre,rad_to_deg(angle_difference(y0,J.cy))])
# chaque pouvoir contre un groupe : degats, etats de sortie, positions folles
func pouvoirs()->void:
	J.H.pvm=1e5
	for k in 8:
		J.nettoie();met(-72,-32,PI/2);J.H.pv=1e5;J.H.en=J.H.enm;J.H.vi.jauge=100;J.H.vi.vu=1;var X:=-72.0;var g:Dictionary=J.groupe([["sbire",X+4,-32,-1.5],["sbire",X+5,-30,-1.5],["lame",X+5.5,-34,-1.5],["colosse",X+7,-32,-1.5],["tireur",X+9,-29,-1.5]],{"vue":0.0});J.cy=PI/2;pas(.3);var L:Array=J.E.duplicate();var p0:=0.0
		for e in L:p0+=e.pv
		if k<6:J.H.po.choisit(k);J.H.tO=.25
		else:J.cmd._met("violet",true);if k==6:pas(.05);J.cmd._met("violet",false)
		var tl:=-1.0;var fou:=0;var st:={};var mx:=0;var tot:=0
		for i in 300:
			if k==7 and i==150:J.cmd._met("violet",false)
			var c:=Time.get_ticks_usec();J.pas_(1/60.0);var d:=Time.get_ticks_usec()-c;mx=maxi(mx,d);tot+=d;st[J.H.etat]=st.get(J.H.etat,0)+1
			if tl<0 and i>20 and J.H.etat=="libre":tl=i/60.0
			if not J.H.pos().is_finite()or not J.cam.position.is_finite():fou+=1
			for e in L:if not e.pos().is_finite()or e.pos().y<J.C.terre(e.pos().x,e.pos().z)-.6 or e.pos().distance_to(J.H.pos())>40:fou+=1
		var p1:=0.0;for e in L:p1+=maxf(0,e.pv)
		print("%-9s degats %4d sur %d, hors combat %d, main rendue a %.2f s, fous %d, tenus %d, moyenne %.2f ms pire %.1f, %s"%[(Pouvoirs.L[k].n if k<6 else "sing" if k==6 else "rayon"),p0-p1,p0,L.filter(func(e):return not e.vivant or e.etat in["fuite","rend"]).size(),tl,fou,L.filter(func(e):return e.etat=="tenu").size(),tot/300000.0,mx/1000.0,st])
func suite()->void:
	J.sauve_.violet=true;var EV:=[[0,"neuf"],[.3,"P5"],[3.4,"neuf"],[3.6,"violet",true],[5,"violet",false]];var d=load("res://outils/duo.gd").new();var a:PackedStringArray=["-72","-32","1.57"];met(-72,-32,PI/2)
	for i in 400:
		var t:=i/60.0
		while EV.size() and EV[0][0]<=t:
			var e:Array=EV.pop_front()
			if e[1]=="neuf":d.neuf(J,a)
			elif e[1]=="P5":J.H.po.choisit(5);J.H.tO=.25
			else:J.cmd._met(e[1],e[2])
		J.pas_(1/60.0)
		if i%9==0:print("%.2f %s po=%s %.2f vi=%s %.2f jauge %.2f rl %.2f combat %s file %d pluie %d libre %s vu %.2f sol %s"%[t,J.H.etat,J.H.po.n,J.H.po.t,J.H.vi.n,J.H.vi.t,J.H.vi.jauge,J.rl,J.combat,J.H.po.file.size(),J.H.po.pluie.size(),J.libre,J.H.vi.vu,J.H.sol])
func murets()->void:
	# tous les obstacles a enjamber ou gravir du village : on essaie chacun, a pied et lance
	paix();J.reg.suit=false;var vus:={};var R:={"franchit":0,"hisse":0,"saut":0,"rien":0};var fou:=0;var ex:=[];var n:=0
	for x in range(-60,61,3):for z in range(-60,61,3):
		var P:=Vector3(x,J.C.terre(x,z),z)
		if P.y<.1 or J.C.pousse(P,.4,1.7)[1]or J.C.sol(x,z,P.y+3)>P.y+.3:continue
		for k in 8:
			var D:=Vector3(sin(k*PI/4),0,cos(k*PI/4));var t:Dictionary=J.C.rayon(P+Vector3(0,.5,0),P+Vector3(D.x*3,.5,D.z*3),.02)
			if t.is_empty()or absf(t.n.y)>.3:continue
			var h:float=J.C.dessus(t.p.x+D.x*.14,t.p.z+D.z*.14,P.y+2.6)-P.y;if h<.45 or h>2.5:continue
			var c:=Vector2i(roundi(t.p.x),roundi(t.p.z));if vus.has(c):continue
			vus[c]=1;n+=1;if n>90:continue
			met(x,z,atan2(D.x,D.z));J.cy=atan2(D.x,D.z);va(0,1,n%2==0);if n%2==0:J.H.vx=D.x*6;J.H.vz=D.z*6;J.H.sx=D.x*6;J.H.sz=D.z*6;J.H.vit=6.0
			var f:="rien";var y0:float=J.H.pos().y;var mxs:=0.0;var av:Vector3=J.H.pos()
			for i in 110:
				var d:Vector3=J.H.pos();if n%2 and J.H.sol and J.H.etat=="libre" and Vector2(t.p.x-d.x,t.p.z-d.z).length()<.75 and f=="rien":J.H.tS=.2
				J.pas_(1/60.0);var q:Vector3=J.H.pos();mxs=maxf(mxs,q.distance_to(av));av=q
				if J.H.etat=="franchit" and f=="rien":f=J.H.ft.n
				if not q.is_finite()or q.y<J.C.terre(q.x,q.z)-.5 or J.C.pousse(q,.2,1.5)[1]and J.H.etat=="libre" and J.C.pousse(q,.2,1.5)[0].distance_to(q)>.12:fou+=1
			if mxs>.32:print("saut de position %.2f a %s %s h %.2f"%[mxs,t.p.snappedf(.1),f,h])
			R[f]+=1
			if f=="rien":
				met(x,z,atan2(D.x,D.z));J.H.p.position=t.p-D*.62;var P2:Vector3=J.H.pos();P2.y=J.C.sol(P2.x,P2.z,P2.y+.5,.3);var N:=Vector3(-t.n.x,0,-t.n.z).normalized();var b:=Vector3(t.p.x,0,t.p.z);var ep:=-1.0
				for kk in range(1,9):
					var q:=b+N*(.2*kk);if J.C.dessus(q.x,q.z,P2.y+2.6)-P2.y<h-.35:ep=.2*kk;break
				var q2:=b+N*.46;var y1:float=J.C.sol(q2.x,q2.z,P2.y+h+.1,.2)
				if ex.size()<40:ex.append(("SPRINT " if n%2==0 else "SAUT ")+"RIEN %d,%d h %.2f ny %.2f N.D %.2f ep %.1f y1-h %.2f pousse %s rayon %s"%[x,z,h,t.n.y,N.dot(D),ep,y1-P2.y-h,J.C.pousse(Vector3(q2.x,y1,q2.z),.24,1.65)[1],J.C.rayon(P2+Vector3(0,.6,0),P2+Vector3(0,h+1.5,0),.1).is_empty()])
			if f!="rien" and ex.size()<60:ex.append("%s %.0f,%.0f lacet %.2f h %.2f"%[f,x,z,atan2(D.x,D.z),h])
	va(0,0);print(n," obstacles ",R," fous ",fou);for e in ex:print("  ",e)
func dedans()->void:
	seed(int(OS.get_environment("GRAINE")));J.H.pvm=300;J.sauve_.violet=true
	for li in[["salle",1400.0,-6.0],["auberge",1000.0,0.0]]:
		J.nettoie();J.heure("nuit");J.lieu(li[0]);J.H.armer(true);J.libre=true;J.H.place(Vector3(li[1],0,li[2]),PI);J.cy=PI;J.raz=true;var X:float=li[1];var so:=0;var nan_:=0;var sm:=0;var ct:=0;var st:={};var lg:=0
		for tour in 8:
			J.groupe([["sbire",X-2,li[2]-3,0.0],["lame",X+2,li[2]-3,0.0],["sbire",X,li[2]-4,0.0]],{"vue":0.0});J.H.po.choisit(tour%6);J.H.en=100;J.H.vi.jauge=100;J.H.pv=300
			if tour<6:J.H.tO=.25
			else:J.cmd._met("violet",true)
			for i in 300:
				if tour==6 and i==5 or i==170:J.cmd._met("violet",false)
				if i>200 and i%40==0:J.cmd.auto=Vector2.from_angle(randf()*TAU)
				var a:=J.H.pos();J.pas_(1/60.0);var b:=J.H.pos();st[J.H.etat]=st.get(J.H.etat,0)+1
				if not b.is_finite():nan_+=1
				if a.distance_to(b)>1.2:so+=1
				var pl:Dictionary=J.C.rayon(b+Vector3(0,1.2,0),J.cam.position,.02);if pl.size():ct+=1
				for d in J.H.vi.d:if J.H.vi.n!="" and J.C.rayon(b+Vector3(0,1.2,0),d.x,.02).size():sm+=1
				for e in J.E:if e.vivant and(e.pos().y<-.3 or J.C.pousse(e.pos(),.1,.8)[1]):lg+=1
			J.cmd.auto=Vector2.ZERO
		print(li[0]," etats ",st," nan ",nan_," sauts ",so," camera derriere un mur ",ct," violets dans un mur ",sm," ennemis dans un mur ",lg)
