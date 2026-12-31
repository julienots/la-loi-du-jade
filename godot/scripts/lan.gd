# Lan dans la bambouseraie : elle ne bloque rien, elle accompagne. Un duel qui apprend le jeu sans jamais blesser
class_name Danseuse extends RefCounted
var id:=9999;var ta:=-9.0;var J;var type:="lan";var t:={"nom":true,"boss":true,"lourd":true,"ech":1.0,"cad":[1,2]};var boss:=true;var nom:="Lan";var pv:=1.0;var pvm:=1.0;var cour:=9.0;var etat:="garde";var te:=0.0;var vivant:=true;var fini:=false;var compte:=true;var vu:=0.0;var alarme:=0.0;var inv:=0.0;var phase:=0;var n:=0;var but:=0;var cote:=1.0;var te2:=1.6;var dern:=-9.0;var gr:Dictionary;var p:Corps;var gl:={};var tr:=0;var porte:=false
func _init(j,x:float,z:float,ry:float)->void:
	J=j;p=Corps.new("lan");p.position=Vector3(x,J.C.sol(x,z,99),z);p.rotation.y=ry;p.nom_="lan";p.solf=(func(a,b,c):return J.C.sol(a,b,c,.34));p.joue("garde",0);J.add_child(p);gr={"m":[self],"alerte":false,"vue":0.0,"chef":null};J.groupes.append(gr);J.E.append(self)
var der:=Vector3.ZERO
func pos()->Vector3:
	if is_instance_valid(p) and not p.is_queued_for_deletion():der=p.position
	return der
func effraie(_q)->void:pass
# elle danse : aucun anneau ne la saisit, elle glisse a cote
var prise:=Callable();var kt:=0.0;var vx:=0.0;var vz:=0.0
func saisi(_f:Callable,_k:=0.0)->bool:return false
func lache(_d:Vector3,_f:float,_h:float)->void:pass
func lance(_a=null,_b=null,_c=null)->void:pass
# une phase : 1 il frappe dans le vide, 2 elle frappe et il doit accompagner, 3 elle detourne les anneaux
func passe(f:int,k:int)->void:
	phase=f;n=0;but=k;gr.alerte=true;te2=1.4;var fin:float=J.t+55;await J.attend(func():return n>=but and etat=="garde" or J.t>fin);phase=0
func feuilles(k:=1.0)->void:var P:=pos();J.vie.tourbillon(P,k);J.herbe_onde(P,1.5+k);J.son("geste",P,.8);J.son("feuilles",P,.4*k)
# rend toujours faux : le coup passe a cote d'elle
func touche(_dg:float,_dir:Vector3,fort:=0.0,_h:=0.0,anneau:=false)->bool:
	var H=J.H;if J.t-dern<.38 or etat=="attaque":return false
	dern=J.t;vu=0;var P:=pos();var a:=atan2(P.x-H.pos().x,P.z-H.pos().z);if randf()<.35:cote=-cote
	if phase==1 and not anneau or phase==3 and anneau:n+=1
	gl={"a":a,"d":maxf(1.3,P.distance_to(H.pos())),"da":cote*(.7 if anneau else 1.75),"t":0.0,"T":.55 if anneau else .44};etat="glisse";te=0
	if anneau:p.joue("onde",.12,{"force":true,"vit":1.7})
	else:p.joue("cote_d" if cote>0 else "cote_g",.12,{"force":true,"vit":1.7})
	feuilles(1.4 if anneau else 1.0);J.pu.lueur(P+Vector3(0,1.2,0),9 if anneau else 3)
	# tous les trois coups elle le pousse du bout des doigts : il a donne trop de force
	tr+=0 if anneau else 1
	if not anneau and tr%3==0:J.apres(.34,func():
		if not vivant:return
		var u:Vector3=H.pos()-pos();u.y=0;u=u.normalized();H.va("touche","e_touche1",.08,{"force":true,"vit":1.1});H.vx=u.x*4;H.vz=u.z*4;H.p.choc(0,-1,2.2);J.son("coup",H.pos(),.3,1.5);feuilles(.8))
	return false
func maj(dt:float)->void:
	var H=J.H;var P:=pos();te+=dt;var d_:=Vector2(H.pos().x-P.x,H.pos().z-P.z);var d:=maxf(.01,d_.length());var u:=d_/d;var cap:=atan2(u.x,u.y);var v:=Vector2.ZERO;var tour:=7.0;H.en=maxf(H.en,H.enm*.6);H.pv=H.pvm;var x0:=P.x;var z0:=P.z
	if etat=="glisse":
		gl.t+=dt;var k:=minf(1,gl.t/gl.T);var e:=k*k*(3-2*k);var a:float=gl.a+gl.da*e;var r:float=gl.d+(1.9-gl.d)*e;P.x=H.pos().x+sin(a)*r;P.z=H.pos().z+cos(a)*r;p.rotation.y=a+PI+(0.0 if phase==3 or k>=1 else(1-e)*cote*TAU);tour=0
		if k>=1:etat="garde";p.joue("garde",.3);te=0
	elif etat=="attaque":
		var im:float=p.piste.c.impact/p.piste.vit;alarme=te/im if te<im else 0.0
		if te<im:
			if d>1.15:v=u*2.8
		elif not porte:
			porte=true;alarme=0
			if d<2.1:
				var z:bool=H.inv>0;var r:int=H.blesse(0,Vector3(u.x,0,u.y),null);H.sang=0
				if r:n+=1;J.message("Juste au bon moment" if r==2 else "Bien");feuilles(1.2)
				elif not z:J.message("Accompagne son geste")
		if p.fini():etat="garde";p.joue("garde",.25);te2=1.0+randf()*.5
	else:
		te2-=dt
		if not(J.libre and not J.cine and phase):p.joue("calme" if J.cine else "garde",.35)
		else:
			var lim:=5.2 if phase==3 else 2.1
			if d>lim+.6:p.joue("e_avance",.25);v=u*1.8
			elif d<lim-.7:p.joue("e_recule",.25);v=-u*1.9
			else:p.joue("e_cote_d" if cote>0 else "e_cote_g",.3);v=Vector2(u.y,-u.x)*cote*.8
			if phase==2 and te2<0 and d<2.8:etat="attaque";te=0;porte=false;p.joue("e_coup" if randf()<.6 else "e_coup3",.16,{"force":true});J.son("geste",P,.9)
	if tour:p.rotation.y+=angle_difference(p.rotation.y,cap)*minf(1,dt*tour)
	P.x+=v.x*dt;P.z+=v.y*dt;P=J.C.pousse(P,.34,1.6)[0];P=J.C.pente(P,Vector3(x0,P.y,z0))[0];P.y=J.C.sol(P.x,P.z,P.y+.4,1.2);p.position=P;var c:Dictionary=p.piste.c
	if c.get("v",0.0) and etat!="glisse":p.piste.vit=clampf(v.length()/absf(c.v),.5,1.6)
	p.regard.x=clampf(angle_difference(p.rotation.y,cap),-.7,.7);p.maj(dt)
func retire()->void:vivant=false;fini=true;p.queue_free()
