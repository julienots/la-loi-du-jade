# La Loi du Jade, version Godot : boucle, camera, combat, trait
class_name Jeu extends Node3D
var C:Collisions;var V:Vallee;var H:Heros;var E:=[];var fx:Effets;var cmd:=Commandes.new();var hud:Hud;var cam:Camera3D;var t:=0.0;var pret:=false
var cy:=0.0;var cp:=.10;var cd_:=2.4;var ch:=0.0;var cs:=Vector4.ZERO;var ccb:=Vector2.ZERO;var cq:=Vector3.ZERO;var cqv:=Vector3.ZERO;var cro:=0.0;var crv:=0.0;var cvi:=0.0;var cy0:=0.0;var cg:=0.0;var csec:=0.0;var clibre:=0.0;var cpr:=0.0;var ck:=1.0;var raz:=true;var cserre:=0.0;var cmo:=0.0
var cible:=Vector3.ZERO;var verrou=null
var rl:=0.0;var rf:=1.0;var gel:=0.0;var clem:=.7;var combat:=false;var a_finir=null
var groupes:=[];var sons:={};var voix:=[];var ivoix:=0
var traces:=[];var ondes_h:=[]
var tactile_force:=false;var fige:=false;var auto=null
const GROUPES:=[[["sbire",50,-3,0],["sbire",53,-5,.6],["sbire",47.5,-1,-.4]],[["lame",-35,3,1.4],["sbire",-37,0,1.2],["sbire",-37,6,1.8]],[["colosse",-118,-15,-.5],["lame",-122,-13,0],["sbire",-117,-19,0],["sbire",-124,-20,0]],[["colosse",82,-220,0],["colosse",74,-220,0],["lame",78,-221,0],["lame",80,-217,0],["sbire",76,-217,0]]]
func _ready()->void:
	Engine.max_fps=60;RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true);cam=Camera3D.new();cam.near=.06;cam.far=900;cam.fov=54;add_child(cam);hud=Hud.new();hud.J=self;var cl:=CanvasLayer.new();add_child(cl);cl.add_child(hud);hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);var vp:=get_viewport();vp.scaling_3d_mode=Viewport.SCALING_3D_MODE_BILINEAR;vp.scaling_3d_scale=echelle0()
	await etape(.03);V=Vallee.new();add_child(V);await V.charge(etape);C=V.C;fx=Effets.new();add_child(fx);_sons();H=Heros.new(self);await etape(.92);depart();await etape(.97)
	# premiers rendus pendant le voile : aucune compilation en plein jeu
	H.a.trace_debut();fx.onde(H.pos(),1);fx.bulle(H.pos(),1);fx.gerbe(H.pos(),3,Vector3.UP,1);fx.poussiere(H.pos(),2);H.a.coupe();pret=true
	for i in 8:await get_tree().process_frame
	hud.voile=-1.0
func echelle0()->float:var h:=float(DisplayServer.window_get_size().y);return clampf(760.0/maxf(h,1),.55,1)
func etape(x:float)->void:print("etape %.2f a %d ms"%[x,Time.get_ticks_msec()]);hud.voile=x;hud.queue_redraw();await get_tree().process_frame;await get_tree().process_frame
func depart()->void:
	for e in E:e.retire()
	E.clear();groupes.clear()
	for g in GROUPES:
		var q:={"m":[],"alerte":false,"vue":12.0};groupes.append(q)
		for e in g:E.append(Ennemi.new(self,e[0],e[1],e[2],e[3],q))
	H.pv=H.pvm;H.en=H.enm;H.etat="libre";var x:=45.0;var z:=15.0;H.place(Vector3(x,C.sol(x,z,C.terre(x,z)+.5),z),PI-.25);H.p.joue("repos",.1);cy=PI-.25;cp=.08;raz=true;hud.fin=0
func _sons()->void:
	for f in["claque","ricochet","coup","geste","pas","pas_dur","pas_eau","sort","onde","parade","bond","charge","cri","trait"]:sons[f]=load("res://son/"+f+".wav") if ResourceLoader.exists("res://son/"+f+".wav") else null
	for i in 14:var a:=AudioStreamPlayer3D.new();a.unit_size=6;a.max_distance=60;a.attenuation_filter_cutoff_hz=9000;add_child(a);voix.append(a)
	for f in[["vent",-15.0],["musique",-13.0]]:
		if ResourceLoader.exists("res://son/"+f[0]+".ogg"):var a:=AudioStreamPlayer.new();var s=load("res://son/"+f[0]+".ogg");s.loop=true;a.stream=s;a.volume_db=f[1];add_child(a);a.play()
func son(n:String,x:Vector3,v:=1.0,h:=1.0)->void:
	if sons.get(n)==null:return
	var a:AudioStreamPlayer3D=voix[ivoix];ivoix=(ivoix+1)%voix.size();a.stream=sons[n];a.position=x+Vector3(0,1,0);a.volume_db=linear_to_db(v);a.pitch_scale=h*randf_range(.96,1.04);a.play()
func pas(P:Vector3,v:float)->void:
	var h:=C.terre(P.x,P.z);var dur:=P.y>h+.08;var eau:=h<-.02 and not dur;son("pas_eau" if eau else "pas_dur" if dur else "pas",P,.22+minf(.4,v*.05),randf_range(.9,1.1));traces.append([P,.42,1.0])
	if not dur and not eau and v>5.6:fx.poussiere(P,2,.22)
func vibre(ms:int)->void:
	if cmd.tactile:Input.vibrate_handheld(ms,.4)
func secoue(k:float)->void:csec=minf(.6,maxf(csec,k))
func ralenti(f:float,d:float)->void:rf=f;rl=d
func message(s:String)->void:hud.dit(s)
func vide()->void:message("Plus d'énergie : frappe pour la recharger")
func defaite()->void:ralenti(.35,1.4);get_tree().create_timer(3.0).timeout.connect(func():depart())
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
	for o in E:if o.vivant and o.etat in["approche","attaque"]and o.cour>=.32:
		tot+=1
		if o!=e and o.pos().distance_squared_to(H.pos())<d:n+=1
	return n<(3 if tot>6 else 2)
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
		if e.touche(dg,v,fort,1.0 if fort>1 else 0.0):n+=1;var q:Vector3=e.pos()-v*.25;q.y=P.y+1.25;fx.impact(q,v,maxf(.5,fort));son("coup",q,.6+fort*.25,1.05-fort*.15);H.en=minf(H.enm,H.en+(9 if fort>0 else 6))
	if n:gel=.095 if fort>1 else .055;secoue(.05+fort*.1);cq+=f*(.05+fort*.05);hud.serie+=n;hud.tserie=2.2;vibre(18)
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
			if e.touche(15 if tr else 9,D,1.0 if e.pv<20 else .55 if tr else 0.0,0,true):fx.gerbe(c,10,D,4);fx.lueur(c,1.6);son("ricochet",c,.55,.8);gel=maxf(gel,.018);secoue(.05);hud.serie+=1;hud.tserie=2.2
func sur_neutre(_e)->void:pass
const LIEUX:=["le marché","la rive ouest","l'escalier du dojo","la porte de la forteresse"]
func objectif()->Array:
	var b:=1e9;var r:=[]
	for i in groupes.size():
		var c:=Vector3.ZERO;var n:=0
		for e in groupes[i].m:if is_instance_valid(e)and e.vivant and not e.fini and e.etat not in["rend","fuite"]:c+=e.pos();n+=1
		if n and i<b:b=i;r=[c/n,LIEUX[i],n]
	return r
func sur_mort(e)->void:
	H.pv=minf(H.pvm,H.pv+7);var rest:=E.any(func(o):return o!=e and o.vivant and o.gr==e.gr and o.etat not in["rend","fuite"]);ralenti(.55 if rest else .22,.12 if rest else .75)
	for o in E.duplicate():if o!=e and o.vivant and o.pos().distance_to(e.pos())<14:o.effraie(.17)
	if not rest:message("La place est à toi")
func herbe_onde(P:Vector3,R:float)->void:ondes_h.append([P,R,0.0])
# ---------- le trait : la courbe dessinee devient un chemin dans l'espace
var trait_:="";var tt:=0.0;var tP0:=Vector3.INF;var tL:=0.0;var tdr:=-1.0;var tpx:=PackedVector2Array();var t3:=PackedVector3Array();var trait_cap:=0.0;var trait_haut:=0.0;var tplein:=false;var boucle:=false;var tf_:=0.0
func trait_point(s:Vector2)->Vector3:
	var O:=cam.global_position;var d:=cam.project_ray_normal(s);var f:=-cam.global_basis.z;var df:=d.dot(f);var w:=0.0;var ze:=0.0;var som:=0.0;var n:=0;var ec:=get_viewport().get_visible_rect().size
	for e in E:
		if not e.vivant or e.etat=="fuite":continue
		var P:Vector3=e.pos();var z:=(P+Vector3.UP-O).dot(f)
		if z<1 or z>22:continue
		var a:=cam.unproject_position(P+Vector3(0,.25,0));var b:=cam.unproject_position(P+Vector3(0,1.75,0));var q:=s.distance_to(Geometry2D.get_closest_point_to_segment(s,a,b))-absf(a.y-b.y)*.13;var k:=1-smoothstep(0,maxf(46,ec.y*.2),q)
		if a.x>-60 and a.x<ec.x+60 and z<15:som+=z;n+=1
		if k>w:w=k;ze=z
	var ba:=som/n if n else 6.2;var l:=(w*ze+(1-w)*(tdr*.55+ba*.45 if tdr>0 else ba))/df;var r:=C.rayon(O,O+d*24,.02)
	if r.size():l=minf(l,r.t*24-.28)
	if d.y<-.02:l=minf(l,(O.y-H.pos().y-.16)/-d.y)
	l=maxf(1.5,l);tdr=l*df;return O+d*l
func trait_ajoute(s:Vector2)->void:
	if tpx.size():
		var q:=tpx[-1]
		if s.distance_to(q)<3:return
		s=q.lerp(s,.72)
	else:trait_="dessin";H.a.trace_debut();son("trait",H.pos(),.6);tpx.append(s)
	var q:=tpx[-1];var n:=maxi(1,ceili(q.distance_to(s)/11))
	for i in range(1,n+1):
		if tplein:break
		var p:=trait_point(q.lerp(s,i/float(n)))
		if tP0!=Vector3.INF:
			var l:=p.distance_to(tP0)
			if l<.07:continue
			if l>1.1:p=tP0.lerp(p,.55)
			var c:=minf(l,2)
			if tL+c>34 or H.en<5:tplein=true;break
			tL+=c;H.en-=c*1.45
		tP0=p;H.a.trace_point(p);t3.append(p)
	tpx.append(s)
func trait_ouvre()->void:
	if H.en<16:vide();return
	if H.etat in["mort","plonge","onde","exec"]:return
	if H.guide:H.lache_guide()
	if H.sol and H.etat!="libre":H.va("libre")
	trait_="pret";tt=0;tL=0;tpx.clear();t3.clear();tP0=Vector3.INF;tdr=-1;tplein=false;tf_=1;trait_cap=cy;cmd.trait_on=true;cmd.trait_id=-1;cmd.trait_fin=false;cmd.L.clear();H.trace=true;H.p.tient("doigt")
func trait_ferme()->void:
	cmd.trait_on=false;H.trace=false
	if H.p.nom_sur()=="doigt":H.p.tient("")
func trait_maj(dt:float)->void:
	if trait_=="" or trait_=="vol":
		if cmd.presse("trait"):trait_ouvre()
		tf_=maxf(0,tf_-dt*(2.2 if trait_=="" else .5))
		return
	tt+=dt;rl=.12;rf=.10 if trait_=="pret" else .17;H.inv=maxf(H.inv,.1)
	if H.etat=="mort":trait_ferme();trait_="";H.a.coupe();return
	for s in cmd.L:trait_ajoute(s)
	cmd.L.clear()
	if tpx.size():var d:=cam.project_ray_normal(tpx[-1]);trait_cap=atan2(d.x,d.z);trait_haut=clampf(-asin(d.y),-1,.8)
	if trait_=="pret":
		if tt>6 or(tt>.3 and cmd.presse("trait")):trait_ferme();trait_=""
	elif cmd.trait_fin or tplein or tt>7:
		trait_ferme()
		if t3.size()<2 or tL<.5:trait_="";H.a.coupe();return
		var l:=0.0
		for i in range(1,tpx.size()):l+=tpx[i].distance_to(tpx[i-1])
		boucle=l>get_viewport().get_visible_rect().size.y*.55 and tpx[0].distance_to(tpx[-1])<maxf(60,l*.17)
		if boucle:
			var p:=t3[-1];var q:=t3[0];var n:=maxi(1,ceili(p.distance_to(q)/.3))
			for i in range(1,n+1):H.a.trace_point(p.lerp(q,i/float(n)))
		H.a.trace_fin(2 if boucle else 0);trait_="vol";ralenti(.55,.12);son("geste",H.pos(),.7,.7);secoue(.07)
func trait_fini()->void:
	trait_=""
	if t3.is_empty():return
	var m:=t3[-1];var r:=1.35
	if boucle:
		m=Vector3.ZERO
		for p in t3:m+=p
		m/=t3.size();r=0
		for p in t3:r=maxf(r,Vector2(p.x-m.x,p.z-m.z).length())
		r=clampf(r,1.4,5);fx.onde(Vector3(m.x,C.sol(m.x,m.z,H.pos().y+1,.3),m.z),r*1.5);fx.gerbe(m,34,Vector3(0,.6,0),8);son("onde",m,.8,1.2);secoue(.32);gel=.06
	fx.bulle(m,r*1.4);fx.lueur(m,4);fx.gerbe(m,14,Vector3.ZERO,5)
	for e in E.duplicate():
		if not e.vivant or e.etat=="fuite":continue
		var v:Vector3=e.pos()-m;var y:=v.y+1;v.y=0
		if v.length()<r and absf(y)<2.4:e.touche(34 if boucle else 14,v.normalized()*(-1 if boucle else 1),1.35 if boucle else 1.1,1.5 if boucle else .5,true);e.effraie(.12)
# ---------- camera a ressorts
func camera(dt:float,l:Vector2)->void:
	var P:=H.pos();var ex:=func(q:float)->float:return 1-exp(-dt*q)
	csec=maxf(0,csec-dt*1.3*(1+csec));var s:=csec*csec*.9;var tr:=t*31;cy=wrapf(cy-l.x,-PI,PI);cp=clampf(cp+l.y,-1.05,1.15);cg+=((1.0 if H.guide else 0.0)-cg)*ex.call(9)
	clibre=0.0 if l!=Vector2.ZERO or H.guide or combat or trait_!="" else clibre+dt
	if cmd.tactile and clibre>.9 and H.vit>1.2 and H.etat=="libre":
		var a:=angle_difference(cy,atan2(H.vx,H.vz));var k:=minf(1,(clibre-.9)*1.2)*minf(1,H.vit/4.4)
		if absf(a)<2.5:cy+=sin(a)*k*.55*dt
		cp+=(.10-cp)*k*.5*dt
	if raz or Vector2(P.x-cs.x,P.z-cs.y).length()>2.5:cs=Vector4(P.x,P.z,0,0)
	var n:=maxi(1,ceili(dt/.012));var h:=minf(dt,.1)/n
	for i in n:cs.z+=(529*(P.x-cs.x)-46*cs.z)*h;cs.w+=(529*(P.z-cs.y)-46*cs.w)*h;cs.x+=cs.z*h;cs.y+=cs.w*h;cqv+=(-210*cq-15*cqv)*h;cq+=cqv*h;crv+=(-150*cro-17*crv)*h;cro+=crv*h
	var b:=Vector2.ZERO;var bn:=0.0
	if combat and not H.guide:
		for e in E:if e.vivant and e.gr.alerte and e.etat!="fuite":
			var v:=Vector2(e.pos().x-P.x,e.pos().z-P.z);var d:=v.length()
			if d<7:b+=v*(1-d/7);bn+=1-d/7
		if bn>0:b/=bn;b=b.normalized()*minf(.5,b.length()*.2)
	ccb=ccb.lerp(b,ex.call(2.6));var Y:=H.p.rotation.y;var w:=angle_difference(cy0,Y)/maxf(dt,.004);cy0=Y;cvi+=((clampf(w*H.vit*.0021,-.026,.026) if H.sol else 0.0)-cvi)*ex.call(3.2)
	cserre=lerpf(cserre,1.0 if H.etat=="exec" else 0.0,ex.call(6));var vit:=minf(1,H.vit/8);cd_+=((2.62+(.42 if combat else 0.0)-cg*.75-cserre*.7+(.35 if H.etat=="air" else 0.0))-cd_)*ex.call(5);cam.fov+=((50+vit*11-cg*5-cserre*6+(4 if combat else 0)+(3 if H.etat=="esquive" else 0))-cam.fov)*ex.call(5)
	var S:=sin(cy);var K:=cos(cy);var c_:=cos(cp);var d:=Vector3(S*c_,-sin(cp),K*c_);ch+=(P.y-ch)*(1-exp(-dt*(14 if absf(P.y-ch)>1.5 else 9)))
	if raz:ch=P.y;raz=false
	var ep:=.42+cg*.16+cpr*.30;var y:=ch+1.50-vit*.05+cg*.08;var a:=Vector3(P.x-K*ep*.4,y,P.z+S*ep*.4);var o:=Vector3(cs.x-K*ep*.4+ccb.x,y,cs.y+S*ep*.4+ccb.y);var r:=C.rayon(a,o,.16,true)
	if r.size():o=a.lerp(o,maxf(0,r.t-.1))
	var but:=o-d*cd_+Vector3(-K*ep*.6,.10,S*ep*.6);r=C.rayon(o,but,.18,true);var k:=maxf(.12,r.t-.02) if r.size()else 1.0;ck=k if k<ck else ck+(k-ck)*ex.call(3.5);var x:=o.lerp(but,ck);var lo:=x.distance_to(o);var pr:=clampf((1.75-lo)/1.1,0,1);cpr+=(pr-cpr)*ex.call(7);cmo+=(pr*.40-cmo)*ex.call(7);x.y+=cmo;d.y-=cmo*.40;x+=Vector3(sin(tr)*s*.5,cos(tr*1.27)*s*.5,0)+cq;var g:=C.terre(x.x,x.z)+.22
	if x.y<g:x.y=g
	cam.position=x;cam.look_at(x+d.normalized()+cq*Vector3(.4,.55,.4)*.0+Vector3(0,cq.y*.4,0));cam.rotate_object_local(Vector3.BACK,sin(tr*.8)*s*.05+cro+cvi);H.p.visible=lo>.6
func vise(dt:float)->void:
	if not H.guide:verrou=null;cible=H.pos()+Vector3(0,1.3,0)-cam.global_basis.z*5;return
	var d:=-cam.global_basis.z;var a:=cam.global_position+d*2.6;var r:=C.rayon(a,a+d*30);var L:float=r.t*30 if r.size()else 30.0;var b=null;var bs:=.105
	for e in E:if e.vivant and e.etat!="fuite":
		var v:Vector3=e.pos()+Vector3(0,1.1,0)-cam.global_position;var l:=v.length();var g:=v.angle_to(d)
		if l<L+3.5 and g<bs+.35/l:bs=g;b=e
	verrou=b;cible=cible.lerp(b.pos()+Vector3(0,1.15,0) if b!=null else a+d*maxf(1.5,L-.3),1-exp(-dt*22))
func _input(e:InputEvent)->void:
	if not pret:return
	if e is InputEventMouseButton and not cmd.tactile and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED and not DisplayServer.is_touchscreen_available()and OS.get_name()!="Android":pass
	cmd.entree(e,get_viewport().get_visible_rect().size)
func _process(dt0:float)->void:
	if not pret or fige:return
	var vrai:=dt0;dt0=minf(dt0,.05)
	if auto!=null:auto.call(self,dt0)
	pas_(dt0);resolution(vrai)
func pas_(dt0:float)->void:
	var l:=cmd.lit(dt0);trait_maj(dt0);var k:=1.0
	if rl>0:rl-=dt0;k=rf
	if gel>0:gel-=dt0;k=.04
	var dt:=dt0*k;t+=dt;combat=E.any(func(e):return e.vivant and e.gr.alerte and e.etat not in["rend","fuite"]and e.pos().distance_to(H.pos())<34);a_finir=null
	if H.etat in["libre","coup"]:
		for e in E:if e.vivant and e.etat not in["rend","fuite"]and e.pos().distance_to(H.pos())<2.6 and(e.etat in["sol","peur"]or e.pv<e.pvm*.3):a_finir=e;break
	H.maj(dt)
	for i in range(E.size()-1,-1,-1):
		var e=E[i];var d:float=e.pos().distance_to(H.pos());e.p.visible=d<90
		if d<70:e.maj(dt)
		if e.fini:e.retire();E.remove_at(i)
	vise(dt);fx.maj(dt);camera(dt0,l);V.maj(dt,H.pos());_herbe(dt);cmd.fin();hud.maj(dt0)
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
	for e in E:if L.size()<12 and e.pos().distance_to(P)<14:L.append(Vector4(e.pos().x,e.pos().z,.5,.9))
	L.resize(12)
	for m in V.mh:m.set_shader_parameter("pas_",L)
# paliers : on retire d'abord ce qui se voit le moins
func allege(n:int)->void:
	niveau=n;var vp:=get_viewport()
	if n>=1:vp.msaa_3d=Viewport.MSAA_DISABLED;vp.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	if n>=2:V.env.glow_enabled=false;V.soleil.directional_shadow_max_distance=20;V.herbe_legere()
	if n>=3:V.soleil.shadow_enabled=false
	message("Réglages allégés pour garder la fluidité")
# ---------- la finesse suit la machine : on vise soixante images, le reste va dans l'image
var ri:=0.0;var rn:=0;var rlent:=0;var rvite:=0;var img:=60.0;var pire:=0.0;var pire_:=0.0;var fixe:=0.0;var niveau:=0;var tg_:=0.0;var tc_:=0.0;var mg:=0.0;var mc:=0.0
func resolution(dt:float)->void:
	ri+=dt;rn+=1;pire_=maxf(pire_,dt);var vr:=get_viewport().get_viewport_rid();tg_+=RenderingServer.viewport_get_measured_render_time_gpu(vr);tc_+=RenderingServer.viewport_get_measured_render_time_cpu(vr)+Performance.get_monitor(Performance.TIME_PROCESS)*1000
	if ri<1:return
	img=rn/ri;mg=tg_/rn;mc=tc_/rn;tg_=0;tc_=0;pire=pire_*1000;ri=0;rn=0;pire_=0;var vp:=get_viewport()
	if fixe>0:return
	if img<54:rlent+=1;rvite=0
	elif img>58.5:rvite+=1;rlent=0
	if rlent>=2:
		rlent=0
		if vp.scaling_3d_scale>.52 or(niveau>=3 and vp.scaling_3d_scale>.42):vp.scaling_3d_scale=maxf(.42,vp.scaling_3d_scale*.88)
		elif niveau<3:allege(niveau+1)
	elif rvite>=20 and vp.scaling_3d_scale<minf(.85,echelle0()*1.25):vp.scaling_3d_scale=minf(.85,vp.scaling_3d_scale*1.07);rvite=0
