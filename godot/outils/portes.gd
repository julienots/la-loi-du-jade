# Les six portes : fermee elle arrete, ouverte elle laisse passer, a pied, au centre et pres du montant, dans les deux sens, a trois fluidites. Les sorties ne donnent jamais sur le vide
extends Node
func _ready()->void:
	var J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1;J.essai=true
	while not J.pret:await get_tree().process_frame
	RenderingServer.render_loop_enabled=false;J.fige=true;J.titre_=false;J.en_jeu=true;J.hud.mode="jeu";J.menus.ferme();J.nc=0;var ok:=0;var rate:=0
	for n in["atelier","auberge","salle"]:
		J.hist.etape=2;J.nettoie();J.lieu(n);J.libre=true;J.cine=false;var A=J.lieux[n]
		for i in A.portes.size():
			var q=A.portes[i].P.P;var x:float=(q[0][0]+q[2][0])/2;var z:float=(q[0][1]+q[2][1])/2;var passe:bool=Lieu.PASSE.get(n,[]).has(i);var dedans:=-1.0 if z>0 else 1.0
			for ouvre in[false,true]:for sens in([1.0,-1.0] if passe else [dedans]):for dx in[0.0,.65,-.65]:for im in[20.0,30.0,60.0]:
				for p in A.portes:p.cib=0;p.o=0
				A.portes[i].cib=1 if ouvre else 0;J.H.place(Vector3(x+dx,0,z+sens*1.6),0);J.H.va("libre");J.cy=0.0 if sens<0 else PI
				for k in int(im*2.2):J.cmd.auto=Vector2(0,1);J.cmd.maj_=k%2==0;J.pas_(1/im)
				var P:Vector3=J.H.pos();var franchi:bool=(P.z-z)*sens<-1.0;var bon:bool=franchi==(ouvre and passe);ok+=int(bon);rate+=int(not bon)
				if not bon:print("  RATE ",n," porte ",i," ouverte ",ouvre," sens ",sens," dx ",dx," img ",im," arrive ",P.snappedf(.01)," porte z ",z)
	print("PORTES ok %d rate %d"%[ok,rate]);get_tree().quit()
