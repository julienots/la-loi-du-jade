# Relief, murs, toits : tout en prismes convexes ranges dans une grille
class_name Collisions
class Prisme:
	var e:PackedVector3Array;var p:PackedVector2Array;var y0:float;var y1:float;var a:float;var b:float;var c:float;var d:float
	var off:=false;var fin:=false;var toit:=0;var o:=Vector2.ZERO;var n:=Vector2.ZERO;var T:=1.0;var H:=0.0;var cr:=0.0;var ep:=0.0;var yt:=0.0
	func f(x:float,z:float)->float:
		if toit==0:return y1
		var q:float=(x-o.x)*n.x+(z-o.y)*n.y
		q=clampf(1.0-absf(q)/T if toit==1 else -q/T,0,1)
		return yt+H*((1-cr)*q+cr*q*q)+ep
	func dedans(x:float,z:float)->bool:
		if x<a or x>c or z<b or z>d:return false
		for k in e:
			if k.x*x+k.y*z>k.z:return false
		return true
const TC:=8.0
const VIDE:Array=[]
var g:={}
var HM:PackedFloat32Array
var herbe_:Image
var chemin_:Image
func ajoute(P:PackedVector2Array,y0:float,y1:float)->Prisme:
	var q:=Prisme.new();q.p=P;q.y0=y0;q.y1=y1;q.a=1e9;q.b=1e9;q.c=-1e9;q.d=-1e9;var m:=Vector2.ZERO
	for v in P:q.a=minf(q.a,v.x);q.b=minf(q.b,v.y);q.c=maxf(q.c,v.x);q.d=maxf(q.d,v.y);m+=v
	m/=P.size()
	for i in P.size():
		var u:=P[i];var w:=P[(i+1)%P.size()];var l:=u.distance_to(w)
		if l<1e-4:continue
		var n:=Vector2(w.y-u.y,u.x-w.x)/l
		if n.dot(m-u)>0:n=-n
		q.e.append(Vector3(n.x,n.y,n.dot(u)))
	for i in range(floori(q.a/TC),floori(q.c/TC)+1):for j in range(floori(q.b/TC),floori(q.d/TC)+1):
		var k:=i*4096+j
		if not g.has(k):g[k]=[]
		g[k].append(q)
	return q
func pres(x:float,z:float)->Array:return g.get(floori(x/TC)*4096+floori(z/TC),VIDE)
func terre(x:float,z:float)->float:
	if x>700:return 0.0
	var u:=clampf(x+320,0,639.99);var v:=clampf(z+320,0,639.99);var i:=int(u);var j:=int(v);var a:=u-i;var b:=v-j;var k:=j*641+i
	if a+b<1:return HM[k]*(1-a-b)+HM[k+1]*a+HM[k+641]*b
	return HM[k+642]*(a+b-1)+HM[k+641]*(1-a)+HM[k+1]*(1-b)
func grad(x:float,z:float)->Vector2:return Vector2(terre(x+.7,z)-terre(x-.7,z),terre(x,z+.7)-terre(x,z-.7))/1.4
func lac(x:float,z:float)->bool:return pow((x-55)/60,2)+pow((z-118)/40,2)<1
func sol(x:float,z:float,y:float,marge:=.55)->float:
	var h:=terre(x,z)
	if h<-.92 and not lac(x,z):h=-.92
	for o:Prisme in pres(x,z):
		if o.off or o.y1<=h or(o.toit==0 and o.y1>y+marge)or not o.dedans(x,z):continue
		var t:=o.f(x,z)
		if t>h and t<=y+marge:h=t
	return h
# la surface la plus haute a cet endroit, sans dependre de l'altitude de qui demande ; un mur trop haut rend 99 et plus
func dessus(x:float,z:float,ymax:float)->float:
	var h:=terre(x,z)
	for o:Prisme in pres(x,z):
		if o.off or not o.dedans(x,z)or o.y0>ymax:continue
		var t:=o.f(x,z)
		if t>h:h=t
	return h
func pente(p:Vector3,av:Vector3)->Array:
	if p.x>700:return [p,false]
	p.x=clampf(p.x,-312,312);p.z=clampf(p.z,-312,312);var h:=terre(p.x,p.z)
	if p.y>h+.9:return[p,false]
	var m:=false;var G:=grad(p.x,p.z);var L:=G.length()
	if L>1.05:
		var n:=G/L;var d:=(p.x-av.x)*n.x+(p.z-av.z)*n.y
		if d>0:p.x-=n.x*d;p.z-=n.y*d;m=true
		if L>1.6:var q:=minf(.05,(L-1.6)*.05);p.x-=n.x*q;p.z-=n.y*q
	if p.y<.3 and terre(p.x,p.z)<-.85 and lac(p.x,p.z):
		var n:=grad(p.x,p.z).normalized();var d:=(p.x-av.x)*n.x+(p.z-av.z)*n.y
		if d<0:p.x-=n.x*d;p.z-=n.y*d
		p.x+=n.x*.012;p.z+=n.y*.012;m=true
	return[p,m]
func pousse(p:Vector3,r:float,h:=1.7)->Array:
	var t:=false
	for k in 3:
		var m:=false;var vus:=[]
		for i in range(floori((p.x-r)/TC),floori((p.x+r)/TC)+1):for j in range(floori((p.z-r)/TC),floori((p.z+r)/TC)+1):
			for o:Prisme in g.get(i*4096+j,VIDE):
				if o.off or p.x+r<o.a or p.x-r>o.c or p.z+r<o.b or p.z-r>o.d or p.y+h<o.y0 or p.y+.5>o.f(p.x,p.z)or vus.has(o):continue
				vus.append(o);var b:=-1e9;var n:=Vector3.ZERO
				for e in o.e:
					var s:=e.x*p.x+e.y*p.z-e.z
					if s>b:b=s;n=e
				if b>=r:continue
				if b>0:
					var q:=1e9;var qx:=Vector2.ZERO;var c:=Vector2(p.x,p.z)
					for a in o.p.size():
						var w:=c-Geometry2D.get_closest_point_to_segment(c,o.p[a],o.p[(a+1)%o.p.size()]);var l:=w.length_squared()
						if l<q:q=l;qx=w
					q=sqrt(q)
					if q>=r:continue
					qx*=(r-q)/maxf(q,1e-5);p.x+=qx.x;p.z+=qx.y
				else:p.x+=n.x*(r-b);p.z+=n.y*(r-b)
				m=true;t=true
		if not m:break
	return[p,t]
# rayon : rend {} ou {t,p,n}
func rayon(a:Vector3,b:Vector3,ep:=0.0,cam:=false)->Dictionary:
	var best:=1.0;var no:=Vector3.ZERO;var d:=b-a;var l:=Vector2(d.x,d.z).length();var N:=maxi(1,ceili(l/(TC*.45)));var vus:=[]
	for k in N+1:
		for o:Prisme in pres(a.x+d.x*k/N,a.z+d.z*k/N):
			if o.off or(cam and o.fin)or vus.has(o):continue
			vus.append(o);var t0:=0.0;var t1:=1.0;var n:=Vector3.ZERO;var ok:=true
			for q in o.e.size()+2:
				var s:float;var v:float;var nn:Vector3
				if q<o.e.size():var e:=o.e[q];s=e.x*a.x+e.y*a.z-e.z-ep;v=e.x*d.x+e.y*d.z;nn=Vector3(e.x,0,e.y)
				elif q==o.e.size():s=a.y-o.y1-ep;v=d.y;nn=Vector3.UP
				else:s=o.y0-ep-a.y;v=-d.y;nn=Vector3.DOWN
				if absf(v)<1e-9:
					if s>0:ok=false;break
				else:
					var t:=-s/v
					if v<0:
						if t>t0:t0=t;n=nn
					elif t<t1:t1=t
				if t0>=t1:ok=false;break
			if not ok:continue
			if o.toit:
				if a.y+d.y*t0-o.f(a.x+d.x*t0,a.z+d.z*t0)>0:
					var tr:=-1.0
					for i in range(1,13):
						var t:=t0+(t1-t0)*i/12.0
						if a.y+d.y*t-o.f(a.x+d.x*t,a.z+d.z*t)-ep<0:tr=t-(t1-t0)/12.0;break
					if tr<0:continue
					t0=maxf(tr,0);n=Vector3.UP
			if n!=Vector3.ZERO and t0<best:best=t0;no=n
	# relief
	var L:=d.length();var t:=0.0;var pr:=0.0
	if L>1e-5 and a.y-terre(a.x,a.z)>ep:
		for k in 60:
			if t>=best:break
			var y:=a.y+d.y*t-terre(a.x+d.x*t,a.z+d.z*t)-ep*.8
			if y<0:
				for i in 6:
					var m:=(pr+t)/2
					if a.y+d.y*m-terre(a.x+d.x*m,a.z+d.z*m)-ep*.8<0:t=m
					else:pr=m
				best=pr;var G:=grad(a.x+d.x*pr,a.z+d.z*pr);no=Vector3(-G.x,1,-G.y).normalized();break
			pr=t;t+=maxf(.35,y*.55)/L
	if no==Vector3.ZERO:return{}
	return{"t":best,"p":a+d*best,"n":no}
