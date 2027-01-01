# Interface : vie, energie, colere, dialogues, bandes, titres, carte, reperes, boutons, trait du doigt
class_name Hud extends Control
var J;var voile:=0.0;var vt:="Val-Cendre s’éveille";var opa:=1.0;var msg:="";var tm:=0.0;var serie:=0;var tserie:=0.0;var F:Font;var FT:Font;var FL:Font;var vv:=1.0;var ve:=1.0;var vs:=1.0;var tact:=false;var mode:="";var aide:="";var ta:=0.0;var at_:="";var obj:="";var to_:=0.0;var chap:=[];var qui:="";var dit_:="";var tsil:=0.0;var bd:=0.0;var boss_n:="";var vb:=1.0;var tb:=0.0;var lettre:="";var tl:=0.0;var lt_:="";var vis:=0.0;var tv:=0.0;var plan:Texture2D;var ic:={};var tp:=0.0;var vig:Texture2D;var pap:Texture2D;var post:ColorRect;var ps:=Vector3.ZERO;var rp:=0.0;var rv:=0.0;var posee:=0.0
const OR:=Color(1,.80,.46);const IV:=Color(.953,.914,.847);const RG:=Color(.88,.22,.17);const VT:=Color(.74,.50,1.0);const NU:=Color(.047,.039,.043)
func _init()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE;F=load("res://ui/texte.woff2");FT=load("res://ui/titre.woff2");var v:=FontVariation.new();v.base_font=load("res://ui/lettre.ttf");v.variation_opentype={"wght":500};FL=v;plan=load("res://ui/plan.webp");pap=load("res://tex/papier.png")
	for n in["frappe","guide","saut","esquive","onde","parade","agir","trait","dragon","fouet","rafale","etau","tornade","meteores","violet","trou","rayon","roues","temps","faille","jugement"]:ic[n]=load("res://ui/i_%s.svg"%n)
	var g:=Gradient.new();g.set_color(0,Color(1,1,1,0));g.set_color(1,Color(1,1,1,1));for i in range(1,8):var q:=i/8.0;g.add_point(q,Color(1,1,1,(1-pow(1-.375*q*q,.4545))/.1925))
	var t:=GradientTexture2D.new();t.gradient=g;t.fill=GradientTexture2D.FILL_RADIAL;t.fill_from=Vector2(.5,.5);t.fill_to=Vector2(1.2071,.5);t.width=128;t.height=128;vig=t
	# passe plein ecran : flou de vitesse et couleurs qui se decalent, seulement quand il y en a
	post=ColorRect.new();post.show_behind_parent=true;post.mouse_filter=MOUSE_FILTER_IGNORE;var m:=ShaderMaterial.new();m.shader=Shader.new();m.shader.code="shader_type canvas_item;uniform sampler2D e:hint_screen_texture,filter_linear;uniform float r=0.;uniform float a=0.;uniform float s=0.;void fragment(){vec2 d=SCREEN_UV-.5;float l=dot(d,d)*4.;vec3 c=vec3(0.);for(int i=0;i<6;i++){float k=(float(i)/5.-.5)*r*.10*l;c+=vec3(textureLod(e,SCREEN_UV+d*(k+a*.007*l),0.).r,textureLod(e,SCREEN_UV+d*k,0.).g,textureLod(e,SCREEN_UV+d*(k-a*.007*l),0.).b);}c/=6.;float m=dot(c,vec3(.3,.5,.2));c=mix(c,c*mix(vec3(.30,.24,.50),vec3(1.),smoothstep(.42,.95,m))*(1.-.35*l),s);COLOR=vec4(c,1.);}";post.material=m;post.visible=false;add_child(post);post.set_anchors_preset(Control.PRESET_FULL_RECT)
func dit(s:String)->void:msg=s;tm=2.6
func touche(e:InputEvent)->bool:
	var p:=Vector2.ZERO
	if e is InputEventScreenTouch and e.pressed:J.cmd.tactile=true;p=e.position
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED:p=e.position
	else:return false
	var u:=size.y/768.0;if p.distance_to(Vector2(size.x-50*u,50*u))<52*u:J.met_pause(true);return true
	if J.cine:
		if J.qte:J.cmd.f["agir"]=true
		elif tp>0 and p.x>size.x-230*u and p.y>size.y-130*u:J.passe=true
		else:tp=3.5
		return true
	return false
func maj(dt:float)->void:
	var H=J.H;tm=maxf(0,tm-dt);tserie-=dt;tp=maxf(0,tp-dt);if tserie<=0:serie=0
	if voile<0:opa=maxf(0,opa-dt*1.1)
	if J.menus!=null and(opa>0 or J.menus.modulate.a<1):J.menus.modulate.a=clampf(1-opa*1.9,0,1) # le menu nait quand le titre du chargement est parti
	if chap.size():chap[2]+=dt;if chap[2]>4.6:chap=[]
	if tsil<1e8:tsil=maxf(0,tsil-dt)
	bd=move_toward(bd,1.0 if J.cine and mode=="jeu" else 0.0,dt*2.4);ta=move_toward(ta,1.0 if aide!="" else 0.0,dt*4);if aide!="":at_=aide
	to_=move_toward(to_,1.0 if obj!="" and not J.cine else 0.0,dt*3);tb=move_toward(tb,1.0 if J.boss!=null and not J.cine else 0.0,dt*2);tl=move_toward(tl,1.0 if lettre!="" else 0.0,dt*1.2);if lettre!="":lt_=lettre
	if J.boss!=null:vb=lerpf(vb,J.boss.pv/J.boss.pvm,1-exp(-dt*6))
	else:vb=1.0
	vv=lerpf(vv,H.pv/H.pvm,1-exp(-dt*9));ve=lerpf(ve,H.en/H.enm,1-exp(-dt*12));vs=maxf(vv,vs-dt*.28);var vif:bool=J.combat or H.pv<H.pvm*.985 or H.en<H.enm*.97 or H.guide;tv=0.0 if vif else tv+dt;vis=move_toward(vis,1.0 if tv<3.5 else 0.0,dt*(5 if tv<3.5 else 1.4));tact=DisplayServer.is_touchscreen_available()or J.cmd.tactile;posee=0.0 if J.cmd.k.values().any(func(v):return v)or J.combat else posee+dt;_boutons()
	# passe d'image
	var sp:bool=H.etat=="libre" and H.vit>4.8 and not J.cine;var cib:=Vector3(.30 if sp and J.niveau<1 else .32 if H.etat=="esquive" else 0.0,.9 if J.rl>0 and J.rf<.5 else .5 if J.gel>0 else 0.0,0);rp+=(cib.x-rp)*minf(1,dt*7);rv+=(cib.y-rv)*minf(1,dt*8);var so:float=minf(1.0,H.vi.pv.som)*.85;post.visible=((rp>.03 or rv>.05)and J.niveau<2 or so>.02)and mode=="jeu"
	if post.visible:post.material.set_shader_parameter("r",rp);post.material.set_shader_parameter("a",rv);post.material.set_shader_parameter("s",so)
	var sa:=.8 if H.etat=="mort" else .25 if J.rl>0 and not J.cine else 0.0;ps.z+=(sa-ps.z)*minf(1,dt*3);J.V.we.environment.adjustment_saturation=(1.0 if J.ville else 1.2)*(1-ps.z);queue_redraw()
func _boutons()->void:
	var s:=size;var u:=s.y/768.0;var B:=[];var o:=Vector2(s.x-140*u,s.y-140*u);var H=J.H
	if not J.cine and mode=="jeu" and J.libre:
		B.append({"n":"frappe","c":o,"r":66*u})
		var L:=[["saut",-172.0,148.0,48],["esquive",-133.0,150.0,46],["parade",-94.0,150.0,46]]
		if H.arme_:L.append_array([["guide",-160.0,262.0,50],["trait",-130.0,266.0,50],["onde",-99.0,264.0,50]])
		if H.arme_ and H.vi.ici():L.append(["violet",-116.0,376.0,46])
		if J.act!=null or J.a_finir!=null:L.append(["agir",-187.0,268.0,48])
		if H.rage>=100 and H.arme_ and not J.calme:L.append(["dragon",-145.0,374.0,52])
		for q in L:B.append({"n":q[0],"c":o+Vector2.from_angle(deg_to_rad(q[1]))*q[2]*u,"r":q[3]*u})
	J.cmd.boutons=B
func _jauge(x:float,y:float,L:float,h:float,v:float,c:Color,a:float,tr:=0.0)->void:
	var b:=h*1.1;var f:=func(l:float,m:float)->PackedVector2Array:return PackedVector2Array([Vector2(x-m,y-m),Vector2(x+l+m*1.6,y-m),Vector2(x+l-b+m*.6,y+h+m),Vector2(x-m,y+h+m)])
	draw_colored_polygon(f.call(L,1.8),Color(.03,.025,.025,.55*a));if tr>v+.004:draw_colored_polygon(f.call(maxf(b*1.2,L*tr),0.0),Color(1,.886,.745,.75*a))
	if v>.012:var P:PackedVector2Array=f.call(maxf(b*1.2,L*v),0.0);var k:=Color(c.r*.65,c.g*.55,c.b*.6,a);draw_polygon(P,PackedColorArray([k,Color(c,a),Color(c,a),k]));draw_line(P[0],P[1],Color(1,.94,.84,.30*a),1.5)
func txt(s:String,p:Vector2,t:int,c:Color,f:Font=null,al_:=HORIZONTAL_ALIGNMENT_LEFT,l:=-1.0)->void:
	if t<4 or c.a<.01:return
	if f==null:f=F
	draw_string_outline(f,p,s,al_,l,t,maxi(3,t/6),Color(0,0,0,.55*c.a));draw_string(f,p,s,al_,l,t,c)
func para(s:String,p:Vector2,l:float,t:int,c:Color,f:Font,al_:=HORIZONTAL_ALIGNMENT_CENTER)->void:draw_multiline_string_outline(f,p,s,al_,l,t,-1,maxi(3,t/6),Color(0,0,0,.6*c.a));draw_multiline_string(f,p,s,al_,l,t,-1,c)
func ecran(P:Vector3)->Variant:return null if J.cam.is_position_behind(P) else J.cam.unproject_position(P)
func _draw()->void:
	var s:=size;var u:=s.y/768.0;var c:=s/2
	if J.pret:
		if J.noir>.001:draw_rect(Rect2(Vector2.ZERO,s),Color(.012,.01,.012,J.noir))
		var H=J.H;var bas:float=maxf(H.sang*.9,(.55+.25*sin(J.t*4))*(1-H.pv/H.pvm/.3) if H.pv<H.pvm*.3 else 0.0) if mode=="jeu" else 0.0
		draw_texture_rect(vig,Rect2(Vector2.ZERO,s),false,Color(0,0,0,.1925).lerp(Color(.62,.02,.02,.75),clampf(bas,0,1)))
		if bd>0:var h:=s.y*.128*bd;draw_rect(Rect2(0,0,s.x,h),Color.BLACK);draw_rect(Rect2(0,s.y-h,s.x,h),Color.BLACK)
		if mode=="jeu":
			if not J.cine:_jeu(u,s,c)
			elif tp>0 and not J.qte:txt("Passer",Vector2(s.x-190*u,s.y-26*u),int(24*u),Color(IV,minf(1,tp)*.9),F,HORIZONTAL_ALIGNMENT_RIGHT,150*u)
			_textes(u,s)
	if opa>0:
		draw_rect(Rect2(Vector2.ZERO,s),Color(NU,opa));var ot:=clampf(opa*2.2-1.2,0,1);txt("La Loi du Jade",Vector2(0,c.y-10*u),int(72*u),Color(IV,ot),FT,HORIZONTAL_ALIGNMENT_CENTER,s.x);txt(vt,Vector2(0,c.y+34*u),int(22*u),Color(OR,ot*.8),F,HORIZONTAL_ALIGNMENT_CENTER,s.x)
		if voile>=0:draw_rect(Rect2(c.x-150*u,c.y+78*u,300*u,3*u),Color(1,1,1,.12));draw_rect(Rect2(c.x-150*u,c.y+78*u,300*u*minf(1,voile),3*u),OR)
func _jeu(u:float,s:Vector2,c:Vector2)->void:
	var H=J.H;var x:=46*u;_jauge(x,42*u,290*u,10*u,vv,Color(1,.35,.24) if vv<.3 else RG,vis,vs)
	if H.arme_:
		_jauge(x,60*u,220*u,5*u,ve,Color(.965,.74,.36),vis);var a:=maxf(vis,.55) if H.rage>0 or J.dragon.on else vis;var pl:bool=H.rage>=100 or J.dragon.on
		if a>.01:for i in 10:
			var f:=1.0 if J.dragon.on else clampf(H.rage/10-i,0,1);var p:=Vector2(x+(9+i*22)*u,86*u);draw_arc(p,7*u,0,TAU,24,Color(.04,.03,.03,.7*a),3.4*u,true);draw_arc(p,7*u,0,TAU,24,Color(IV,.28*a),2.2*u,true);var b:=.5+.5*sin(J.t*7-i*.7) if pl else 0.0
			if f>0:draw_arc(p,7*u,-PI/2,-PI/2+TAU*f,24,Color(1,.63+.3*b,.19+.55*b,a),3.2*u,true)
		# les quatre violets : leur propre reserve
		if H.vi.vu>.02:
			var av:float=maxf(vis,.55)*H.vi.vu;var fv:float=H.vi.jauge/100.0
			for i in 4:var p:=Vector2(x+(259+i*17)*u,86*u);draw_arc(p,8.5*u,0,TAU,30,Color(.04,.03,.05,.7*av),3.8*u,true);draw_arc(p,8.5*u,0,TAU,30,Color(IV,.22*av),2.4*u,true);if fv>0:draw_arc(p,8.5*u,-PI/2,-PI/2+TAU*fv,30,Color(.70,.42,1.0,av*(1.0 if fv*100>=H.vi.pv.cout() else .55)),3.0*u,true)
		if H.rage>=100 and not tact:txt("R  Dragon",Vector2(x+334*u,92*u),int(19*u),OR)
	if J.reg.get("mesure",false):
		txt("%d img/s"%roundi(J.img),Vector2(x,130*u),int(22*u),Color(.55,.95,.6) if J.img>=54 else Color(1,.8,.4) if J.img>=40 else Color(1,.45,.35));txt("pire %d ms   carte %.1f   calcul %.1f   finesse %d %%   palier %d"%[roundi(J.pire),J.mg,J.mc,roundi(get_viewport().scaling_3d_scale*100),J.niveau],Vector2(x,154*u),int(17*u),Color(1,1,1,.85))
	var pz:=Vector2(s.x-50*u,50*u);draw_circle(pz,25*u,Color(.05,.04,.045,.42),true,-1,true);for k in[-1,1]:draw_rect(Rect2(pz.x+k*6*u-2.2*u,pz.y-9*u,4.4*u,18*u),Color(IV,.85))
	if J.muet:return
	if H.guide:
		var p:Vector2=c;var v=J.verrou;if v!=null:var z=ecran(v.pos()+Vector3(0,1.15,0));if z!=null:p=z
		var r:=(20 if v!=null else 13)*u;for k in 3:var o:float=J.t*2.2+k*TAU/3;draw_arc(p,r,o,o+1.35,12,Color((VT if H.vi.guide and k==1 else OR) if v!=null else IV,.92),2.2*u,true)
		draw_circle(p,2.4*u,OR if H.a.guide or not H.vi.guide else VT)
	for e in J.E:
		if not e.vivant:continue
		var d:float=e.pos().distance_to(H.pos());if d>22:continue
		var z=ecran(e.pos()+Vector3(0,2.0*e.t.get("ech",1.0),0));if z==null:continue
		var p:Vector2=z
		if e.vu>0 and not e.boss and e.etat!="rend":_jauge(p.x-(44 if e.t.get("nom",false) else 30)*u,p.y,(88 if e.t.get("nom",false) else 60)*u,4*u,e.pv/e.pvm,Color(.91,.85,.75) if e.cour<.32 and not e.t.get("nom",false) else RG,minf(1,e.vu*2))
		if e.alarme>.05:var k:=Color(1,.23,.16) if e.alarme>.72 else Color(1,.88,.66);draw_arc(p+Vector2(0,-16)*u,(6+19*(1-e.alarme))*u,0,TAU,28,k,3*u,true);draw_circle(p+Vector2(0,-16)*u,3.4*u,k)
		if e==J.a_finir:txt("Achever" if tact else "F  Achever",p+Vector2(-70,-34)*u,int(19*u),OR,F,HORIZONTAL_ALIGNMENT_CENTER,140*u)
	_marques(u);if J.ville:_carte(u)
	if serie>2:var k:=1+maxf(0,tserie-2.35)*1.2;txt("%d"%serie,Vector2(s.x-420*u,s.y*.30),int(62*u*k),Color(OR,minf(1,tserie*1.5)),FT,HORIZONTAL_ALIGNMENT_RIGHT,200*u);txt("coups",Vector2(s.x-420*u,s.y*.30+26*u),int(19*u),Color(IV,minf(1,tserie*1.5)*.8),F,HORIZONTAL_ALIGNMENT_RIGHT,200*u)
	if tb>0:var L:=520*u;txt(boss_n,Vector2(0,54*u),int(23*u),Color(IV,tb),FT,HORIZONTAL_ALIGNMENT_CENTER,s.x);_jauge(c.x-L/2,68*u,L,8*u,vb,RG,tb)
	if to_>0 and tb<=0 and J.trait_=="":txt(obj,Vector2(0,50*u),int(23*u),Color(IV,to_*.95),F,HORIZONTAL_ALIGNMENT_CENTER,s.x)
	if J.rk>.01:_roue(u,c)
	_trait(u);if tact and J.trait_!="pret" and J.trait_!="dessin":_tactile(u)
func _marques(u:float)->void:
	var H=J.H;var s:=size;if J.trait_!="":return
	for m in J.marques():
		var d:=Vector2(m.x-H.pos().x,m.z-H.pos().z).length();if d<m.get("min",3.0):continue
		var P:=Vector3(m.x,m.y+2.6,m.z);var c:=s/2;var p:Vector2=J.cam.unproject_position(P);if J.cam.is_position_behind(P):p=c+(c-p).normalized()*s.x
		var x0:=120*u;var r:=Rect2(x0,116*u,s.x-x0-(470 if tact else 120)*u,s.y-(330 if tact else 240)*u);p=Vector2(clampf(p.x,r.position.x,r.end.x),clampf(p.y,r.position.y,r.end.y));var q:=(6 if m.has("p") else 9)*u;draw_colored_polygon(PackedVector2Array([p+Vector2(0,-q-3*u),p+Vector2(q+3*u,0),p+Vector2(0,q+3*u),p+Vector2(-q-3*u,0)]),Color(.04,.03,.03,.7));draw_colored_polygon(PackedVector2Array([p+Vector2(0,-q),p+Vector2(q,0),p+Vector2(0,q),p+Vector2(-q,0)]),m.c);txt("%d m"%roundi(d),p+Vector2(-45,30)*u,int(17*u),Color(IV,.92),F,HORIZONTAL_ALIGNMENT_CENTER,90*u)
func _carte(u:float)->void:
	var R:=62*u;var o:=Vector2(size.x-160*u,84*u);var H:Vector3=J.H.pos();var a:float=J.cy+PI;var k:=1.12*u;var ca:=cos(a);var sa:=sin(a);var P:=PackedVector2Array();var U:=PackedVector2Array();var w:=Color(1,1,1,.92)
	draw_circle(o,R+2*u,Color(.05,.043,.055,.62),true,-1,true)
	for i in 40:var d:=Vector2.from_angle(i*TAU/40)*R;P.append(o+d);var e:=d/k;U.append(Vector2((H.x+e.x*ca+e.y*sa+320)/640,(H.z-e.x*sa+e.y*ca+320)/640))
	draw_colored_polygon(P,w,U,plan)
	var f:=func(x:float,z:float)->Vector2:var d:=Vector2(x-H.x,z-H.z);return Vector2(d.x*ca-d.y*sa,d.x*sa+d.y*ca)*k
	for e in J.E:if e.vivant:var d:Vector2=f.call(e.pos().x,e.pos().z);if d.length()<R:draw_circle(o+d,3.4*u,Color(1,.29,.20),true,-1,true)
	for m in J.marques():draw_circle(o+(f.call(m.x,m.z) as Vector2).limit_length(R-6*u),(3.4 if m.has("p") else 5.2)*u,m.c,true,-1,true)
	var g:float=J.cy-J.H.p.rotation.y;var T:=PackedVector2Array();for q in[Vector2(0,-8),Vector2(5.6,6.6),Vector2(0,3.2),Vector2(-5.6,6.6)]:T.append(o+(q*u).rotated(g))
	draw_colored_polygon(T,IV);draw_arc(o,R,0,TAU,64,Color(.94,.69,.29,.5),1.8*u,true)
func _textes(u:float,s:Vector2)->void:
	if chap.size():
		var t:float=chap[2];var a:=smoothstep(0.0,.7,t)*smoothstep(4.6,3.7,t);var y:=s.y*(.80 if J.cine else .29);var x:=70*u if J.cine else 0.0;var al:=HORIZONTAL_ALIGNMENT_LEFT if J.cine else HORIZONTAL_ALIGNMENT_CENTER;txt(chap[0],Vector2(x,y),int(56*u),Color(IV,a),FT,al,s.x);if chap[1]!="":txt(chap[1],Vector2(x,y+34*u),int(23*u),Color(OR,a),F,al,s.x)
	if tm>0:txt(msg,Vector2(0,s.y*(.30 if ta>.1 and tact else .22)),int(26*u),Color(IV,minf(1,tm*2)),F,HORIZONTAL_ALIGNMENT_CENTER,s.x)
	if tl>0:
		var h:=s.y*.80;var w:=h*.86;var x:=s.x*.60;draw_texture_rect(pap,Rect2(x,s.y*.10,w,h),false,Color(1,1,1,tl));draw_multiline_string(FL,Vector2(x+w*.10,s.y*.10+h*.13),lt_,HORIZONTAL_ALIGNMENT_LEFT,w*.84,int(h*.046),-1,Color(.17,.14,.19,tl))
	if tsil>0 and dit_!="":
		var a:=minf(1,tsil*4);var l:=s.x*(.60 if not J.cine or not tact else .66);var x:=(s.x-l)/2 if tl<=0 else 40*u;if tl>0:l=s.x*.50
		var t:=int(27*u);var h:=F.get_multiline_string_size(dit_,HORIZONTAL_ALIGNMENT_CENTER,l,t).y;var y:=s.y*(.985 if J.cine else .885)-h
		if not J.cine:draw_style_box(_boite(),Rect2(x-10*u,y-32*u,l+20*u,h+44*u))
		txt(qui,Vector2(x,y-6*u),int(20*u),Color(OR,a),F,HORIZONTAL_ALIGNMENT_CENTER,l);para(dit_,Vector2(x,y+F.get_ascent(t)+2*u),l,t,Color(IV,a),F)
	if ta>0:_aide(u,s)
var bx:StyleBoxFlat
func _boite()->StyleBoxFlat:
	if bx==null:bx=StyleBoxFlat.new();bx.bg_color=Color(.04,.03,.035,.46);bx.set_corner_radius_all(int(size.y*.012))
	return bx
# aide : [clavier|tactile] devient une touche dessinee
func _aide(u:float,s:Vector2)->void:
	var M:=[];var i:=0;var t:=int(23*u)
	while i<at_.length():
		if at_[i]=="[":
			var j:=at_.find("]",i);var q:=at_.substr(i+1,j-i-1).split("|");M.append([q[1] if tact and q.size()>1 else q[0],true]);i=j+1
		else:
			var j:=at_.find("[",i);if j<0:j=at_.length()
			for w in at_.substr(i,j-i).split(" ",false):M.append([w,false])
			i=j
	var L:=[[]];var W:=[0.0];var mx:=s.x*(.52 if tact else .74);var e:=8*u
	for m in M:
		var w:=F.get_string_size(m[0],HORIZONTAL_ALIGNMENT_LEFT,-1,t).x+(24*u if m[1] else 0.0)
		if W[-1]+w>mx and L[-1].size():L.append([]);W.append(0.0)
		L[-1].append([m[0],m[1],w]);W[-1]+=w+e
	var h:=38*u;var haut:bool=tact and not J.qte and not J.cine;var y:=s.y*.135 if haut else s.y*(.78 if J.cine else .90)-h*L.size();if not haut and tsil>0 and not J.cine:y-=s.y*.14
	var wm:float=W.max();draw_style_box(_boite(),Rect2(s.x/2-wm/2-20*u,y-6*u,wm+34*u,h*L.size()+12*u))
	for k in L.size():
		var x:float=s.x/2-W[k]/2
		for m in L[k]:
			if m[1]:draw_rect(Rect2(x,y+k*h+4*u,m[2],h-8*u),Color(OR,.16*ta));draw_rect(Rect2(x,y+k*h+4*u,m[2],h-8*u),Color(OR,.75*ta),false,1.5*u);draw_string(F,Vector2(x+12*u,y+k*h+27*u),m[0],HORIZONTAL_ALIGNMENT_LEFT,-1,t,Color(OR,ta))
			else:draw_string(F,Vector2(x,y+k*h+27*u),m[0],HORIZONTAL_ALIGNMENT_LEFT,-1,t,Color(IV,ta))
			x+=m[2]+e
const NOMS:={"guide":"Doigt","trait":"Tracé","frappe":"Frapper","parade":"Garde"}
func _tactile(u:float)->void:
	var H=J.H;var pa:=1.0 if posee<6 else maxf(.42,1-(posee-6)*.6);var PV=H.vi.pv
	for b in J.cmd.boutons:
		# sur les trois boutons d'anneaux, un liseré violet dit que les quatre violets partiront avec les dix
		var on:bool=J.cmd.tient(b.n);var vb:bool=b.n=="violet";var se:float={"onde":PV.cout(),"trait":16.0,"guide":8.0}.get(b.n,-1.0);var duo:bool=se>=0 and(H.violets(se)or b.n=="guide" and H.vi.guide);var ac:bool=vb and H.vi.n!=""
		var ok:bool=true
		match b.n:
			"onde":ok=H.en>=H.po.cout()or duo
			"trait","guide":ok=H.reserve(se)or H.guide
			"violet":ok=ac or H.violets(PV.cout())
		var co:=VT if vb else OR;var ur:bool=b.n in["agir","dragon"];var a:=(1.0 if ok else .38)*(1.0 if ur else pa);var pu:=.5+.5*sin(J.t*6) if ur else 0.0;draw_circle(b.c,b.r,Color(.30,.12,.58,.62*a) if ac else Color(.06,.045,.05,(.55 if on else .34)*a),true,-1,true);draw_arc(b.c,b.r,0,TAU,56,Color(co,(.95 if on or ur or ac else .42)*a),(2.6 if on or ac else 1.6+pu*2)*u,true)
		if duo:draw_arc(b.c,b.r+4*u,0,TAU,56,Color(.66,.36,1.0,(.95 if on else .62)*a),2.2*u,true)
		var r:float=b.r*(.50 if on else .56);var im:Texture2D=ic[PV.q().ic] if vb else ic[H.po.q().n] if b.n=="onde" else ic[b.n];draw_texture_rect(im,Rect2(b.c-Vector2(r,r+b.r*.10),Vector2(r,r)*2),false,Color(co if on or ur or ac else IV,(.98 if on or ac else .88)*a))
		if vb:draw_arc(b.c,b.r+4*u,-PI/2,-PI/2+TAU*H.vi.jauge/100.0,56,Color(.66,.36,1.0,.95*a),3.2*u,true)
		txt(PV.q().t if vb else H.po.q().t if b.n=="onde" else NOMS.get(b.n,b.n.capitalize()),b.c+Vector2(-b.r*1.4,b.r*.72),int(13.5*u),Color(IV,.78*a),F,HORIZONTAL_ALIGNMENT_CENTER,b.r*2.8)
	# le manche : dans le cercle il marche, dehors il trotte, plus loin il court
	var m:=size.y*.115;var g:bool=J.cmd.gid>=0;var o:Vector2=J.cmd.g0 if g else Vector2(170*u,size.y-170*u);var al:int=J.cmd.al_ if g else 0;draw_circle(o,m,Color(.05,.04,.045,(.26 if g else .14)*pa),true,-1,true);draw_arc(o,m,0,TAU,56,Color(IV,(.40 if g else .22)*pa),1.6*u,true)
	var z:Vector2=J.cmd.gv*m*(clampf(J.cmd.tire,1.0,2.1) if g else 1.0);if al>0:draw_arc(o,m*1.32,0,TAU,64,Color(OR,.55 if al==1 else .30),2.2*u,true)
	if al>0:draw_arc(o,m*1.95,-PI*.82,-PI*.18,40,Color(OR,.85 if al==2 else .22),2.2*u,true)
	draw_circle(o+z,m*.40,Color(OR if al>0 else IV,(.55 if g else .25)*pa),true,-1,true);tal_=lerpf(tal_,1.0 if g and J.H.vit>.6 else 0.0,.12);if tal_>.02:txt(["Marche","Trot","Course"][al],o+Vector2(-m,m*1.34+18*u),int(15*u),Color(OR if al else IV,.75*tal_),F,HORIZONTAL_ALIGNMENT_CENTER,m*2)
var tal_:=0.0
# la roue : six parts autour du centre, celle qu'on vise s'avance
func _roue(u:float,c:Vector2)->void:
	var k:float=smoothstep(0,1,J.rk);var PL:Array=J.rp().L;var vi:bool=J.rq=="violet";var co:=VT if vi else OR;var n:=PL.size();var R1:=96*u;var R2:=(214+18*(1-k))*u;var H=J.H;draw_rect(Rect2(Vector2.ZERO,size),Color(.02,.015,.02,.38*k));var o:=c-Vector2(0,14*u)
	for i in n:
		var q:Dictionary=PL[i];var s_:bool=i==J.rsel;var m:=-PI/2+i*TAU/n;var g:=TAU/n*.5-.028;var P:=PackedVector2Array();var e:=(12.0 if s_ else 0.0)*u;var ok:bool=(H.vi.jauge if vi else H.en)>=q.c
		for j in 15:P.append(o+Vector2.from_angle(m-g+g*2*j/14.0)*(R2+e))
		for j in 15:P.append(o+Vector2.from_angle(m+g-g*2*j/14.0)*(R1+e*.4))
		var fo:=(Color(.27,.10,.56,.82*k) if vi else Color(.42,.09,.07,.80*k)) if s_ else Color(.06,.045,.05,.66*k);var fp:=PackedColorArray([fo,fo,fo,fo])
		for j in 14:draw_primitive(PackedVector2Array([P[j],P[j+1],P[28-j],P[29-j]]),fp,PackedVector2Array())
		P.append(P[0]);draw_polyline(P,Color(co,(.95 if s_ else .28)*k),(2.4 if s_ else 1.2)*u,true)
		var p:=o+Vector2.from_angle(m)*(R1+R2+e*1.4)*.5;var r:=(34 if s_ else 29)*u;draw_texture_rect(ic[q.get("ic",q.n)],Rect2(p-Vector2(r,r),Vector2(r,r)*2),false,Color(co if s_ else IV,(.98 if ok else .32)*k))
	var z:Dictionary=PL[J.rsel];txt(z.t,o+Vector2(-R1,8*u),int(30*u),Color(IV,k),FT,HORIZONTAL_ALIGNMENT_CENTER,R1*2);txt(z.d,Vector2(0,o.y+R2+48*u),int(21*u),Color(IV,.86*k),F,HORIZONTAL_ALIGNMENT_CENTER,size.x)
func _trait(u:float)->void:
	if J.trait_=="pret":
		var c:=size*Vector2(.5,.46);var k:=fmod(J.tt*1.1,1.6);draw_arc(c,9*u,0,TAU,32,Color("ffd79a"),2*u,true);var Q:=PackedVector2Array();var m:=minf(1,k)
		if J.H.violets(16):draw_arc(c,14*u,0,TAU,32,VT,1.6*u,true)
		for i in int(24*m)+1:var z:=i/24.0;Q.append(c+Vector2(z*240-120,sin(z*5.4)*34)*u)
		if Q.size()>1:draw_polyline(Q,Color(1,.745,.353,.41),5*u,true)
	if J.tf_<=.01 or J.t3.size()<2:return
	var P:=PackedVector2Array();var i0:=0;var tc=J.H.a.tc if J.H.a.tc!=null else J.H.vi.tc;var vi:bool=J.tviol;var or_:bool=J.tdor
	if tc!=null and tc.fin and not tc.tours:i0=int(clampf((tc.S-3.6)/maxf(.01,tc.L),0,1)*(J.t3.size()-2))
	for i in range(i0,J.t3.size()):if not J.cam.is_position_behind(J.t3[i]):P.append(J.cam.unproject_position(J.t3[i]))
	if P.size()<2:return
	var n:=P.size();var N:=PackedVector2Array();N.resize(n)
	for i in n:var d:=(P[mini(n-1,i+1)]-P[maxi(0,i-1)]).normalized();N[i]=Vector2(-d.y,d.x)
	# trois lueurs superposees, effilees aux deux bouts
	for q in([[30,Color(.36,.08,1,.20)],[17,Color(.58,.26,1,.34)],[8,Color(1,.59,.18,.46)],[2.6,Color(1,.93,.77,.95)]] if vi and or_ else [[24,Color(.36,.08,1,.15)],[11,Color(.58,.26,1,.38)],[3.2,Color(.93,.84,1,.96)]] if vi else [[17,Color(1,.43,.08,.13)],[8,Color(1,.59,.18,.34)],[2.6,Color(1,.93,.77,.95)]]):
		for i in range(1,n):
			var g:=minf(1,i/6.0)*minf(1,(n-i)/3.0+.35);var g0:=minf(1,(i-1)/6.0)*minf(1,(n-i+1)/3.0+.35);var w:float=q[0]*(.45+.55*g)*u*.5;var w0:float=q[0]*(.45+.55*g0)*u*.5;var c:=Color(q[1],q[1].a*J.tf_*minf(1,g+.15))
			if P[i].distance_squared_to(P[i-1])<.2:continue
			draw_primitive(PackedVector2Array([P[i-1]+N[i-1]*w0,P[i]+N[i]*w,P[i]-N[i]*w,P[i-1]-N[i-1]*w0]),PackedColorArray([c,c,c,c]),PackedVector2Array())
	if J.trait_=="dessin":draw_circle(P[-1],4.5*u,Color(.94,.88,1) if vi else Color(1,.95,.86),true,-1,true);draw_arc(P[-1],19*u,-PI/2,-PI/2+TAU*(1-J.tL/maxf(.01,J.tmax)),40,Color(.70,.42,1,.9) if vi else Color(1,.745,.353,.8),2*u,true)
