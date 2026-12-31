# Sous une robe longue, la jambe est affinee : elle ne perce plus l'etoffe quand le personnage se bat ou court
extends SceneTree
var P:=[]
func f(a:int)->int:
	while P[a]!=a:a=P[a]
	return a
func _init():
	var B:=OS.get_environment("BRUT")
	for nm in ["lan","ancien","passante","passant"]:
		var F:="%s/%s_tenue.res"%[B,nm];if not FileAccess.file_exists(F+".origine"):DirAccess.copy_absolute(F,F+".origine")
		DirAccess.copy_absolute(F+".origine","user://o.res");var m:ArrayMesh=ResourceLoader.load("user://o.res","",ResourceLoader.CACHE_MODE_IGNORE);var A:=m.surface_get_arrays(0);var V:PackedVector3Array=A[0];var I:PackedInt32Array=A[12];P=range(V.size());var H:={}
		for i in V.size():
			var k:=V[i].snapped(Vector3.ONE*.0005)
			if H.has(k):P[i]=H[k]
			else:H[k]=i
		for t in range(0,I.size(),3):
			var a:=f(I[t])
			for j in [1,2]:
				var b:=f(I[t+j]);P[b]=a
		var bb:={}
		for i in V.size():
			var r:=f(i)
			if not bb.has(r):bb[r]=AABB(V[i],Vector3.ZERO)
			bb[r]=bb[r].expand(V[i])
		var n:=0;var hr:=0.0
		for r in bb:if bb[r].size.y>.8 and bb[r].size.x>.4:hr=bb[r].position.y
		if hr>-.45:print(nm," pas de robe longue");continue
		for i in V.size():
			var b:AABB=bb[f(i)];var bas:=b.position.y;var haut:=bas+b.size.y;if haut>-.2 or bas<-.80:continue
			var s:=signf(V[i].x);var u:=clampf((-.38-V[i].y)/.37,0,1);var ax:=Vector3(s*lerpf(.129,.157,u),V[i].y,lerpf(.047,.028,u));var k:=lerpf(1.0,.52,clampf((-.27-V[i].y)*8,0,1));V[i]=ax+(V[i]-ax)*k;n+=1
		A[0]=V;var o:=ArrayMesh.new();o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A,[],{},m.surface_get_format(0)&(Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS));ResourceSaver.save(o,F,ResourceSaver.FLAG_COMPRESS);print(nm," ",n," sommets affines, robe a ",hr)
	quit()
