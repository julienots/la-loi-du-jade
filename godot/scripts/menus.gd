# Ecran titre, pause (ameliorations, cahier, commandes, reglages), choix, defaite
class_name Menus extends Control
signal repond(v:int)
var J;var u:=1.0;var F:Font;var FT:Font;var fond:ColorRect;var th:=Theme.new()
const IV:=Color(.953,.914,.847);const OR:=Color(.94,.69,.29);const RG:=Color(.79,.15,.11);const NU:=Color(.047,.039,.043)
const AM:={"vie":["Cœur de pierre","+35 de vie",4],"energie":["Souffle long","+30 d’énergie",4],"guide":["Doigt sûr","anneaux guidés plus forts, moins d’énergie",4],"onde":["Colère sourde","onde plus large, dragon plus fort",4],"bond":["Pas de géant","bond plus haut, un saut de plus",2]}
func _init(j)->void:J=j;F=load("res://ui/texte.woff2");FT=load("res://ui/titre.woff2");mouse_filter=MOUSE_FILTER_IGNORE;process_mode=PROCESS_MODE_ALWAYS
func _ready()->void:set_anchors_and_offsets_preset(PRESET_FULL_RECT)
func ferme()->void:for c in get_children():c.queue_free()
func _voile(a:float)->void:
	ferme();u=get_viewport_rect().size.y/768.0;th=Theme.new();th.default_font=F;th.default_font_size=int(22*u);var s:=func(c:Color,b:Color,w:=1.6)->StyleBoxFlat:var x:=StyleBoxFlat.new();x.bg_color=c;x.border_color=b;x.set_border_width_all(int(maxf(1,w*u)));x.set_corner_radius_all(int(5*u));x.content_margin_left=26*u;x.content_margin_right=26*u;x.content_margin_top=11*u;x.content_margin_bottom=11*u;return x
	th.set_stylebox("normal","Button",s.call(Color(.05,.04,.045,.55),Color(IV,.35)));th.set_stylebox("hover","Button",s.call(Color(RG,.55),Color(OR,.9)));th.set_stylebox("pressed","Button",s.call(Color(RG,.85),OR));th.set_stylebox("focus","Button",s.call(Color(0,0,0,0),Color(OR,.8),2.2));th.set_stylebox("disabled","Button",s.call(Color(.05,.04,.045,.3),Color(IV,.12)));th.set_color("font_color","Button",IV);th.set_color("font_disabled_color","Button",Color(IV,.35));th.set_color("font_color","Label",IV);th.set_constant("separation","VBoxContainer",int(9*u));th.set_constant("separation","HBoxContainer",int(12*u))
	var r:=StyleBoxFlat.new();r.bg_color=Color(IV,.18);r.set_corner_radius_all(int(3*u));r.content_margin_top=3*u;r.content_margin_bottom=3*u;th.set_stylebox("slider","HSlider",r);var r2:=r.duplicate();r2.bg_color=OR;th.set_stylebox("grabber_area","HSlider",r2);th.set_stylebox("grabber_area_highlight","HSlider",r2);var g:=GradientTexture2D.new();g.width=int(30*u);g.height=int(30*u);g.fill=GradientTexture2D.FILL_RADIAL;g.fill_from=Vector2(.5,.5);g.fill_to=Vector2(1,.5);var gd:=Gradient.new();gd.set_color(0,IV);gd.set_color(1,Color(IV,0));gd.add_point(.86,IV);gd.add_point(.96,Color(IV,0));g.gradient=gd;for n in["grabber","grabber_highlight"]:th.set_icon(n,"HSlider",g)
	theme=th
	if a>0:fond=ColorRect.new();fond.color=Color(NU,a);add_child(fond);fond.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
func lab(p:Node,s:String,t:=22,c:=IV,f:Font=null,l:=0.0)->Label:
	var x:=Label.new();x.text=s;x.add_theme_font_size_override("font_size",int(t*u));x.add_theme_color_override("font_color",c);if f!=null:x.add_theme_font_override("font",f)
	if l>0:x.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;x.custom_minimum_size.x=l*u
	p.add_child(x);return x
func but(p:Node,s:String,f:Callable,t:=24)->Button:
	var b:=Button.new();b.text=s;b.add_theme_font_size_override("font_size",int(t*u));b.pressed.connect(func():J.S.bref("clic",.6);f.call());p.add_child(b);return b
func titre()->void:
	_voile(0);var g:=TextureRect.new();var gt:=GradientTexture2D.new();var gr:=Gradient.new();gr.set_color(0,Color(NU,.86));gr.set_color(1,Color(NU,0));gt.gradient=gr;gt.fill_to=Vector2(1,0);g.texture=gt;add_child(g);g.set_anchors_and_offsets_preset(PRESET_FULL_RECT);g.anchor_right=.66;g.mouse_filter=MOUSE_FILTER_IGNORE;g.offset_right=0
	var v:=VBoxContainer.new();add_child(v);v.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE);v.offset_left=96*u;v.alignment=BoxContainer.ALIGNMENT_CENTER;v.add_theme_constant_override("separation",int(18*u));var h:=lab(v,"La Loi\ndu Jade",96,IV,FT);h.add_theme_constant_override("line_spacing",int(-14*u));lab(v,"Pour elle, il avait rangé les dix anneaux. Ils l’ont tuée. Il lui reste une fille, et une promesse.",23,Color(IV,.86),null,520)
	var n:=HBoxContainer.new();v.add_child(n);var a:Button=null;if J.existe:a=but(n,"Continuer",func():ferme();J.commence(false),27)
	var b:=but(n,"Nouvelle partie",func():
		if J.existe:
			var r:int=await choix("Ta partie en cours sera effacée.","Garder ma partie","Tout recommencer")
			if r==0:titre();return
		ferme();J.commence(true)
	,27)
	(a if a!=null else b).grab_focus()
	but(n,"Réglages",func():_reglages(),27)
	# depart a l'auberge, violets en main : la sauvegarde avance, elle ne recule jamais
	var w:=but(v,"Partir avec les anneaux violets",func():ferme();J.commence(false,2),22);w.size_flags_horizontal=SIZE_SHRINK_BEGIN;w.add_theme_color_override("font_color",Color(.80,.66,1.0));lab(v,"Casque conseillé, le jeu parle. Violence sans gore.",17,Color(IV,.5))
func _reglages()->void:
	_voile(.72);var v:=VBoxContainer.new();add_child(v);v.set_anchors_and_offsets_preset(PRESET_CENTER);v.grow_horizontal=GROW_DIRECTION_BOTH;v.grow_vertical=GROW_DIRECTION_BOTH;v.custom_minimum_size.x=560*u;lab(v,"Réglages",40,IV,FT);_regl(v);but(v,"Retour",func():J.sauve();titre())
func _curseur(p:Node,s:String,k:String,a:float,b:float,pa:float,f:Callable)->void:
	var h:=HBoxContainer.new();p.add_child(h);var l:=lab(h,s,20,Color(IV,.85));l.custom_minimum_size.x=170*u;var x:=HSlider.new();x.min_value=a;x.max_value=b;x.step=pa;x.value=J.reg[k];x.size_flags_horizontal=SIZE_EXPAND_FILL;x.size_flags_vertical=SIZE_SHRINK_CENTER;x.custom_minimum_size=Vector2(220,34)*u;x.value_changed.connect(func(v:float):J.reg[k]=v;f.call());h.add_child(x)
func _regl(v:Node)->void:
	var so:=func():J.S.volumes()
	_curseur(v,"Volume","son",0,1,.05,so);_curseur(v,"Voix","voix",0,1,.05,so);_curseur(v,"Musique","mus",0,1,.05,so);_curseur(v,"Sensibilité","sens",.3,2.5,.1,func():J.cmd.sens=J.reg.sens);_curseur(v,"Dégâts reçus","dif",.4,1.8,.2,func():J.dif=J.reg.dif)
	var Q:=["auto","haute","basse"];var N:={"auto":"automatique","haute":"haute","basse":"légère"};var b:Button=null;b=but(v,"Image : "+N[J.reg.qual],func():pass,20);b.pressed.connect(func():J.reg.qual=Q[(Q.find(J.reg.qual)+1)%3];b.text="Image : "+N[J.reg.qual];J.qualite_())
	var C_:=["proche","moyenne","large"];var d:Button=null;d=but(v,"Distance : "+C_[int(J.reg.get("cam",0))],func():pass,20);d.pressed.connect(func():J.reg.cam=(int(J.reg.get("cam",0))+1)%3;d.text="Distance : "+C_[J.reg.cam])
	var e_:Button=null;var ce:=func()->String:return "Caméra : "+("revient seule derrière Duan" if J.reg.get("seule",false) else "ne tourne qu’avec ton doigt")
	e_=but(v,ce.call(),func():pass,20);e_.pressed.connect(func():J.reg.seule=not J.reg.get("seule",false);e_.text=ce.call())
	var m:Button=null;m=but(v,"Mesure de fluidité : "+("oui" if J.reg.get("mesure",false) else "non"),func():pass,20);m.pressed.connect(func():J.reg.mesure=not J.reg.get("mesure",false);m.text="Mesure de fluidité : "+("oui" if J.reg.mesure else "non"))
func pause()->void:
	_voile(.80);var m:=MarginContainer.new();add_child(m);m.set_anchors_and_offsets_preset(PRESET_FULL_RECT);for q in[["left",70],["right",70],["top",34],["bottom",26]]:m.add_theme_constant_override("margin_"+q[0],int(q[1]*u))
	var V:=VBoxContainer.new();m.add_child(V);var h:=HBoxContainer.new();V.add_child(h);var t:=lab(h,"Pause",44,IV,FT);t.size_flags_horizontal=SIZE_EXPAND_FILL;but(h,"Reprendre",func():J.met_pause(false)).grab_focus();but(h,"Menu principal",func():J.quitte())
	var C:=HBoxContainer.new();C.size_flags_vertical=SIZE_EXPAND_FILL;C.add_theme_constant_override("separation",int(56*u));V.add_child(C);var col:=[]
	for i in 2:var s:=ScrollContainer.new();s.size_flags_horizontal=SIZE_EXPAND_FILL;s.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;s.scroll_deadzone=int(14*u);C.add_child(s);var v:=VBoxContainer.new();v.size_flags_horizontal=SIZE_EXPAND_FILL;s.add_child(v);col.append(v)
	var e:=lab(col[0],"",26,OR,FT);var L:=VBoxContainer.new();col[0].add_child(L);_ams(L,e);lab(col[0],"Cahier de Lan   %d sur 10"%J.sauve_.pages.size(),26,OR,FT)
	if J.sauve_.pages.is_empty():lab(col[0],"Des feuilles volent encore dans la vallée. Elles brillent un peu.",19,Color(IV,.6),null,440)
	for i in 10:if J.sauve_.pages.has(i):lab(col[0],Histoire.PAGES[i][3],19,Color(IV,.86),null,440)
	lab(col[1],"Commandes",26,OR,FT);var tac:bool=J.hud.tact;var g:=GridContainer.new();g.columns=2;g.add_theme_constant_override("h_separation",int(22*u));g.add_theme_constant_override("v_separation",int(5*u));col[1].add_child(g)
	for q in[["Se déplacer","Pouce gauche","ZQSD"],["Marcher, trotter, courir","Pouce dans le cercle, dehors, loin","Seul, Maj, Maj maintenue"],["Esquiver","Esquive","Maj brève"],["Sauter, grimper, planer","Saut","Espace"],["Frapper, coup lourd","Frapper, maintenu","Clic gauche, maintenu"],["Guider les anneaux du doigt","Doigt, puis glisse","Clic droit maintenu"],["Tracer la course des anneaux","Tracé, puis dessine","T maintenu, souris"],["Pouvoir des dix et des violets, ensemble","Pouvoir, bref","A, bref, ou 1 à 6"],["Choisir celui des dix","Pouvoir, maintenu et glissé","A maintenu, souris"],["Pouvoir violet seul, l’arrêter","Bouton violet, bref","V, bref"],["Choisir celui des violets","Bouton violet, maintenu et glissé","V maintenu, souris"],["Enjamber, se hisser","Saut, contre l’obstacle","Espace, contre l’obstacle"],["Garde, parade","Garde","E"],["Dragon, quand les dix anneaux brûlent","Dragon","R"],["Agir, achever","Agir","F"]]:lab(g,q[0],18,Color(IV,.72));lab(g,q[1] if tac else q[2],18)
	lab(col[1],"Réglages",26,OR,FT);_regl(col[1]);lab(col[1],"Mouvements captés sur de vrais acteurs. Voix de synthèse libres (Supertonic 3, licence MIT). The data used in this project was obtained from mocap.cs.cmu.edu. The database was created with funding from NSF EIA-0196217. Moteur : Godot (licence MIT).",14,Color(IV,.45),null,440)
func _ams(L:Node,e:Label)->void:
	for c in L.get_children():c.queue_free()
	e.text="Améliorations   %d échos"%int(J.sauve_.echos)
	for k in AM:
		var n:int=J.am(k);var a:Array=AM[k];var c:=(n+1)*30;var b:=but(L,"%s  %s\n%s"%[a[0],"%d sur %d"%[n,a[2]],a[1]+("" if n>=a[2] else "   %d échos"%c)],func():J.sauve_.am[k]=n+1;J.sauve_.echos-=c;J.ameliore();J.S.bref("objectif",.7);J.sauve();_ams(L,e),19);b.alignment=HORIZONTAL_ALIGNMENT_LEFT;b.disabled=n>=a[2]or J.sauve_.echos<c
func _centre(s:String,t:int)->VBoxContainer:
	var v:=VBoxContainer.new();add_child(v);v.set_anchors_and_offsets_preset(PRESET_CENTER);v.grow_horizontal=GROW_DIRECTION_BOTH;v.grow_vertical=GROW_DIRECTION_BOTH;v.add_theme_constant_override("separation",int(28*u));var l:=lab(v,s,t,IV,FT);l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;return v
func choix(q:String,a:String,b:String)->int:
	J.pause_choix=true;Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;_voile(.62);var v:=_centre(q,32);var h:=HBoxContainer.new();h.alignment=BoxContainer.ALIGNMENT_CENTER;h.add_theme_constant_override("separation",int(50*u));v.add_child(h);but(h,a,func():repond.emit(0),30);but(h,b,func():repond.emit(1),30)
	var r:int=await repond;ferme();J.pause_choix=false;if J.en_jeu and not J.hud.tact:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	return r
func mort()->void:
	J.pause_choix=true;Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;_voile(.55);var v:=_centre("Pas ce soir.",64)
	var b:=but(v,"Se relever",func():
		ferme();J.pause_choix=false;if not J.hud.tact:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		J.hist.reprend()
	,30)
	b.size_flags_horizontal=SIZE_SHRINK_CENTER;b.grab_focus()
