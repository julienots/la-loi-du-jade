# Marche au manche : intensites, virages, manche tremblant ; vitesse, pas, clips, a-coups du bassin, rotation du torse
extends Node
var J:Jeu
func _ready():
	J=load("res://jeu.tscn").instantiate();add_child(J);J.fixe=1
	while not J.pret:await get_tree().process_frame
	J.fige=true;J.hud.opa=0;J.hud.voile=-1;var o:=OS.get_environment("SORTIE");J.hud.visible=false
	for e in J.E:e.gr.vue=0
	# [nom, tirage du pouce en rayons, sorte] : vrai pouce sur l'ecran, 0 droit, 1 tremblant, 2 virages, 3 demi-tours
	for c in [["doux",.45,0],["plein",1.0,0],["tremble",.95,1],["bord",1.22,1],["trot",1.6,1],["cours",2.3,1],["virage",.9,2],["demi",.9,3]]:
		if OS.has_environment("CAS") and not OS.get_environment("CAS").split(",").has(c[0]):continue
		J.H.place(Vector3(30,J.C.sol(30,4,30),4),PI/2);J.cy=PI/2;J.raz=true;J.H.va("libre");J.cmd.auto=Vector2.ZERO;J.cmd.maj_=false
		for i in 60:J.pas_(1/60.0)
		var ps:=int(OS.get_environment("PAS")) if OS.has_environment("PAS") else 5;var d0:=int(OS.get_environment("DEB")) if OS.has_environment("DEB") else 150
		var d_:=InputEventScreenTouch.new();d_.index=1;d_.position=Vector2(300,450);d_.pressed=true;J.cmd.boutons=[];J.cmd.entree(d_,Vector2(1700,768))
		var N:={};var V:=[];var pc:=0;var pf:=[false,false];var gl:=[];var A:={};var sa:=0;var hy:=[];var acc:=0.0;var va:=0.0;var pre:Vector3=J.H.p.os("spine05")
		for i in(d0+ps*8 if o!="" else 360):
			var a:float=c[1];var v:=Vector2(0,a)
			if c[2]==1:v=Vector2(.16*sin(i*.21)+.09*sin(i*.53),a+.10*sin(i*.17))
			elif c[2]==2:v=Vector2(0,a).rotated(-sin(i/60.0*1.2)*1.2)
			elif c[2]==3:v=Vector2(0,a*(1 if (i/100)%2==0 else -1))
			var M:=88.0;var e:=InputEventScreenDrag.new();e.index=1;e.position=Vector2(300,450)+Vector2(v.x,-v.y)*M;J.cmd.entree(e,Vector2(1700,768));J.pas_(1/60.0);V.append(J.H.vit);var mm=J.H.p.piste.mm;var h:Vector3=J.H.p.os("spine05");var vb:=(h-pre).length()*60;pre=h;if i>60:acc=maxf(acc,absf(vb-va)*60)
			va=vb;hy.append(h.y-J.H.pos().y)
			if mm!=null:var z:String=str(Base.S[Base.seg[mm.i0]][0]);N[z]=N.get(z,0)+1;sa=mm.sauts
			for s in 2:
				var b:Vector3=J.H.p.os("foot."+["L","R"][s]);var bas:bool=J.H.pf&(1<<s)
				if i>90:
					if bas and not pf[s]:pc+=1
					if bas and pf[s] and A.has(s):gl.append(Vector2(b.x-A[s].x,b.z-A[s].z).length()*60)
				A[s]=b;pf[s]=bas
			if o!="" and i>=d0 and i<d0+ps*8 and (i-d0)%ps==0:
				for vv in 2:
					var Y:float=J.H.p.rotation.y;J.cam.position=J.H.pos()+(Vector3(0,1.1,4.2) if vv==0 else Vector3(sin(Y)*4.2,1.1,cos(Y)*4.2));J.cam.fov=32;J.cam.far=9;J.cam.look_at(J.H.pos()+Vector3(0,.92,0))
					await get_tree().process_frame
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png(o+"/%s_%d_%d.png"%[c[0],vv,(i-d0)/ps])
		d_.pressed=false;J.cmd.entree(d_,Vector2(1700,768))
		if o!="":continue
		gl.sort();var m:float=V.slice(120).reduce(func(x,y):return x+y,0.0)/240;var k:=N.keys();k.sort_custom(func(x,y):return N[x]>N[y])
		print("%-8s %.2f m/s (%.2f a %.2f) %.2f pas/s pas %.2f m glisse p90 %.2f sauts %d accel bassin max %.0f  "%[c[0],m,V.slice(120).min(),V.slice(120).max(),pc/4.5,m*4.5/maxf(1,pc),gl[int(gl.size()*.9)] if gl.size() else 0.0,sa,acc],k.slice(0,6).map(func(x):return "%s:%d"%[x,N[x]]))
	get_tree().quit()
