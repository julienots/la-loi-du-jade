# Marche, trot, course : vitesse, pas par seconde, longueur de pas, glissement des appuis, depart et arret
extends Node
var J:Jeu
func _ready():
	J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.hud.opa=0;J.hud.voile=-1;var o:=OS.get_environment("SORTIE")
	for e in J.E:e.gr.vue=0
	for a in [["marche",.45,false],["trot",.9,false],["course",1.0,true]]:
		J.H.place(Vector3(30,J.C.sol(30,4,30),4),PI/2);J.cy=PI/2;J.raz=true;J.H.va("libre");J.cmd.auto=Vector2.ZERO
		for i in 60:J.pas_(1/60.0)
		J.cmd.auto=Vector2(0,a[1]);J.cmd.maj_=a[2];var V:=[];var gl:=[];var pc:=0;var A:={};var pf:=[false,false];var P0:Vector3=J.H.pos();var noms:={};var t90:=-1.0
		for i in 300:
			J.pas_(1/60.0);V.append(J.H.vit);if J.H.p.piste.mm!=null:var z:String=str(Base.S[Base.seg[J.H.p.piste.mm.i0]][0]);noms[z]=noms.get(z,0)+1
			for s in 2:
				var b:Vector3=J.H.p.os("foot."+["L","R"][s]);var bas:bool=J.H.pf&(1<<s)
				if i>90:
					if bas and not pf[s]:pc+=1
					if bas and pf[s] and A.has(s):gl.append(Vector2(b.x-A[s].x,b.z-A[s].z).length()*60)
				A[s]=b;pf[s]=bas
			if o!="" and i>=150 and i<150+10*4 and i%4==2:
				J.cam.position=J.H.pos()+Vector3(0,1.15,4.6);J.cam.fov=38;J.cam.look_at(J.H.pos()+Vector3(0,.95,0))
				for k in 2:await get_tree().process_frame
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(o+"/%s%d.png"%[a[0],(i-150)/4])
		var m:float=V.slice(120).reduce(func(x,y):return x+y,0.0)/180
		for i in V.size():if V[i]>m*.9:t90=i/60.0;break
		gl.sort();var Pa:Vector3=J.H.pos();J.cmd.auto=Vector2.ZERO;J.cmd.maj_=false;for i in 90:J.pas_(1/60.0)
		var k:=noms.keys();k.sort_custom(func(x,y):return noms[x]>noms[y])
		print("%-7s %.2f m/s (%.0f km/h, de %.2f a %.2f)  %.2f pas/s  pas %.2f m  glisse median %.2f p90 %.2f  lance en %.2f s  arret %.2f m  "%[a[0],m,m*3.6,V.slice(120).min(),V.slice(120).max(),pc/3.5,m*3.5/maxf(1,pc),gl[gl.size()/2] if gl.size() else 0.0,gl[int(gl.size()*.9)] if gl.size() else 0.0,t90,Pa.distance_to(J.H.pos())],k.slice(0,5).map(func(x):return "%s:%d"%[x,noms[x]]))
	get_tree().quit()
