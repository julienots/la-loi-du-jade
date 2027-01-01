# Les Crocs Noirs : courage qui s'use, attaques annoncees, corps projetes. Animation native du moteur.
class_name Ennemi
const TYPES:={"sbire":{"pv":46,"dg":9,"cour":.62,"v":3.3,"geste":["e_coup","e_coup2","e_coup3"],"cad":[1.6,3.0],"ech":1.0,"lourd":false},"lame":{"pv":62,"dg":15,"cour":.75,"v":3.7,"geste":["e_lame"],"cad":[1.8,3.4],"ech":1.0,"lourd":false},"colosse":{"pv":190,"dg":24,"cour":1.1,"v":2.6,"geste":["e_coup2","e_coup"],"cad":[2.2,3.8],"ech":1.02,"lourd":true},"tireur":{"pv":38,"dg":10,"cour":.55,"v":3.1,"geste":["e_coup"],"cad":[1.9,3.1],"ech":1.0,"lourd":false,"tir":true},"chef":{"mod":"lame","pv":230,"dg":18,"cour":1.5,"v":3.9,"geste":["e_lame","e_coup3"],"cad":[1.4,2.6],"lourd":true,"ech":1.05,"nom":true},"gao":{"mod":"gao","pv":880,"dg":16,"cour":9,"v":4.3,"geste":["e_lame","coup4","coup3b","e_coup2"],"cad":[.9,1.9],"lourd":true,"ech":1.04,"nom":true,"boss":true}}
var boss:=false;var nom:="";var inv:=0.0;var tb:=5.0;var b0:=Vector3.ZERO;var b1:=Vector3.ZERO;var pose_:=false;var nc:=0.0;var tcb:=0.0;var salve:=0;var det:=0.0;var sd:=1.0;var blq:=0.0;var pb:=Vector3.ZERO;var compte:=false;var nb:=0;var vf:=4.3
var J:Jeu;var type:String;var t:Dictionary;var p:CorpsE;var pv:float;var pvm:float;var cour:float;var etat:="garde";var te:=0.0;var te2:=1.0;var vx:=0.0;var vz:=0.0;var vy:=0.0;var w:=Vector2.ZERO;var sol:=true;var vivant:=true;var cote:=1.0;var gr:Dictionary;var fini:=false;var tmort:=-1.0;var porte:=false;var rep:String;var gar:String;var ta:=-9.0;var id:=0;var choque:=false;var at:=false;var alarme:=0.0;var tc:=1.0;var im:=false;var enc:=0;var vu:=0.0
static var nid:=0
func _init(j:Jeu,ty:String,x:float,z:float,ry:float,g:Dictionary,y0:=INF,nm:="")->void:
	J=j;type=ty;t=TYPES[ty];pv=t.pv;pvm=pv;cour=t.cour;gr=g;nid+=1;id=nid;cote=1.0 if randf()<.5 else -1.0;te2=randf_range(t.cad[0],t.cad[1]);boss=t.get("boss",false);nom=nm;p=CorpsE.new(t.get("mod",ty),t.ech);J.add_child(p);p.position=Vector3(x,J.C.sol(x,z,(J.C.terre(x,z) if y0==INF else y0)+.5),z);p.rotation.y=ry;rep=["e_repos","e_repos2","e_repos3"].pick_random();gar=["e_garde","e_garde2"].pick_random();p.joue(rep,0);p.ap.seek(randf()*2,true);g.m.append(self);if ty=="chef":g.chef=self
# son corps peut etre libere alors qu'un coup, un anneau ou un pouvoir le vise encore
var der:=Vector3.ZERO
func la_()->bool:return is_instance_valid(p) and not p.is_queued_for_deletion()
func pos()->Vector3:return p.position if la_() else der
func va(e:String,geste:String,fondu:=.18,force:=false,vit:=1.0)->void:etat=e;te=0;p.joue(geste,fondu,force,vit)
func effraie(q:float)->void:
	if not vivant or boss:return
	var ch=gr.get("chef");if ch!=null and ch!=self and ch.vivant and ch.etat!="rend":q*=.45
	cour-=q
	if cour<0 and etat not in["rend","fuite","vole","sol","mort","tenu"]:
		if type!="colosse" and randf()<.55:va("fuite",["sprint","e_fuite"].pick_random(),.25);vf=randf_range(3.9,4.7)
		else:va("rend","e_rend",.2)
		if p.mail.has("arme")and p.mail.arme.visible:p.arme(false);J.son("ricochet",pos(),.35);J.fx.poussiere(pos(),3,.2)
		J.cri("rend" if etat=="rend" else "peur",pos());J.sur_neutre(self)
func touche(dg:float,dir:Vector3,fort:=0.0,h:=0.0,anneau:=false)->bool:
	if not vivant:return false
	gr.alerte=true;if J.H.vi.pv.garde(self,dg,dir,fort,h):return true
	if anneau and t.lourd:dg*=.22 if boss else .65
	if boss and inv<=0 and not anneau:
		if J.t-tcb>1.4:nc=0
		tcb=J.t;nc+=1+fort
		if nc>=6:
			nc=0
			if sol and etat not in["vole","bond"]:inv=.95;J.fx.onde(pos(),2.6,.35);J.son("parade",pos(),.8);te2=.5;pose_=false;va("bond","air",.1,true);return true
	if boss and inv>0:J.fx.impact(pos()+Vector3(0,1.2,0),dir,.3);J.son("ricochet",pos(),.6);return true
	if etat in["rend","fuite"]:dg*=1.5
	pv-=dg;vu=3;var y:=p.rotation.y;var f:=((3.4 if anneau else 5.2)+fort*2.2)*(.55 if t.lourd else 1.0);p.choc(dir.x*cos(y)-dir.z*sin(y)+randf_range(-.4,.4),dir.x*sin(y)+dir.z*cos(y),f)
	if pv<=0:return meurt(dir,maxf(fort,.6),h)
	if etat=="tenu":return true
	var arm:bool=t.lourd and fort==0 and etat=="attaque";effraie(.03 if t.lourd else .07)
	if arm or etat=="rend" or(etat=="fuite" and fort==0):return true
	if fort>=1 and not(boss and fort<2):lance(dir,(3.6 if t.lourd else 6.2)*fort,1.6 if t.lourd else 3.2+h)
	else:
		enc+=1
		if not t.lourd or fort>0 or enc%3==0:va("touche","e_touche1" if randf()<.5 else "e_touche2",.05,true);vx=dir.x*2.6;vz=dir.z*2.6
	return true
func lance(dir:Vector3,f:float,h:float)->void:va("vole","e_vole",.06,true);vx=dir.x*f;vz=dir.z*f;vy=h;sol=false;p.tourne(atan2(-dir.x,-dir.z));choque=false;at=false
# saisi par les anneaux : il ne touche plus terre tant qu'on le tient. Le premier qui le prend le garde
var prise:=Callable();var kt:=9.0
func saisi(f:Callable,k:=9.0)->bool:
	if not vivant or boss or etat in["rend","fuite","mort","tenu"]:return false
	gr.alerte=true;prise=f;kt=k*(.7 if t.lourd else 1.0);sol=false;vx=0;vz=0;vy=0;va("tenu","e_vole",.16,true,.42);if p.mail.has("arme")and p.mail.arme.visible and randf()<.5:p.arme(false)
	return true
func lache(dir:Vector3,f:float,h:float)->void:if etat=="tenu":prise=Callable();lance(dir,f,h)
func meurt(dir:Vector3,f:=1.0,h:=0.0)->bool:
	pv=0;vivant=false;p.eteint=1
	if f>=1 or not sol:lance(dir,5.5+f*2.4,2.8+h)
	else:va("mort","e_mort" if randf()<.5 else "e_mort2",.14,true);vx=dir.x*2.4;vz=dir.z*2.4;p.tourne(atan2(-dir.x,-dir.z))
	tmort=0;J.son("cri",pos(),.6,randf_range(.85,1.1));J.sur_neutre(self);J.sur_mort(self);return true
func maj(dt:float)->void:
	var H:=J.H;var P:=pos();te+=dt;vu=maxf(0,vu-dt);inv=maxf(0,inv-dt);var dx:=H.pos().x-P.x;var dz:=H.pos().z-P.z;var d:=maxf(.01,sqrt(dx*dx+dz*dz));var dy:=H.pos().y-P.y;var cap:=atan2(dx,dz);var v:=Vector2.ZERO;var tour:=0.0;var ge:="";alarme=0;var u:=Vector2(dx,dz)/d
	if tmort>=0:
		tmort+=dt
		if tmort>9:p.position.y-=dt*.25
		if tmort>12:fini=true
	match etat:
		"garde":
			p.joue(rep,.3)
			if J.libre and not J.cine and(gr.alerte or(d<gr.vue and absf(dy)<4 and(d<4 or absf(angle_difference(p.rotation.y,cap))<1.5)and J.voit(P,H.pos()))):gr.alerte=true;va("approche",gar,.2);J.son("cri",P,.35,randf_range(.9,1.2));J.cri("alerte",P)
		"approche":
			tour=7
			if d<9 and H.vit>.4 and H.vit<2.6 and J.libre:effraie(dt*.035);if etat!="approche":return
			if H.etat=="mort"or not J.libre or J.cine:ge=gar
			elif not boss and cour<.32 and te>.5 and d<6:
				ge="e_recule";v=-u*1.5;te2-=dt*.4
				if te2<0 and randf()<.5:va("peur","e_peur",.25);te2=randf_range(t.cad[0],t.cad[1])
			elif t.has("tir"):
				te2-=dt;var vo:bool=J.voit(P,H.pos())
				if d>15 or not vo:ge="e_course";v=u*t.v
				elif d<5:ge="e_recule";v=-u*1.5
				else:ge="e_vise"
				if te2<0 and vo and J.jeton_tir():va("vise","e_vise",.12);ge=""
			else:
				te2-=dt;var mien:=J.jeton(self);var lim:=1.55 if mien else 3.2+(cote+1)*.5
				if d>lim+3:ge="e_course";v=u*t.v
				elif d>lim+.25:ge="e_avance";v=u*1.7
				elif d<lim-1:ge="e_recule";v=-u*1.4
				elif te2>.45 or boss:
					tc-=dt
					if tc<0:
						tc=randf_range(.8,2.6);im=not im
						if randf()<.4:cote=-cote
					if im:ge=gar
					else:ge="e_cote_d" if cote>0 else "e_cote_g";v=Vector2(u.y,-u.x)*cote*.95
				else:ge=gar
				if d<2.1 and absf(dy)<1.2 and te2<0 and mien:porte=false;va("attaque",t.geste.pick_random(),.14,true,1.25 if boss else 1.0);J.son("geste",P,.4,.8);ge=""
			if boss and etat=="approche":
				tb-=dt;if tb<0 and d>3 and J.libre and not J.cine:tb=randf_range(5,8)*J.fureur();pose_=false;va("bond","air",.1,true);ge="";J.son("cri",P,.9,.75)
			# un obstacle entre lui et le heros : il le contourne
			var V_:=v.length();var m_:=Vector2(P.x-pb.x,P.z-pb.z).length();pb=P
			if det>0:det-=dt;var q:float=maxf(t.v*.8,1.6);v=v*.25+Vector2(-u.y,u.x)*sd*q
			elif V_>1 and d>(5 if t.has("tir") else 1.9)and m_<V_*dt*.35:
				blq+=dt;if blq>.3:blq=0;det=randf_range(.5,1.1);sd=-sd
			else:blq=0
			for e in J.E:if e!=self and e.vivant:
				var X:=Vector2(P.x-e.pos().x,P.z-e.pos().z);var l:=X.length()
				if l<1.14 and l>.01:v+=X/l*(1.14-l)*2
		"attaque":
			var c:Dictionary=Base.clips[p.nom];var i:float=c.impact/(1.25 if boss else 1.0)
			if te<i*.72:tour=9
			if te<i:alarme=te/i
			if te<i and te>i*.35 and d>1.25:v=u*(5.0 if boss else 2.6)
			if not porte and te>=i:
				porte=true
				if d<c.portee+.35 and absf(dy)<1.3 and absf(angle_difference(p.rotation.y,cap))<1:H.blesse(t.dg,Vector3(u.x,0,u.y),self)
			if p.fini():va("approche",gar,.2);te2=randf_range(t.cad[0],t.cad[1])*(J.fureur() if boss else 1.0);cote=-cote
		"bond":
			var uu:=minf(1,te/.95)
			if not pose_:pose_=true;b0=P;b1=J.C.pousse(H.pos()+Vector3(H.vx,0,H.vz)*.5,.5,1.6)[0];b1.y=J.C.sol(b1.x,b1.z,b1.y+.4,.6);J.fx.cercle(b1,3.3,.95)
			P=b0.lerp(b1,uu);P.y+=sin(uu*PI)*3.2;p.position=P;p.rotation.y+=angle_difference(p.rotation.y,cap)*minf(1,dt*6)
			if uu>=1:
				pose_=false;J.fx.onde(P,3.6,.5);J.pu.seisme(P,3.6,.7);J.souffle(P,4,7);J.son("onde",P,.9);J.secoue(.35);if d<3.3 and H.pos().y-P.y<.9:H.blesse(14,Vector3(u.x,0,u.y),null)
				va("approche",gar,.15);te2=.7
			p.ancre=2;p.maj(dt,d,J.C);return
		"vise":
			tour=8;p.joue("e_vise",.1);alarme=minf(1,te/.85)
			if te>.9:
				te=0;p.joue("e_tir",.03,true);var m:=p.os("finger2-1.R");var q:=.035+(.02 if cour<.3 else 0.0);var D:=(H.pos()+Vector3(H.vx*.12,1.1,H.vz*.12)-m).normalized()+Vector3(randf_range(-q,q),randf_range(-q,q)*.6,randf_range(-q,q));J.fx.balle(m,D,34,self,t.dg);J.fx.gerbe(m,8,D,3);J.fx.lueur(m,2.4,.12);J.son("tir",m,.8);etat="tir";salve+=1
		"tir":
			tour=5
			if te>.22:
				if salve<(3 if cour>.4 else 2)and randf()<.75:etat="vise";te=.62
				else:salve=0;va("approche",gar,.2);te2=randf_range(t.cad[0],t.cad[1])
		"touche":
			v=Vector2(vx,vz);var k:=exp(-dt*7);vx*=k;vz*=k
			if p.fini():va("approche",gar,.15)
		"vole":
			vy-=14*dt;P+=Vector3(vx,vy,vz)*dt;var av:=Vector2(vx,vz).length();var z:=J.C.pousse(P,.36,.9);P=z[0]
			if z[1]and av>3 and not choque:choque=true;J.son("coup",P,.9,.7);J.fx.poussiere(P+Vector3(0,.9,0),10,.4);J.secoue(.12);vx*=-.18;vz*=-.18
			if av>3.5:
				for e in J.E:if e!=self and e.vivant and e.etat not in["vole","sol"]and e.pos().distance_squared_to(P)<.8:e.touche(10,Vector3(vx/av,0,vz/av),.9)
			var s:=J.C.sol(P.x,P.z,P.y,.4)
			if P.y<=s and vy<0:
				P.y=s;vy=0;sol=true;var k:=exp(-dt*5);vx*=k;vz*=k
				if not at:at=true;J.son("coup",P,.6,.6);J.fx.eau(P,6);J.fx.poussiere(P,5,.3)
			p.position=P
			if p.fini()and sol:
				if vivant:etat="sol";te=0
				else:etat="mort"
		"tenu":
			if not prise.is_valid()or te>4.5:lache(Vector3.ZERO,0,0)
			else:
				var b:Vector3=prise.call();var w:Vector3=((b-P)*(1-exp(-dt*kt))).limit_length(40*dt+.05);var N:=maxi(1,ceili(Vector2(w.x,w.z).length()/.28))
				# par petits pas : tenu ou traine, il ne traverse pas un mur
				for i in N:P=J.C.pousse(P+w/N,.3,.9)[0]
				p.position=P;if J.ville:p.position.y=maxf(p.position.y,J.C.terre(p.position.x,p.position.z)+.05)
				p.rotation.y+=dt*2.2
				if p.fini():p.joue("e_vole",.3,true,.42)
		"sol":
			if te>.5+(.8 if cour<.3 else 0.0):va("releve","e_releve",.12)
		"releve":
			if p.fini():va("approche",gar,.15)
		"peur":
			tour=3
			if te>1.8:va("approche",gar,.25)
		"fuite":
			var a:=atan2(-dx,-dz)+cote*.35;p.rotation.y+=angle_difference(p.rotation.y,a)*minf(1,dt*8);v=Vector2(sin(p.rotation.y),cos(p.rotation.y))*vf
			if te>6 or d>38:fini=true
			if te>1 and J.C.pousse(P,.40,1.6)[1]:
				cote=-cote;nb+=1;if nb>40 and not J.ville:va("rend","e_rend",.2)
		"mort":var k:=exp(-dt*6);vx*=k;vz*=k;P.x+=vx*dt;P.z+=vz*dt;p.position=P
	if etat not in["vole","mort","libre","tenu"]:
		var av:=P
		if etat in["touche","attaque"]:w=v
		else:w=w.move_toward(v,(17 if ge=="e_course" or etat=="fuite" else 11)*dt)
		if ge!="":p.joue(ge,.25)
		P.x+=w.x*dt;P.z+=w.y*dt;var z:=J.C.pousse(P,.36,1.6);P=J.C.pente(z[0],av)[0];var s:=J.C.sol(P.x,P.z,P.y,.6)
		if P.y>s+.02:vy-=18*dt;P.y=maxf(s,P.y+vy*dt)
		else:P.y=s;vy=0
		p.position=P;var cv:float=Base.clips[p.nom].get("v",0.0);p.ap.speed_scale=clampf(w.length()/absf(cv)/p.k,.5,1.7) if cv!=0 and etat!="fuite" else p.vit
	if tour:p.rotation.y+=angle_difference(p.rotation.y,cap)*minf(1,dt*tour)
	p.pente=Vector3.UP;p.ancre=2 if etat in["vole","mort","sol","releve","bond","tenu"]else 1
	if etat in["sol","mort"]or(etat=="vole" and sol):
		var q:=pos()
		if absf(q.y-J.C.terre(q.x,q.z))<.3:p.pente=Vector3(J.C.terre(q.x-.7,q.z)-J.C.terre(q.x+.7,q.z),1.4,J.C.terre(q.x,q.z-.7)-J.C.terre(q.x,q.z+.7)).normalized()
	p.regard.x=clampf(angle_difference(p.rotation.y,cap),-.7,.7) if etat in["approche","vise","peur"]else 0.0;p.maj(dt,d,J.C)
func retire()->void:
	if la_():der=p.position;p.queue_free()
	vivant=false;etat="parti"
