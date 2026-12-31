# Sept vraies lampes pour des dizaines de lanternes : elles s'eteignent ici et se rallument la, jamais d'un coup
class_name Lampes extends Node3D
const N:=7
var l:=[];var L:=[];var k:=0.0;var t:=0.0;var J
func _init(j)->void:
	J=j
	for i in N:var o:=OmniLight3D.new();o.omni_attenuation=1.6;o.omni_range=10;o.visible=false;o.light_specular=.6;add_child(o);l.append({"o":o,"i":-1,"e":0.0,"b":0.0})
func pose(li:Array,force:float,net:=true)->void:
	L=li;k=force
	for q in l:q.i=-1
	if net:for q in l:q.i=-1;q.e=0.0
	t=0;maj(0.0 if not net else 9.0,true)
func maj(dt:float,net:=false)->void:
	t-=dt
	if t<=0 and L.size()and k>.02:
		t=.35;var P:Vector3=J.cam.position*.35+J.H.pos()*.65;var D:=[]
		for i in L.size():var d:=Vector3(L[i][0],L[i][1],L[i][2]).distance_squared_to(P);if d<2100:D.append([d,i])
		D.sort();var V:=[]
		for i in mini(N,D.size()):V.append(D[i][1])
		for q in l:
			if V.has(q.i):V.erase(q.i);q.b=1.0
			else:q.b=0.0
		for q in l:if q.b==0 and(q.e<.02 or net)and V.size():q.i=V.pop_front();q.b=1.0;q.e=1.0 if net else 0.0;var z:Array=L[q.i];q.o.position=Vector3(z[0],z[1],z[2]);q.o.light_color=Color(z[3][0],z[3][1],z[3][2]).linear_to_srgb();q.v=z[4];q.o.omni_range=(9.0 if z[4]<7 else 11.5)*(1.0 if J.ville else 1.35)
	for q in l:
		q.e=move_toward(q.e,q.b if q.i>=0 and k>.02 else 0.0,dt*3.5);q.o.visible=q.e>.01
		if q.o.visible:q.o.light_energy=q.get("v",0.0)*(.165 if J.ville else .19)*k*q.e*(.94+.06*sin(J.t*9+q.i*2.1)*sin(J.t*5.3+q.i))
