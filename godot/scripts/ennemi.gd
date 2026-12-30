# Les Crocs Noirs : courage qui s'use, attaques annoncees, corps projetes. Animation native du moteur.
class_name Ennemi
const TYPES:={"sbire":{"pv":46,"dg":9,"cour":.62,"v":4.1,"geste":["e_coup","e_coup2","e_coup3"],"cad":[1.6,3.0],"ech":1.0,"lourd":false},"lame":{"pv":62,"dg":15,"cour":.75,"v":4.6,"geste":["e_lame"],"cad":[1.8,3.4],"ech":1.0,"lourd":false},"colosse":{"pv":190,"dg":24,"cour":1.1,"v":3.1,"geste":["e_coup2","e_coup"],"cad":[2.2,3.8],"ech":1.02,"lourd":true}}
var J:Jeu;var type:String;var t:Dictionary;var p:CorpsE;var pv:float;var pvm:float;var cour:float;var etat:="garde";var te:=0.0;var te2:=1.0;var vx:=0.0;var vz:=0.0;var vy:=0.0;var w:=Vector2.ZERO;var sol:=true;var vivant:=true;var cote:=1.0;var gr:Dictionary;var fini:=false;var tmort:=-1.0;var porte:=false;var rep:String;var gar:String;var ta:=-9.0;var id:=0;var choque:=false;var at:=false;var alarme:=0.0;var tc:=1.0;var im:=false;var enc:=0;var vu:=0.0
static var nid:=0
func _init(j:Jeu,ty:String,x:float,z:float,ry:float,g:Dictionary)->void:
	J=j;type=ty;t=TYPES[ty];pv=t.pv;pvm=pv;cour=t.cour;gr=g;nid+=1;id=nid;cote=1.0 if randf()<.5 else -1.0;te2=randf_range(t.cad[0],t.cad[1]);p=CorpsE.new(ty,t.ech);J.add_child(p);p.position=Vector3(x,J.C.sol(x,z,J.C.terre(x,z)+.5),z);p.rotation.y=ry;rep=["e_repos","e_repos2","e_repos3"].pick_random();gar=["e_garde","e_garde2"].pick_random();p.joue(rep,0);p.ap.seek(randf()*2,true);g.m.append(self)
func pos()->Vector3:return p.position
func va(e:String,geste:String,fondu:=.18,force:=false,vit:=1.0)->void:etat=e;te=0;p.joue(geste,fondu,force,vit)
func effraie(q:float)->void:
	if not vivant:return
	cour-=q
	if cour<0 and etat not in["rend","fuite","vole","sol","mort"]:
		if type!="colosse" and randf()<.55:va("fuite","e_fuite",.25)
		else:va("rend","e_rend",.2)
		p.arme(false);J.sur_neutre(self)
func touche(dg:float,dir:Vector3,fort:=0.0,h:=0.0,anneau:=false)->bool:
	if not vivant:return false
	gr.alerte=true
	if anneau and t.lourd:dg*=.65
	if etat in["rend","fuite"]:dg*=1.5
	pv-=dg;vu=3;var y:=p.rotation.y;var f:=((3.4 if anneau else 5.2)+fort*2.2)*(.55 if t.lourd else 1.0);p.choc(dir.x*cos(y)-dir.z*sin(y)+randf_range(-.4,.4),dir.x*sin(y)+dir.z*cos(y),f)
	if pv<=0:return meurt(dir,maxf(fort,.6),h)
	var arm:bool=t.lourd and fort==0 and etat=="attaque";effraie(.03 if t.lourd else .07)
	if arm or etat=="rend" or(etat=="fuite" and fort==0):return true
	if fort>=1:lance(dir,(3.6 if t.lourd else 6.2)*fort,1.6 if t.lourd else 3.2+h)
	else:
		enc+=1
		if not t.lourd or fort>0 or enc%3==0:va("touche","e_touche1" if randf()<.5 else "e_touche2",.05,true);vx=dir.x*2.6;vz=dir.z*2.6
	return true
func lance(dir:Vector3,f:float,h:float)->void:va("vole","e_vole",.06,true);vx=dir.x*f;vz=dir.z*f;vy=h;sol=false;p.tourne(atan2(-dir.x,-dir.z));choque=false;at=false
func meurt(dir:Vector3,f:=1.0,h:=0.0)->bool:
	pv=0;vivant=false
	if f>=1 or not sol:lance(dir,5.5+f*2.4,2.8+h)
	else:va("mort","e_mort" if randf()<.5 else "e_mort2",.14,true);vx=dir.x*2.4;vz=dir.z*2.4;p.tourne(atan2(-dir.x,-dir.z))
	tmort=0;J.son("cri",pos(),.6,randf_range(.85,1.1));J.sur_neutre(self);J.sur_mort(self);return true
func maj(dt:float)->void:
	var H:=J.H;var P:=pos();te+=dt;vu=maxf(0,vu-dt);var dx:=H.pos().x-P.x;var dz:=H.pos().z-P.z;var d:=maxf(.01,sqrt(dx*dx+dz*dz));var dy:=H.pos().y-P.y;var cap:=atan2(dx,dz);var v:=Vector2.ZERO;var tour:=0.0;var ge:="";alarme=0;var u:=Vector2(dx,dz)/d
	if tmort>=0:
		tmort+=dt
		if tmort>9:p.position.y-=dt*.25
		if tmort>12:fini=true
	match etat:
		"garde":
			p.joue(rep,.3)
			if gr.alerte or(d<gr.vue and absf(dy)<4 and(d<4 or absf(angle_difference(p.rotation.y,cap))<1.5)and J.voit(P,H.pos())):gr.alerte=true;va("approche",gar,.2);J.son("cri",P,.35,randf_range(.9,1.2))
		"approche":
			tour=7
			if H.etat=="mort":ge=gar
			elif not t.lourd and cour<.32 and te>.5 and d<6:
				ge="e_recule";v=-u*1.5;te2-=dt*.4
				if te2<0 and randf()<.5:va("peur","e_peur",.25);te2=randf_range(t.cad[0],t.cad[1])
			else:
				te2-=dt;var mien:=J.jeton(self);var lim:=1.55 if mien else 3.2+(cote+1)*.5
				if d>lim+3:ge="e_course";v=u*t.v
				elif d>lim+.25:ge="e_avance";v=u*1.7
				elif d<lim-1:ge="e_recule";v=-u*1.4
				elif te2>.45:
					tc-=dt
					if tc<0:
						tc=randf_range(.8,2.6);im=not im
						if randf()<.4:cote=-cote
					if im:ge=gar
					else:ge="e_cote_d" if cote>0 else "e_cote_g";v=Vector2(u.y,-u.x)*cote*.95
				else:ge=gar
				if d<2.1 and absf(dy)<1.2 and te2<0 and mien:porte=false;va("attaque",t.geste.pick_random(),.14,true);J.son("geste",P,.4,.8);ge=""
			for e in J.E:if e!=self and e.vivant:
				var X:=Vector2(P.x-e.pos().x,P.z-e.pos().z);var l:=X.length()
				if l<1.14 and l>.01:v+=X/l*(1.14-l)*2
		"attaque":
			var c:Dictionary=Base.clips[p.nom];var i:float=c.impact
			if te<i*.72:tour=9
			if te<i:alarme=te/i
			if te<i and te>i*.35 and d>1.25:v=u*2.6
			if not porte and te>=i:
				porte=true
				if d<c.portee+.35 and absf(dy)<1.3 and absf(angle_difference(p.rotation.y,cap))<1:H.blesse(t.dg,Vector3(u.x,0,u.y),self)
			if p.fini():va("approche",gar,.2);te2=randf_range(t.cad[0],t.cad[1]);cote=-cote
		"touche":
			v=Vector2(vx,vz);var k:=exp(-dt*7);vx*=k;vz*=k
			if p.fini():va("approche",gar,.15)
		"vole":
			vy-=14*dt;P+=Vector3(vx,vy,vz)*dt;var av:=Vector2(vx,vz).length();var z:=J.C.pousse(P,.36,.9);P=z[0]
			if z[1]and av>3 and not choque:choque=true;J.son("coup",P,.9,.7);J.fx.poussiere(P+Vector3(0,.9,0),10,.5);J.secoue(.12);vx*=-.18;vz*=-.18
			if av>3.5:
				for e in J.E:if e!=self and e.vivant and e.etat not in["vole","sol"]and e.pos().distance_squared_to(P)<.8:e.touche(10,Vector3(vx/av,0,vz/av),.9)
			var s:=J.C.sol(P.x,P.z,P.y,.4)
			if P.y<=s and vy<0:
				P.y=s;vy=0;sol=true;var k:=exp(-dt*5);vx*=k;vz*=k
				if not at:at=true;J.son("coup",P,.6,.6);J.fx.poussiere(P,6,.4)
			p.position=P
			if p.fini()and sol:
				if vivant:etat="sol";te=0
				else:etat="mort"
		"sol":
			if te>.5+(.8 if cour<.3 else 0.0):va("releve","e_releve",.12)
		"releve":
			if p.fini():va("approche",gar,.15)
		"peur":
			tour=3
			if te>1.8:va("approche",gar,.25)
		"fuite":
			var a:=atan2(-dx,-dz)+cote*.35;p.rotation.y+=angle_difference(p.rotation.y,a)*minf(1,dt*8);v=Vector2(sin(p.rotation.y),cos(p.rotation.y))*5.2;ge="e_fuite"
			if te>6 or d>38:fini=true
		"mort":var k:=exp(-dt*6);vx*=k;vz*=k;P.x+=vx*dt;P.z+=vz*dt;p.position=P
	if etat not in["vole","mort"]:
		var av:=P
		if etat in["touche","attaque"]:w=v
		else:w=w.move_toward(v,(17 if ge=="e_course" else 11)*dt)
		if ge!="":p.joue(ge,.25)
		P.x+=w.x*dt;P.z+=w.y*dt;var z:=J.C.pousse(P,.36,1.6);P=J.C.pente(z[0],av)[0];var s:=J.C.sol(P.x,P.z,P.y,.6)
		if P.y>s+.02:vy-=18*dt;P.y=maxf(s,P.y+vy*dt)
		else:P.y=s;vy=0
		p.position=P;var cv:float=Base.clips[p.nom].get("v",0.0);p.ap.speed_scale=clampf(w.length()/absf(cv)/p.k,.5,1.7) if cv!=0 and etat!="fuite" else p.vit
	if tour:p.rotation.y+=angle_difference(p.rotation.y,cap)*minf(1,dt*tour)
	p.pente=Vector3.UP
	if etat in["sol","mort"]or(etat=="vole" and sol):
		var q:=pos()
		if absf(q.y-J.C.terre(q.x,q.z))<.3:p.pente=Vector3(J.C.terre(q.x-.7,q.z)-J.C.terre(q.x+.7,q.z),1.4,J.C.terre(q.x,q.z-.7)-J.C.terre(q.x,q.z+.7)).normalized()
	p.maj(dt,d,J.C)
func retire()->void:p.queue_free()
