# Defaite, relever, sauvegarde, reprise, pages, ameliorations : JADE_ESSAI doit etre absent
extends Node
var J:Jeu
func nouv():
	if J!=null:J.queue_free();await get_tree().process_frame;await get_tree().process_frame
	J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.hud.voile=-1
func av(s:float):
	for i in int(s*60):
		J.pas_(1/60.0);if i%10==0:await get_tree().process_frame
func dit(n:String,ok:bool):print("OK  " if ok else "RATE ",n)
func _ready():
	DirAccess.remove_absolute(J.FICH);await nouv();dit("premiere fois : rien a continuer",not J.existe);J.commence(true);J.menus.ferme();await av(2);dit("partie neuve",J.hist.etape==0 and J.en_jeu)
	J.hist.lance(3,"");await av(1);J.hist.occ="";J.cine=false;J.hist.lance(3,"port");await av(8);dit("combat au port",J.E.size()>3)
	J.H.blesse(9999,Vector3(0,0,1),null);await av(1);dit("a terre",J.H.pv<=0);await av(5);dit("menu de defaite",J.pause_choix and J.menus.get_child_count()>0)
	var b:Button=null
	for x in J.menus.find_children("*","Button",true,false):b=x
	if b!=null:b.pressed.emit()
	await av(6);print("OK  detail ",J.H.pv," ",J.pause_choix," ",J.E.size()," ",J.hist.etape,J.hist.point,"/",J.hist.occ," ",J.H.etat," cine ",J.cine);dit("releve",J.H.pv>50 and not J.pause_choix and J.E.size()>3 and J.hist.occ=="port")
	J.sauve_.fronts={"port":1,"riz":1};J.sauve_.am.vie=2;J.sauve_.echos=77;J.reg.mus=.3;J.sauve_.etape=5;J.sauve();J.hist.lance(5,"");await av(3)
	var n0:int=J.sauve_.pages.size();var Pp:Array=J.hist.Pp
	for i in Pp.size():
		if J.sauve_.pages.has(i):continue
		var P:Vector3=Pp[i];J.H.place(P+Vector3(.4,.5,.4),0.0);J.H.sol=true;for k in 6:J.pas_(1/60.0);J.H.place(P+Vector3(.3,.2,.3),0.0)
		await av(.5);if not J.sauve_.pages.has(i):print("OK  detail page ",i," en ",P," heros ",J.H.pos()," terre ",J.C.terre(P.x,P.z)," cine ",J.cine)
	dit("pages ramassees %d -> %d"%[n0,J.sauve_.pages.size()],J.sauve_.pages.size()==10);print("OK  manque ",range(10).filter(func(q):return not J.sauve_.pages.has(q)));J.quitte();await av(1);dit("retour au titre",J.titre_ and not J.en_jeu)
	await nouv();dit("sauvegarde relue",J.existe and J.sauve_.etape==5 and J.sauve_.fronts.has("riz") and J.sauve_.am.vie==2 and absf(J.reg.mus-.3)<.01 and J.sauve_.pages.size()==10)
	J.commence(false);J.menus.ferme();await av(3);dit("reprise etape 5, vie amelioree %d"%J.H.pvm,J.hist.etape==5 and J.H.pvm>J.H.PV0 if "PV0" in J.H else J.hist.etape==5)
	J.met_pause(true);await av(.2);dit("pause",J.pause);J.met_pause(false);dit("reprise",not J.pause);DirAccess.remove_absolute(J.FICH);get_tree().quit()
