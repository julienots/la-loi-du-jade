# L'histoire et la vallee ouverte : chaque etape est une suite d'attentes, reprise au dernier point sur en cas de defaite
class_name Histoire extends Node3D
const D:="Duan";const K:="Kai";const L:="Lan";const M:="Mei";const G:="Gao";const HM:="Homme de main";const VS:="Vieux Shen"
static var FRONTS:={"port":{"n":"L’embarcadère","s":"Les caisses d’armes","x":119.0,"z":96.0},"marche":{"n":"Le marché du pont","s":"Les familles rançonnées","x":47.0,"z":4.0},"riz":{"n":"Les rizières","s":"Le comptable de Gao","x":-166.0,"z":104.0},"carriere":{"n":"La carrière","s":"Les cuves","x":190.0,"z":-162.0}}
const SUITE:=["gris","matin","soir","lune","lune"]
# pages du cahier de Lan : x, z, toit ou sol, texte
const PAGES:=[[-158,-76,1,"Les gens d’ici disent que l’herbe garde la trace de ceux qui passent. J’ai mis dix ans à comprendre que c’était une menace pour les uns, et une promesse pour les autres."],[-40,112,0,"Mei a marché aujourd’hui. Trois pas, dans l’herbe, vers son père. Il n’a pas bougé. Il avait peur de la faire tomber."],[40,-3,0,"Au marché, tout le monde paie. Personne ne dit à qui. On baisse les yeux, et on rend la monnaie."],[104,-40,1,"L’auberge est vide tous les soirs, et pourtant elle gagne de l’argent. C’est exactement ce qu’on lui demande."],[178,-150,0,"Un gamin de la carrière accepte de parler. Il a quinze ans. Il s’appelle Kai. Il tremblait, mais il est venu."],[112,103,0,"Caisse sept, caisse douze, caisse trente. Toujours la même barque, toujours à la nuit tombée."],[-62,-232,0,"Duan grave les noms des morts des autres. Un jour, je lui demanderai s’il a déjà pensé au sien."],[-186,128,0,"Ils ont pris la récolte des Shen. Toute la récolte. Il a dit merci, parce qu’ils lui laissaient la maison."],[207,4,0,"C’est ici que je l’ai vu la première fois. Il portait dix anneaux, et il n’avait personne à qui parler."],[146,118,1,"Si le cahier part demain, je veux être à la maison ce soir. Tous les trois. La soupe, la lampe, et rien d’autre."]]
var J;var H;var etape:=0;var point:="";var cle:="";var occ:="";var forme:=false;var pasH:=Callable();var tenir:=Callable();var Pp:=[];var pg:MultiMeshInstance3D;var fa:=[];var mei;var W:Dictionary;var nca:=0;var gi=null;var tinc:=30.0;var tm:=0.0;var ok_:=false;var x0_:=1200.0;var idx:=0;var luit:=false
func T(x:float,z:float)->float:return J.C.terre(x,z)
func S(x:float,z:float)->Vector3:return Vector3(x,T(x,z),z)
func _init(j)->void:
	J=j;H=J.H;W=Lieu.donnees().dojo
	for k in FRONTS:FRONTS[k].y=T(FRONTS[k].x,FRONTS[k].z)
	var q:=PlaneMesh.new();q.size=Vector2(.31,.42);q.orientation=PlaneMesh.FACE_Z;q.subdivide_width=8;q.subdivide_depth=12;var m:=ShaderMaterial.new();m.shader=Shader.new();m.shader.code="shader_type spatial;render_mode cull_disabled;uniform sampler2D t:source_color,filter_linear_mipmap_anisotropic;varying float s;void vertex(){float x=VERTEX.x/.155,y=VERTEX.y/.21,a=float(INSTANCE_ID)*2.1;VERTEX.z+=.030*x*x+.022*sin(y*2.1+x)+.05*max(0.,x*.6+y*.8-.75)+(.014*sin(TIME*3.1+VERTEX.y*14.+a)+.010*sin(TIME*4.7+VERTEX.x*17.+a))*(.4+abs(VERTEX.y)*4.);NORMAL=normalize(vec3(-x*.35,-cos(y*2.1+x)*.2,1.));}void fragment(){vec4 c=texture(t,UV);if(c.a<.5)discard;ALBEDO=c.rgb;ROUGHNESS=.86;EMISSION=c.rgb*vec3(1.,.76,.45)*.12;}";m.set_shader_parameter("t",load("res://tex/feuillet.png"))
	var mm:=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=q;mm.instance_count=10;pg=MultiMeshInstance3D.new();pg.multimesh=mm;pg.material_override=m;pg.custom_aabb=AABB(Vector3(-400,-50,-400),Vector3(800,300,800));pg.visible=false;add_child(pg)
	for p in PAGES:Pp.append(Vector3(p[0],J.C.sol(p[0],p[1],90,1),p[1]) if p[2] else J.libre_la(p[0],p[1],T(p[0],p[1]),.6))
	# faisceau de lumiere au-dessus des lieux importants
	var cy:=CylinderMesh.new();cy.top_radius=.55;cy.bottom_radius=.9;cy.height=60;cy.radial_segments=24;cy.rings=1;cy.cap_top=false;cy.cap_bottom=false
	for i in 5:
		var o:=MeshInstance3D.new();o.mesh=cy;var s:=ShaderMaterial.new();s.shader=Shader.new();s.shader.code="shader_type spatial;render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;uniform vec3 c=vec3(1.,.55,.18);varying float h;void vertex(){h=VERTEX.y/60.+.5;}void fragment(){float f=pow(abs(dot(normalize(NORMAL),VIEW)),1.6);ALBEDO=(c*f*pow(1.-h,3.)*.42*clamp((length(VERTEX)-5.)/22.,0.,1.))*expo;}";o.material_override=s;o.visible=false;o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(o);fa.append(o)
func marques()->Array:
	if not J.ville or etape<3:return[]
	if etape!=3 or occ!=""or forme:return pages_m()
	var r:=[]
	for k in FRONTS:if not J.sauve_.fronts.has(k):var z:Dictionary=FRONTS[k].duplicate();z.c=Color("ff5a3c");r.append(z)
	if r.is_empty():r.append({"x":91.0,"y":T(91,-208),"z":-208.0,"c":Color("ff2a1c")})
	return r+pages_m()
func pages_m()->Array:
	var r:=[];var P:Vector3=H.pos()
	for i in 10:var p:Vector3=Pp[i];if not J.sauve_.pages.has(i)and Vector2(p.x-P.x,p.z-P.z).length()<75:r.append({"x":p.x,"y":p.y-1.6,"z":p.z,"c":Color("f4efe6"),"p":1,"i":i,"min":1000.0})
	return r
# ---------- lancement et reprise
func lance(e:int,pt:="")->void:
	J.run+=1;var r:int=J.run;J.nettoie();_range();H.etat="libre";H.p.joue("repos",.1);H.p.tient("");J.pause_choix=false;etape=e;point=pt;forme=false;J.vie.feu=null
	if cle!=str(e)+pt:J.clem=1.0
	occ="";J.sauve_.etape=maxi(J.sauve_.etape,e);J.sauve();J.aide();J.objectif();J.hud.lettre="";H.pv=H.pvm;H.sang=0;H.en=H.enm;J.libre=false;J.cine=false;J.plan_=null;J.passe=false;J.S.tais()
	match e:
		0:await legende(pt)
		1:await retour(pt)
		2:await auberge(pt)
		3:await ville(pt)
		4:await forteresse(pt)
		5:await apres(pt)
	if J.run==r and e<5 and e!=3:lance(e+1)
func reprend()->void:
	var k:=str(etape)+(point if point!=""else occ);J.clem=maxf(.45,J.clem-.18) if cle==k else .86;cle=k;J.nc=1;J.noir=1;J.nv=9
	if etape==3 and occ!="":lance(3,occ)
	else:lance(etape,point)
# remet tout en ordre quand une etape est coupee en plein geste
func _range()->void:
	pasH=Callable();tenir=Callable();H.a.lent=1;H.a.retenu=false;J.cmd.qte=false;J.qte=false;for s in["L","R"]:H.p.mains[s].w=0.0
	H.p.regard=Vector2.ZERO;H.p.remove_meta("tete") if H.p.has_meta("tete") else null;H.p.tient("")
	for d in H.a.d:if d.etat=="boite"or d.etat=="orbe":H.a.tout_bras();break
func vers(a,x:float,z:float,v:=1.4,g:="marche")->void:
	a.joue(g,.25);a.piste.vit=v/absf(a.piste.c.get("v",v));a.bouge=func(dt:float):
		var P:Vector3=a.position;var d:=Vector2(x-P.x,z-P.z);var l:=d.length()
		if l<.12:a.bouge=Callable();a.joue("calme",.3);return
		a.rotation.y+=angle_difference(a.rotation.y,atan2(d.x,d.y))*minf(1,dt*8);d=d/l*minf(l,v*dt);P.x+=d.x;P.z+=d.y
		if J.ville:P.y=J.C.sol(P.x,P.z,P.y+.4,1.2)
		a.position=P
	await J.attend(func():return not is_instance_valid(a)or not a.bouge.is_valid()or J.passe)
	if is_instance_valid(a)and a.bouge.is_valid():a.bouge=Callable();a.position=Vector3(x,J.C.sol(x,z,a.position.y+.4,1.2) if J.ville else 0.0,z);a.joue("calme",0)
# le heros marche tout seul pendant une scene ; il s'arrete quand on le lui dit
func marche(x:float,z:float,v:=1.35)->void:
	H.p.joue("marche",.35);H.p.piste.vit=v/H.p.piste.c.v;pasH=func(dt:float):
		var P:Vector3=H.pos();var d:=Vector2(x-P.x,z-P.z);var l:=d.length()
		if l<.1:pasH=Callable();H.p.joue("repos",.35);return
		H.p.rotation.y+=angle_difference(H.p.rotation.y,atan2(d.x,d.y))*minf(1,dt*5);d=d/l*minf(l,v*dt);P.x+=d.x;P.z+=d.y
		if J.ville:P.y=J.C.sol(P.x,P.z,P.y+.4,1.2)
		H.p.position=P
func dist(x:float,z:float)->float:return Vector2(H.pos().x-x,H.pos().z-z).length()
func pres(x:float,z:float,r:=2.2)->void:await J.attend(func():return dist(x,z)<r and not J.cine)
# action contextuelle : attend que le joueur valide au bon endroit
func agir(x:float,y:float,z:float,txt:String,r:=1.9)->void:
	ok_=false;await J.attend(func():
		var p:bool=dist(x,z)<r and absf(H.pos().y-y)<2.5 and J.libre and not J.cine
		if p and J.act==null:J.act={"f":func():ok_=true,"id":"agir"};J.aide("[F|Agir]  "+txt)
		elif not p and J.act!=null and J.act.id=="agir":J.act=null;J.aide()
		return ok_)
	J.act=null;J.aide()
func combat(g:Dictionary,txt:="")->void:
	if txt!="":J.objectif(txt)
	await J.attend(func():return J.reste(g)==0)
	J.objectif()
func noir(f:Callable)->void:
	if J.nc==0 and J.en_jeu and H.etat!="mort":
		if J.plan_!=null:J.plan_=null;await f.call();J.pk=1;J.pkc=0;J.pkd=1.1;J.libre=true;return
		await J.passage(f);return
	J.libre=false;await J.fondu(1,.5);await f.call();await J.dodo(.15);J.nc=0;J.nv=1/.8;J.libre=true
# position dehors : x, z, cap, heure
func dehors(x:float,z:float,ry:float,h:="",arme:=true)->void:
	J.nettoie();if h!="" and J.H_!=h:J.heure(h)
	J.lieu("");H.armer(arme);H.place(Vector3(x,J.C.sol(x,z,T(x,z)+.6,1),z),ry);J.libre=true;cap(ry)
func cap(ry:float,cp:=.10)->void:J.cy=ry;J.cp=cp;J.raz=true
# plan de camera dont les hauteurs partent du sol
func vue(a:Array,b:Array,d:float,o:={})->void:
	var f:=func(p):return Vector3(p[0],T(p[0],p[2])+p[1],p[2])
	var q:=o.duplicate();for k in["a2","b2"]:if q.has(k):q[k]=f.call(q[k])
	J.plan(f.call(a),f.call(b),d,q)
func dj(a:float,b:float)->Vector3:var c:=cos(W.ry);var s:=sin(W.ry);var x:float=W.x+a*c+b*s;var z:float=W.z-a*s+b*c;return Vector3(x,T(x,z),z)
func dc(a:float,h:float,b:float)->Array:var q:=dj(a,b);return[q.x,h,q.z]
func geste_(p,n:String,f:=.18,o:={})->void:var q:=o.duplicate();q.force=true;p.joue(n,f,q)
# ---------- 0. la legende, puis dix ans de paix
func legende(pt:String)->void:
	if pt=="":
		J.nc=1;J.noir=1;J.nv=9;dehors(262,11,-PI/2-.2,"aube");J.calme=true
		await J.scene(func():
			await J.dodo(.4);J.nc=0;J.nv=.45;vue([-30,46,150],[10,6,-20],15,{"a2":[24,38,120],"f":46});await J.dit(L,"On raconte qu’un homme est venu prendre cette vallée, avec dix anneaux et pas un seul ami.",4.6);await J.dodo(.6);await J.dit(L,"C’est vrai. J’étais là.",2.6);await J.dodo(.5);vue([256.6,1.1,8.4],[262,1.3,11],7,{"a2":[257.4,1.3,9.0],"f":36});marche(256,10.6,1.3);J.titre_lieu("La vallée cachée","Dix ans plus tôt");await J.dodo(3.4);pasH=Callable()
		)
		J.cy=-PI/2;J.objectif("Traverse la forêt de bambous",212,T(212,1.5),1.5);J.aide("[ZQSD|Manche gauche] marcher     [Souris|Glisser à droite] regarder");J.apres(7,func():J.aide("[Maj|Pouce hors du cercle] trotter, plus loin : courir     [Espace|Saut] sauter");J.apres(6,func():J.aide()));await pres(214,1.5,5.5);H.stop();J.aide()
	if pt==""or pt=="duel":
		if pt!="":dehors(211.5,1.6,-PI/2,"aube");J.nc=0;J.nv=1
		point="duel";J.calme=true;var l:=Danseuse.new(J,205.6,1.0,PI/2);H.va("libre");H.p.joue("repos",.3)
		await J.scene(func():
			H.place(S(210.8,1.5),-PI/2);vue([213.4,1.75,3.6],[206,1.2,.9],6,{"a2":[212.8,1.7,3.3],"f":38});await J.dodo(1.4);await J.dit(L,"La vallée est fermée.",1.8);vue([207.4,1.5,-.4],[210.8,1.5,1.5],5,{"a2":[207.8,1.5,-.1],"f":32});await J.dit(D,"Aucune porte ne m’a jamais résisté.",2.4);vue([208.4,1.55,2.3],[205.6,1.42,1.0],7,{"a2":[208.1,1.55,2.1],"f":32});await J.dit(L,"Je n’ai pas parlé d’une porte.",2.2);await J.dit(L,"Tu marches sur l’herbe sans la regarder. Les gens comme toi, on les reconnaît à ça.",4)
		)
		J.cy=-PI/2;J.regarde_lan=l;J.objectif("Frappe, si tu y arrives");J.aide("[Clic gauche|Frapper] frapper");await l.passe(1,4);J.aide()
		await J.radio([[L,"Trop dur. Tu tapes comme on ferme un poing.",2.4]]);J.objectif("Accompagne ses gestes");J.aide("[E|Garde] maintenu : au moment où elle frappe, laisse passer sa force");await l.passe(2,3);J.aide()
		await J.radio([[L,"Voilà. Là, tu m’as écoutée.",2.2],[D,"Je n’ai pas l’habitude.",1.8]]);J.objectif("Lance tes anneaux");J.aide("[Clic droit|Doigt] maintenu : pointe l’index, les anneaux suivent. Relâche : ils reviennent.");await l.passe(3,5);J.aide();J.objectif();J.regarde_lan=null;if H.guide:H.lache_guide()
		await J.dodo(.9)
		# elle le retourne d'un geste ; les dix anneaux tombent dans l'herbe
		await J.scene(func():
			var X:=208.0;var Z:=1.4;H.place(S(X,Z),-PI/2);l.etat="garde";l.p.position=S(X-1.25,Z);l.p.rotation.y=PI/2;H.p.joue("garde",.1);vue([X-.4,1.35,Z+3.5],[X-.6,1.12,Z],3,{"a2":[X-.2,1.25,Z+3.1],"f":42});await J.dodo(.5);geste_(H.p,"coup2",.1);await J.dodo(.16);J.ralenti(.35,1.6);geste_(l.p,"onde",.08,{"vit":1.3});l.feuilles(2.4);await J.dodo(.28);geste_(H.p,"e_vole",.1);J.herbe_onde(S(X,Z),4);J.son("onde",S(X,Z),1);J.secoue(.25)
			var sol:=func(i:int)->Transform3D:
				var a:=i*2.399;var r:=.55+.17*sqrt(i)*1.9;var u:=X+.9+cos(a)*r;var w:=Z+sin(a)*r;return Transform3D(Basis.from_euler(Vector3(.16*sin(i*5),i*1.7,0)),Vector3(u,T(u,w)+.06,w))
			H.a.range_(sol);for i in 10:J.son("ricochet",S(X,Z),.25,.8+i*.05)
			await J.dodo(1.5);vue([X+2.7,.55,Z+1.5],[X+.8,.25,Z],5,{"a2":[X+2.3,.5,Z+1.3],"f":36});H.place(S(X+.6,Z),-PI/2);geste_(H.p,"genou",0);await J.dodo(2.6)
			vue([X-.1,1.12,Z+1.7],[X+.42,1.08,Z],5,{"a2":[X-.2,1.12,Z+1.55],"f":33});await J.dit(D,"Personne ne m’avait jamais mis à terre.",2.8);l.p.joue("calme",.4);vue([X+1.2,.95,Z+.75],[X-1.2,1.4,Z],9,{"a2":[X+1.05,1.0,Z+.65],"f":34});await J.dit(L,"Je ne t’ai pas mis à terre. Tu es tombé tout seul. Tu portais trop lourd.",4.2);await J.dit(L,"Regarde. L’herbe plie, et elle se relève. Toi, tu tiens, ou tu casses.",4.4);vue([X-.75,1.12,Z+1.35],[X+.45,1.12,Z],4,{"f":31});await J.dodo(.8);await J.dit(D,"Apprends-moi.",2);vue([X+3.4,2.1,Z+3.2],[X-.2,.9,Z],7,{"a2":[X+4.6,3.4,Z+4.4],"f":42});await J.dit(L,"Alors laisse-les où ils sont. Et lève-toi.",3.2);await J.fondu(1,1.4)
		)
		pt="dojo";point=pt
	if pt=="dojo":
		var q0:=dj(0,14.2);var ry:float=W.ry+PI;dehors(q0.x,q0.z,ry,"jour",false);H.a.tout_bras();J.calme=true;var m0:=dj(1.5,14.3);var me:=J.acteur("mei",m0.x,m0.y,m0.z,ry,"garde") as Corps
		await J.scene(func():
			J.nc=0;J.nv=.6;vue(dc(-9,4.2,24),dc(0,2.2,6),7,{"a2":dc(-6.4,3.4,21.5),"f":46});J.titre_lieu("Dix ans plus tard","Val-Cendre, le dojo");await J.dodo(4.4);vue(dc(3.6,1.05,11.4),dc(1.1,.95,14.3),7,{"a2":dc(3.2,1.05,11.8),"f":36});await J.dit(M,"Papa, regarde ! Je tiens, là, je tiens !",2.6);await J.dit(D,"Tu tiens trop. Laisse tes épaules descendre.",2.6);await J.dit(M,"Maman dit que tu étais l’homme le plus fort du monde.",3);vue(dc(-1.9,1.55,11.9),dc(.1,1.45,14.2),5,{"a2":dc(-1.6,1.55,12.2),"f":32});await J.dit(D,"Elle dit ça pour rire.",1.9);vue(dc(2.7,1.0,12.7),dc(1.5,1.0,14.3),4,{"f":30});await J.dit(M,"Elle ne riait pas.",2)
		)
		await J.scene(func():
			vue(dc(.8,1.7,9.2),dc(.8,1.0,14.2),30,{"a2":dc(1.9,1.4,9.6),"f":44})
			for f in[["bouclier","Montre-lui : la garde"],["onde","Montre-lui : la vague"],["lourd","Montre-lui : le grand coup de pied"]]:
				var b:bool=f[0]=="bouclier";J.objectif(f[1]);await geste(f[1],9);geste_(H.p,f[0],.2,{"vit":.8 if b else 1.0});J.son("geste",H.pos(),.9);await J.dodo(.38);geste_(me,f[0],.2,{"vit":.8 if b else .96});J.son("geste",me.position,.5,1.4);await J.dodo(1.0 if b else 1.35);H.p.joue("garde",.35);me.joue("garde",.35);await J.dodo(.35)
			J.objectif();var q:=dj(-1.6,10.4);J.acteur("lan",q.x,q.y,q.z,W.ry+.2);H.p.joue("repos",.3);me.joue("calme",.3);vue(dc(2.6,1.45,15.9),dc(-1.5,1.35,10.4),8,{"a2":dc(2.3,1.45,15.5),"f":36});await J.dit(L,"Elle a ton équilibre, et mon caractère.",2.8);await J.dit(D,"Alors on est perdus.",2);await J.dit(M,"On va au pré ? Je me cache, et toi tu comptes. Et tu triches pas !",3.6);await J.fondu(1,.7)
		)
	if pt=="dojo"or pt=="pre":
		# cache-cache dans les hautes herbes : on ne la voit pas, on voit l'herbe bouger
		point="pre";var X:=-40.0;var Z:=110.0;dehors(X-13,Z-4,1.3,"soir",false);J.calme=true;J.titre_lieu("Le pré de Lan","L’herbe garde la trace de ceux qui passent");J.nc=0;J.nv=.8;var me:=J.acteur("mei",X+6,T(X+6,Z+5),Z+5,0,"sprint",.94) as Corps;var t0:float=J.t;var s_:={"b":Vector2(X+8,Z+8),"tb":0.0,"ri":2.0}
		me.bouge=func(dt:float):
			var P:=me.position;var hp:Vector3=H.pos();var d:=Vector2(P.x-hp.x,P.z-hp.z).length();s_.tb-=dt
			if s_.tb<0 or s_.b.distance_to(Vector2(P.x,P.z))<1:
				s_.tb=1.6+randf()*1.8;var m:=-1.0
				for k in 10:var c:=Vector2(X,Z)+Vector2.from_angle(randf()*TAU)*(4+randf()*10);var q:=c.distance_to(Vector2(hp.x,hp.z))+randf()*4;if q>m:m=q;s_.b=c
			var fat:=maxf(0,1-(J.t-t0)/46);var v:=3.4+1.7*fat if d<7 else 2.4 if d<12 else 0.0;me.joue("e_course" if v>2.6 else "e_avance" if v>0 else "e_garde",.25)
			if v>0:
				var a:=atan2(s_.b.x-P.x,s_.b.y-P.z);me.rotation.y+=angle_difference(me.rotation.y,a)*minf(1,dt*6);me.piste.vit=v/absf(me.piste.c.get("v",v));var xa:=P.x;var za:=P.z;P.x+=sin(me.rotation.y)*v*dt;P.z+=cos(me.rotation.y)*v*dt;P=J.C.pousse(P,.3,1)[0];P=J.C.pente(P,Vector3(xa,P.y,za))[0];J.traces.append([P,.42,1.0])
			P.y=T(P.x,P.z)-(.10 if v>3 else .34);me.position=P;s_.ri-=dt;if s_.ri<0 and d<14:s_.ri=5+randf()*4;J.S.rire(P,1-d/18)
		J.objectif("Trouve Mei dans les herbes hautes");J.aide("Regarde où l’herbe bouge. [Maj|Pouce hors du cercle] trotter, plus loin : courir");J.apres(8,func():J.aide());await J.attend(func():return J.t-t0>5 and me.position.distance_to(H.pos())<1.55 or J.t-t0>120);me.bouge=Callable();J.objectif();J.aide()
		await J.scene(func():
			var P:=me.position;var Q:Vector3=H.pos();var y:=atan2(P.x-Q.x,P.z-Q.z);var s:=sin(y);var c:=cos(y);me.position=S(Q.x+s*1.15,Q.z+c*1.15);H.p.rotation.y=y;me.rotation.y=y+PI;me.joue("calme",.3);H.p.joue("genou",.6);vue([Q.x+s*.6+c*2.5,1.15,Q.z+c*.6-s*2.5],[Q.x+s*.6,.85,Q.z+c*.6],9,{"a2":[Q.x+s*.6+c*2.2,1.05,Q.z+c*.6-s*2.2],"f":38});await J.dit(M,"C’est pas juste ! Comment tu m’as trouvée ?",2.6);await J.dit(D,"L’herbe. Elle garde la trace de ceux qui passent.",3.2);await J.dit(M,"Pour toujours ?",1.8);vue([Q.x+s*2.0+c*.7,1.15,Q.z+c*2.0-s*.7],[Q.x,.95,Q.z],6,{"f":32});await J.dit(D,"Un moment. Après, elle se relève.",3);await J.dodo(.5);await J.dit(L,"À table, tous les deux !",2);await J.dit(M,"Le dernier arrivé lave les bols !",2.4);await J.fondu(1,1)
		)
		pt="soir";point=pt
	# le soir, la soupe, la promesse
	var X:=1200.0;J.nettoie();J.heure("nuit");J.lieu("atelier");J.lieux.atelier.neuf();H.armer(false);J.calme=true;var p:Dictionary=J.lieux.atelier.portes[0];p.cib=0;p.o=0;H.place(Vector3(X+3.2,0,-2.3),PI*.85);cap(PI*.8);J.noir=1;var la:=J.acteur("lan",X+.6,0,-1.2,1.9) as Corps;J.acteur("mei",X-2.6,0,-.7,0,"genou");J.nc=0;J.nv=.7;J.libre=true
	await J.scene(func():
		J.titre_lieu("La maison","Ce soir-là");J.plan([X-5.5,2.2,4.6],[X+1,1.1,-1.4],6.5,{"a2":[X-3.4,1.9,3.8],"f":46});await J.dodo(4.0);H.p.rotation.y=-1.9;H.p.joue("repos",.2);J.plan([X+1.9,1.62,-.1],[X+3.2,1.42,-2.3],5,{"a2":[X+1.75,1.6,-.4],"f":34});await J.dit(L,"Tu as encore de la pierre dans les cheveux.");await J.dit(D,"C’est elle qui s’accroche.");J.plan([X-1.3,1.25,1.6],[X-2.6,.75,-.7],6,{"a2":[X-1.6,1.15,1.2],"f":36});await J.dit(M,"Papa, pourquoi tu mets un éclat de jade sur toutes les tombes ?",3);await J.dit(D,"Parce que le jade ne plie pas. Il tient, ou il casse. C’est sa loi.",3.8);J.plan([X+4.3,.85,-.1],[X+5.35,.2,1.15],7,{"a2":[X+4.5,.75,.1],"f":36});await J.dit(M,"Et la boîte, sous la grande pierre ? Elle s’ouvre quand ?",3);await J.dit(D,"Jamais.",1.7);await J.dit(L,"Il l’a fermée le jour où il m’a dit oui.",2.8);J.plan([X+2.6,1.6,-2.1],[X+.6,1.38,-1.2],5,{"f":32,"a2":[X+2.4,1.6,-1.95]});await J.dit(M,"Moi, je préfère l’herbe.",2.2);await J.dit(L,"Moi aussi, mon cœur.",2)
	)
	J.cy=-1.9;J.objectif("Parle à Lan",X+.6,0,-1.2);await agir(X+.6,0,-1.2,"Parler à Lan",2.1);H.p.rotation.y=atan2(X+.6-H.pos().x,-1.2-H.pos().z);la.rotation.y=atan2(H.pos().x-X-.6,H.pos().z+1.2)
	await J.scene(func():
		var a:Vector3=H.pos();var s:=la.position;var q:=Vector3(a.x-s.x,0,a.z-s.z).normalized()
		var A:=func():J.plan([a.x+q.x*.5-q.z*.65,1.72,a.z+q.z*.5+q.x*.65],[s.x,1.42,s.z],7,{"f":34})
		var B:=func():J.plan([s.x-q.x*.5+q.z*.65,1.6,s.z-q.z*.5-q.x*.65],[a.x,1.5,a.z],6,{"f":32})
		A.call();await J.dit(L,"J’ai tout écrit. Les noms, les caisses, les dates. Demain, le cahier part pour la ville.",4);B.call();await J.dit(D,"Gao le saura.",1.7);A.call();await J.dit(L,"Gao le sait déjà.",2);await J.dodo(.7);await J.dit(L,"S’il m’arrive quelque chose, la boîte reste fermée. Promets-le.",3.4);B.call();await J.dit(D,"Il ne t’arrivera rien.",2);A.call();await J.dit(L,"Ce n’est pas ce que je t’ai demandé.",2.4);B.call();await J.dodo(1.2);await J.dit(D,"Je te le promets.",2.4);await J.dodo(.8);await J.fondu(1,1.2)
	)
# ---------- 1. la livraison, la fumee, puis la boite
func lum(l:Array,net:=false)->void:J.lampes.pose(l,1.0,net)
func retour(pt:String)->void:
	var X:=1200.0
	if pt=="":
		dehors(-122.5,48.4,1.9,"couchant",false);J.nc=0;J.nv=.8;J.libre=true;J.calme=true;J.titre_lieu("La livraison","Le lendemain soir");J.objectif("Porte la petite stèle au passeur, sur la rive",-1,T(-1,91),91);var sh:=J.acteur("ancien",-1,T(-1,91),91,-1.9,"e_repos") as Corps;J.aide("[Maj|Pouce hors du cercle] trotter, plus loin : courir");J.apres(6,func():J.aide());await pres(-1,91,3.4);H.stop()
		await J.scene(func():
			var x:=-2.7;var z:=90.2;H.place(S(x,z),1.1);sh.rotation.y=1.1+PI;vue([-5.2,1.7,93.4],[-1.6,1.2,90.7],7,{"a2":[-4.7,1.65,92.9],"f":38});await J.dit(VS,"Elle est belle, ta pierre. Mon frère aurait trouvé quelque chose à redire. Il trouvait toujours.",4.6);await J.dit(D,"Sa place est prête, sous l’érable.",2.4);vue([-3.5,1.62,91.9],[-1,1.42,91],5,{"f":30,"a2":[-3.3,1.6,91.7]});J.vie.feu=Vector2(-119,62);await J.dodo(.7);await J.dit(VS,"Duan… C’est chez toi, ça, la fumée ?",2.8);J.calme=false;H.p.rotation.y=atan2(-120-x,58-z);vue([-40,13,96],[-119,13,62],5,{"a2":[-44,15,94],"f":36,"b2":[-119,16,62]});await J.dodo(2.6);var k:=J.acteur("kai",-14,T(-14,82),82,1,"sprint") as Corps;vers(k,-4.3,89.4,5.4,"sprint");vue([-1.9,1.75,87.6],[-7.5,1.25,86.6],2.5,{"f":40,"a2":[-2.0,1.66,88.0],"b2":[-4.3,1.22,89.4]});await J.dit(K,"Monsieur Duan ! Les Crocs Noirs ! Ils sont chez vous ! Courez !",3);J.secoue(.12)
		)
		J.objectif("RENTRE",-124,T(-124,50),50);J.cy=atan2(-124-H.pos().x,50-H.pos().z);J.vie.feu=Vector2(-119,62);await pres(-124,50,5.5);pt="nuit";point=pt
	J.libre=false
	if J.nc>0:await J.fondu(1,.35)
	else:await J.serre()
	J.nettoie();J.vie.feu=null;if J.H_!="nuit":J.heure("nuit")
	J.lieu("atelier");J.pkc=0;J.pk=0;J.nc=1;J.noir=1;J.calme=true;H.armer(false);var A=J.lieux.atelier;A.neuf();A.portes[0].cib=1;A.portes[0].sens=-1;A.portes[0].o=1;H.place(Vector3(X+2,0,4.3),PI);lum([[X-2.6,.55,1.9,[1,.38,.12],3.2],[X+2,2.4,7,[.45,.55,.9],5],[X-6.4,1.4,-5,[1,.45,.2],1.6]],true)
	if pt=="nuit":
		await J.scene(func():
			await J.dodo(.5);J.nc=0;J.nv=.5;J.plan([X+4.6,2.5,-3.4],[X+1.6,1,4],6,{"a2":[X+3.8,2.2,-2.4],"f":44});await J.dodo(3.4);J.plan([X-1.2,.5,3.2],[X-2.7,.35,1.6],4.5,{"a2":[X-1.4,.42,2.9],"f":38});await J.dodo(3.2);await J.dit(D,"Lan…",2.2);var me:=J.acteur("mei",X-6.5,0,1.6,1.6,"e_peur") as Corps;J.plan([X-3.3,1.25,3.1],[X-6.3,.85,1.8],6,{"a2":[X-3.7,1.2,2.9],"f":38});await J.dit(M,"Maman a dit de ne pas bouger. Alors je n’ai pas bougé.",4);H.place(Vector3(X-1.2,0,1.9),-PI/2);await vers(me,X-2.2,2,1.5);me.rotation.y=PI/2;H.p.joue("genou",.5);J.plan([X-2.4,1.5,4.9],[X-1.7,.9,1.9],6,{"f":34,"a2":[X-2.1,1.4,4.6]});await J.dodo(3.5);await J.dit(D,"Tu as bien fait. Tu as très bien fait.",3.6);await J.dit(M,"Elle dort ?",2.6);await J.dodo(2.4);await J.fondu(1,1);J.renvoie(me)
		)
		point="boite"
	await boite(A);lum(A.L);A.portes[0].sens=1;A.portes[0].cib=0;_range()
# le joueur fait le geste lui-meme ; sans reponse, Duan finit par le faire
func geste(txt:String,d:=7.0)->void:
	if J.passe:return
	J.qte=true;J.cmd.qte=true;J.aide("[F|Touche l’écran]  "+txt);var f:float=J.t+d;await J.attend(func():return J.passe or J.cmd.presse("agir")or J.cmd.presse("frappe")or J.cmd.presse("saut")or J.t>f);J.cmd.qte=false;J.qte=false;J.cmd.f.clear();J.aide()
func ton(o:Dictionary)->void:J.S.ton(o)
func bruit(o:Dictionary)->void:J.S.bruit(o)
func boite(A)->void:
	var X:=1200.0;var p:Corps=H.p;var B:Coffre=A.coffre;var Gv:Gravure=A.grav;var nid:=B.nid;var bougie:=[X+4.7,.62,.75,[1,.68,.42],2.4];var lune:=[X+3.2,2.6,-3.2,[.36,.52,1.0],10];var fil:=[X+7.5,2.3,-.6,[.30,.45,.95],7];var sx:=X+6.6
	var main:=func(s:String,x:float,y:float,z:float,w:=1.0,v:=6.0):p.main(s,Vector3(x,y,z),w,v)
	var libre:=func():p.mains.L.w=0.0;p.mains.R.w=0.0
	await J.scene(func():
		J.nc=1;J.nv=9;await J.dodo(.5);A.portes[0].cib=0;A.portes[0].o=0;lum([bougie,lune,fil],true);H.armer(true);H.place(Vector3(sx,0,.72),0);H.a.range_(nid);p.joue("genou",0);Gv.pose(0,0);J.titre_lieu("Trois nuits plus tard","Il grave son nom");J.nc=0;J.nv=.5
		# il grave
		J.plan([X+4.3,1.75,-1.2],[X+6.3,.85,1.0],9,{"a2":[X+4.9,1.5,-.6],"f":38});p.set_meta("tete",-.35);main.call("L",sx+.10,.98,1.44)
		for i in 3:
			for k in(2 if i else 3):
				if J.passe:break
				var gx:=sx-(i-1)*.214;main.call("L",gx+.03,1.02,1.42,1,9);main.call("R",gx-.06,1.12,1.16,1,7);await J.dodo(.42);main.call("R",gx,1.05,1.37,1,26);await J.dodo(.09);ton({"f":2100+k*60,"v":.07,"d":.12});bruit({"f":3400,"v":.14,"d":.05});J.fx.gerbe(Vector3(gx,1.02,1.45),7,Vector3(0,.2,-1),2);J.fx.poussiere(Vector3(gx,.95,1.42),2,.25)
				if k==(1 if i else 2):Gv.pose(i+1,0)
		Gv.pose(3,0);await J.dodo(.5)
		# les outils tombent, il pose la main sur le nom
		ton({"f":1500,"f2":900,"v":.06,"d":.3,"t":.5});bruit({"f":2100,"v":.16,"d":.05,"t":.5});main.call("R",sx-.30,.55,.95,0,3);main.call("L",sx+.02,1.02,1.45,1,3);J.plan([sx-.95,1.22,.80],[sx+.05,1.0,1.2],8,{"a2":[sx-.80,1.18,.72],"f":33});p.set_meta("tete",-.1);await J.dodo(2.4);p.joue("pleure",1.4);p.set_meta("tete",0.0);await J.dodo(1.2);J.S.bref("sanglot",.9);await J.dodo(1.8)
		J.plan([sx+1.15,1.02,.18],[sx-.02,.86,.80],8,{"a2":[sx+1.0,.98,.26],"f":32});await J.dit(D,"Je livrais une pierre. Tu étais là, et moi, je livrais une pierre.",4.4);J.S.bref("sanglot",.6);await J.dodo(1.4)
		# la colere monte : il se leve, crie, frappe
		libre.call();J.plan([sx-1.5,1.05,-1.05],[sx,1.25,.9],4.2,{"a2":[sx-1.25,1.25,-.75],"f":44});geste_(p,"cri",.55);await J.dodo(1.12);J.S.bref("crie",1);J.secoue(.18)
		for i in 10:
			if J.passe:break
			bougie[4]=2.4*(.5+randf());await J.dodo(.12)
		bougie[4]=2.4;await J.dodo(.5)
		J.plan([sx-1.75,1.55,.35],[sx-.05,1.22,1.1],3.4,{"a2":[sx-1.6,1.5,.5],"f":42})
		for q in[[1,"coup1b"],[2,"coup2b"],[3,"coup1b"]]:
			if J.passe:break
			var k:int=q[0];H.place(Vector3(sx,0,.80),0);geste_(p,q[1],.12);await J.dodo(.17);Gv.pose(3,k/3.0);J.S.bref("coup",1.35);ton({"f":64,"f2":30,"v":.7,"d":.5});bruit({"f":900,"f2":220,"v":.45,"d":.22});J.secoue(.22+k*.08);J.vibre(40);J.fx.poussiere(Vector3(sx-.08,.9,1.42),9,.5);J.fx.gerbe(Vector3(sx-.08,.9,1.42),8,Vector3(0,.3,-1),2.4,Vector3(.5,.46,.42));await J.dodo(.36 if k<3 else .7)
		Gv.pose(3,1)
		# il retombe devant la boite
		await J.fondu(1,.45);H.place(Vector3(X+5.35,0,.40),0);geste_(p,"genou",0);p.set_meta("tete",-.35);libre.call();J.nc=0;J.nv=1.1;J.plan([X+3.35,.92,1.55],[X+5.35,.80,.62],9,{"a2":[X+3.6,.88,1.42],"f":38});await J.dodo(1.2);J.S.bref("sanglot",.45);await J.dit(D,"Je t’ai promis de ne jamais l’ouvrir.",3.4);await J.dit(D,"J’ai tenu. Et ça ne t’a pas sauvée.",3.4)
		# le joueur ouvre
		J.plan([X+4.50,1.02,.72],[X+5.30,.24,.90],14,{"a2":[X+4.60,.96,.76],"f":42});main.call("R",X+5.35,.235,.93,1,4);await geste("Briser le sceau");main.call("R",X+5.35,.24,.955,1,16);await J.dodo(.16);B.brise();bruit({"f":2600,"f2":900,"v":.4,"d":.07});ton({"f":310,"f2":120,"v":.22,"d":.12});bruit({"f":700,"f2":300,"v":.16,"a":.05,"d":.35,"t":.08});J.vibre(25);await J.dodo(.35);main.call("R",X+5.12,.30,.80,1,5);await J.dodo(.6)
		var q0:=B.loquet(0);main.call("L",q0.x,q0.y+.03,q0.z-.03,1,6);q0=B.loquet(1);main.call("R",q0.x,q0.y+.03,q0.z-.03,1,6);await geste("Défaire les loquets")
		for k in[1,0]:B.leve(k);p.mains["R" if k else "L"].x.y+=.07;ton({"f":1240-k*130,"f2":640,"v":.16,"d":.16});bruit({"f":3100,"v":.26,"d":.035});J.vibre(14);await J.dodo(.34)
		tenir=func():p.mains.L.x=B.bord(1);p.mains.R.x=B.bord(-1)
		for s in["L","R"]:p.mains[s].w=1.0;p.mains[s].v=7.0
		await J.dodo(.5);await geste("Soulever le couvercle")
		J.plan([X+3.45,1.12,1.42],[X+5.36,.66,.78],8,{"a2":[X+3.62,1.12,1.34],"f":43});B.but=.42;bruit({"f":310,"f2":520,"q":5,"v":.20,"a":.25,"d":.5});ton({"f":96,"f2":148,"ty":1,"v":.035,"a":.2,"d":.7});await J.dodo(.95);B.but=1.78;bruit({"f":240,"f2":620,"q":6,"v":.24,"a":.3,"d":.7});await J.dodo(.75);tenir=Callable();libre.call();lum([bougie,lune,fil,[X+5.15,.95,.72,[1,.80,.58],1.5]]);await J.dodo(.9);J.plan([X+5.35,.95,.72],[X+5.35,.12,1.18],7,{"a2":[X+5.35,.72,.84],"f":38});await J.dodo(2.6)
		# dix ans plus tot
		if not J.passe:
			await J.fondu(1,.4);Gv.visible=false;lum([[X+4.4,1.9,-.6,[1,.62,.34],9],[X+7.2,2.2,-.9,[1,.55,.28],7],[X+5.4,1.2,2.6,[1,.7,.42],3]],true);H.place(Vector3(X+5.0,0,.25),1.15);p.set_meta("tete",0.0);geste_(p,"repos",0);p.remove_meta("tete");var la:=J.acteur("lan",X+5.95,0,.38,-1.75) as Corps;B.ouv=1.7;B.but=1.7;J.titre_lieu("Dix ans plus tôt","");J.nc=0;J.nv=1.2;J.plan([X+4.25,1.55,-1.15],[X+5.45,1.32,.45],9,{"a2":[X+4.45,1.5,-.95],"f":38});await J.dodo(1.4);await J.dit(L,"Avec eux, personne ne peut te faire de mal. Et personne ne peut t’approcher.",4.6);J.plan([X+6.05,1.58,-.55],[X+5.05,1.52,.25],6,{"f":32});await J.dit(D,"Alors je les enferme. Pour toi. Pour ce qui viendra.",3.8);J.plan([X+3.95,.95,1.55],[X+5.35,.38,.95],5,{"a2":[X+4.1,.9,1.5],"f":44});B.but=0;bruit({"f":300,"f2":120,"v":.3,"a":.2,"d":.4});await J.dodo(.75);ton({"f":88,"f2":44,"v":.4,"d":.3});await J.dit(L,"Promets-moi.",2);await J.fondu(1,.5);J.renvoie(la)
		# il les reprend
		Gv.visible=true;Gv.pose(3,1);lum([bougie,lune,fil],true);H.place(Vector3(X+5.35,0,.40),0);H.a.range_(nid);geste_(p,"genou",0);p.set_meta("tete",-.3);libre.call();B.brise();B.ouv=1.78;B.but=1.78;B.leve(0);B.leve(1);J.nc=0;J.nv=1.1;J.plan([X+5.62,1.10,2.15],[X+5.35,.90,.50],6,{"a2":[X+5.58,1.06,1.98],"f":38});await J.dodo(1.2);main.call("R",X+5.28,.42,1.02,1,2.4);await J.dodo(1.3);await J.dit(D,"Pardonne-moi.",2.6)
		H.a.eveille({"nid":nid,"c":Vector3(X+5.35,1.28,1.06),"T1":4.4,"pas":.17});ton({"f":54,"f2":108,"v":.30,"a":1.5,"d":2.6})
		for i in 10:ton({"f":[523,587,698,784,880][i%5]*(2 if i>4 else 1),"v":.045,"a":.12,"d":1.3,"t":.35+i*.17});bruit({"f":4200,"q":3,"v":.05,"d":.06,"t":.35+i*.17})
		lum([bougie,lune,fil,[X+5.35,.9,1.0,[1,.58,.22],3.5]]);J.plan([X+4.35,.85,.05],[X+5.35,.65,1.05],5,{"a2":[X+4.15,1.15,-.35],"f":42});await J.dodo(2.3);libre.call();p.set_meta("tete",0.0);geste_(p,"repos",1.5);J.plan([X+6.55,1.12,1.02],[X+5.35,1.22,.55],6,{"a2":[X+6.8,1.32,.72],"f":42});await J.dodo(2.2);bruit({"f":300,"f2":1600,"q":.7,"v":.34,"a":1.4,"d":.5});J.pu.charge=1.6;J.plan([X+3.2,1.5,-1.5],[X+5.35,1.1,.4],4,{"a2":[X+3.6,1.45,-1.2],"f":46});await J.dodo(1.9)
		# ils se referment sur ses bras, un par un
		H.a.lent=2.3;p.joue("recoit",.5);H.a.fin_figure();J.plan([X+5.95,1.42,1.75],[X+5.45,1.12,.72],6.5,{"a2":[X+5.75,1.34,1.55],"f":40});J.ralenti(.6,2.2);var lim:float=J.t+8;await J.attend(func():return J.passe or J.t>lim or not H.a.dehors());H.a.lent=1;if J.passe or H.a.dehors():H.a.tout_bras()
		J.rl=0;var P:Vector3=H.pos();J.pu.bulle(P+Vector3(0,1.1,0),4.5,.6,.07);J.fx.onde(P+Vector3(0,.02,0),4,.9);J.fx.poussiere(P+Vector3(0,.1,0),26,1.2);J.souffle(P,6,5);J.S.bref("onde",1);J.secoue(.5);J.vibre(90);for d in H.a.d:d.flash=1
		H.a.elan("L");H.a.elan("R");lum([lune,fil,[X+5.35,1.1,.9,[1,.55,.2],2.2]]);geste_(p,"cri",.25,{"debut":1.0});J.S.bref("crie",.8);J.plan([X+4.1,.75,1.9],[X+5.3,1.35,.45],4,{"a2":[X+4.3,.9,1.7],"f":44});await J.dodo(2.9);geste_(p,"repos",.7);await J.dodo(.8);p.remove_meta("tete")
		# Mei a tout vu
		J.acteur("mei",X+2.7,0,-1.0,1.05,"calme");J.plan([X+4.25,1.12,-.35],[X+2.7,1.02,-1.0],4.5,{"a2":[X+4.1,1.10,-.40],"f":32});await J.dit(M,"C’est ça qu’il y avait dans la boîte.",2.8);H.p.rotation.y=-2.05;J.plan([X+4.15,1.62,-.75],[X+5.35,1.48,.36],7,{"a2":[X+4.3,1.6,-.6],"f":32});await J.dit(D,"C’est ce que j’étais avant vous.",3);await J.dit(M,"Tu avais promis à maman.",2.6);await J.dodo(1.6);await J.dit(D,"Je sais.",2.2);await J.dodo(.8)
		ton({"f":880,"v":.10,"d":.18});ton({"f":880,"v":.10,"d":.18,"t":.35});await J.dodo(.8);await J.dit(K,"Monsieur Duan… Ils fêtent ça. À l’auberge du Relais. Ils sont une vingtaine.",4);J.plan([X+5.95,1.55,-.35],[X+5.3,1.55,.36],4,{"f":28});await J.dit(D,"Ferme la porte derrière moi, Mei.",3)
	)
# ---------- 2. l'auberge du Relais
func dedans(x:float,z:float)->void:J.nettoie();J.lieu("auberge");H.place(Vector3(x,0,z),PI);cap(PI,.08)
func auberge(pt:String)->void:
	var X:=1000.0;var A=J.lieux.auberge;J.calme=false;H.armer(true);var P:Array=A.portes;for i in 4:P[i].cib=0;P[i].sens=1;P[i].o=0
	P[0].sens=-1
	if pt=="":
		await noir(func():dehors(26,6,1.7,"nuit"));J.titre_lieu("L’auberge du Relais","Ils ne savent pas encore");J.objectif("Va à l’auberge du Relais",105.4,T(105.4,-32),-32);var dire:=func():
			await J.dodo(4.2);await J.dodo(7.5);J.aide() if J.act==null else null;await J.radio([[K,"Suivez les lanternes, après le marché. C’est la grande maison rouge."],[D,"Tu devrais dormir, petit."],[K,"Vous aussi."]]);J.aide("[Espace|Saut] en l’air : second bond. Maintenu contre un mur : tu grimpes. En chute : tu planes.");await J.dodo(6);if J.act==null:J.aide()
		dire.call();await agir(105.4,T(105.4,-32),-32,"Entrer",3.4);point="hall"
	if pt==""or pt=="hall":
		await noir(func():
			if J.H_!="nuit":J.heure("nuit")
			dedans(X,4.7)
		)
		var g:Dictionary=J.groupe([["sbire",X+1.2,-1.8,.2],["sbire",X-1.4,-2.4,.1],["sbire",X+4.6,.6,-1.0],["lame",X-3.2,1.6,1.2]],{"vue":0.0})
		await J.scene(func():
			P[0].o=0;P[0].cib=1;J.son("coup",Vector3(X,0,5.4),1.6);bruit({"f":300,"f2":80,"v":.8,"d":.5});J.secoue(.4);J.fx.poussiere(Vector3(X,.4,5.6),30,1.3);J.plan([X+3.4,1.25,-3.6],[X,1.35,4.8],4,{"a2":[X+2.8,1.3,-2.8],"f":40});await J.dodo(1.7);J.plan([X+.6,1.7,3.5],[X-.2,1.2,-2.2],3.4,{"f":44});await J.dit(HM,"C’est qui, lui ?",1.5);await J.dit(HM,"C’est le mari.",1.5);J.plan([X-1.1,1.25,2.6],[X,1.48,4.7],3.6,{"a2":[X-.9,1.3,2.9],"f":32});await J.dit(HM,"Fermez la porte. Il ne sort pas d’ici.",2);P[0].cib=0;J.son("coup",Vector3(X,0,5.4),1.2);await J.dit(D,"Laissez. Je m’en occupe.",2.2)
		)
		J.cy=PI;J.aide("[Clic gauche|Frapper] frapper, maintenu : coup lourd     [Maj|Esquive] esquiver     [E|Garde] parer");g.alerte=true;await combat(g,"Aucun ne sort");J.aide("[F|Achever] près d’un homme à terre : tu l’achèves, les autres paniquent");J.apres(6,func():J.aide("[T|Tracé] glisse le doigt depuis le bouton : tes anneaux suivent ton trait");J.apres(7,func():J.aide()));P[1].cib=1;J.son("coup",Vector3(X,0,-6),1);point="couloir";pt=""
	if pt==""or pt=="couloir":
		if pt!="":await noir(func():dedans(X,-3);P[1].cib=1)
		var g:Dictionary=J.groupe([["sbire",X-.8,-13,0.0],["tireur",X+1.1,-18,0.0],["sbire",X-.9,-20.5,0.0],["lame",X+.6,-22,0.0],["tireur",X-.8,-26.5,0.0]],{"vue":0.0});J.objectif("Nettoie le couloir",X,0,-8);await J.attend(func():return H.pos().z<-7.2);J.objectif()
		J.aide("[Clic droit|Doigt] maintenu : pointe l’index, les anneaux suivent ta visée. Relâche : ils reviennent.");J.ralenti(.35,1.6);await J.radio([[HM,"Tirez ! Mais tirez !",1.4]]);g.alerte=true;await combat(g,"Guide les anneaux du doigt");J.aide();P[2].cib=1;J.son("coup",Vector3(X,0,-29),1);point="salle";pt=""
	if pt==""or pt=="salle":
		if pt!="":await noir(func():dedans(X,-27);P[1].cib=1;P[2].cib=1)
		var g:Dictionary=J.groupe([["sbire",X-4,-34,0.0],["sbire",X+3.4,-34.5,0.0],["lame",X-8.5,-39,.8],["lame",X+8.6,-38,-.8],["tireur",X-3.6,-46,0.0],["tireur",X+5,-46.5,0.0],["sbire",X+.6,-40.5,0.0],["sbire",X-2.8,-39.5,.4],["chef",X+3.4,-40.6,0.0,0.0,"Broc"]],{"vue":0.0});J.objectif("Entre",X,0,-31);await J.attend(func():return H.pos().z<-30.2);J.objectif();for e in g.m:if not e.t.get("nom",false):e.cour*=.62
		await J.scene(func():
			P[2].cib=0;H.place(Vector3(X,0,-31.6),PI);J.plan([X+1.6,1.8,-30.9],[X+.4,1.3,-40],3.4,{"f":50});await J.dit("Broc","Vous êtes neuf ! Il est tout seul !",2.1);J.plan([X-2.2,1.3,-35.4],[X,1.45,-31.6],3.6,{"a2":[X-1.8,1.35,-34.6],"f":34});await J.dit(D,"Lequel de vous a parlé à ma femme en dernier ?",3.4);J.plan([X+6.2,1.5,-38.8],[X+3.4,1.4,-40.6],2.6,{"f":34});await J.dit(HM,"Broc… On fait quoi ?",1.7)
		)
		J.cy=PI;J.aide("[A|Pouvoir] onde de choc. Maintenu : la roue des six pouvoirs");J.apres(9,func():J.aide());g.alerte=true;await combat(g,"Ils ont peur. Avance.");await J.dodo(1.2)
		await J.scene(func():
			J.acteur("sbire",X+7.2,0,-46.8,0,"e_rend");H.place(Vector3(X+7.1,0,-44.6),PI);J.plan([X+5.2,1.5,-44.2],[X+7.2,.95,-46.6],6,{"f":38,"a2":[X+5.5,1.4,-44.4]});await J.dit(HM,"C’est Gao ! L’ordre venait de la forteresse ! On ne savait même pas son nom !",3.4);J.plan([X+6.5,1.2,-46.6],[X+7.1,1.5,-44.6],5,{"f":32});await J.dit(D,"Lan. Elle s’appelait Lan. Répète.",3);await J.dit(HM,"Lan… Lan. Pardon. Il en reste dehors, dans la cour…",3)
		)
		P[3].cib=1;point="cour";J.objectif("Sors dans la cour",X+8,0,-49.4);await agir(X+8,0,-49,"Sortir",2);pt=""
	await noir(func():dehors(105.4,-31,.2,"nuit"));var g:Dictionary=J.groupe([["tireur",96,-16,PI,T(96,-16)],["tireur",116,-14,PI,T(116,-14)],["sbire",101,-20,PI,T(101,-20)],["lame",109,-19,PI,T(109,-19)],["colosse",104,-14,PI,T(104,-14)]],{"alerte":true});J.titre_lieu("La cour","");await combat(g,"Termine")
	await J.scene(func():
		var x:=99.0;var z:=-24.0;J.acteur("kai",101.2,T(101.2,-21.6),-21.6,-2.4,"calme");H.place(S(x,z),.8);vue([x+3.8,1.7,z-1.4],[x+1.0,1.3,z+1.2],9,{"a2":[x+3.4,1.65,z-1.0],"f":38});await J.dodo(1.2);await J.dit(K,"J’ai recopié le cahier de votre femme. Quatre endroits font vivre Gao : l’embarcadère, le marché, les rizières, la carrière.",5);await J.dit(K,"Sans eux, sa forteresse n’est plus qu’un tas de pierres.",3);vue([x+1.5,1.6,z+1.9],[x,1.52,z],5,{"f":30});await J.dit(D,"Pourquoi tu m’aides ?",1.8);vue([x+.9,1.36,z+1.05],[x+2.2,1.31,z+2.4],6,{"a2":[x+1.0,1.36,z+1.15],"f":29});await J.dit(K,"Elle m’a demandé si j’avais mangé. Personne ne m’avait jamais demandé ça.",3.8);await J.dodo(.8)
	)
# ---------- 3. la vallee ouverte
func n0()->int:return J.sauve_.fronts.size()
func h_()->String:return SUITE[mini(4,n0())]
func ville(oc:String)->void:
	var s:Dictionary=J.sauve_;J.calme=false;H.armer(true)
	if not J.ville or oc!=""or J.H_!=h_()or not H.sol or J.nc>0:await noir(func():
		if oc!="":var f:Dictionary=FRONTS[oc];var p:Vector3=J.libre_la(f.x,f.z,f.y);dehors(p.x,p.z,PI,h_())
		else:dehors(100,-18,-2.4,h_()))
	J.nc=0;J.nv=1/.6;J.libre=true
	if n0()==0 and oc=="":J.titre_lieu("Val-Cendre","Quatre fronts, dans l’ordre que tu veux");J.aide("[Échap|II] pause : améliorations et cahier de Lan");J.apres(8,func():J.aide())
	while true:
		var rest:=[];for k in FRONTS:if not s.fronts.has(k):rest.append(k)
		occ="";J.objectif("Libère la vallée : %d sur 4"%(4-rest.size()) if rest.size() else "La forteresse de Gao")
		if rest.is_empty():
			if not s.forme:await copie();s.forme=1;J.sauve()
			J.objectif("La forteresse de Gao");J.radio([[K,"Il n’a plus rien. Il est là-haut, au nord. Il vous attend."],[D,"Reste avec Mei. Ferme la porte."]]);await pres(91,-208,6);lance(4);return
		var c_:={"k":oc};oc=""
		if c_.k=="":await J.attend(func():
			for q in rest:if dist(FRONTS[q].x,FRONTS[q].z)<(16 if q=="carriere" else 12)and H.pos().y<FRONTS[q].y+12:c_.k=q;break
			return c_.k!=""and not J.combat)
		var k:String=c_.k;occ=k;gi=null;J.marq=J.marq.filter(func(m):return not m.has("inc"));for e in J.E:e.retire()
		J.E.clear();J.titre_lieu(FRONTS[k].n,FRONTS[k].s)
		match k:
			"port":await f_port()
			"marche":await f_marche()
			"riz":await f_riz()
			"carriere":await f_carriere()
		s.fronts[k]=1;s.echos+=60;J.sauve();H.pv=H.pvm;J.titre_lieu(FRONTS[k].n,"Libéré");J.S.bref("objectif",1);await J.dodo(3);if J.combat:await J.attend(func():return not J.combat)
		var p:Vector3=H.pos();var r:float=H.p.rotation.y;await noir(func():dehors(p.x,p.z,r,h_()));var N:=n0()
		if N==1:await J.radio([[M,"Papa ? C’est Mei. Kai m’a montré comment on appuie. Tu rentres manger ?"],[D,"Pas ce soir, ma puce."],[M,"J’ai fait la soupe. Elle est pas bonne."]])
		if N==2:await J.radio([[K,"Les gens rouvrent leurs portes. Un vieux a posé un bol de riz devant chez vous."],[D,"Mangez-le, tous les deux."]])
		if N==3:await J.radio([[M,"Papa ? Tu fais mal aux gens ?"],[D,"Seulement à ceux qui lui ont fait mal."],[M,"Et ça marche ?"]])
# Mei repete ce qu'elle a vu : ce n'est plus la forme du dojo
func copie()->void:
	forme=true;await noir(func():var q:=dj(1.5,17.5);dehors(q.x,q.z,W.ry+PI,"lune");J.calme=true;var m:=dj(-6.0,11.0);mei=J.acteur("mei",m.x,m.y,m.z,W.ry-1.1,"garde"));var a:Corps=mei
	await J.scene(func():
		vue(dc(-1.6,1.3,15.2),dc(-6.4,.9,10.9),9,{"a2":dc(-2.4,1.2,14.2),"f":38});J.titre_lieu("Le dojo","La nuit tombe tard, cette saison")
		for g in[["coup1",.55],["coup2",.55],["coup1b",.5],["lourd",1.3]]:geste_(a,g[0],.12);await J.dodo(.17);J.son("coup",a.position,.9);J.secoue(.04);await J.dodo(g[1])
		a.joue("garde",.3);await J.dodo(.7);await J.dit(M,"Regarde, papa. Je fais comme toi.",2.4);vue(dc(-.4,1.6,15.4),dc(1.5,1.5,17.5),4,{"f":30});await J.dit(D,"Qui t’a montré ça ?",1.9);a.joue("calme",.4)
		var ya:=a.rotation.y;var d:=angle_difference(ya,atan2(H.pos().x-a.position.x,H.pos().z-a.position.z));var u_:=[0.0];a.bouge=func(dt:float):
			u_[0]=minf(1,u_[0]+dt*1.6);var u:float=u_[0];a.rotation.y=ya+d*u*u*(3-2*u);if u>=1:a.bouge=Callable()
		vue(dc(-4.6,1.15,12.2),dc(-6.0,1.02,11.0),5,{"f":30});await J.dit(M,"Toi. Je t’ai vu, au marché. J’étais derrière les paniers.",3.4);vue(dc(.2,1.6,15.9),dc(1.5,1.5,17.5),4,{"f":27});await J.dodo(1.2);await J.dit(D,"Ce n’est pas la forme que je t’ai apprise.",2.8);vue(dc(-4.9,1.12,12.0),dc(-6.0,1.02,11.0),5,{"f":28});await J.dit(M,"Non. Celle-là, elle marche mieux.",2.6);await J.dodo(1.4);H.place(dj(-4.9,11.9),W.ry-2.2);geste_(H.p,"genou",0);vue(dc(-6.6,1.35,13.6),dc(-5.4,.95,11.5),8,{"a2":dc(-6.2,1.3,13.2),"f":36});await J.dit(D,"Demain, c’est fini.",2.2);await J.dit(M,"Tu promets ?",1.8);await J.dodo(2.6);await J.fondu(1,1)
	)
	await noir(func():dehors(-117,-9,2.2,"lune"));J.nc=0;J.nv=1;forme=false;J.calme=false;J.libre=true
func objet(n:String,r:float)->MeshInstance3D:nca+=1;var o:=MeshInstance3D.new();o.mesh=load("res://mesh/bati_%s_0.res"%n);o.material_override=J.V.mb;o.rotation.y=nca*r;return o
func detruire(C:Array,txt:String)->void:
	while true:
		var r:=C.filter(func(c):return not c.mort);if r.is_empty():break
		J.objectif("%s : %d sur %d"%[txt,C.size()-r.size(),C.size()]);for c in r:J.marq.append({"x":c.o.position.x,"y":c.o.position.y,"z":c.o.position.z,"obj":1,"p":1,"c":Color("ffb03c")})
		var n:=r.size();await J.attend(func():return C.filter(func(c):return not c.mort).size()<n)
	J.objectif()
# les hommes sont poses au sol : la hauteur vient du terrain
func gens(Z:Array,o:={})->Dictionary:return J.groupe(Z.map(func(z):return[z[0],z[1],z[2],z[3] if z.size()>3 else 0.0,T(z[1],z[2]),z[4] if z.size()>4 else ""]),o)
func f_port()->void:
	var C:=[];for q in[[113,97],[117,104],[125,92],[122,106],[104,91]]:var p:Vector3=J.libre_la(q[0],q[1],T(q[0],q[1]),1.1);C.append(J.cible_(objet("caisses",2.1),p.x,p.y,p.z,{"r":.9,"h":1.1,"pv":70.0}))
	var g:=gens([["sbire",115,100,1.0],["sbire",118,101,2.0],["tireur",126,96,-1.0],["lame",123,95,-1.0],["colosse",114,92,0.0],["tireur",107,95,-1.0],["sbire",120,107,-1.0],["sbire",103,95,1.0]],{"vue":14.0});J.radio([[K,"Les caisses marquées de rouge. Des armes. Lan les a comptées pendant un an, depuis l’autre rive."]]);J.aide("Vise les caisses peintes en rouge avec les anneaux");J.apres(6,func():J.aide())
	await detruire(C,"Détruis les caisses");var h:=gens([["lame",121,86],["lame",114,86],["tireur",127,88],["sbire",110,88],["chef",118,88,0.0,"Mâchefer"]],{"alerte":true});await J.radio([["Mâchefer","Tu sais ce que ça coûte, une caisse ?",2],[D,"Oui. Je sais exactement ce que ça coûte.",2]]);g.m.append_array(h.m);await combat(g,"Mâchefer")
func f_marche()->void:
	var O:=[[38.0,13.5,2.9],[42.0,-4.5,.25],[60.0,9.5,3.3]];var G0:=[]
	for i in 3:
		var x:float=O[i][0];var z:float=O[i][1];var p:Vector3=J.libre_la(x,z,T(x,z));var a:=J.acteur("passante" if i%2 else "passant",p.x,p.y,p.z,O[i][2],"e_peur") as Corps
		G0.append([a,gens([["sbire",x+2.4,z-1.5,-1.0],["lame",x-2.2,z-1,1.0]] if i==0 else [["sbire",x+2.2,z+1,-1.0],["sbire",x-2.2,z+1,1.0],["tireur",x+1,z+4,0.0]] if i==1 else [["lame",x+2,z-1,-1.0],["lame",x-2,z-1,1.0],["colosse",x,z-3,0.0]],{"vue":10.0}),x,z,false])
	J.radio([[K,"Trois étals, trois familles. Ils passent chaque soir, à la même heure."]]);var n:=func()->int:return G0.filter(func(q):return J.reste(q[1])==0).size()
	var Z:=[["Marchande","Merci… Merci. Lan avait dit que quelqu’un viendrait."],["Marchand","Je n’ai plus rien à vous offrir. Prenez au moins les poires."],["Marchande","Ma fille est cachée derrière les paniers. Avec la vôtre."]];var k:=0
	while k<3:
		J.objectif("Protège les marchands : %d sur 3"%k);for q in G0:if J.reste(q[1])>0:J.marq.append({"x":q[2],"y":T(q[2],q[3]),"z":q[3],"obj":1,"p":1,"c":Color("ffb03c")})
		var k0:=k;await J.attend(func():return n.call()>k0);k=n.call()
		for q in G0:if not q[4]and J.reste(q[1])==0:q[4]=true;q[0].joue("calme",.4);J.S.bref("objectif",1);J.radio([Z[k-1]])
	J.objectif();var g:=gens([["sbire",51,2],["sbire",44,2],["lame",47,0],["tireur",56,3],["chef",48,5,0.0,"La Dîme"]],{"alerte":true});await J.radio([["La Dîme","C’est toi qui fais peur à mes clients ?",2.1]]);await combat(g,"La Dîme")
# le comptable s'enfuit le long du chemin des rizieres, jusqu'au village
func f_riz()->void:
	var g:=gens([["tireur",-162,99],["tireur",-172,108],["lame",-165,107],["lame",-160,104],["sbire",-170,101],["sbire",-157,99]],{"vue":16.0});J.radio([[K,"Le comptable est à la ferme. Gros registre, petites jambes."]]);await combat(g,"Vide la ferme")
	var C:Dictionary=Lieu.donnees().C;var R:Array=C.riz.duplicate();R.reverse();R=R.slice(3);var P_:Array=C.pont_o.slice(0,14);P_.reverse();R=R+P_+C.lan.slice(1,8);var a:=J.acteur("ancien",R[0][0],T(R[0][0],R[0][1]),R[0][1],0,"e_fuite",.97) as Corps;var s_:={"i":0,"so":8.6,"tc":0.0};a.joue("sprint",0);J.objectif("Rattrape le comptable",a.position.x,a.position.y,a.position.z)
	a.bouge=func(dt:float):
		var P:=a.position;var d:=Vector2(R[s_.i][0]-P.x,R[s_.i][1]-P.z);var l:=maxf(.01,d.length())
		if l<2:
			s_.i+=1;if s_.i>=R.size():s_.i=R.size()-1;a.joue("e_rend",.3);return
		a.rotation.y+=angle_difference(a.rotation.y,atan2(d.x,d.y))*minf(1,dt*5);s_.tc+=dt;var q:float=P.distance_to(H.pos());s_.so=maxf(3.0 if s_.tc>50 else 3.9 if s_.tc>25 else 4.8,s_.so-dt*(.18 if q<30 else .07));a.joue("sprint" if s_.so>5.6 else "e_fuite",.4);var s:float=s_.so*(.5 if q>38 else 1.0);a.piste.vit=s/absf(a.piste.c.get("v",s));P.x+=d.x/l*s*dt;P.z+=d.y/l*s*dt;P.y=J.C.sol(P.x,P.z,P.y+.4,1.2);a.position=P
		for m in J.marq:if m.has("obj"):m.x=P.x;m.y=P.y;m.z=P.z
	J.son("cri",a.position,.8,1.2);J.aide("[Maj|Pouce loin du cercle] cours. Il ne tiendra pas longtemps.");J.apres(5,func():J.aide());await J.attend(func():return a.position.distance_to(H.pos())<1.9 and not J.combat);a.bouge=Callable();J.objectif()
	await J.scene(func():
		var P:=a.position;a.joue("e_rend",.25);var y:=atan2(P.x-H.pos().x,P.z-H.pos().z);a.rotation.y=y+PI;var s:=sin(y);var c:=cos(y);H.place(S(P.x-s*1.7,P.z-c*1.7),y);vue([P.x-s*1.5+c*2.5,1.55,P.z-c*1.5-s*2.5],[P.x-s*.45,.95,P.z-c*.45],8,{"f":40,"a2":[P.x-s*1.2+c*2.2,1.45,P.z-c*1.2-s*2.2]});await J.dit("Le comptable","Le registre ! Prenez-le ! Dix ans de récoltes volées, tout est écrit, tout est vrai !",3);vue([P.x-s*.2-c*.8,1.25,P.z-c*.2+s*.8],[P.x-s*1.7,1.45,P.z-c*1.7],6,{"f":32});await J.dit(D,"Tu vas le rendre toi-même. Porte par porte. Et tu diras son nom à chaque fois.",3.6)
	)
func f_carriere()->void:
	var C:=[];for q in[[186,-176],[206,-172],[196,-150],[213,-160]]:var p:Vector3=J.libre_la(q[0],q[1],T(q[0],q[1]),1.2);C.append(J.cible_(objet("cuve",1.7),p.x,p.y,p.z,{"r":.95,"h":2.4,"pv":95.0}))
	var g:=gens([["tireur",203,-178,-1.0],["tireur",214,-164,-1.6],["sbire",188,-168,-1.0],["lame",193,-166,-1.0],["sbire",198,-160,-1.4],["colosse",200,-170,-1.0],["lame",208,-158,-1.6],["sbire",194,-154,-2.0]],{"vue":15.0});J.radio([[K,"C’est là que je travaillais. J’avais quatorze ans. Cassez tout, s’il vous plaît."]]);await detruire(C,"Détruis les cuves")
	var h:=gens([["colosse",194,-170],["colosse",202,-164],["lame",190,-164],["tireur",207,-168],["chef",198,-168,0.0,"Le Chimiste"]],{"alerte":true});await J.radio([["Le Chimiste","Deux ans de production… Retenez-le !",2]]);g.m.append_array(h.m);await combat(g,"Le Chimiste")
# ---------- 4. la forteresse
var vu_gao:=false
func salle(z:float)->void:
	if J.H_!="lune":J.heure("lune")
	J.nettoie();J.lieu("salle");H.place(Vector3(1400,0,z),PI);cap(PI,.08)
func forteresse(pt:String)->void:
	var X:=1400.0;H.armer(true);J.libre=true
	if pt=="":
		if not J.ville or dist(91,-208)>24 or J.H_!="lune"or J.nc>0:await noir(func():dehors(92,-203,PI+.3,"lune"))
		J.titre_lieu("La forteresse de Gao","Dernière adresse");var g0:=gens([["sbire",74,-234],["sbire",82,-234],["tireur",70,-240],["tireur",86,-240],["lame",76,-240],["lame",81,-241],["colosse",78,-238],["colosse",84,-244]],{"vue":22.0});J.objectif("Passe la porte",78,T(78,-230),-230);await J.attend(func():return g0.alerte or H.pos().z<-229);J.radio([[HM,"Il est là ! Fermez la grande salle !",1.8]]);await combat(g0,"La garde de la cour");J.objectif("Entre dans la grande salle",78,T(78,-251),-251);await agir(78,J.C.sol(78,-251,60),-251,"Pousser les portes",3.6);point="haut"
	if pt==""or pt=="haut":
		await noir(func():salle(13));J.titre_lieu("La grande salle","");var g1:Dictionary=J.groupe([["lame",X-3,3],["lame",X+3,3],["lame",X-6,-2],["tireur",X+7,-6],["tireur",X-7,-6],["colosse",X,0],["sbire",X+6,2]],{"alerte":true});await combat(g1,"La garde rapprochée");point="gao"
	await noir(func():salle(6.5));var g:Dictionary=J.groupe([["gao",X,-7.6,0.0,0.0,"Gao"]],{"vue":0.0});var b=g.m[0];b.p.position=Vector3(X,0,-7.6)
	if not vu_gao:await J.scene(func():
		J.plan([X+4.5,1.9,-3],[X,1.3,-7.6],6,{"a2":[X+2.9,1.6,-4.7],"f":42});await J.dit(G,"Un tailleur de pierre. On m’avait annoncé une armée.",3.2);J.plan([X-1.4,1.5,4.4],[X,1.5,6.5],4,{"a2":[X-1.2,1.5,4.7],"f":32});await J.dit(D,"Tu avais une armée.",2.4);J.plan([X-1.35,1.66,-5.6],[X,1.60,-7.6],9,{"a2":[X-1.05,1.64,-5.9],"f":32});await J.dit(G,"Je me souviens de toi, il y a dix ans. Dix anneaux, et des villages qui se vidaient à ton passage.",4.4);await J.dit(G,"Nous sommes le même homme. Toi, tu as juste rencontré quelqu’un.",3.6);J.plan([X-1.0,1.55,4.8],[X,1.52,6.5],4,{"f":28});await J.dit(D,"Oui.",1.4);await J.dodo(.5);await J.dit(D,"Et tu l’as tuée.",2.4)
	)
	vu_gao=true;J.cy=PI;J.boss=b;J.hud.boss_n="Gao, maître des Crocs Noirs";g.alerte=true;J.objectif();var ph:=0
	while b.vivant:
		var f:float=b.pvm*(.66 if ph==0 else .33);var p2:=ph;await J.attend(func():return not b.vivant or b.pv<f and p2<2);if not b.vivant:break
		ph+=1;b.inv=2.4;b.lance((b.pos()-H.pos()).normalized(),4,3);var r:Dictionary=J.groupe([["lame",X-9,2,1.0],["lame",X+9,2,-1.0],["sbire",X,11,PI]] if ph==1 else [["lame",X-9,0,1.0],["lame",X+9,0,-1.0]],{"alerte":true});g.m.append_array(r.m);J.radio([[G,"Eh bien ? Tenez-le !" if ph==1 else "Restez ! C’est un ordre ! Restez !",1.8]]);if ph==2:for e in J.E:if e!=b:e.cour*=.35
	J.boss=null;for e in J.E:if e!=b and e.vivant:e.effraie(3)
	await J.dodo(2.4);var c_:=[0]
	await J.scene(func():
		for e in J.E:e.retire()
		J.E.clear();J.acteur("gao",X,0,-4,0,"e_rend",1.04);H.place(Vector3(X,0,-1.6),PI);J.plan([X+2.4,1.7,-.6],[X,1,-3.4],8,{"a2":[X+2,1.5,-.9],"f":40});await J.dit(G,"Finis. Qu’est-ce que tu attends ? Elle ne reviendra pas.",3.2);J.plan([X-.9,1.15,-3.6],[X,1.5,-1.6],60,{"a2":[X-.7,1.25,-3.1],"f":30});await J.dodo(1.2);J.S.bref("friture",.8);await J.dit(M,"Papa ? Je n’arrive pas à dormir.",2.6);await J.dodo(.8);await J.dit(M,"Tu rentres ?",1.6);await J.dodo(1.2);c_[0]=await J.choix("Gao est à genoux. Mei attend au bout de la radio.","Rentrer","L’achever")
		if c_[0]==0:
			await J.dit(D,"J’arrive, ma puce.",2);J.plan([X+1.6,1.7,-.4],[X,1,-3.4],8,{"f":36});await J.dit(D,"Le juge arrive demain, avec le cahier de ma femme. Tu l’écouteras jusqu’au bout.",4);await J.dit(G,"Tu as plié.",1.6);J.plan([X-.8,1.35,-3.2],[X,1.52,-1.6],4,{"f":27});await J.dit(D,"Oui.",1.8)
		else:J.S.bref("friture",.6);await J.dodo(.6);await J.dit(D,"Le jade tient, ou il casse.",2.8);geste_(H.p,"lourd",.1);J.passe=false;await J.dodo(.38);J.noir=1;J.nc=1;J.S.bref("onde",1);await J.dodo(1.6);await J.dit(M,"Papa ?",2)
	)
	J.sauve_.fin=c_[0];J.sauve_.echos+=150;J.sauve();await fin(c_[0])
# ---------- la colline, au lever du jour
func fin(ch:int)->void:
	J.libre=false;await J.fondu(1,.8);dehors(-39.7,160.7,-.9,"aube");J.calme=true
	await J.scene(func():
		var s0:=Vector2(-42.6,163.2);var hx:=-40.6;var hz:=161.0;var mx:=-37.6 if ch else -40.0;var mz:=159.4 if ch else 162.6;H.place(S(hx,hz),atan2(s0.x-hx,s0.y-hz));H.p.joue("repos",0);var me:=J.acteur("mei",mx,T(mx,mz),mz,atan2(s0.x-mx,s0.y-mz)) as Corps;J.nc=0;J.nv=.35;vue([-49.5,5.2,151.0],[-41.8,1.1,162.0],10,{"a2":[-47.8,4.6,153.2],"f":36});J.titre_lieu("La colline de Lan","Au lever du jour");await J.dodo(5)
		if ch==0:
			vue([-43.3,1.5,159.6],[-40.4,1.12,161.6],7,{"a2":[-43.0,1.45,160.0],"f":36});await J.dit(M,"C’est écrit quoi, sous son nom ?",2.4);await J.dit(D,"« Ici, l’herbe se relève. »",3);await J.dit(M,"C’est pas une phrase de tombe, ça.",2.4);await J.dit(D,"Non. C’est une phrase d’elle.",2.6);await J.dodo(.8)
			# il rend les anneaux a l'herbe
			var sol:=func(i:int)->Transform3D:var a:=i*2.399+.4;var r:=.16+.105*sqrt(i);var u:=-41.55+cos(a)*r;var w:=162.15+sin(a)*r;return Transform3D(Basis.from_euler(Vector3(.10*sin(i*5),i*1.7,0)),Vector3(u,T(u,w)+.04+.012*(i%3),w))
			H.p.joue("genou",.9);await J.dodo(1.1);H.a.lent=1.5;vue([-40.2,.85,163.2],[-41.5,.22,162.1],8,{"a2":[-40.4,.7,163.0],"f":34});H.a.range_(sol);for i in 10:ton({"f":[523,587,698,784,880][i%5]*2,"v":.05,"a":.02,"d":1.2,"t":i*.12})
			await J.dodo(2.4);await J.dit(M,"Tu n’en auras plus besoin ?",2.2);await J.dit(D,"J’espère que non.",2.2);geste_(H.p,"repos",.9);await J.dodo(1.2)
		else:vue([-43.6,1.5,160.6],[-40.4,1.4,161.0],8,{"a2":[-43.3,1.45,160.8],"f":36});await J.dit(M,"Tu as fini, papa ?",2.4);await J.dodo(2);await J.dit(D,"Oui.",1.8);await J.dit(M,"Alors pourquoi tu gardes les anneaux ?",3);await J.dodo(2.6);await J.dit(M,"Regarde. Là où tu marches, elle ne se relève plus.",3.6);await J.dodo(1.6)
		# la lettre : la derniere page du cahier
		J.hud.lettre="Si vous lisez cette page,\nc’est que je ne suis pas rentrée.\n\nDuan, je te connais. Tu vas vouloir tenir.\nNe tiens pas. Plie. Tu te relèveras.\n\nMei, ton père ne sait pas faire la soupe.\nSois patiente avec lui.\n\nEt marchez dans l’herbe, tous les deux.\nJe vous verrai passer.\n\n                                        Lan"
		vue([-46.6,2.0,158.2],[-42.6,1.3,163.0],26,{"a2":[-48.5,3.4,155.0],"f":40});await J.dit(L,"Si vous lisez cette page, c’est que je ne suis pas rentrée.",4);await J.dodo(.6);await J.dit(L,"Duan, je te connais. Tu vas vouloir tenir. Ne tiens pas. Plie. Tu te relèveras.",5.4);await J.dodo(.6);await J.dit(L,"Mei, ton père ne sait pas faire la soupe. Sois patiente avec lui.",4.4);await J.dodo(.6);await J.dit(L,"Et marchez dans l’herbe, tous les deux. Je vous verrai passer.",4.6);await J.dodo(1.2);J.hud.lettre=""
		if ch==0:
			vue([-33.0,1.5,145.5],[-38.4,1.2,155],9,{"a2":[-31.5,1.6,142.5],"b2":[-37.4,1.0,150],"f":36});H.place(S(-38.8,155.2),2.75);me.position=S(-37.6,155.4);me.rotation.y=-1.2;geste_(H.p,"repos",.3);await J.dit(M,"On marche ?",1.8);await J.dit(D,"On marche.",1.8);vers(me,-35.0,145.6,1.2);marche(-36.3,145.0,1.2);await J.dodo(6);H.place(S(-36.6,145.2),2.5);me.bouge=Callable();me.position=S(-35.3,145.5);vers(me,-22.8,125.6,1.2);marche(-24.0,125.2,1.2);vue([-34,2.4,150],[-34.6,1.0,141],14,{"a2":[-40,14,152],"b2":[-21,2,114],"f":46});await J.dodo(9)
		else:
			vue([-33.0,1.5,145.5],[-38.4,1.2,155],9,{"a2":[-31.0,1.6,142.0],"b2":[-37.4,1.0,151],"f":36});H.place(S(-39,156),2.75);me.position=S(-37.4,153);vers(me,-34.6,143,1.25);await J.dodo(3.2);await J.dit(D,"Mei. Attends-moi.",2.4);marche(-37,147,1.1);await J.dodo(3.4);H.place(S(-37.6,146.4),2.5);me.bouge=Callable();me.position=S(-31.6,139.4);vers(me,-21.6,123,1.1);marche(-26,130,1.1);vue([-34,2.8,154],[-33.4,1.0,145],14,{"a2":[-40,14,152],"b2":[-21,2,114],"f":46});await J.dodo(8)
		await J.fondu(1,2);pasH=Callable();H.a.lent=1;J.titre_lieu("La Loi du Jade","Fin : l’herbe" if ch==0 else "Fin : le jade");await J.dodo(5.5)
	)
	H.a.tout_bras();J.sauve_.etape=5;J.sauve()
# ---------- 5. apres : la vallee reste ouverte
func apres(_pt:String)->void:
	await noir(func():dehors(-50,150,.6,"jour"));J.nc=0;J.calme=false;J.titre_lieu("Val-Cendre","La vallée respire. Il reste des pages du cahier, et quelques imbéciles.");var k:=0
	while true:
		await J.dodo(260);await J.attend(func():return not J.combat and J.libre and not J.cine and H.sol and H.etat=="libre");k+=1;var h:String=["jour","soir","lune","aube","matin","gris"][k%6];var p:Vector3=H.pos();var r:float=H.p.rotation.y;await noir(func():dehors(p.x,p.z,r,h))
# ---------- vie du monde ouvert : pages, agressions
func maj(dt:float)->void:
	if tenir.is_valid():tenir.call()
	if not J.cine:pasH=Callable()
	if pasH.is_valid():pasH.call(dt)
	tm+=dt;var on:bool=J.ville and etape>=3 and J.en_jeu;pg.visible=on;var P:Vector3=H.pos();var s:Dictionary=J.sauve_
	if on:for i in 10:
		var p:Vector3=Pp[i];var v:bool=not s.pages.has(i);var e:=Vector3(-.42+.24*sin(tm*1.3+i*2),sin(tm*.37+i)*1.1+i,.20*sin(tm*.9+i*3));pg.multimesh.set_instance_transform(i,Transform3D(Basis.from_euler(e,EULER_ORDER_XYZ).scaled(Vector3.ONE*(1.0 if v else .0001)),Vector3(p.x+.10*sin(tm*.8+i),p.y+1.15+sin(tm*1.1+i)*.09,p.z)))
		if v and dist(p.x,p.z)<1.9 and absf(p.y-P.y)<2.6 and not J.cine:s.pages.append(i);s.echos+=15;J.sauve();J.S.bref("objectif",1);J.radio([["Cahier de Lan",PAGES[i][3]]]);J.message("Page %d sur 10"%s.pages.size())
	var n:=0
	if J.ville and J.en_jeu and not J.cine:for m in J.marques():if not m.has("p")and n<5:var f:MeshInstance3D=fa[n];n+=1;f.visible=true;f.position=Vector3(m.x,m.y+30,m.z);f.material_override.set_shader_parameter("c",Vector3(1,.08,.03) if m.c==Color("ff5a3c") else Vector3(1,.32,.04))
	while n<5:fa[n].visible=false;n+=1
	# un incident sur les chemins de temps en temps
	if on and J.libre and not J.cine and not forme and(etape==3 and occ==""or etape==5):
		if gi!=null:
			var fini:bool=J.reste(gi)==0
			if fini:J.message("Chemin libre : +20 échos");s.echos+=20;J.S.bref("objectif",1);tinc=50+randf()*45
			elif gi.p.distance_to(P)>120:
				fini=true;tinc=20;for e in gi.m:e.fini=true
			if fini:gi=null;J.marq=J.marq.filter(func(m):return not m.has("inc"))
		elif not J.combat:
			tinc-=dt
			if tinc<0:
				var C:Dictionary=Lieu.donnees().C;var Z:=[]
				for k in["pont_o","lan","est","nord","sud","riz","rives"]:for q in C[k]:
					var d:=dist(q[0],q[1]);if d>42 and d<85 and absf(q[0])<230 and not FRONTS.values().any(func(f):return Vector2(q[0]-f.x,q[1]-f.z).length()<32):Z.append(q)
				if Z.is_empty():tinc=8;return
				var q:Array=Z.pick_random();var x:float=q[0];var z:float=q[1];var l:=[["sbire",x+1.6,z],["sbire",x-1.6,z],["lame" if randf()<.5 else "tireur",x,z+1.4]];if etape==5 or randf()<.4:l.append(["colosse",x+2.4,z-1])
				gi=gens(l,{"vue":15.0});gi.p=S(x,z);J.marq.append({"x":x,"y":gi.p.y,"z":z,"inc":1,"c":Color("ffb03c"),"p":1});J.message("Des Crocs Noirs barrent un chemin")
	elif gi!=null and occ!="":gi=null;J.marq=J.marq.filter(func(m):return not m.has("inc"))
