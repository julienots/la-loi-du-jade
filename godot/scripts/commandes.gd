# Tactile, clavier, souris, manette
class_name Commandes
var x:=0.0;var y:=0.0;var look:=Vector2.ZERO;var sprint:=false;var k:={};var f:={};var tactile:=false;var trait_on:=false;var trait_id:=-1;var L:=PackedVector2Array();var trait_fin:=false
var gid:=-1;var g0:=Vector2.ZERO;var gv:=Vector2.ZERO;var did:=-1;var bid:={};var boutons:=[];var tmaj:=0.0;var maj_:=false;var auto:=Vector2.ZERO;var plein:=0.0;var al_:=0;var tal:=0.0;var vl:=Vector2.ZERO;var pas_:=0;var tire:=0.0;var scrute:=0.0
const T:={KEY_SPACE:"saut",KEY_C:"esquive",KEY_Q:"onde",KEY_E:"parade",KEY_T:"trait",KEY_F:"agir",KEY_R:"dragon",KEY_V:"violet"};var rv:=Vector2.ZERO;var num:=-1;var roue:=false;var sens:=1.0;var qte:=false;var tsh:=0.0
func presse(n:String)->bool:return f.has(n)
func tient(n:String)->bool:return k.get(n,false)
func _met(n:String,v:bool)->void:
	if v and not k.get(n,false):f[n]=true
	k[n]=v
func bouton_a(p:Vector2)->Dictionary:
	for b in boutons:if p.distance_to(b.c)<b.r*1.18:return b
	return{}
func entree(e:InputEvent,ecran:Vector2)->void:
	if e is InputEventScreenTouch:
		tactile=true
		if e.pressed:
			var b:=bouton_a(e.position)
			if trait_on and b.get("n","")!="trait":
				if trait_id<0:trait_id=e.index;L.append(e.position)
			elif b.size():
				bid[e.index]=b.n;_met(b.n,true)
				if b.n=="guide" or b.n=="frappe":did=e.index if did<0 else did
			elif e.position.x<ecran.x*.42 and gid<0:gid=e.index;g0=e.position;gv=Vector2.ZERO;tire=0
			elif did<0:did=e.index
		else:
			if e.index==trait_id:trait_id=-1;trait_fin=true
			if e.index==gid:gid=-1;gv=Vector2.ZERO;tire=0
			if e.index==did:did=-1
			if bid.has(e.index):_met(bid[e.index],false);bid.erase(e.index)
	elif e is InputEventScreenDrag:
		if e.index==trait_id:L.append(e.position)
		elif e.index==gid:
			var m:=ecran.y*.115;gv=(e.position-g0)/m;tire=gv.length()
			if tire>2.5:g0=e.position-gv.normalized()*m*2.5;tire=2.5
			gv=gv.limit_length(1)
		elif bid.get(e.index,"")in["onde","violet"]:rv+=e.relative
		elif e.index==did:look+=e.relative*sens*.0044*(768/ecran.y)
	elif e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		if trait_on:L.append((L[-1] if L.size() else ecran*.5)+e.relative)
		elif tient("onde")or tient("violet"):rv=(rv+e.relative).limit_length(120)
		else:look+=e.relative*sens*.0024
	elif e is InputEventMouseButton and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		if e.button_index==MOUSE_BUTTON_LEFT:_met("frappe",e.pressed)
		if e.button_index==MOUSE_BUTTON_RIGHT:_met("guide",e.pressed)
	elif e is InputEventKey and not e.echo:
		if e.pressed and e.physical_keycode>=KEY_1 and e.physical_keycode<=KEY_6:num=e.physical_keycode-KEY_1
		if T.has(e.physical_keycode):_met(T[e.physical_keycode],e.pressed)
		if e.physical_keycode==KEY_SHIFT:
			maj_=e.pressed
			if e.pressed:tsh=Time.get_ticks_msec()/1000.0
			elif Time.get_ticks_msec()/1000.0-tsh<.22:f["esquive"]=true
func lit(dt:float)->Vector2:
	var q:=func(a:Key,b:Key)->float:return float(Input.is_physical_key_pressed(a)or Input.is_physical_key_pressed(b))
	x=q.call(KEY_D,KEY_RIGHT)-q.call(KEY_A,KEY_LEFT);y=q.call(KEY_W,KEY_UP)-q.call(KEY_S,KEY_DOWN);plein=plein+dt if maj_ else 0.0;pas_=(2 if plein>1.1 else 1) if maj_ else 0
	if gid>=0:
		# dans le cercle il marche ; le pouce qui sort du cercle le fait trotter ; plus loin vers l'avant, il court
		x=gv.x;y=-gv.y;pas_=2 if tire>(1.65 if al_==2 else 1.95) and gv.y<-.3 else 1 if tire>(1.12 if al_ else 1.32) else 0
	if auto!=Vector2.ZERO:x=auto.x;y=auto.y;pas_=2 if maj_ else 1 if auto.length()>.62 else 0
	# il change d'allure quand le geste dure, pas pour un doigt qui hesite au bord du cercle
	if pas_==al_:tal=0
	else:
		tal+=dt
		if tal<(.10 if pas_>al_ else .30)and gid>=0:pas_=al_
		else:al_=pas_;tal=0
	sprint=pas_==2
	var v:=Vector2(x,y)
	if v.length()<.16:v=Vector2.ZERO
	v=v.limit_length(1)
	if v==Vector2.ZERO or vl==Vector2.ZERO or vl.dot(v)<0:vl=v
	else:vl=vl.lerp(v,1-exp(-dt*15))
	x=vl.x;y=vl.y;var l:=look;look=Vector2.ZERO;return l
func fin()->void:f.clear()
