# Depart violets : depuis chaque sauvegarde possible, et au fil d'une partie continue. JADE_ESSAI doit etre absent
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
func bouton()->Button:
	for x in J.menus.find_children("*","Button",true,false):if x.text.begins_with("Partir avec"):return x
	return null
func essaie(n:String):
	await av(6.0);dit(n+" : anneaux violets la, etape %d calme %s vu %.2f"%[J.hist.etape,J.calme,J.H.vi.vu],J.H.vi.peut());print("    aide : ",J.hud.aide)
	dit(n+" : sur les bras",J.H.vi.d.all(func(a):return a.et=="bras") and J.sauve_.has("brac"))
	if J.H.viol:J.cmd._met("violet",true);await av(.1);J.cmd._met("violet",false)
	J.cmd._met("violet",true);await av(.1);J.cmd._met("violet",false);await av(.2);dit(n+" : en main",J.H.viol)
	J.cmd._met("guide",true);await av(.9);dit(n+" : suivent le doigt",J.H.vi.d.all(func(a):return a.et=="vol") and J.H.a.d.all(func(a):return a.etat=="bras"));J.cmd._met("guide",false);await av(2.2);dit(n+" : revenus sur les bras",not J.H.vi.dehors())
	J.H.vi.jauge=100;J.cmd.num=0;await av(.8);dit(n+" : trou noir lance",J.H.vi.n=="sing");await av(4.5)
	J.H.vi.jauge=100;J.cmd.num=1;await av(.8);dit(n+" : rayon lance",J.H.vi.n=="rayon");await av(4.0);dit(n+" : au repos",J.H.vi.n=="" and not J.H.vi.dehors())
func _ready():
	DirAccess.remove_absolute("user://jade.json") if FileAccess.file_exists("user://jade.json") else null
	await nouv();dit("jamais joue : bouton present",bouton()!=null and not J.existe);bouton().pressed.emit();await essaie("jamais joue");dit("sauve a l'etape 2",J.sauve_.etape==2)
	for c in [[1,{}],[3,{"port":1,"riz":1}],[5,{"port":1,"riz":1,"marche":1,"carriere":1}]]:
		J.sauve_.etape=c[0];J.sauve_.fronts=c[1];J.sauve_.echos=77;J.sauve_.pages=[0,3];J.sauve_.am.vie=2;J.sauve();await nouv();bouton().pressed.emit();await essaie("sauvegarde etape %d"%c[0])
		await nouv();dit("rien de perdu : etape %d, fronts %d, pages %d, echos %d"%[J.sauve_.etape,J.sauve_.fronts.size(),J.sauve_.pages.size(),J.sauve_.echos],J.existe and J.sauve_.etape==maxi(2,c[0]) and J.sauve_.fronts.size()==c[1].size() and J.sauve_.pages.size()==2 and J.sauve_.echos>=77 and J.sauve_.am.vie==2)
		J.commence(false);J.menus.ferme();await av(2);dit("Continuer reprend a l'etape %d"%J.hist.etape,J.hist.etape==maxi(2,c[0]))
	# partie jouee d'une traite : l'auberge arrive apres la boite, monde encore calme
	J.calme=true;J.hist.lance(2,"");J.calme=true if J.hist.etape!=2 else J.calme;await essaie("d'une traite");J.H.rage=100;J.H.dragon();await av(.3);dit("dragon permis a l'auberge",J.dragon.on)
	DirAccess.remove_absolute(J.FICH);get_tree().quit()
