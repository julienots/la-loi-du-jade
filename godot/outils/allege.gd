# Niveaux de detail des personnages + un corps simplifie pour l'ombre portee
extends SceneTree
const G:={"duan":[["toile","veste","peau","metal","bord","ceinture","dragon"],["toile","veste","peau"]],"sbire":[["peau","tenue"],["peau","tenue"]],"lame":[["peau","tenue"],["peau","tenue"]],"colosse":[["peau","tenue"],["peau","tenue"]]}
func _init():
	var src:=OS.get_environment("BRUT")
	for p in G:
		var om:=[]
		for n in DirAccess.get_files_at(src):
			if not n.begins_with(p+"_")or not n.ends_with(".res"):continue
			var k:=n.trim_suffix(".res").trim_prefix(p+"_");var m:ArrayMesh=ResourceLoader.load(src+"/"+n,"",ResourceLoader.CACHE_MODE_IGNORE);var im:=ImporterMesh.new();var a:=m.surface_get_arrays(0);var fl:int=m.surface_get_format(0)&Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
			if k=="cheveux" or k=="poils" or k=="yeux" or k=="pans":continue
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES,a,[],{},null,"",fl);im.generate_lods(60,25,[]);var L:=[];var best=a[12]
			for i in im.get_surface_lod_count(0):
				var ix:=im.get_surface_lod_indices(0,i);L.append("%d@%.4f"%[ix.size()/3,im.get_surface_lod_size(0,i)])
				if ix.size()/3>(2600 if p=="duan" else 1300):best=ix
			var r:=im.get_mesh();ResourceSaver.save(r,"res://mesh/"+n,ResourceSaver.FLAG_COMPRESS);print(n," ",a[12].size()/3," ",L)
			if G[p][1].has(k):om.append([a,best,fl])
		# ombre : une seule maille, 
		var A:=[];A.resize(Mesh.ARRAY_MAX);var V:=PackedVector3Array();var N:=PackedVector3Array();var B:=PackedInt32Array();var W:=PackedFloat32Array();var I:=PackedInt32Array();var F:=0
		for o in om:
			var a:Array=o[0];var nb:int=a[10].size()/a[0].size();F=o[2];var mp:={}
			for v in o[1]:
				if not mp.has(v):
					mp[v]=V.size();V.append(a[0][v]);N.append(a[1][v])
					for q in 8:
						if q<nb:B.append(a[10][v*nb+q]);W.append(a[11][v*nb+q])
						else:B.append(0);W.append(0.0)
				I.append(mp[v])
		A[0]=V;A[1]=N;A[10]=B;A[11]=W;A[12]=I;var m:=ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,A,[],{},Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS);ResourceSaver.save(m,"res://mesh/%s_ombre.res"%p,ResourceSaver.FLAG_COMPRESS);print(p," ombre ",I.size()/3," tri ",V.size()," sommets")
	quit()
