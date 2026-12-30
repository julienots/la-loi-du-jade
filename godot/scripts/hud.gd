# Interface : icones dessinees, jauges, compteur d'images, ruban du trait
class_name Hud extends Control
var J;var voile:=0.0;var opa:=1.0;var msg:="";var tm:=0.0;var serie:=0;var tserie:=0.0;var fin:=0;var F:Font;var FT:Font;var vv:=1.0;var ve:=1.0;var al:=0.0;var tact:=true
const OR:=Color(1,.80,.46);const IV:=Color(.96,.92,.84)
func _init()->void:mouse_filter=Control.MOUSE_FILTER_IGNORE;F=load("res://ui/texte.woff2");FT=load("res://ui/titre.woff2")
func dit(s:String)->void:msg=s;tm=2.4
func maj(dt:float)->void:
	tm=maxf(0,tm-dt);tserie-=dt
	if tserie<=0:serie=0
	if voile<0:opa=maxf(0,opa-dt*1.1)
	vv=lerpf(vv,J.H.pv/J.H.pvm,1-exp(-dt*9));ve=lerpf(ve,J.H.en/J.H.enm,1-exp(-dt*12));al=move_toward(al,1.0 if J.combat or J.H.pv<J.H.pvm-1 or J.H.en<J.H.enm-1 else .0,dt*1.6);tact=DisplayServer.is_touchscreen_available()or J.cmd.tactile;_boutons();queue_redraw()
func _boutons()->void:
	var s:=size;var u:=s.y/768.0;var B:=[];var o:=Vector2(s.x-150*u,s.y-150*u)
	B.append({"n":"frappe","c":o,"r":66*u})
	for q in[["saut",-172.0,148.0,48],["esquive",-133.0,150.0,46],["parade",-94.0,150.0,46],["guide",-160.0,262.0,50],["trait",-130.0,266.0,50],["onde",-100.0,262.0,46]]:B.append({"n":q[0],"c":o+Vector2.from_angle(deg_to_rad(q[1]))*q[2]*u,"r":q[3]*u})
	J.cmd.boutons=B
func pts(L:Array,c:Vector2,k:float)->PackedVector2Array:
	var P:=PackedVector2Array()
	for i in range(0,L.size(),2):P.append(c+Vector2(L[i],L[i+1])*k)
	return P
func ico(n:String,c:Vector2,r:float,col:Color)->void:
	var k:=r/24.0;var w:=maxf(1.5,r*.055)
	match n:
		"frappe":
			draw_polyline(pts([-9,-1,-9,-6,-7,-8,-4.5,-8,-3.5,-9.5,-1,-9.5,0,-8.5,2.5,-9,4,-7.5,6.5,-7.5,8,-5,8,2,5,7,5,10,-5,10,-5,7,-9,3,-9,-1],c,k),col,w,true);draw_polyline(pts([-4,-8,-4,-2],c,k),col,w,true);draw_polyline(pts([0,-8,0,-2],c,k),col,w,true);draw_polyline(pts([4,-7.5,4,-2],c,k),col,w,true);draw_polyline(pts([-9,-1,-2,-1,0,1,-3,3],c,k),col,w,true)
		"saut":draw_polyline(pts([-7,1,0,-7,7,1],c,k),col,w*1.2,true);draw_polyline(pts([-7,8,0,0,7,8],c,k),col*Color(1,1,1,.55),w*1.2,true)
		"esquive":draw_arc(c,8*k,-2.6,1.2,24,col,w,true);draw_polyline(pts([-9.8,1.5,-6.9,-4.1,-2,-1],c,k),col,w,true);draw_circle(c+Vector2(1,0)*k,1.8*k,col)
		"parade":draw_polyline(pts([0,-10,8,-7,8,0,5.5,6,0,10,-5.5,6,-8,0,-8,-7,0,-10],c,k),col,w,true);draw_arc(c+Vector2(0,-.5)*k,3.4*k,0,TAU,20,col,w,true)
		"guide":
			draw_arc(c,3.2*k,0,TAU,20,col,w,true);draw_arc(c,8*k,.35,1.2,10,col,w,true);draw_arc(c,8*k,1.95,2.8,10,col,w,true);draw_arc(c,8*k,3.5,4.35,10,col,w,true);draw_arc(c,8*k,5.05,5.95,10,col,w,true)
			for a in 4:var d:=Vector2.from_angle(a*PI/2);draw_line(c+d*7*k,c+d*11*k,col,w,true)
		"trait":
			var P:=PackedVector2Array()
			for i in 25:var t:=i/24.0;P.append(c+Vector2(-9+t*18,sin(t*6.6+.4)*6.0-.5)*k)
			draw_polyline(P,col,w*1.3,true);draw_arc(P[24],2.4*k,0,TAU,16,col,w,true)
		"onde":
			for i in 3:draw_arc(c+Vector2(0,3)*k,(3.4+i*3.6)*k,0,TAU,30,col*Color(1,1,1,1-i*.28),w,true)
func _jauge(x:float,y:float,L:float,h:float,v:float,c:Color,a:float)->void:
	var b:=h*.9;var f:=func(l:float,m:float)->PackedVector2Array:return PackedVector2Array([Vector2(x-m+b,y-m),Vector2(x+l+m+b,y-m),Vector2(x+l+m,y+h+m),Vector2(x-m,y+h+m)])
	draw_colored_polygon(f.call(L,2.0),Color(.03,.025,.03,.62*a));if v>.01:draw_colored_polygon(f.call(L*v,0.0),Color(c.r,c.g,c.b,a))
func txt(s:String,p:Vector2,t:int,c:Color,f:Font=null,al_:=HORIZONTAL_ALIGNMENT_LEFT,l:=-1.0)->void:
	if t<4:return
	if f==null:f=F
	draw_string_outline(f,p,s,al_,l,t,maxi(3,t/6),Color(0,0,0,.55*c.a));draw_string(f,p,s,al_,l,t,c)
func _draw()->void:
	var s:=size;var u:=s.y/768.0;var c:=s/2
	if J.pret:
		_jauge(54*u,40*u,300*u,11*u,vv,Color(.78,.16,.13),al);_jauge(54*u,60*u,220*u,6*u,ve,OR,al)
		var fl:="%d img/s"%roundi(J.img);txt(fl,Vector2(s.x-190*u,48*u),int(24*u),Color(.55,.95,.6) if J.img>=54 else Color(1,.8,.4) if J.img>=40 else Color(1,.45,.35));txt("pire %d ms   carte %.1f   calcul %.1f   finesse %d %%   palier %d"%[roundi(J.pire),J.mg,J.mc,roundi(get_viewport().scaling_3d_scale*100),J.niveau],Vector2(s.x-660*u,76*u),int(20*u),Color(1,1,1,.85),F,HORIZONTAL_ALIGNMENT_RIGHT,610*u)
		_objectif(u)
		if J.H.guide:
			var w:Color=OR if J.verrou!=null else IV;var p:Vector2=J.cam.unproject_position(J.verrou.pos()+Vector3(0,1.15,0)) if J.verrou!=null else c;draw_arc(p,(20 if J.verrou!=null else 13)*u,0,TAU,40,Color(w,.85),2*u,true);draw_circle(p,2.4*u,w)
		for e in J.E:
			if not e.vivant or J.cam.is_position_behind(e.pos()+Vector3.UP):continue
			var d:float=e.pos().distance_to(J.H.pos())
			if d>18:continue
			var p:Vector2=J.cam.unproject_position(e.pos()+Vector3(0,2.0*e.t.ech,0))
			if e.vu>0:_jauge(p.x-34*u,p.y,68*u,4*u,e.pv/e.pvm,Color(.85,.22,.16),minf(1,e.vu))
			if e.alarme>.05:draw_arc(p+Vector2(4,-16)*u,9*u,-PI/2,-PI/2+TAU*e.alarme,24,Color(1,.35,.2,.95),3*u,true)
			if e==J.a_finir:txt("Achever",p+Vector2(-60,-12)*u,int(18*u),OR,F,HORIZONTAL_ALIGNMENT_CENTER,120*u)
		if serie>2:txt("%d"%serie,Vector2(s.x-130*u,s.y*.36),int(54*u),Color(OR,minf(1,tserie)),FT)
		_trait(u)
		if tm>0:txt(msg,Vector2(0,s.y*.22),int(27*u),Color(IV,minf(1,tm*2)),F,HORIZONTAL_ALIGNMENT_CENTER,s.x)
		if tact and J.trait_!="pret" and J.trait_!="dessin":_tactile(u)
		if J.H.sang>.02:
			var a:float=J.H.sang*.35;for i in 5:draw_rect(Rect2(Vector2.ONE*i*9*u,s-Vector2.ONE*i*18*u),Color(.55,.02,.02,a*(1-i*.2)),false,10*u)
	if opa>0:
		draw_rect(Rect2(Vector2.ZERO,s),Color(.045,.036,.04,opa));txt("La Loi du Jade",Vector2(0,c.y-10*u),int(66*u),Color(IV,opa),FT,HORIZONTAL_ALIGNMENT_CENTER,s.x);txt("essai Godot",Vector2(0,c.y+34*u),int(22*u),Color(OR,opa*.8),F,HORIZONTAL_ALIGNMENT_CENTER,s.x)
		if voile>=0:draw_rect(Rect2(c.x-150*u,c.y+78*u,300*u,3*u),Color(1,1,1,.12));draw_rect(Rect2(c.x-150*u,c.y+78*u,300*u*voile,3*u),OR)
func _tactile(u:float)->void:
	for b in J.cmd.boutons:
		var on:bool=J.cmd.tient(b.n);var ok:bool=not((b.n=="onde" and J.H.en<28)or(b.n=="trait" and J.H.en<16)or(b.n=="guide" and J.H.en<8));var a:=1.0 if ok else .38;draw_circle(b.c,b.r,Color(.06,.045,.05,(.55 if on else .34)*a),true,-1,true);draw_arc(b.c,b.r,0,TAU,56,Color(OR,(.95 if on else .42)*a),(2.6 if on else 1.6)*u,true);ico(b.n,b.c,b.r*(.93 if on else 1.0),Color(OR if on else IV,(.98 if on else .86)*a))
	var m:=size.y*.115;var g:bool=J.cmd.gid>=0;var o:Vector2=J.cmd.g0 if g else Vector2(170*u,size.y-170*u);draw_circle(o,m,Color(.05,.04,.045,.26 if g else .14),true,-1,true);draw_arc(o,m,0,TAU,56,Color(IV,.40 if g else .22),1.6*u,true);draw_circle(o+J.cmd.gv*m,m*.40,Color(OR if J.cmd.sprint else IV,.55 if g else .25),true,-1,true)
func _trait(u:float)->void:
	if J.trait_=="pret":txt("Glisse le doigt : les anneaux suivent ton trait. Ferme la boucle pour les enserrer.",Vector2(0,size.y*.16),int(24*u),IV,F,HORIZONTAL_ALIGNMENT_CENTER,size.x);var a:=fmod(J.tt*1.1,1.6);var P:=PackedVector2Array();for i in range(0,int(minf(1,a)*28)+2):P.append(size/2+Vector2(-150+i*10.7,sin(i*.22)*42)*u)
	if J.tf_<=.01 or J.t3.size()<2:return
	var P:=PackedVector2Array();var i0:=0;var tc=J.H.a.tc
	if tc!=null and tc.fin and not tc.tours:i0=int(clampf((tc.S-3.6)/maxf(.01,tc.L),0,1)*(J.t3.size()-2))
	for i in range(i0,J.t3.size()):if not J.cam.is_position_behind(J.t3[i]):P.append(J.cam.unproject_position(J.t3[i]))
	if P.size()<2:return
	for q in[[17,Color(1,.43,.08,.13)],[8,Color(1,.59,.18,.34)],[2.6,Color(1,.93,.77,.95)]]:draw_polyline(P,Color(q[1],q[1].a*J.tf_),q[0]*u,true)
	if J.trait_=="dessin":draw_circle(P[-1],4.5*u,Color(1,.95,.86));draw_arc(P[-1],20*u,-PI/2,-PI/2+TAU*(1-J.tL/34),40,OR,2*u,true)

var tob:=0.0
func _objectif(u:float)->void:
	if J.combat or J.trait_!="":return
	var o:Array=J.objectif()
	if o.is_empty():txt("Val-Cendre est libre",Vector2(0,size.y*.10),int(26*u),Color(OR,.9),F,HORIZONTAL_ALIGNMENT_CENTER,size.x);return
	var d:float=o[0].distance_to(J.H.pos());var P:Vector3=o[0]+Vector3(0,2.6,0);var c:=size/2;var p:Vector2=J.cam.unproject_position(P)
	if J.cam.is_position_behind(P):p=c+(c-p).normalized()*size.x
	var m:=Rect2(90*u,110*u,size.x-180*u,size.y-300*u)
	if not m.has_point(p):var v:=p-m.get_center();p=m.get_center()+v*minf(m.size.x/2/maxf(absf(v.x),.01),m.size.y/2/maxf(absf(v.y),.01))
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-9)*u,p+Vector2(8,0)*u,p+Vector2(0,9)*u,p+Vector2(-8,0)*u]),Color(OR,.9));txt("%d m"%roundi(d),p+Vector2(-40,28)*u,int(17*u),Color(IV,.85),F,HORIZONTAL_ALIGNMENT_CENTER,80*u);txt("Chasse les Crocs Noirs : "+o[1],Vector2(54*u,102*u),int(20*u),Color(IV,.85))
