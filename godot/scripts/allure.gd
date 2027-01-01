# Deplacements par recherche de mouvement, avec le miroir des captures
class_name Allure
var p:Corps;var f:=0.0;var i0:=0;var m:=0;var nom:="marche";var fin:=false;var t:=0.0;var age:=0.0;var h:=0.0;var bits:=0;var va:=Vector2.ZERO;var w:=0.0;var vd:=Vector2.ZERO;var dy_:=0.0;var k:=1.0;var vu:=[];var neuf:=true;var sauts:=0;var ts:=0;var Q:=PackedFloat32Array()
var u_nb:=0;var u_b:=0;var u_best:=0.0;var u_bi:=-1
func _init(c:Corps)->void:p=c;Q.resize(27)
func entre()->void:neuf=true;t=0;age=0
func maj(dt:float,vs:Vector2,v:Vector2,dy:float,hv:=.10,hr:=.10)->void:
	age+=dt;t-=dt;h+=dt
	if not neuf:
		f+=dt*30*k;var s:Array=Base.S[Base.seg[mini(Base.N-1,i0)]];var a:=float(s[1]);var n:=float(s[2])
		if s[3]:f=a+fmod(f-a,n)
		elif f>a+n-1.02:
			f=a+n-1.02
			if not fin:fin=true;t=0
		i0=int(f)
	if neuf or t<=0 or(age>.05 and(v.distance_to(vd)>1.1 or absf(angle_difference(dy_,dy))>.8)):vd=v;t=.1;cherche(vs,v,dy,hv,hr)
	dy_=dy;var j:=Base.suiv(i0);var u:=f-i0;var r:=Base.rc;var g:=-1.0 if m else 1.0;var a7:=i0*7;var b7:=j*7
	va=Vector2(lerpf(r[a7+3],r[b7+3],u)*g,lerpf(r[a7+4],r[b7+4],u));w=lerpf(r[a7+5],r[b7+5],u)*g;var b:=int(r[(a7 if u<.5 else b7)+6]);bits=((b&1)<<1)|(b>>1) if m else b
func cherche(vs:Vector2,v:Vector2,dy:float,hv:float,hr:float)->void:
	var N:=Base.N;var F:=Base.F;var E:=Base.E;var ne:=neuf;const ND:=27
	var y:=1.386/hv;var jx:=vs-v;var Q_:=Q
	for c in 3:
		var tt:float=Base.TT[c]/30.0;var q:=(v*tt+jx*((1-exp(-y*tt))/y))*E[0];Q_[c*2]=q.x;Q_[c*2+1]=q.y;var a:=dy*(1-exp(-1.386/hr*tt)*(1+1.386/hr*tt*.5));Q_[6+c*2]=sin(a)*E[6];Q_[7+c*2]=cos(a)*E[6]
	if ne:
		for s in 2:
			var P:=p.pied(s)/p.k
			for q in 3:Q_[12+s*3+q]=P[q]*E[12];Q_[18+s*3+q]=0
		Q_[24]=vs.x*E[24];Q_[25]=0;Q_[26]=vs.y*E[24]
	else:
		var o:=(i0+(N if m else 0))*ND
		for q in range(12,ND):Q_[q]=F[o+q]
	Q=Q_
	var best:=1e9;var bi:=-1;var V:=v.length();var Vs:=vs.length();var lent:=14.0 if V<2.3 and Vs<2.3 else 0.0;var vite:=1.2 if V>3 else 0.0;var stop:=V<.05 and Vs>.35;var ps:=0.0
	if stop:ts+=1;ps=4+ts*2.5
	else:ts=0
	var part:=ne and Vs<.5 and V>.3
	while vu.size()and h-vu[0][2]>.7:vu.pop_front()
	var si_:=-1 if ne else Base.seg[i0]
	if ne:vu.clear()
	else:vu.append([i0,m,h])
	var tout_droit:=not ne and si_>=0 and Base.bou[si_] and V>.7 and Vs>.6 and absf(Vs-V)<.7 and absf(dy)<.55 and v.dot(vs)>.86*V*Vs and bool(Base.sty[si_])==(V>2.3)and absf(Vector2(Base.rc[i0*7+3],Base.rc[i0*7+4]).length()/V-1)<(.17 if V<2.3 else .11)
	var ici:=-1 if ne else i0+(N if m else 0);var si:=-1 if ne else Base.seg[i0];var seg:=Base.seg;var ok:=Base.ok;var sty:=Base.sty;var bou:=Base.bou;var arr:=Base.arr
	if ici>=0 and not fin:
		best=0;var o:=ici*ND
		for q in ND:var d:=F[o+q]-Q_[q];best+=d*d
		best=best*.86-.25+(lent if sty[si] else vite)+(ps if stop and not arr[si] else 0.0);bi=ici
	# en ligne droite il garde sa foulee : un pouce qui tremble ne change pas son pas
	if tout_droit:neuf=false;return
	var bas:=Base.bas;var hau:=Base.hau;var plein:=Base.plein;var nb:=Base.nb
	for b in nb:
		if not plein[b]:continue
		var o:=b*ND;var c:=0.0;var lim:=best+.35
		for q in ND:
			var x:=Q_[q];var d:=maxf(bas[o+q]-x,x-hau[o+q])
			if d>0:
				c+=d*d
				if c>=lim:break
		if c>=lim:continue
		var mi:=1 if b>=nb/2 else 0;var f0:=(b-(nb/2 if mi else 0))*16
		for ff in range(f0,mini(N,f0+16)):
			if not ok[ff]:continue
			var g:=ff+mi*N;var z:=seg[ff];var l:=(.35 if bou[z] else 0.0)-(lent if sty[z] else vite)-(ps if stop and not arr[z] else 0.0)-(5.0 if part and bou[z] else 0.0);var li:=best+l;var s:=0.0;var oo:=g*ND
			for q in ND:
				var d:=F[oo+q]-Q_[q];s+=d*d
				if s>=li:break
			if s>=li:continue
			if bou[z]:
				if z==si and mi==m:
					var d:=absi(ff-i0)
					if mini(d,int(Base.S[z][2])-d)<5:continue
			else:
				var non:=false
				for x in vu:
					if x[1]==mi and absi(x[0]-ff)<6:non=true;break
				if non:continue
			best=s-l;bi=g
	if bi!=ici and bi>=0:m=1 if bi>=N else 0;i0=bi%N;f=i0;fin=false;sauts+=1;p.inertie(.11 if ne else .095)
	neuf=false
