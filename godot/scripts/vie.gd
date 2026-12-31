# La vallee vit : villageois, poules, canards, oiseaux, papillons, lucioles, feuilles, fumees, sons
class_name Vie extends Node3D
const LIGNES:=[["Villageoise","Votre femme m’a appris à lire. À quarante ans. Vous le saviez ?"],["Villageois","Avant eux, on laissait les portes ouvertes."],["Villageois","Ils parlent d’un homme en rouge. Moi, je n’ai rien vu. Je coupe du bois."],["Villageoise","La petite est passée ce matin. Elle a demandé comment on fait la soupe."],["Villageois","L’eau est haute, cette année. Le moulin tourne tout seul."],["Villageoise","Doucement, dans les hautes herbes. Il y a des œufs de caille."],["Villageois","Mon père disait que la vallée était cachée. Gao l’a trouvée en une journée."],["Villageoise","Vous devriez dormir, Duan. Vous marchez comme un fantôme."]]
const CRIS:={"alerte":["C’est lui !","Il est là !","L’homme en rouge !","Encerclez-le !","Prenez-le de dos !"],"peur":["Reculez, reculez !","Ce n’est pas un homme, ça !","Je me tire !","On va tous y passer !"],"rend":["Pitié !","Arrête, arrête !","J’ai une famille !","D’accord, d’accord, je pose tout !"]}
const SOUPE:=[["Villageoise","Mangez, Duan. Ce soir, c’est moi qui offre."],["Villageois","Un bol bien chaud. Votre femme prenait toujours le bouillon clair."],["Villageoise","Doucement, c’est brûlant. Et vous n’avez rien mangé, ça se voit."]]
const NP:=10;const NF:=170;const NG:=60
class V_:
	var p:CorpsE;var vieux:=false;var femme:=false;var poste=null;var peur:=0.0;var fu:=[];var fige:=0.0;var cause:=0.0;var ch:Array;var i:=0;var s:=1;var l:=0.0;var vm:=1.2;var mar:=""
	var position:Vector3:
		get:return p.position
var J;var C:Collisions;var pt:=[];var f:=0.0;var tq:=0.0;var tp:=0.0;var postes:=[];var et:=[];var po:=[];var ca:=[];var vo:=[];var pa:=[];var ip:=[];var ic:MultiMesh;var iv:MultiMesh;var ib:MultiMesh;var ife:MultiMesh;var fum:MultiMesh;var nF:=0;var mf:ShaderMaterial;var tb:={};var tl:=0.0;var tf:=0.0;var ts:=0.0;var nl:={};var pr_=null;var demi:=0
var fp:=PackedVector3Array();var fv:=PackedVector3Array();var fr:=PackedVector3Array();var fw:=PackedVector3Array();var ft:=PackedFloat32Array();var fe:=PackedFloat32Array()
var feu=null:
	set(q):
		feu=q
		for i in NG:
			var a:=randf()*TAU;var r:=sqrt(randf())*3.6;fum.set_instance_transform(nF+i,Transform3D(Basis.IDENTITY,Vector3(q.x+cos(a)*r,C.terre(q.x,q.y)+randf_range(2.5,5.2),q.y+sin(a)*r) if q!=null else Vector3(0,-500,0)))
static func al(a:float,b:float)->float:return randf_range(a,b)
func _mm(m:Mesh,mt:Material,n:int,omb:=false,cd:=false,co:=false)->MultiMesh:
	var q:=MultiMesh.new();q.transform_format=MultiMesh.TRANSFORM_3D;q.use_custom_data=cd;q.use_colors=co;q.mesh=m;q.instance_count=n;var o:=MultiMeshInstance3D.new();o.multimesh=q;o.material_override=mt;o.custom_aabb=AABB(Vector3(-400,-60,-400),Vector3(800,400,800));o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if omb else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(o);return q
func _bete(r:float,fr_:=0.0,k:=0.0,teinte:=false)->Material:
	if fr_==0:var m:=StandardMaterial3D.new();m.vertex_color_use_as_albedo=true;m.roughness=r;m.cull_mode=BaseMaterial3D.CULL_DISABLED;return m
	# battement : les ailes suivent la distance a l'axe, chaque animal a sa phase
	var m:=ShaderMaterial.new();m.shader=Shader.new();m.shader.code="shader_type spatial;render_mode cull_disabled;varying vec3 c;void vertex(){float ph=float(INSTANCE_ID)*1.7,pl=smoothstep(-.35,.45,sin(TIME*.6+ph*2.3)),b=sin(TIME*%.1f+ph)*mix(.25,1.,pl);VERTEX.y+=abs(VERTEX.x)*b*%.1f;VERTEX.x*=1.-.18*abs(b);c=COLOR.rgb%s;}void fragment(){ALBEDO=c;ROUGHNESS=.8;}"%[fr_,k,"*INSTANCE_CUSTOM.rgb" if teinte else ""];return m
func _init(j)->void:
	J=j;C=J.C;var W:Dictionary=Lieu.donnees();var B:Array=J.V.D.B
	for b in B:
		var n:String=b[0];var c:=cos(b[3]);var s:=sin(b[3]);var x0:float=b[1];var z0:float=b[2];var ry:float=b[3];var P:=func(x:float,z:float,r:float,v:=false):postes.append({"x":x0+x*c+z*s,"z":z0-x*s+z*c,"ry":ry+r,"vend":v,"pris":false})
		if n=="ferme"or n=="duan":for i in 4:var lx:=al(-3,3);var lz:=5.6+al(0,2.2);po.append({"x":x0+lx*c+lz*s,"z":z0-lx*s+lz*c,"ox":x0+lz*s,"oz":z0+lz*c,"a":al(0,TAU),"t":al(0,3),"v":0.0,"e":al(.85,1.1)*(1.0 if i else 1.12),"k":i%3,"ry":0.0,"cri":false})
		match n:
			"echoppe":
				et.append(Vector2(x0,z0));P.call(al(-.7,.7),-1.15,0.0,true);P.call(al(-.9,.9),2.5,PI);if randf()<.5:P.call(1.9,2.9,PI+.5)
			"ferme":P.call(al(-2,2),6.4,al(-1,1))
			"auberge":P.call(3.4,8.2,.3);P.call(4.6,8.4,-1.4)
			"moulin":P.call(1.5,6.5,.4)
	var mp:=_bete(.8);for i in 3:ip.append(_mm(load("res://mesh/vie_poule%d.res"%i),mp,po.size(),true))
	for q in[[110,112],[88,118],[60,128],[20,108],[132,126]]:for i in 4:ca.append({"x":q[0]+al(-5,5),"z":q[1]+al(-5,5),"ox":float(q[0]),"oz":float(q[1]),"a":al(0,TAU),"ry":0.0,"t":0.0,"v":.2,"f":al(0,6)})
	ic=_mm(load("res://mesh/vie_canard.res"),_bete(.55),ca.size(),true)
	for g in 3:for i in 11:vo.append({"g":g,"i":i,"o":Vector3(al(-6,6)-i*.9,al(-1.6,1.6),(1 if i%2 else -1)*i*.8+al(-1,1))})
	for i in 9:vo.append({"g":9,"i":i,"f":al(0,60),"ry":0.0})
	iv=_mm(load("res://mesh/vie_oiseau.res"),_bete(.8,9,1.1),vo.size());for i in 22:pa.append({"p":Vector3(1e4,0,0),"a":0.0,"t":al(0,9),"y":.6})
	ib=_mm(load("res://mesh/vie_papillon.res"),_bete(.8,26,1.5,true),pa.size(),false,true);var CP:=[Color(.95,.92,.80),Color(.95,.62,.10),Color(.35,.52,.95),Color(.98,.86,.25)];for i in 22:ib.set_instance_custom_data(i,CP[i%4])
	# feuilles et petales : chute, vent, tourbillon
	var ml:=ShaderMaterial.new();ml.shader=Shader.new();ml.shader.code="shader_type spatial;render_mode cull_disabled;varying vec3 c;void vertex(){c=INSTANCE_CUSTOM.rgb;}void fragment(){ALBEDO=c;ROUGHNESS=.7;BACKLIGHT=c*.5;}";ife=_mm(load("res://mesh/vie_feuille.res"),ml,NF,false,true);var CF:=[Color(.62,.12,.03),Color(.72,.30,.05),Color(.75,.52,.12),Color(.45,.09,.03),Color(.85,.52,.50)]
	for i in NF:fp.append(Vector3(1e4,-99,0));fv.append(Vector3.ZERO);fr.append(Vector3(al(0,6),al(0,6),al(0,6)));fw.append(Vector3(al(-4,4),al(-3,3),al(-4,4)));ft.append(0);fe.append(1);ife.set_instance_custom_data(i,CF.pick_random())
	# fumees des cuisines, et le grand feu : chaque bouffee monte, tourne et s'etale toute seule
	var F:=[];var k:=0
	for b in B:
		if not(b[0]in["maison","ferme","duan","auberge"]):continue
		k+=1;if k%4==0:continue
		var h:float=W.haut[b[0]];var e:=1.25 if b[0]=="auberge" else al(.75,1.05);var dx:=al(-1.5,1.5)*cos(b[3]);var dz:float=-dx*sin(b[3]);for i in 14:F.append([Vector3(b[1]+dx,b[4]+h-.25,b[2]+dz),.26,Color(i/14.0+k*.013,1/al(13,15),e,0)])
	nF=F.size();for i in NG:F.append([Vector3(0,-500,0),.85,Color(i/float(NG),1/al(7,9),al(1.7,3.1),1)])
	mf=ShaderMaterial.new();mf.shader=load("res://shaders/fumee.gdshader");var q:=QuadMesh.new();q.size=Vector2(2,2);fum=_mm(q,mf,F.size(),false,true,true);for i in F.size():fum.set_instance_transform(i,Transform3D(Basis.IDENTITY,F[i][0]));fum.set_instance_custom_data(i,F[i][2]);fum.set_instance_color(i,Color(1,1,1,F[i][1]))
# les feuilles se levent et tournent autour d'un point
func tourbillon(P:Vector3,k:=1.0)->void:tb={"p":P,"k":k,"t":2.6}
func cree(x:float,z:float,ry:float)->V_:
	var u:=randf();var v:=V_.new();v.femme=u<.45;v.vieux=u>.80;v.p=CorpsE.new("passante" if v.femme else "ancien" if v.vieux else "passant",al(.95,1.03),randi()%7);v.p.position=Vector3(x,C.sol(x,z,99),z);v.p.rotation.y=ry;J.add_child(v.p);pt.append(v);return v
func libere(v:V_)->void:if v.poste!=null and v.poste.has("pris"):v.poste.pris=false
func vide()->void:
	for v in pt:libere(v);v.p.queue_free()
	pt.clear()
func montre(on:bool)->void:visible=on;vide();tq=0
func gens(dt:float)->void:
	var H:Vector3=J.H.pos();var h:Dictionary=J.V.h;var nuit:bool=h.nuit>.9;var N:int=mini(pt.size(),NP) if J.cine and not J.titre_ else 0 if J.calme and J.en_jeu else 4 if nuit else NP;tq-=dt
	if tq<0 and not J.combat and not J.cine:
		tq=.1 if pt.size()<N*.5 else .7
		if pt.size()<N and not J.E.any(func(e):return e.vivant and e.pos().distance_to(H)<40):
			var loin:=6.0 if J.t<3 else 19.0;var b=null;var m:=50.0
			if pt.filter(func(p):return p.poste!=null).size()<NP*.6:
				for q in postes:
					if q.pris:continue
					var d:=Vector2(q.x-H.x,q.z-H.z).length();if d>loin and d<m:m=d;b=q
			if b!=null:var p:=cree(b.x,b.z,b.ry);b.pris=true;p.poste=b;p.p.joue("parle" if b.vend else["e_repos","e_repos2","e_repos3","parle"].pick_random(),0,true,al(.85,1.1));p.p.ap.advance(al(0,3))
			else:
				var K:Dictionary=Lieu.donnees().C;var Q:=[]
				for k in K:
					if k=="rives"and randf()>.4:continue
					for i in K[k].size():
						var x:float=K[k][i][0];var z:float=K[k][i][1];var d:=Vector2(x-H.x,z-H.z).length();if d>loin+2 and d<48 and z>-205:Q.append([k,i,x,z])
				if Q.size():
					var q:Array=Q.pick_random();var p:=cree(q[2],q[3],0);p.ch=K[q[0]];p.i=q[1];p.s=1 if randf()<.5 else -1;p.l=al(-.8,.8);p.vm=al(1.0,1.45);p.mar=["p_marche","p_marche2","p_marche3","e_marche"].pick_random();p.p.joue(p.mar,0);p.p.ap.advance(randf());var w:Array=p.ch[clampi(p.i+p.s,0,p.ch.size()-1)];p.p.rotation.y=atan2(w[0]-q[2],w[1]-q[3])
	var pres:V_=null;var pd:=2.5
	for n in range(pt.size()-1,-1,-1):
		var p:V_=pt[n];var o:CorpsE=p.p;var P:=o.position;var d:=Vector2(P.x-H.x,P.z-H.z).length()
		if d>64:libere(p);o.queue_free();pt.remove_at(n);continue
		if(J.combat or J.H.etat=="onde")and d<24 and p.peur<=0 and p.fige<=0:
			p.peur=al(5,8);libere(p);p.poste=null;p.fu=["sprint",5.6] if randf()<.5 else["e_fuite",4.6];o.joue(p.fu[0],.25);if randf()<.4:J.son("cri",P,.4,1.25)
		if p.peur>0:
			p.peur-=dt;o.rotation.y+=angle_difference(o.rotation.y,atan2(P.x-H.x,P.z-H.z))*minf(1,dt*6);_vit(o,p.fu[1]);var x:float=P.x+sin(o.rotation.y)*p.fu[1]*dt;var z:float=P.z+cos(o.rotation.y)*p.fu[1]*dt
			if C.terre(x,z)>.15 and absf(C.terre(x,z)-C.terre(P.x,P.z))<.2:P.x=x;P.z=z
			else:o.rotation.y+=dt*5
			P=C.pousse(P,.3,1.6)[0];P.y=C.sol(P.x,P.z,P.y,.6);if p.peur<=0:o.joue("e_peur",.4);p.fige=6
		elif p.fige>0:
			p.fige-=dt;if p.fige<=0:o.joue("e_repos",.5);p.poste={"ry":o.rotation.y}
		elif p.cause>0 or p.poste!=null:
			o.rotation.y+=angle_difference(o.rotation.y,atan2(H.x-P.x,H.z-P.z) if p.cause>0 else p.poste.ry)*minf(1,dt*3)
			if p.cause>0:
				p.cause-=dt;if p.cause<=0:o.parle_=0;o.joue("e_repos" if p.poste!=null else p.mar,.4)
			o.regard.x=clampf(angle_difference(o.rotation.y,atan2(H.x-P.x,H.z-P.z)),-.9,.9) if d<7 else sin(f*.4+P.x)*.35
		else:
			var q=p.ch[p.i+p.s] if p.i+p.s>=0 and p.i+p.s<p.ch.size() else null
			if q==null:p.s=-p.s;p.i=clampi(p.i,0,p.ch.size()-1)
			else:
				var r:Array=p.ch[clampi(p.i,0,p.ch.size()-1)];var l0:=maxf(.01,Vector2(q[0]-r[0],q[1]-r[1]).length());var D:=Vector2(q[0]+(q[1]-r[1])/l0*p.l-P.x,q[1]-(q[0]-r[0])/l0*p.l-P.z);if D.length()<1:p.i+=p.s
				o.rotation.y+=angle_difference(o.rotation.y,atan2(D.x,D.y))*minf(1,dt*3.5);_vit(o,p.vm);P.x+=sin(o.rotation.y)*p.vm*dt;P.z+=cos(o.rotation.y)*p.vm*dt;P=C.pousse(P,.28,1.6)[0];P.y=C.sol(P.x,P.z,P.y,.6)
			o.regard.x=clampf(angle_difference(o.rotation.y,atan2(H.x-P.x,H.z-P.z)),-.8,.8) if d<6 else 0.0
		o.position=P;if d<pd and p.peur<=0 and p.fige<=0 and p.cause<=0:pd=d;pres=p
		if o==_dit:o.parle_=J.S.bouche() if p.cause>0 else 0.0
		o.maj(dt,d,C)
	var ok:bool=pres!=null and J.libre and not J.cine and not J.combat and J.H.sol and f>tp
	if ok:
		var e:=et.any(func(b):return b.distance_to(Vector2(H.x,H.z))<4.2);var id:="bol" if e else "parle"
		if J.act==null or J.act.has("vie")and J.act.id!=id:J.act={"id":id,"vie":1,"f":func():parle(pr_,e)};J.aide("[F|Agir]  Un bol de soupe" if e else "[F|Agir]  Parler")
		pr_=pres
	elif J.act!=null and J.act.has("vie"):J.act=null;J.aide()
var _dit:CorpsE
func _vit(o:CorpsE,v:float)->void:var c:Dictionary=Base.clips.get(o.nom,{});o.ap.speed_scale=v/absf(c.get("v",v)) if c.get("v",0.0) else 1.0
func parle(p:V_,etal:bool)->void:
	var h=J.H;var P:=p.p.position;J.act=null;J.aide();h.stop();h.p.tourne(atan2(P.x-h.pos().x,P.z-h.pos().z),.2);p.cause=5.5;p.p.joue("parle",.3);_dit=p.p;var bol:bool=etal and h.pv<h.pvm;var q:="Villageoise" if p.femme else "Villageois";var L:=(SOUPE if bol else LIGNES).filter(func(l):return l[0]==q);var k:=q+("s" if bol else "");nl[k]=(int(nl.get(k,randi()%L.size()))+1)%L.size();tp=f+6;J.dit(q,L[nl[k]][1],-1.0,P);if bol:h.pv=h.pvm;h.en=h.enm;J.S.bref("objectif",1)
static func _b(x:float,y:float,z:float,e:=1.0)->Basis:return Basis.from_euler(Vector3(x,y,z)).scaled(Vector3.ONE*e)
func maj(dt:float)->void:
	if dt<=0:return
	f+=dt;gens(dt);demi+=1;var H:Vector3=J.H.pos();var h:Dictionary=J.V.h;var cam:Vector3=J.cam.position;var t:=f;mf.set_shader_parameter("vent",h.get("vent",.6));var nuit:float=h.nuit
	# poules : elles picorent, trottinent, s'ecartent du heros
	var np:=[0,0,0]
	if nuit<=.9:for p in po:
		if Vector2(p.x-cam.x,p.z-cam.z).length_squared()>3600:continue
		var d:=Vector2(p.x-H.x,p.z-H.z)
		if d.length()<2.6:
			p.a=atan2(d.x,d.y)+sin(t*3+p.t)*.5;p.v=2.6;p.t=.5;if not p.cri:p.cri=true;J.son("poule",Vector3(p.x,H.y,p.z),.5)
		else:
			p.t-=dt;if p.t<0:
				p.cri=false;p.t=al(1,4)
				if randf()<.55:p.v=al(.3,.7);p.a=atan2(p.ox-p.x,p.oz-p.z) if Vector2(p.x-p.ox,p.z-p.oz).length()>4 else p.a+al(-1.4,1.4)
				else:p.v=0.0
		if p.v>0:var x:float=p.x+sin(p.a)*p.v*dt;var z:float=p.z+cos(p.a)*p.v*dt;var a:Vector3=C.pousse(Vector3(x,C.terre(x,z),z),.2,.4)[0];p.x=a.x;p.z=a.z
		p.ry+=angle_difference(p.ry,p.a)*minf(1,dt*7);var pic:=0.0 if p.v>0 else maxf(0,sin(t*1.3+p.e*40))*(.5+.5*sin(t*11+p.e*9));ip[p.k].set_instance_transform(np[p.k],Transform3D(_b(pic*.75,p.ry,sin(t*16*p.e)*.09 if p.v>0 else 0.0,p.e),Vector3(p.x,C.terre(p.x,p.z)+(absf(sin(t*16*p.e))*.015 if p.v>0 else 0.0),p.z)));np[p.k]+=1
	for i in 3:ip[i].visible_instance_count=np[i]
	var n:=0
	for p in ca:
		if Vector2(p.x-cam.x,p.z-cam.z).length_squared()>16900:continue
		p.t-=dt;if p.t<0:p.t=al(2,7);p.a=atan2(p.ox-p.x,p.oz-p.z) if Vector2(p.x-p.ox,p.z-p.oz).length()>9 else p.a+al(-1.5,1.5);p.v=al(.05,.4)
		var x:float=p.x+sin(p.a)*p.v*dt;var z:float=p.z+cos(p.a)*p.v*dt
		if C.terre(x,z)<-.35:p.x=x;p.z=z
		else:p.a+=PI*.7;p.t=1.5
		p.ry+=angle_difference(p.ry,p.a)*minf(1,dt*1.6);ic.set_instance_transform(n,Transform3D(_b(sin(t*1.7+p.f)*.04,p.ry,sin(t*1.3+p.f)*.05,1.25),Vector3(p.x,-.02+sin(t*1.9+p.f)*.012,p.z)));n+=1
	ic.visible_instance_count=n;n=0
	# volees : trois groupes qui tournent haut, hirondelles autour du heros
	if nuit<.95:for b in vo:
		if b.g==9:
			if nuit>.8:continue
			var u:float=t*.55+b.f;var r:float=11+6*sin(b.f*3+t*.13);var cx:float=H.x+sin(b.f)*16;var cz:float=H.z+cos(b.f*1.7)*16;var P:=_vol(cx,cz,r,u,b.f,cam);var D:=_vol(cx,cz,r,u+.06,b.f,cam)-P;var e:=atan2(D.x,D.z);var q:=angle_difference(b.ry,e);b.ry=e;b.p=P;iv.set_instance_transform(n,Transform3D(_b(-atan2(D.y,Vector2(D.x,D.z).length()),e,clampf(-q/dt*.18,-1,1),.62),P))
		else:
			var w:=(.05 if b.g else .035)*(1 if b.g%2 else -1);var u:float=t*w+b.g*2.1;var R:float=70+b.g*32;var x:=cos(u)*R+H.x*.35;var z:=sin(u)*R*.8+H.z*.35;var e:=atan2(-sin(u)*signf(w),cos(u)*.8*signf(w));var c:=cos(e);var s:=sin(e);iv.set_instance_transform(n,Transform3D(_b(0,e,-.12*signf(w),1.7),Vector3(x+b.o.z*c+b.o.x*s,46+b.g*9+b.o.y+sin(t*.8+b.i)*.4,z-b.o.z*s+b.o.x*c)))
		n+=1
	iv.visible_instance_count=n;n=0
	# papillons au-dessus des fleurs ; lucioles la nuit
	if nuit<.6:for p in pa:
		if Vector2(p.p.x-H.x,p.p.z-H.z).length()>17:
			for k in 3:
				var a:=al(0,TAU);var r:=al(3,15);var x:=H.x+cos(a)*r;var z:=H.z+sin(a)*r;if J.V.herbe_la(x,z)>.45:p.p=Vector3(x,C.terre(x,z)+.6,z);break
		p.t-=dt;if p.t<0:p.t=al(.5,1.6);p.a+=al(-1.6,1.6);p.y=al(.35,1.3)
		p.p.x+=sin(p.a)*.9*dt;p.p.z+=cos(p.a)*.9*dt;p.p.y+=(C.terre(p.p.x,p.p.z)+p.y+sin(t*7+p.y*20)*.10-p.p.y)*minf(1,dt*3);ib.set_instance_transform(n,Transform3D(_b(-.35,p.a,sin(t*3+p.y*9)*.3,1.15*clampf(p.p.distance_to(cam)-.9,.001,1)),p.p));n+=1
	ib.visible_instance_count=n
	if nuit>.8:
		tl-=dt;if tl<0:
			tl=.05;var a:=al(0,TAU);var r:=al(2,22);var x:=H.x+cos(a)*r;var z:=H.z+sin(a)*r;if J.V.herbe_la(x,z)>.4:J.fx.luciole(Vector3(x,C.terre(x,z)+al(.3,1.6),z),Vector3(al(-.3,.3),al(-.05,.25),al(-.3,.3)))
	_feuilles(dt,cam,h.get("vent",.6))
	if feu!=null:
		var y:=C.terre(feu.x,feu.y);var d:=Vector2(feu.x-cam.x,feu.y-cam.z).length()
		if d<140:for i in 6:
			var a:=al(0,TAU);var r:=sqrt(randf())*3.9;var P:=Vector3(feu.x+cos(a)*r,y+al(.3,4.4),feu.y+sin(a)*r);J.fx.flamme(P,al(1.6,3.4),Vector3(al(-.4,.8),al(1.8,4.4),al(-.4,.4)));if i<2:J.fx.braise(P+Vector3(0,1.5,0),Vector3(al(-1,2.5),al(3,7),al(-1,1)))
	sons(dt)
func _vol(cx:float,cz:float,r:float,v:float,g:float,cam:Vector3)->Vector3:var x:=cx+cos(v)*r;var z:=cz+sin(v*1.31)*r;return Vector3(x,C.terre(x,z)+2.6+1.7*sin(v*2.1+g)+maxf(0,3-Vector2(x-cam.x,z-cam.z).length())*1.2,z)
func _feuilles(dt:float,cam:Vector3,ve:float)->void:
	var T:=not tb.is_empty();var t:=f
	if T:
		tb.t-=dt;if tb.t<0:tb={};T=false
	var tp_:Vector3=tb.p if T else Vector3.ZERO;var tk:float=tb.k if T else 0.0
	# une feuille sur deux par image, deux fois le pas de temps
	var d2:=dt*2
	for i in range(1-(demi&1),NF,2):fp[i]+=fv[i]*dt;if fv[i]!=Vector3.ZERO:fr[i]+=fw[i]*dt
	for i in NF:if (i&1)!=(demi&1):ife.set_instance_transform(i,Transform3D(_b(fr[i].x,fr[i].y,fr[i].z,fe[i]*clampf(ft[i]*2,.001,1)),fp[i]))
	for i in range(demi&1,NF,2):
		var P:=fp[i];var v:=fv[i];ft[i]-=d2
		if T and P.distance_to(tp_)>4.5 and randf()<d2*2.2*tk:var a:=al(0,TAU);var r:=al(.6,2.4);P=tp_+Vector3(cos(a)*r,al(.05,.5),sin(a)*r);v=Vector3(-sin(a)*3,al(1.2,2.8),cos(a)*3);ft[i]=al(4,8);fe[i]=al(.9,1.6)
		elif ft[i]<0 or Vector2(P.x-cam.x,P.z-cam.z).length_squared()>676:var a:=al(0,TAU);var r:=al(2,24);var x:=cam.x+cos(a)*r;var z:=cam.z+sin(a)*r;P=Vector3(x,maxf(C.terre(x,z),0)+al(.5,6.5),z);v=Vector3(0,-.4,0);ft[i]=al(4,11);fe[i]=al(.7,1.3)
		if T:
			var x:=P.x-tp_.x;var z:=P.z-tp_.z;var d:=maxf(.01,sqrt(x*x+z*z));if d<4.2 and P.y-tp_.y<3.4:var q:=(1-d/4.2)*tk;v+=Vector3((-z/d*7-x/d*2.4)*3.4,6.8,(x/d*7-z/d*2.4)*3.4)*q*d2
		var g:=ve*(.5+.5*sin(t*.7+P.x*.1+P.z*.07));v.x+=(.9*g+sin(t*2.3+fr[i].x)*.5-v.x)*d2*1.1;v.z+=(.7*g+cos(t*1.9+fr[i].y)*.5-v.z)*d2*1.1;v.y+=(-.55+sin(t*3.1+fr[i].z)*.28-v.y)*d2*1.4;var y:=maxf(C.terre(P.x,P.z),0)+.03
		if P.y<=y and v.y<=0:P.y=y;v=Vector3.ZERO;ft[i]-=d2
		else:P+=v*dt;fr[i]+=fw[i]*dt
		fp[i]=P;fv[i]=v;ife.set_instance_transform(i,Transform3D(_b(fr[i].x,fr[i].y,fr[i].z,fe[i]*clampf(ft[i]*2,.001,1)),P))
func sons(dt:float)->void:
	ts-=dt;if ts>0:return
	ts=.25;var H:Vector3=J.H.pos();var h:Dictionary=J.V.h;var S:Son=J.S;var e:=1e9
	for q in J.V.D.riv:e=minf(e,(q[0]-H.x)**2+(q[1]-H.z)**2)
	e=sqrt(e);var R:Dictionary=Lieu.donnees().roue;var ca_:=Vector2(H.x+73.5,H.z+272).length();var mo:=Vector2(R.x-H.x,R.z-H.z).length();S.nature(.35+.4*float(h.get("vent",.6))+(.3 if H.y>30 else 0.0),maxf(0,1-e/34)**2+.7*maxf(0,1-mo/16),maxf(0,1-ca_/115)**2)
	var p:=func(k:float)->bool:return randf()<k*.25
	var ou:=func(r:float)->Vector3:var a:=randf()*TAU;return H+Vector3(cos(a)*r,2,sin(a)*r)
	if h.nuit<=.8:
		if not J.combat and p.call(.42):J.son("oiseau%d"%(randi()%4),ou.call(al(8,24)),.6)
	else:
		if p.call(1.6):J.son("grillon",ou.call(al(6,18)),.35)
		if e<26 and p.call(.35):J.son("grenouille",ou.call(al(6,16)),.6*(1-e/26))
	if J.H_=="aube" and p.call(.05):J.son("coq",ou.call(30),.8)
	if mo<14 and p.call(1.1):J.son("moulin",Vector3(R.x,H.y,R.z),.5)
	if feu!=null and p.call(3.0):J.son("feu",Vector3(feu.x,H.y,feu.y),1)
	for q in pt:if q.poste!=null and q.peur<=0 and not J.combat and randf()<.02 and q.position.distance_to(H)<13:J.son("bavarde",q.position,.5,1.25 if q.femme else 1.0)
