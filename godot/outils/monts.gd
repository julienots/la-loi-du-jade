# Montagnes au-dela de la vallee : meme relief que la version web, huit secteurs allegeables -> mesh/mont_N.res
extends SceneTree
var C:Collisions
func hh(x:float,y:float)->float:var a:=sin(x*127.1+y*311.7)*43758.5453;return a-floor(a)
func n2(x:float,y:float)->float:
	var i:=floorf(x);var j:=floorf(y);var f:=x-i;var g:=y-j;var u:=f*f*(3-2*f);var v:=g*g*(3-2*g);return(hh(i,j)*(1-u)+hh(i+1,j)*u)*(1-v)+(hh(i,j+1)*(1-u)+hh(i+1,j+1)*u)*v
func rid(x:float,y:float)->float:
	var a:=.55;var q:=0.0
	for k in 5:q+=a*(1-absf(n2(x,y)*2-1));x=x*2.07+13;y=y*2.07+5;a*=.48
	return q
func ht(x:float,y:float)->float:
	var r:=sqrt(x*x+y*y);var c:=x/r;var z:=y/r;var k:=318/maxf(absf(c),absf(z));var d:=maxf(0,r-k);var m:=minf(1,d/420);var aig:=pow(maxf(0,rid(x*.0024+7,y*.0024)-.50)*2,1.35)*300;var mas:=rid(x*.0011+2,y*.0011+9)*250;var det:=(rid(x*.011,y*.011+3)-.6)*46
	return C.terre(c*k,z*k)*exp(-d/260)+(mas*.8+aig+det)*m*(.75+.5*minf(1,d/900))
func _init()->void:
	C=Collisions.new();C.HM=(load("res://mesh/hauteur.res") as Texture2D).get_image().get_data().to_float32_array();const NA:=400;const NR:=30;const S:=8;var tot:=0
	for s in S:
		var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);var w:=NA/S
		for j in NR+1:for i in w+1:
			var a:=float(s*w+i)/NA*TAU;var c:=cos(a);var z:=sin(a);var k:=318/maxf(absf(c),absf(z));var t:=float(j)/NR;var r:=k+t*t*1750+t*90;var x:=c*r;var y:=z*r;var e:=5+t*13;var n:=Vector3(ht(x-e,y)-ht(x+e,y),2*e,ht(x,y-e)-ht(x,y+e)).normalized()
			st.set_normal(n);st.add_vertex(Vector3(x,ht(x,y)-(1.5 if j==0 else 0.0),y))
		for j in NR:for i in w:
			var a:=j*(w+1)+i;for q in[a,a+1,a+w+1,a+1,a+w+2,a+w+1]:st.add_index(q)
		var ar:=st.commit_to_arrays();var im:=ImporterMesh.new();im.add_surface(Mesh.PRIMITIVE_TRIANGLES,ar);im.generate_lods(60,-1,[]);var m:=im.get_mesh();ResourceSaver.save(m,"res://mesh/mont_%d.res"%s,ResourceSaver.FLAG_COMPRESS);tot+=NR*w*2;print(s," ",m.get_aabb())
	print("triangles ",tot);quit()
