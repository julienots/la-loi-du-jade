# La Loi du Jade, version Godot : boucle, camera, combat, trait
class_name Jeu extends Node3D
var C:Collisions;var V:Vallee;var H:Heros;var E:=[];var fx:Effets;var cmd:=Commandes.new();var hud:Hud;var cam:Camera3D;var t:=0.0;var pret:=false
var cy:=0.0;var cp:=.10;var cd_:=2.4;var ch:=0.0;var cs:=Vector4.ZERO;var cq:=Vector3.ZERO;var cqv:=Vector3.ZERO;var cro:=0.0;var crv:=0.0;var cy0:=0.0;var cg:=0.0;var csec:=0.0;var clibre:=0.0;var cpr:=0.0;var ck:=1.0;var raz:=true;var cserre:=0.0;var cmo:=0.0
var cible:=Vector3.ZERO;var verrou=null
var rl:=0.0;var rf:=1.0;var gel:=0.0;var clem:=.7;var combat:=false;var a_finir=null
var groupes:=[];var sons:={};var voix:=[];var ivoix:=0
var traces:=[];var ondes_h:=[]
var A:=[];var W_:=[];var run:=0;var dif:=1.0;var cine:=false;var en_jeu:=false;var pause:=false;var pause_choix:=false;var libre:=false;var calme:=false;var ville:=true;var nom_lieu:="";var H_:="soir";var passe:=false;var plan_=null;var act=null;var boss=null;var marq:=[];var cibles:=[];var TJ:=[];var muet:=false
var nc:=0.0;var nv:=1.0;var noir:=0.0;var pk:=0.0;var pkc:=0.0;var pkd:=.6;var existe:=false;var regarde_lan=null;var titre_:=false;var essai:=false;var qte:=false
var dragon:Dragon;var pu:Puissance;var lampes:Lampes;var lieux:={};var hist:Histoire;var vie:Vie;var S:Son;var menus:Menus;var cle:OmniLight3D;var foyer:=5.0;var at_:CameraAttributesPractical
var reg:={"son":.8,"mus":.7,"voix":1.0,"sens":1.0,"qual":"auto","dif":1.0,"cam":0,"seule":false};var sauve_:={"etape":0,"fronts":{},"pages":[],"echos":0,"am":{"vie":0,"energie":0,"guide":0,"onde":0,"bond":0},"fin":null,"forme":0}
var tactile_force:=false;var fige:=false;var auto=null
const GROUPES:=[[["sbire",50,-3,0],["sbire",53,-5,.6],["sbire",47.5,-1,-.4]],[["lame",-35,3,1.4],["sbire",-37,0,1.2],["sbire",-37,6,1.8]],[["colosse",-118,-15,-.5],["lame",-122,-13,0],["sbire",-117,-19,0],["sbire",-124,-20,0]],[["colosse",82,-220,0],["colosse",74,-220,0],["lame",78,-221,0],["lame",80,-217,0],["sbire",76,-217,0]]]
func _ready()->void:
	essai=OS.has_environment("JADE_ESSAI");_lit();Engine.max_fps=60;RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true);cam=Camera3D.new();cam.near=.06;cam.far=2600;cam.fov=54;at_=CameraAttributesPractical.new();at_.dof_blur_far_enabled=false;cam.attributes=at_;add_child(cam);hud=Hud.new();hud.J=self;var cl:=CanvasLayer.new();add_child(cl);cl.add_child(hud);hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);var vp:=get_viewport();vp.scaling_3d_mode=Viewport.SCALING_3D_MODE_BILINEAR;vp.scaling_3d_scale=echelle0();cmd.sens=reg.sens;dif=reg.dif
	for k in["atelier","auberge","salle"]:lieux[k]=null
	await etape(.03,"La vallée sort de la brume");V=Vallee.new();add_child(V);await V.charge(func(x:float):await etape(x*.62));C=V.C;Lieu.collisions(C);fx=Effets.new();add_child(fx);fx.J=self;pu=Puissance.new(self);add_child(pu);_sons();S=Son.new(self);add_child(S);cle=OmniLight3D.new();cle.omni_range=9;cle.light_color=Color(1,.89,.77);cle.light_specular=.3;add_child(cle)
	var x:=.55
	for k in["atelier","auberge","salle"]:
		await etape(x,"Le mobilier");x+=.07;var l:=Lieu.new(self,k);add_child(l);l.construit();lieux[k]=l
	await etape(.76,"La famille");for n in["lan","mei","kai","ancien"]:
		var a:=acteur(n,0,-80,0,0);a.visible=false;await etape(x);x+=.01
	await etape(.82,"Duan Kuo");dragon=Dragon.new(self);add_child(dragon);H=Heros.new(self);H.vi=Violets.new(self);add_child(H.vi);H.po.choisit(int(sauve_.get("pouvoir",0)));ameliore();lampes=Lampes.new(self);add_child(lampes);vie=Vie.new(self);add_child(vie);hist=Histoire.new(self);add_child(hist);await etape(.92,"On allume les lanternes")
	# premiers rendus pendant le voile : aucune compilation en plein jeu
	hud.voile=.95;lieu("");H.place(Vector3(-52,C.sol(-52,150,99),150),.4);await _chauffe();nettoie();menus=Menus.new(self);var c2:=CanvasLayer.new();c2.layer=3;add_child(c2);c2.add_child(menus);pret=true
	if essai:depart()
	else:titre()
	for i in 6:await get_tree().process_frame
	hud.voile=-1.0
func _chauffe()->void:
	for k in["atelier","auberge","salle",""]:
		lieu(k);var P:Vector3=Vector3(-52,C.sol(-52,150,99),150) if k=="" else lieux[k].spawn;H.place(P,.4);cam.position=P+Vector3(0,1.6,-2.6);cam.look_at(P+Vector3(0,1.2,0));H.p.maj(.016);H.a.pose(.016,P)
		fx.onde(P,1);fx.bulle(P,1);pu.seisme(P,2,1);pu.charge=.2;fx.gerbe(P,3,Vector3.UP,1);fx.poussiere(P,2);fx.flamme(P+Vector3.UP);fx.braise(P+Vector3.UP);fx.cercle(P,1,.2);fx.balle(P+Vector3(0,1.4,0),Vector3(1,.3,0),2)
		if k=="":
			var i:=0
			for n in["sbire","lame","tireur","colosse","gao"]:E.append(Ennemi.new(self,n,P.x-2+i*.8,P.z+3,PI,{"m":[],"alerte":false,"vue":0.0}));i+=1
			H.a.trace_debut();H.po.cone.visible=true;H.po.cone.position=P+Vector3(3,0,3);H.vi.trou.visible=true;H.vi.trou.position=P+Vector3(-2,2,3);H.vi.ray.visible=true;H.vi.ray.material_override.set_shader_parameter("a",P+Vector3(-1,1,2));H.vi.ray.material_override.set_shader_parameter("b",P+Vector3(1,1,5));H.vi.vu=1;H.vi.place();H.vi.dome.visible=true;H.vi.dome.position=P;H.vi.dome.scale=Vector3.ONE*3;for q in 2:H.vi.por[q].visible=true;H.vi.por[q].position=P+Vector3(-3+q*6,1,3)
			H.vi.pv._gel(E[0])
			dragon.on=true;dragon.visible=true;dragon.uv=1.0;dragon.p=P+Vector3(0,3,3);dragon.L.fill(dragon.p);dragon._corps_();en_jeu=true
		for i in 3:
			for q in 2:pu.maj(.016);fx.maj(.016);lampes.maj(.2)
			await get_tree().process_frame
	en_jeu=false;dragon.cache();H.a.coupe();H.po.cone.visible=false;H.vi.trou.visible=false;H.vi.ray.visible=false;H.vi.dome.visible=false;for q in 2:H.vi.por[q].visible=false
	H.vi.vu=0
func echelle0()->float:var h:=float(DisplayServer.window_get_size().y);return clampf(760.0/maxf(h,1),.55,1)
func etape(x:float,q:="")->void:
	if q!="":hud.vt=q
	if essai:print("etape %.2f a %d ms"%[x,Time.get_ticks_msec()])
	hud.voile=x;hud.queue_redraw();await get_tree().process_frame;await get_tree().process_frame
func depart()->void:
	run+=1;nettoie();en_jeu=true;libre=true;calme=false;cine=false;hud.mode="jeu";lieu("")
	for e in E:e.retire()
	E.clear();groupes.clear()
	for g in GROUPES:
		var q:={"m":[],"alerte":false,"vue":12.0};groupes.append(q)
		for e in g:E.append(Ennemi.new(self,e[0],e[1],e[2],e[3],q))
	H.pv=H.pvm;H.en=H.enm;H.etat="libre";var x:=45.0;var z:=15.0;H.place(Vector3(x,C.sol(x,z,C.terre(x,z)+.5),z),PI-.25);H.p.joue("repos",.1);cy=PI-.25;cp=.08;raz=true;
func _sons()->void:
	for f in Son.NOMS:sons[f]=load("res://son/"+f+".wav") if ResourceLoader.exists("res://son/"+f+".wav") else null
	for i in 14:var a:=AudioStreamPlayer3D.new();a.unit_size=6;a.max_distance=60;a.attenuation_filter_cutoff_hz=9000;a.bus="Bruits";add_child(a);voix.append(a)
func son(n:String,x:Vector3,v:=1.0,h:=1.0)->void:
	if sons.get(n)==null:return
	var a:AudioStreamPlayer3D=voix[ivoix];ivoix=(ivoix+1)%voix.size();a.stream=sons[n];a.position=x+Vector3(0,1,0);a.volume_db=linear_to_db(v);a.pitch_scale=h*randf_range(.96,1.04);a.play()
func surface(P:Vector3)->String:
	if not ville:return"bois"
	var h:=C.terre(P.x,P.z);if h<-.04 and P.y<.05:return"eau"
	if P.y>h+.12:return"bois"
	if P.z<-226 and P.y>39:return"dur"
	return"herbe" if V.herbe_la(P.x,P.z)>.35 else"terre"
func pas(P:Vector3,v:float)->void:
	var m:=surface(P);son({"eau":"pas_eau","dur":"pas_dur","bois":"pas_bois","herbe":"pas_herbe","terre":"pas"}[m],P,.22+minf(.4,v*.05),randf_range(.9,1.1));traces.append([P,.42,1.0])
	if m=="eau":fx.eau(P,9 if v>7 else 5 if v>3 else 2)
	if m=="terre" and v>5.6:fx.poussiere(P,2,.16,.10)
func vibre(ms:int)->void:
	if cmd.tactile:Input.vibrate_handheld(ms,.4)
func secoue(k:float)->void:csec=minf(.6,maxf(csec,k))
func ralenti(f:float,d:float)->void:rf=f;rl=d
func message(s:String)->void:hud.dit(s)
func vide()->void:message("Plus d'énergie : frappe pour la recharger")
func defaite()->void:
	ralenti(.35,1.4);var r:=run
	apres(2.4,func():
		if run!=r:return
		if essai:depart()
		else:menus.mort())
func voit(a:Vector3,b:Vector3)->bool:return C.rayon(a+Vector3(0,1.5,0),b+Vector3(0,1.3,0)).is_empty()
func proche(P:Vector3,r:float):
	var c=null
	for e in E:if e.vivant and e.etat not in["rend","fuite"]:
		var d:float=e.pos().distance_to(P)
		if d<r:r=d;c=e
	return c
func vise_proche(dir:Vector3,P:Vector3,r:float):
	var b:=1e9;var c=null
	for e in E:
		if not e.vivant or e.etat=="fuite" or absf(e.pos().y-P.y)>1.6:continue
		var x:Vector3=e.pos()-P;x.y=0;var d:=x.length()
		if d>r:continue
		var k:=x.dot(dir)/maxf(d,.01)
		if k<.1 and d>1.4:continue
		var s:=d*(1.9-k)+(6.0 if e.etat=="rend" else 3.0 if e.etat in["vole","sol"]else 0.0)
		if s<b:b=s;c=e
	return c
func jeton(e)->bool:
	if e.etat=="attaque":return true
	var n:=0;var d:float=e.pos().distance_squared_to(H.pos());var tot:=0
	for o in E:if o.vivant and not o.t.has("tir")and o.etat in["approche","attaque"]and(o.cour>=.32 or o.boss):
		tot+=1
		if o!=e and o.pos().distance_squared_to(H.pos())<d:n+=1
	return n<(3 if tot>6 or dif>1.2 else 2)
func jeton_tir()->bool:return E.filter(func(o):return o.vivant and o.etat in["vise","tir"]).size()<(2 if dif>1.2 else 1)
func fureur()->float:var b=boss;return 1.0 if b==null else .55 if b.pv/b.pvm<.33 else .78 if b.pv/b.pvm<.66 else 1.0
func am(k:String)->int:return int(sauve_.am.get(k,0))
func compte(n:int)->void:hud.serie+=n;hud.tserie=2.6
func frappe(x:Vector3,f:Vector3,por:float,dg:float,fort:float,ex)->void:
	var n:=0;var P:=H.pos()
	for e in E:
		if not e.vivant:continue
		var v:Vector3=e.pos()-P;var y:=v.y;v.y=0;var d:=v.length();v/=maxf(d,.01)
		if ex!=null:
			if e!=ex:continue
			dg=999
			for o in E:if o!=e and o.vivant and o.pos().distance_to(P)<13:o.effraie(.42)
		elif d>por or absf(y)>1.3 or v.dot(f)<.35:continue
		if e.touche(dg,v,fort,1.0 if fort>1 else 0.0):n+=1;var q:Vector3=e.pos()-v*.25;q.y=P.y+1.25;fx.impact(q,v,maxf(.5,fort));pu.choc(q,v,1.0 if fort>1 else .25);H.colere(8 if fort>0 else 5);son("coup",q,.6+fort*.25,1.05-fort*.15);H.en=minf(H.enm,H.en+(9 if fort>0 else 6))
	casse(P+f*1.2,1.6,dg)
	if n:gel=.095 if fort>1 else .055;secoue(.05+fort*.1);cq+=f*(.05+fort*.05)-Vector3(0,.02*fort,0);compte(n);vibre(18)
	elif fort>1:secoue(.06)
func coupe_anneau(d,p:Vector3,q:Vector3)->void:
	if not H.guide and d.etat=="vol":return
	for e in E.duplicate():
		if not e.vivant:continue
		var P:Vector3=e.pos()
		if absf(P.x-q.x)>3 or absf(P.z-q.z)>3:continue
		var k:int=d.i*1000+e.id
		if t-H.a.touches.get(k,-9.0)<.55 or t-e.ta<.07:continue
		var c:=Geometry3D.get_closest_point_to_segment(Vector3(P.x,clampf(q.y,P.y,P.y+1.9),P.z),p,q)
		if Vector2(c.x-P.x,c.z-P.z).length()<.52 and c.y>P.y and c.y<P.y+1.95:
			H.a.touches[k]=t;e.ta=t;var tr:bool=d.etat=="trace";var D:=Vector3(d.v.x,0,d.v.z).normalized()
			if e.touche((15 if tr else 9)+am("guide")*3,D,1.0 if e.pv<20 else .55 if tr else 0.0,0,true):fx.impact(c,D,.35);pu.lueur(c,12,.14);pu.arc(d.x,P+Vector3(0,1.1,0),.14,1);son("entaille",c,.6);H.colere(2.6);gel=maxf(gel,.018);secoue(.05);compte(1)
	for c in cibles:
		if c.mort:continue
		var o:Vector3=c.o.position
		if Vector2(q.x-o.x,q.z-o.z).length()<c.r+.15 and q.y>o.y-.2 and q.y<o.y+c.h+.2 and t-c.tt>.05:c.tt=t;abime(c,12+am("guide")*3,q)
func casse(P:Vector3,r:float,dg:float)->void:
	for c in cibles:if not c.mort:
		var o:Vector3=c.o.position;if Vector2(P.x-o.x,P.z-o.z).length()<r+c.r and absf(P.y-o.y)<2.5:abime(c,dg,o+Vector3(0,c.h*.6,0))
func abime(c:Dictionary,dg:float,p:Vector3)->void:
	c.pv-=dg;fx.gerbe(p,8,Vector3.ZERO,4);son("ricochet",p,.5)
	if c.pv>0:return
	c.mort=true;c.o.visible=false;c.col.off=true;var o:Vector3=c.o.position;var q:=o+Vector3(0,c.h/2,0);fx.gerbe(q,60,Vector3.ZERO,11,Vector3(3,1.3,.3));fx.poussiere(q,26,1.6,.10);for i in 14:fx.flamme(q+Vector3(randf()-.5,randf()-.5,randf()-.5)*1.4)
	pu.seisme(o,4.6,.8);son("onde",o,1);secoue(.4)
	for e in E.duplicate():if e.vivant:
		var v:Vector3=e.pos()-o;v.y=0;if v.length()<4.5:e.touche(40,v.normalized(),1.2,1)
		if v.length()<16:e.effraie(.22)
func souffle(p:Vector3,Ra:float,F:float)->void:if nom_lieu!="":lieux[nom_lieu].souffle(p,Ra,F)
func sur_neutre(e)->void:
	if e.compte:return
	e.compte=true;sauve_.echos+=25 if e.t.get("nom",false) else 10 if e.t.lourd else 4
func sur_mort(e)->void:
	if H.etat!="mort":H.pv=minf(H.pvm,H.pv+7)
	var rest:=E.any(func(o):return o!=e and o.vivant and o.etat not in["rend","fuite"]);ralenti(.55 if rest else .22,.12 if rest else .75)
	for o in E.duplicate():if o!=e and o.vivant and o.pos().distance_to(e.pos())<14:o.effraie(.7 if e.t.get("nom",false) else .17)
func herbe_onde(P:Vector3,R:float)->void:ondes_h.append([P,R,0.0])
# ---------- le trait : la courbe dessinee devient un chemin dans l'espace
var trait_:="";var tt:=0.0;var tdor:=true;var tviol:=false;var tP0:=Vector3.INF;var tL:=0.0;var tdr:=-1.0;var tpx:=PackedVector2Array();var t3:=PackedVector3Array();var trait_cap:=0.0;var trait_haut:=0.0;var tplein:=false;var boucle:=false;var tf_:=0.0
func trait_point(s:Vector2)->Vector3:
	var O:=cam.global_position;var d:=cam.project_ray_normal(s);var f:=-cam.global_basis.z;var df:=d.dot(f);var w:=0.0;var ze:=0.0;var som:=0.0;var n:=0;var ec:=get_viewport().get_visible_rect().size
	for e in E:
		if not e.vivant or e.etat=="fuite":continue
		var P:Vector3=e.pos();var z:=(P+Vector3.UP-O).dot(f)
		if z<1 or z>22:continue
		var a:=cam.unproject_position(P+Vector3(0,.25,0));var b:=cam.unproject_position(P+Vector3(0,1.75,0));var q:=s.distance_to(Geometry2D.get_closest_point_to_segment(s,a,b))-absf(a.y-b.y)*.13;var k:=1-smoothstep(0,maxf(46,ec.y*.2),q)
		if a.x>-60 and a.x<ec.x+60 and z<15:som+=z;n+=1
		if k>w:w=k;ze=z
	var ba:=som/n if n else 6.2;var l:=(w*ze+(1-w)*(tdr*.55+ba*.45 if tdr>=0 else ba))/df;var r:=C.rayon(O,O+d*24,.02)
	if r.size():l=minf(l,r.t*24-.28)
	if d.y<-.02:l=minf(l,(O.y-H.pos().y-.16)/-d.y)
	l=maxf(1.5,l);var p:=O+d*l;var ho:=Vector2(p.x-H.pos().x,p.z-H.pos().z).length()
	if ho<.75 and p.y<H.pos().y+2:var pl:=Vector2(d.x,d.z);p+=Vector3(d.x,0,d.z)/maxf(.01,pl.length())*(.75-ho)*1.6
	tdr=l*df;return p
var tmax:=34.0;var tcout:=1.45;var tvi:=0.0;var tn0:=0
func trait_mets(s:Vector2)->void:
	var p:=trait_point(s)
	if tP0!=Vector3.INF:
		var l:=p.distance_to(tP0)
		if l<.07:return
		var c:=minf(l,2)
		if tL+c>tmax:tplein=true;return
		tL+=c
		if tdor:H.en=maxf(0,H.en-c*tcout)
		if tviol:H.vi.jauge=maxf(0,H.vi.jauge-c*tcout)
	tP0=p;H.a.trace_point(p);H.vi.trace_point(p);t3.append(p)
func trait_ajoute(s:Vector2)->void:
	var ec:=get_viewport().get_visible_rect().size;s=s.clamp(Vector2(4,4),ec-Vector2(4,4))
	if tpx.is_empty():
		trait_="dessin";tviol=H.violets(16);tdor=H.en>=16 or not tviol;tcout=1.45-am("guide")*.12;tmax=minf(34+am("guide")*5,((H.en if tdor else H.vi.jauge)-6)/tcout);tplein=false
		if tdor:H.a.trace_debut()
		if tviol:H.vi.trace_debut()
		tt=0;tpx.append(s);trait_mets(s);S.bruit({"f":300,"f2":2200,"v":.3,"a":.03,"d":.35,"q":.7});S.ton({"f":90,"f2":220,"v":.25,"d":.3});return
	var q:=tpx[-1]
	if s.distance_to(q)<3:return
	s=q.lerp(s,.72);var n:=maxi(1,ceili(q.distance_to(s)/9))
	for i in range(1,n+1):
		if tplein:break
		trait_mets(q.lerp(s,i/float(n)))
	tpx.append(s)
func trait_ouvre()->void:
	if trait_=="vol":trait_coupe()
	if trait_!="" or not H.arme_ or dragon.on or H.etat in["mort","plonge","onde","exec","dragon"]or H.tenu():return
	if not H.reserve(16):vide();return
	if H.guide:H.lache_guide()
	H.tamp=0;H.tO=0;H.tE=0
	if H.sol and H.etat!="libre":H.va("libre")
	trait_="pret";tt=0;tL=0;tpx.clear();t3.clear();tP0=Vector3.INF;tdr=-1;tplein=false;tf_=1;boucle=false;trait_cap=cy;cmd.trait_on=true;cmd.trait_id=-1;cmd.trait_fin=false;cmd.L.clear();H.trace=true;H.p.tient("doigt")
	S.bruit({"f":1800,"f2":260,"q":.7,"v":.22,"a":.01,"d":.5});S.ton({"f":92,"f2":58,"v":.30,"d":.6})
	if not sauve_.get("trait",false):sauve_.trait=true;aide("Glisse le doigt : les anneaux suivent ton trait. Une boucle fermée les enserre.")
func trait_ferme()->void:
	cmd.trait_on=false;H.trace=false;S.jade(false);aide()
	if H.p.nom_sur()=="doigt":H.p.tient("")
func trait_coupe()->void:
	if trait_=="":return
	if trait_!="vol":trait_ferme()
	trait_="";if H.a.tc!=null:H.a.coupe()
	if H.vi.tc!=null:H.vi.coupe()
func trait_maj(dt:float)->void:
	var peut:bool=libre and not cine and not pause_choix;var se:=.72 if trait_ in["pret","dessin"] else 1.0;var en_:Environment=V.we.environment
	if absf(en_.adjustment_saturation-se)>.002:en_.adjustment_saturation=lerpf(en_.adjustment_saturation,se,1-exp(-dt*14));en_.adjustment_contrast=1+(1-en_.adjustment_saturation)*.18
	if trait_=="" or trait_=="vol":
		if peut and cmd.presse("trait"):trait_ouvre()
		tf_=maxf(0,tf_-dt*(2.2 if trait_=="" else 1.25 if boucle else .35))
		if trait_=="vol" and H.a.tc==null and H.vi.tc==null:trait_=""
		return
	if not peut or H.etat in["mort","touche"]:trait_coupe();return
	tt+=dt;rl=.12;rf=.10 if trait_=="pret" else .17;H.inv=maxf(H.inv,.1)
	if H.p.nom_sur()!="doigt":H.p.tient("doigt")
	for s in cmd.L:trait_ajoute(s)
	cmd.L.clear()
	var d:=cam.project_ray_normal(tpx[-1] if tpx.size() else get_viewport().get_visible_rect().size*Vector2(.5,.46));trait_cap=atan2(d.x,d.z);trait_haut=clampf(-asin(d.y),-1,.8)
	tvi+=((1.0 if tpx.size()>tn0 else 0.0)-tvi)*minf(1,dt*9);tn0=tpx.size();S.jade(trait_=="dessin",tvi)
	if trait_=="pret":
		if tt>6 or cmd.trait_fin or(tt>.25 and cmd.presse("trait")):trait_coupe()
	elif cmd.trait_fin or tplein or tt>7:trait_lache()
func trait_lache()->void:
	trait_ferme()
	if t3.size()<2 or tpx.size()<2 or tL<.5:
		trait_="";if H.a.tc!=null:H.a.coupe()
		if H.vi.tc!=null:H.vi.coupe()
		return
	var l:=0.0
	for i in range(1,tpx.size()):l+=tpx[i].distance_to(tpx[i-1])
	boucle=l>get_viewport().get_visible_rect().size.y*.55 and tpx[0].distance_to(tpx[-1])<maxf(46,l*.17)
	if boucle:
		var p:=t3[-1];var q:=t3[0];var n:=maxi(1,ceili(p.distance_to(q)/.3))
		for i in range(1,n+1):H.a.trace_point(p.lerp(q,i/float(n)));H.vi.trace_point(p.lerp(q,i/float(n)))
	H.a.trace_fin(2 if boucle else 0);H.vi.trace_fin(2 if boucle else 0);trait_="vol";tt=0;tf_=1;ralenti(.55,.12);S.bruit({"f":500,"f2":3200,"q":.7,"v":.34,"a":.02,"d":.4});secoue(.07);H.p.couche("doigt_lance",.3)
# arrivee : la boucle se referme sur ceux qu'elle entoure ; un trait finit par un choc
func trait_fini(violets:bool)->void:
	if trait_=="vol" and H.a.tc==null and H.vi.tc==null:trait_=""
	if t3.is_empty():return
	if violets:_trait_violet();return
	var m:=t3[-1];var r:=1.35;var fo:=1.1;var hh:=.5;var dg:=14.0
	if boucle:
		m=Vector3.ZERO
		for p in t3:m+=p
		m/=t3.size();r=0
		for p in t3:r=maxf(r,Vector2(p.x-m.x,p.z-m.z).length())
		r=clampf(r,1.4,5);var s:=Vector3(m.x,C.sol(m.x,m.z,H.pos().y+1,.3),m.z);pu.bulle(m,r*1.5,.42,.07);pu.lueur(m,46,.4);pu.fissure(s,minf(3,r),8);pu.blocs(s,14,.8,5.5);fx.gerbe(m,34,Vector3(0,.6,0),8);souffle(s,r*1.4,7);son("onde",m,.9);secoue(.32);gel=.06
		for i in 7:pu.arc(t3[int(i/7.0*t3.size())],m,.2,1.3)
		fo=1.35;hh=1.5;dg=34.0+am("guide")*5;casse(m,r,50)
	else:pu.bulle(m,1.7,.30,.055);pu.lueur(m,26,.26);fx.gerbe(m,16,Vector3.ZERO,5);son("ricochet",m,1.0);secoue(.10);casse(m,1.2,30)
	for e in E.duplicate():
		if not e.vivant or e.etat=="fuite":continue
		var v:Vector3=e.pos()-m;var y:=v.y+1;v.y=0
		if v.length()<r and absf(y)<2.4:e.touche(dg,v.normalized()*(-1 if boucle else 1),fo,hh,true);e.effraie(.12)
# avec les violets, le trait reste grave dans l'air et saute d'un bout a l'autre
func _trait_violet()->void:
	var L_:=0.0;var P_:=[t3[0]];for i in range(1,t3.size()):
		L_+=t3[i].distance_to(t3[i-1]);if L_>1.15:L_=0;P_.append(t3[i])
	if boucle:
		var m:=Vector3.ZERO;var r:=0.0
		for p in t3:m+=p/t3.size()
		for p in t3:r=maxf(r,Vector2(p.x-m.x,p.z-m.z).length())
		r=clampf(r,1.6,5.5);H.vi.pv._souffle(m,clampf(r/4.5,.6,1.1));H.vi.pv._blesse(m-Vector3(0,1,0),r*1.15,62+am("guide")*6,1.6,2.0,.2);casse(m,r,80)
	var pas_q:=maxi(1,ceili(P_.size()/16.0));var nu:={};var k:=0
	for i in range(0,P_.size(),pas_q):
		var x:Vector3=P_[i];var der:=i+pas_q>=P_.size()
		apres(.02+k*.045,func():
			pu.bulle(x,2.3 if der else 1.5,.28,.06,1.0);pu.lueur(x,40 if der else 22,.24,1.0);fx.gerbe(x,22 if der else 11,Vector3(0,.3,0),7,Vector3(1.4,.5,3.2));son("onde" if der else "ricochet",x,.8,.8 if der else randf_range(.6,.8));secoue(.22 if der else .08);vibre(20);casse(x,1.2,30);pu.arc(x,x+Vector3(randf()-.5,randf()-.5,randf()-.5)*3,.2,1.4,1.0)
			for e in E.duplicate():
				if not e.vivant or nu.has(e.id):continue
				var v:Vector3=e.pos()+Vector3(0,1.1,0)-x;if v.length()<(2.4 if der else 1.6):nu[e.id]=true;v.y=0;e.touche(30+am("guide")*4,v.normalized() if v.length()>.1 else Vector3.FORWARD,1.1,1.2,true);e.effraie(.1);compte(1))
		k+=1
# ---------- les roues : bref, le pouvoir choisi part ; maintenu, le temps se suspend et on choisit. Pouvoir : les dix, et les violets partent avec. Violet : les violets seuls
var dtr:=0.0;var roue:=false;var rq:="onde"
func rp():return H.vi.pv if rq=="violet" else H.po
var rk:=0.0;var rsel:=0;var rt:=-1.0
func roue_maj(dt:float)->void:
	var peut:bool=libre and not cine and H.arme_ and not dragon.on and H.etat not in["mort","exec","dragon"]and trait_ in["","vol"];rk=move_toward(rk,1.0 if roue else 0.0,dt*7)
	if cmd.num>=0:
		if peut and not roue:H.po.choisit(cmd.num);H.tO=.25
		cmd.num=-1
	for b in["onde","violet"]:if cmd.presse(b)and rt<0 and peut and(b=="onde" or H.vi.peut()):rq=b;rt=0.0;cmd.rv=Vector2.ZERO;rsel=rp().i
	if rt<0:return
	rt+=dt
	if not peut:rt=-1;roue=false;return
	if cmd.tient(rq):
		if rt>.24 and not roue:roue=true;S.bruit({"f":1500,"f2":300,"q":.7,"v":.20,"a":.01,"d":.35});S.ton({"f":110,"f2":82,"v":.20,"d":.4});vibre(15)
		if roue:
			rl=.12;rf=.10;H.inv=maxf(H.inv,.05)
			if cmd.rv.length()>26*sens_roue():
				var n:=Pouvoirs.L.size();var g:=posmod(roundi((cmd.rv.angle()+PI*.5)/TAU*n),n)
				if g!=rsel:rsel=g;S.bref("clic",.45,1.1);vibre(8)
	else:
		if roue:rp().choisit(rsel);sauve()
		rt=-1;roue=false
		if rq=="onde":H.tO=.25
		else:H.tV=.25
func sens_roue()->float:return get_viewport().get_visible_rect().size.y/768.0
# ---------- cadrages : un grand pouvoir recule un peu la camera et ouvre le champ ; elle ne tourne pas, ne bascule pas, Duan reste au centre
var cad:={}
func cadre(o:Dictionary)->void:var v:=float(cad.get("e",0.0)) if cad.size() else 0.0;cad={"t":0.0,"T":1.5,"d":0.0,"y":0.0,"f":0.0,"e":v};cad.merge(o,true);cad.d=clampf(float(cad.d)*.6,0.0,1.5);cad.y*=.4;cad.f=clampf(float(cad.f)*.5,0.0,6.0)
# ---------- camera : Duan au milieu, et seul le doigt la tourne. Le reglage "seule" rend le retour automatique derriere lui
var cla:=Vector2.ZERO;var clv:=Vector2.ZERO;var cbas:=0.0;var ccad:=Vector3.ZERO
const LOIN:=[0.0,.62,1.45]
const MOUST:=[[-.50,.22],[-.24,.50],[.24,.50],[.50,.22]]
var mk:=[1.0,1.0,1.0,1.0];var mt_:=0
var pres_:=0
func camera(dt:float,l:Vector2)->void:
	var pr:=2 if plan_!=null or pk>0 or cine or H.etat=="exec" else 1
	if pr!=pres_:pres_=pr;H.p.finesse(3.0 if pr==2 else .9)
	_camera(dt,Vector2.ZERO if cine or pause_choix else l);pk=move_toward(pk,pkc,dt/pkd)
	if pk>0:
		# passage sans coupure : la camera se colle au dos, le decor change derriere le tissu, elle recule
		var k:=pk*pk*(3-2*pk);var P:=H.pos();var r:=H.p.rotation.y;var f:=Vector3(sin(r),0,cos(r));var q0:=cam.quaternion;cam.position=cam.position.lerp(P-f*.43+Vector3(0,1.24,0),k);cam.look_at(cam.position+f);cam.quaternion=cam.quaternion.slerp(q0,1-k);cam.fov=lerpf(cam.fov,25,k);H.p.visible=true
	H.a.visible=H.arme_ and(H.p.visible or H.a.dehors());var P2:Vector3=plan_.vb if plan_!=null else H.pos()+Vector3(0,1.4,0);var d:=maxf(.8,cam.position.distance_to(P2));cle.position=cam.position+Vector3((P2.z-cam.position.z)*.45,.5+d*.25,-(P2.x-cam.position.x)*.45);cle.light_energy=(V.h.nuit*(.75 if plan_!=null else .42)+(0.0 if plan_!=null else .10) if ville else 1.1 if plan_!=null else .46)*minf(d*d,12)*.11;cle.visible=cle.light_energy>.02
	var net:=plan_!=null and niveau<2;at_.dof_blur_far_enabled=net;at_.dof_blur_near_enabled=false
	if net:foyer=d;at_.dof_blur_far_distance=foyer*1.5+.6;at_.dof_blur_far_transition=foyer*2.4+2;at_.dof_blur_amount=.055 if cam.fov<46 else .03
func _camera(dt:float,l:Vector2)->void:
	if plan_!=null:
		var q:Dictionary=plan_;q.t+=dt;var u:=minf(1,q.t/q.d);var e:=u*u*(3-2*u)*.6+u*.4;csec=maxf(0,csec-dt*1.3*(1+csec));var s:=csec*csec*.9;cam.position=q.a.lerp(q.a2,e)+Vector3(sin(t*31)*s*.3,sin(t*.9)*.006+cos(t*40)*s*.3,0);q.vb=q.b.lerp(q.b2,e);cam.fov=lerpf(q.f,q.f2,e);cam.look_at(q.vb);cam.rotate_object_local(Vector3.BACK,sin(t*.7)*.002);H.p.visible=true;raz=true;return
	var P:=H.pos();var ex:=func(q:float)->float:return 1-exp(-dt*q)
	# le doigt pousse, la camera suit avec un rien d'inertie, et glisse encore un peu quand on lache
	var fin_:=H.guide or trait_!="" or H.vi.n in["rayon","jugement"];cla+=l;var pr_:Vector2=cla*ex.call(46.0 if fin_ else 26.0);cla-=pr_
	if l!=Vector2.ZERO:clv=clv.lerp(pr_/maxf(dt,.004),ex.call(18))
	elif fin_ or not cmd.tactile:clv=Vector2.ZERO
	else:clv*=exp(-dt*8.5)
	l=pr_+(clv*dt*.30 if cla.length()<.0006 and clv.length()>.05 else Vector2.ZERO);var libre_l:=l.length()<.0004
	csec=maxf(0,csec-dt*1.3*(1+csec));var s:=csec*csec*.45;var tr:=t*31;cy=wrapf(cy-l.x,-PI,PI);cp=clampf(cp+l.y,-1.05,1.15);cg+=((1.0 if H.guide else 0.0)-cg)*ex.call(9)
	clibre=0.0 if not libre_l or H.guide or trait_!="" or H.vi.n in["rayon","jugement"] else clibre+dt;var vs:=clampf((H.vit-5.0)/2.4,0,1) if H.etat=="libre" else 0.0
	var att_:=.8 if cmd.tactile else 1.6
	var seule:bool=reg.get("seule",false)
	if seule and clibre>att_ and H.vit>1.2 and H.etat in["libre","air","franchit"]and not combat:
		# elle revient derriere lui, plus vite quand il sprinte, et regarde dans la pente
		var a:=angle_difference(cy,atan2(H.vx,H.vz));var k:=minf(1,(clibre-att_)*1.2)*minf(1,H.vit/3.4)
		if absf(a)<2.6:cy+=sin(a)*k*(.75+1.15*vs)*dt
		var pe:=0.0
		if ville:var f_:=Vector2(H.vx,H.vz).normalized();pe=clampf((C.terre(P.x+f_.x*4,P.z+f_.y*4)-C.terre(P.x-f_.x*1.5,P.z-f_.y*1.5))/5.5,-.5,.5) if H.sol and P.y<C.terre(P.x,P.z)+.6 else 0.0
		cp+=((.10 if ville else .14)-vs*.035-pe*.42-cp)*k*(.7+.5*vs)*dt
	elif seule and combat and cmd.tactile and clibre>.7 and not H.guide and trait_=="":
		# au combat elle ne vole pas la main, elle ramene seulement l'adversaire dans le champ
		var e=proche(P,9)
		if e!=null:var a:=angle_difference(cy,atan2(e.pos().x-P.x,e.pos().z-P.z));if absf(a)>.62 and absf(a)<2.7:cy+=signf(a)*(absf(a)-.62)*1.15*minf(1,(clibre-.7)*1.5)*dt
	# cadrage des pouvoirs
	var ce:=0.0
	if cad.size():
		cad.t+=dt;var ou:=float(cad.t)<float(cad.T);cad.e=move_toward(float(cad.e),1.0 if ou else 0.0,dt*(4.2 if ou else 1.7));ce=smoothstep(0,1,float(cad.e))
		ccad=ccad.lerp(Vector3(cad.d,cad.y,cad.f),ex.call(5));if ce<=0 and not ou:cad={}
	else:ccad=ccad.lerp(Vector3.ZERO,ex.call(5))
	if raz or Vector2(P.x-cs.x,P.z-cs.y).length()>(14.0 if H.vi.pv.glisse or H.vi.n=="faille" else 2.5):cs=Vector4(P.x,P.z,0,0);ck=1;cpr=0;cmo=0;mk=[1.0,1.0,1.0,1.0];cd_=(2.62 if ville else 2.40)+LOIN[int(reg.get("cam",0))];cla=Vector2.ZERO;clv=Vector2.ZERO;cq=Vector3.ZERO;cqv=Vector3.ZERO
	var n:=maxi(1,ceili(dt/.012));var h:=minf(dt,.1)/n
	var ce_:=Vector2(H.vx,H.vz)*.92
	for i in n:cs.z+=(420*(P.x-cs.x)-41*(cs.z-ce_.x))*h;cs.w+=(420*(P.z-cs.y)-41*(cs.w-ce_.y))*h;cs.x+=cs.z*h;cs.y+=cs.w*h;cqv+=(-210*cq-15*cqv)*h;cq+=cqv*h;crv+=(-150*cro-17*crv)*h;cro+=crv*h
	cserre=lerpf(cserre,1.0 if H.etat=="exec" else 0.0,ex.call(6));var vit:=minf(1,H.vit/5.8);cd_+=(((2.62 if ville else 2.40)+LOIN[int(reg.get("cam",0))]*(1.0 if ville else .6)+vs*.30+ccad.x*ce*(1.0 if ville else .55)+(-.55 if H.vi.n=="rayon" else 0.0)+(.20 if ville else .10)+((2.8 if ville else 1.3) if dragon.on else 0.0)-cg*.75-cserre*.7+(.35 if H.etat=="air" else 0.0)+maxf(0,-(H.vx*sin(cy)+H.vz*cos(cy)))*.13)-cd_)*ex.call(5);cam.fov+=((56+vit*5+vs*2+ccad.z*ce+(3.0*sin(t*23)*.12 if H.vi.n=="rayon" else 0.0)-cg*5-cserre*6+(1-ck)*15)-cam.fov)*ex.call(5)
	var S:=sin(cy);var K:=cos(cy);var c_:=cos(cp);var d:=Vector3(S*c_,-sin(cp),K*c_);ch+=(P.y-ch)*(1-exp(-dt*(14.0 if absf(P.y-ch)>1.3 else 5.5 if H.etat in["air","franchit"]else 9.0)));cbas+=(vs-cbas)*ex.call(3)
	if raz:ch=P.y;raz=false
	# le regard passe juste au-dessus de sa tete : il reste au milieu sans cacher ce qu'on vise
	var y:=ch+1.66-vit*.03-cbas*.06+cg*.34+(1-ck)*.20+ccad.y*ce;var a:=Vector3(P.x,y,P.z);var o:=Vector3(cs.x,y,cs.y);var r:=C.rayon(a,o,.16,true)
	if r.size():o=a.lerp(o,maxf(0,r.t-.1))
	var but:=o-d*cd_;r=C.rayon(o,but,.17,true);var k:=maxf(.15,r.t-.03) if r.size()else 1.0;var ks:=k
	# deux antennes de chaque cote, une par image, sentent le mur avant qu'il ne gene : elle s'approche en glissant, jamais d'un coup
	mt_=(mt_+1)%4;r=C.rayon(o,o-d.rotated(Vector3.UP,MOUST[mt_][0])*cd_,.12,true);mk[mt_]=lerpf(1.0,maxf(.15,r.t-.03),MOUST[mt_][1]) if r.size()else 1.0
	for z in mk:ks=minf(ks,z)
	ck+=maxf((ks-ck)*ex.call(16 if k<ck else 5),-dt*10.0/cd_) if ks<ck else (ks-ck)*ex.call(2.2);var x:=o.lerp(but,ck);var lo:=x.distance_to(o);var pr:=clampf((1.75-lo)/1.1,0,1);cpr+=(pr-cpr)*ex.call(7);x.y=maxf(x.y,maxf(.22,C.terre(x.x,x.z)+.28) if ville else .25);var hm:=0.0
	if pr>0:
		# dos au mur : la camera passe par-dessus l'epaule, sans traverser un plafond
		var mx:=.40+clampf((.95-lo)/.45,0,1)*.34;r=C.rayon(x,x+Vector3(0,1.25,0),.12,true);hm=pr*minf(mx,maxf(0,r.t*1.25-.1) if r.size()else mx)
	cmo+=(hm-cmo)*ex.call(7);x.y+=cmo;d.y-=cmo*(.40+maxf(0,cmo-.40)*1.1);d=d.normalized();var vq:=t*1.0;var am_:=.0025+.002*cbas;var bo:=Vector2(sin(vq*.83)+.6*sin(vq*1.97+1.3),sin(vq*1.11+.7)+.5*sin(vq*2.43))*am_;x+=Vector3(-K,0,S)*bo.x;x.y+=bo.y;var cu:=cq*.45;cam.position=Vector3(x.x+sin(tr)*s*.5+cu.x,maxf(x.y+cos(tr*1.27)*s*.5+cu.y,x.y-.35),x.z+cu.z);cam.look_at(x+d+cu);cam.rotate_object_local(Vector3.BACK,sin(tr*.8)*s*.05+cro*.35+bo.x*.12);H.p.visible=lo>.6
func vise(dt:float)->void:
	if not H.guide:verrou=null;cible=H.pos()+Vector3(0,1.3,0)-cam.global_basis.z*5;return
	var d:=-cam.global_basis.z;var a:=cam.global_position+d*2.6;var r:=C.rayon(a,a+d*30);var L:float=r.t*30 if r.size()else 30.0;var b=null;var bs:=.105
	for e in E:if e.vivant and e.etat!="fuite":
		var v:Vector3=e.pos()+Vector3(0,1.1,0)-cam.global_position;var l:=v.length();var g:=v.angle_to(d)
		if l<L+3.5 and g<bs+.35/l:bs=g;b=e
	verrou=b;cible=cible.lerp(b.pos()+Vector3(0,1.15,0) if b!=null else a+d*maxf(1.5,L-.3),1-exp(-dt*22))
func _input(e:InputEvent)->void:
	if not pret:return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in[KEY_ESCAPE,KEY_P,KEY_TAB]and en_jeu:met_pause(not pause);return
	if not en_jeu or pause or pause_choix:return
	if hud.touche(e):return
	cmd.entree(e,get_viewport().get_visible_rect().size)
func _process(dt0:float)->void:
	if not pret or fige:return
	var vrai:=dt0;dt0=minf(dt0,.05)
	if auto!=null:auto.call(self,dt0)
	if pause or pause_choix:hud.maj(dt0);cmd.lit(dt0);cmd.fin();S.maj(dt0);return
	# en dessous de quarante images, deux petits pas : les gestes restent justes
	if dt0>.026:pas_(dt0/2,false);pas_(dt0/2)
	else:pas_(dt0)
	S.maj(dt0);resolution(vrai)
func pas_(dt0:float,fin:=true)->void:
	dtr=dt0;if H.vi.n!="jugement":H.vi.pv.pouce=Vector2.ZERO
	var l:=cmd.lit(dt0);if H.vi.n=="jugement" and H.vi.pv.ph<2:H.vi.pv.pouce+=l*.35;l=Vector2.ZERO
	trait_maj(dt0);roue_maj(dt0);var k:=1.0
	if rl>0:rl-=dt0;k=rf
	if gel>0:gel-=dt0;k=.04
	var dt:=dt0*k;t+=dt;if passe and not cine:passe=false
	combat=E.any(func(e):return e.vivant and e.gr.alerte and e.etat not in["rend","fuite"]and e.pos().distance_to(H.pos())<34);a_finir=null
	if libre and not cine and H.arme_ and H.etat in["libre","coup"]:
		for e in E:if e.vivant and not e.boss and e.etat not in["rend","fuite"]and e.pos().distance_to(H.pos())<2.6 and(e.etat in["sol","peur"]or e.pv<e.pvm*.3):a_finir=e;break
	if cine and not qte and cmd.presse("saut"):passe=true
	if cmd.presse("agir")and libre and not cine and H.etat in["libre","coup"]:
		if a_finir!=null:H.execute(a_finir)
		elif act!=null:act.f.call()
	if A.size():regards()
	H.maj(dt)
	for i in range(E.size()-1,-1,-1):
		var e=E[i];var d:float=e.pos().distance_to(H.pos());e.p.visible=d<90
		var ge:float=H.vi.pv.fige(e);if ge>0 and(d<70 or e.etat!="garde"):e.maj(dt*ge)
		if e.fini:e.retire();E.remove_at(i)
	for a in A.duplicate():
		if a.bouge.is_valid():a.bouge.call(dt)
		if a.visible and not H.vi.pv.dans(a.position):a.maj(dt)
	if ville:vie.maj(dt)
	vise(dt);fx.maj(dt);lampes.maj(dt)
	if nom_lieu!="":lieux[nom_lieu].maj(dt)
	for i in range(TJ.size()-1,-1,-1):if i<TJ.size()and t>=TJ[i][0]:var f:Callable=TJ[i][1];TJ.remove_at(i);f.call()
	hist.maj(dt);_jalons();camera(dt0,l);dragon.maj(dt);pu.maj(dt);noir=move_toward(noir,nc,dt0*nv)
	if ville:V.maj(dt,H.pos() if plan_==null or not cine else cam.position.lerp(plan_.vb,.35));_herbe(dt)
	cmd.fin();if fin:hud.maj(dt0)
func _herbe(dt:float)->void:
	var L:=PackedVector4Array();var P:=H.pos();L.append(Vector4(P.x,P.z,.55,1.0 if H.sol else 0.0))
	for i in range(ondes_h.size()-1,-1,-1):
		var o:Array=ondes_h[i];o[2]+=dt*1.4
		if o[2]>1:ondes_h.remove_at(i)
		else:L.append(Vector4(o[0].x,o[0].z,o[1]*sqrt(o[2]),1.3*(1-o[2])))
	for i in range(traces.size()-1,-1,-1):
		traces[i][2]-=dt*.35
		if traces[i][2]<=0 or i<traces.size()-7:traces.remove_at(i)
		else:L.append(Vector4(traces[i][0].x,traces[i][0].z,traces[i][1],traces[i][2]*.8))
	for e in A+vie.pt:if L.size()<12 and e.position.distance_to(P)<14:L.append(Vector4(e.position.x,e.position.z,.42,.9))
	for e in E:if L.size()<12 and e.pos().distance_to(P)<14:L.append(Vector4(e.pos().x,e.pos().z,.5,.9))
	L.resize(12)
	for m in V.mh:m.set_shader_parameter("pas_",L)
# paliers : on retire d'abord ce qui se voit le moins
func allege(n:int)->void:
	niveau=n;var vp:=get_viewport()
	if n>=1:vp.msaa_3d=Viewport.MSAA_DISABLED;vp.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	if n>=2:V.env.glow_enabled=false;V.soleil.directional_shadow_max_distance=20;V.herbe_legere()
	if n>=3:V.soleil.shadow_enabled=false
	if n>=2:pu.tord=false;V.miroir.actif=false
# ---------- la finesse suit la machine : on vise soixante images, le reste va dans l'image
var ri:=0.0;var rn:=0;var rlent:=0;var rvite:=0;var img:=60.0;var pire:=0.0;var pire_:=0.0;var fixe:=0.0;var niveau:=0;var tg_:=0.0;var tc_:=0.0;var mg:=0.0;var mc:=0.0
func resolution(dt:float)->void:
	ri+=dt;rn+=1;pire_=maxf(pire_,dt);var vr:=get_viewport().get_viewport_rid();tg_+=RenderingServer.viewport_get_measured_render_time_gpu(vr);tc_+=RenderingServer.viewport_get_measured_render_time_cpu(vr)+Performance.get_monitor(Performance.TIME_PROCESS)*1000
	if ri<1:return
	img=rn/ri;mg=tg_/rn;mc=tc_/rn;tg_=0;tc_=0;pire=pire_*1000;ri=0;rn=0;pire_=0;var vp:=get_viewport()
	if fixe>0 or reg.qual!="auto":return
	if img<54:rlent+=1;rvite=0
	elif img>58.5:rvite+=1;rlent=0
	if rlent>=2:
		rlent=0
		if vp.msaa_3d==Viewport.MSAA_4X and vp.scaling_3d_scale<.72:vp.msaa_3d=Viewport.MSAA_2X
		elif V.miroir.actif and vp.scaling_3d_scale<.62:V.miroir.actif=false
		elif vp.scaling_3d_scale>.52 or(niveau>=3 and vp.scaling_3d_scale>.42):vp.scaling_3d_scale=maxf(.42,vp.scaling_3d_scale*.88)
		elif niveau<3:allege(niveau+1)
	elif rvite>=20 and vp.scaling_3d_scale<minf(.85,echelle0()*1.25):vp.scaling_3d_scale=minf(.85,vp.scaling_3d_scale*1.07);rvite=0
# ---------- lieux, heures, acteurs
func lieu(n:String)->void:
	ville=n=="";nom_lieu=n
	for k in lieux:if lieux[k]!=null:lieux[k].visible=k==n
	V.dehors(ville);cam.far=2600.0 if ville else 75.0;lampes.pose(Lieu.donnees().lampes if ville else lieux[n].L,V.h.nuit if ville else 1.0);S.interieur(not ville)
	if vie!=null:vie.montre(ville)
func heure(n:String)->void:
	H_=n;V.heure(n);V.dehors(ville)
	if ville:lampes.pose(Lieu.donnees().lampes,V.h.nuit)
func ameliore()->void:H.pvm=120+am("vie")*35;H.enm=100+am("energie")*30;H.pv=H.pvm;H.en=H.enm
func libre_la(x:float,z:float,y:=0.0,r:=.5)->Vector3:
	for k in 60:
		var a:=k*2.4;var d:=.385*sqrt(k);var p:=Vector3(x+cos(a)*d,y,z+sin(a)*d);p.y=C.sol(p.x,p.z,y+.6,.5)
		if absf(p.y-y)<.7 and not C.pousse(p,r,1.7)[1]:return p
	return Vector3(x,y,z)
func groupe(L:Array,o:={})->Dictionary:
	var g:={"m":[],"vue":o.get("vue",11.0),"alerte":o.get("alerte",false),"chef":null}
	for e in L:
		var y:float=e[4] if e.size()>4 else 0.0;var p:=libre_la(e[1],e[2],y);E.append(Ennemi.new(self,e[0],p.x,p.z,e[3] if e.size()>3 else 0.0,g,p.y,e[5] if e.size()>5 else ""))
	groupes.append(g);return g
func reste(g:Dictionary)->int:return g.m.filter(func(e):return e.vivant and e.etat not in["rend","fuite"]and not e.fini).size()
func acteur(n:String,x:float,y:float,z:float,ry:float,g:="calme",ech:=1.0)->Corps:
	var p:=Corps.new(n,ech);p.position=Vector3(x,y,z);p.rotation.y=ry;p.nom_=n;p.solf=(func(a,b,c):return C.sol(a,b,c,.34));p.joue(g,0,{"debut":randf()});add_child(p);p.maj(0);A.append(p);return p
func renvoie(p)->void:if A.has(p):A.erase(p);p.queue_free()
func cible_(o:Node3D,x:float,y:float,z:float,q:={})->Dictionary:
	var c:={"o":o,"pv":60.0,"r":.8,"h":1.6,"mort":false,"tt":-9.0};c.merge(q,true);o.position=Vector3(x,y,z);if o.get_parent()==null:add_child(o)
	var r:float=c.r;c.col=C.ajoute(PackedVector2Array([Vector2(x-r,z-r*.8),Vector2(x+r,z-r*.8),Vector2(x+r,z+r*.8),Vector2(x-r,z+r*.8)]),y,y+c.h);cibles.append(c);return c
func nettoie()->void:
	for e in E:e.retire()
	for a in A:a.queue_free()
	for c in cibles:c.o.queue_free();c.col.off=true
	if pu!=null:pu.vide()
	if H!=null:H.po.vide();H.vi.vide()
	cad={};roue=false
	E.clear();groupes.clear();A.clear();cibles.clear();fx.bal.clear();marq.clear();TJ.clear();act=null;boss=null;regarde_lan=null;combat=false;if dragon.on:dragon.cache()
# ---------- temps scenarise : une etape est une suite d'attentes ; si le tour change, elles s'eteignent sans suite
class Attente extends RefCounted:
	signal fini
func attend(f:Callable)->void:
	if passe and f.call():return
	var a:=Attente.new();W_.append([a,f,run]);await a.fini
func _jalons()->void:
	for w in W_.duplicate():
		if w[2]!=run:
			W_.erase(w);for c in w[0].fini.get_connections():w[0].fini.disconnect(c.callable)
		elif w[1].call():W_.erase(w);w[0].fini.emit()
func dodo(s:float)->void:var q:=t+s;await attend(func():return t>=q or passe)
func apres(s:float,f:Callable)->void:TJ.append([t+s,f])
# ---------- textes
func aide(s:="")->void:
	if s!="" and cine and not qte:return
	hud.aide=s
func objectif(s:="",x=null,y:=0.0,z:=0.0)->void:
	hud.obj=s;marq=marq.filter(func(m):return not m.has("obj"))
	if x!=null:marq.append({"x":float(x),"y":y,"z":z,"obj":1,"c":Color(.94,.69,.29)})
	if s!="":S.bref("objectif",.5)
func marques()->Array:return marq+hist.marques()
func titre_lieu(a:String,b:="")->void:hud.chap=[a,b,0.0]
const NOMS:={"Lan":"lan","Mei":"mei","Gao":"gao","Duan":"duan","Kai":"kai"}
const HU0:={"lan":Vector3(0,0,.45),"mei":Vector3(0,0,.6),"duan":Vector3(0,0,.12)};const HU1:={"duan":Vector3(.38,.30,0),"mei":Vector3(.55,0,0),"kai":Vector3(.45,.1,0),"gao":Vector3(0,.45,.18),"lan":Vector3(.2,0,.2)}
var voix_:=""
# ils se regardent, et celui qui parle s'anime
func regards()->void:
	var qui:String=NOMS.get(voix_,"-");var L:=[];for a in A:L.append([a.nom_,a])
	L.append(["duan",H.p])
	for z in L:
		var n:String=z[0];var p:Corps=z[1];p.parle_=S.bouche() if n==qui else 0.0;p.humeur=(HU0 if hist.etape==0 else HU1).get(n,Vector3.ZERO)
		if n=="duan" and not cine:continue
		var c:String=p.piste.c.nom;var ok:=c=="calme"or c=="parle"or c.contains("repos")or c=="genou"or c=="e_rend";var x:=0.0;var y:=0.0
		if ok:
			var b=null;var m:=6.5
			for w in L:if w[1]!=p:var d:float=w[1].position.distance_to(p.position)-(20 if w[0]==qui else 0);if d<m:m=d;b=w[1]
			if b!=null:var v:Vector3=b.os("head")-p.os("head");var g:=angle_difference(p.rotation.y,atan2(v.x,v.z));if absf(g)<1.9:x=clampf(g,-.95,.95);y=clampf(-atan2(v.y,maxf(.01,Vector2(v.x,v.z).length()))-(.62 if c=="genou" else 0.0),-.95,.55)
		if not(n=="duan" and p.has_meta("tete")):p.regard=Vector2(x,y)
		if p.has_meta("tete"):p.regard=Vector2(0,p.get_meta("tete"))
		if cine and n!="duan" and(c=="calme"or c=="parle"):
			if c!="calme":p.joue("calme",.5)
			if n==qui:p.sur_max=.5 if n=="gao" else .36;if p.nom_sur()!="parle":p.tient("parle")
			elif p.nom_sur()=="parle":p.tient("")
func dit(n:String,s:String,d:=-1.0,ou=null)->void:
	voix_=n;var k:=n+"|"+s;var dv:=S.duree(k);var a_=null
	for a in A:if a.nom_==NOMS.get(n,"-"):a_=a
	if dv>0 and not passe:S.parle(k,{"radio":n in["Kai","Mei"]and a_==null,"off":(n=="Lan" and a_==null)or n=="Cahier de Lan","ou":ou})
	hud.qui=n;hud.dit_=s;hud.tsil=1e9;var D:=dv+.42 if dv>0 else d if d>0 else maxf(1.7,.9+s.length()*.052)
	if passe:return
	await dodo(D)
	if passe:S.tais()
	if hud.dit_==s:hud.tsil=.35;voix_=""
var tcri:=0.0;var icri:=0
func cri(k:String,P:Vector3)->void:
	if t<tcri or cine or S.occupe():return
	var d:=P.distance_to(H.pos());if d>26:return
	var L:Array=Vie.CRIS[k];tcri=t+randf_range(2.4,5.4);icri+=1+randi()%2;S.parle("Crocs|"+L[icri%L.size()],{"fil":false,"ou":P,"v":.95-d/32})
func radio(L:Array)->void:for l in L:await dit(l[0],l[1],l[2] if l.size()>2 else -1.0)
func fondu(v:float,d:=.6)->void:
	nc=v;nv=1/d;await attend(func():
		if passe:noir=v
		return absf(noir-v)<.01)
func scene(f:Callable)->void:
	aide();objectif();cine=true;passe=false;H.stop();if H.etat!="mort" and H.sol:H.etat="cine";H.p.joue("repos",.3)
	await f.call();fin_scene()
func fin_scene()->void:
	cine=false;passe=false;plan_=null;qte=false;hud.tsil=0;if H.etat=="cine":H.etat="libre"
static func v3(a)->Vector3:return a if a is Vector3 else Vector3(a[0],a[1],a[2])
func plan(a,b,d:=4.0,o:={})->void:pk=0;pkc=0;var f:float=o.get("f",42.0);plan_={"a":v3(a),"a2":v3(o.get("a2",a)),"b":v3(b),"b2":v3(o.get("b2",b)),"d":d,"f":f,"f2":o.get("f2",f),"t":0.0,"vb":v3(b)}
func choix(q:String,a:String,b:String)->int:return await menus.choix(q,a,b)
func serre(d:=.6)->void:pkc=1;pkd=d;await attend(func():return pk>=1)
func passage(f:Callable)->void:
	libre=false;if H.etat!="mort" and H.sol:H.etat="libre"
	await serre();await f.call();cd_=2.4;ck=1;await dodo(.07);pkc=0;pkd=1.05;libre=true
# ---------- partie
const FICH:="user://jade.json"
func _lit()->void:
	if not FileAccess.file_exists(FICH):return
	var s=JSON.parse_string(FileAccess.get_file_as_string(FICH))
	if s is Dictionary and s.has("s"):
		reg.merge(s.get("reg",{}),true);sauve_.merge(s.s,true);sauve_.etape=int(sauve_.etape);sauve_.pages=sauve_.pages.map(func(x):return int(x));existe=sauve_.etape>0 or sauve_.has("dbt")
func sauve()->void:
	if essai:return
	var f:=FileAccess.open(FICH+".tmp",FileAccess.WRITE);if f==null:return
	f.store_string(JSON.stringify({"reg":reg,"s":sauve_}));f.close();DirAccess.rename_absolute(FICH+".tmp",FICH)
func titre()->void:
	en_jeu=false;titre_=true;run+=1;nettoie();lieu("");cine=true;calme=true;nc=0;nv=.8;heure("soir");H.armer(true);var x:=-52.0;var z:=150.0;var y:=C.sol(x,z,99);H.a.tout_bras();H.place(Vector3(x,y,z),1.62);H.etat="cine";H.p.tient("");H.p.joue("repos",0);hud.mode="titre";hud.boss_n="";plan([x+2.2,y+1.32,z+2.5],[x-.54,y+1.35,z+.6],60,{"a2":[x+2.7,y+1.5,z+2.1],"f":36.0});if menus!=null:menus.titre()
func commence(neuf:bool,e:=-1)->void:
	S.bref("clic",.6);titre_=false;en_jeu=true;calme=false;hud.mode="jeu"
	if neuf:sauve_={"etape":0,"fronts":{},"pages":[],"echos":0,"am":{"vie":0,"energie":0,"guide":0,"onde":0,"bond":0},"fin":null,"forme":0,"dbt":1}
	existe=true;H.rage=0;ameliore();sauve();if not cmd.tactile and OS.get_name()!="Android":Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	hist.lance(e if e>=0 else int(sauve_.etape))
func met_pause(v:bool)->void:
	if not en_jeu or(pause_choix and v):return
	pause=v;S.bref("clic",.5);if v:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;menus.pause()
	else:
		menus.ferme();sauve();if not cmd.tactile and OS.get_name()!="Android":Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func quitte()->void:pause=false;pause_choix=false;S.tais();sauve();aide();objectif();titre()
func _notification(w:int)->void:
	if not pret:return
	if w==NOTIFICATION_WM_GO_BACK_REQUEST:
		if pause:met_pause(false)
		elif en_jeu:met_pause(true)
		else:get_tree().quit()
	elif w==NOTIFICATION_APPLICATION_PAUSED or w==NOTIFICATION_WM_WINDOW_FOCUS_OUT and OS.get_name()=="Android":
		if en_jeu and not pause and not essai:met_pause(true)
func qualite_()->void:
	if reg.qual=="basse":
		while niveau<3:allege(niveau+1)
		get_viewport().scaling_3d_scale=minf(echelle0(),.62)
	elif reg.qual=="haute":get_viewport().scaling_3d_scale=minf(1,echelle0()*1.15)
