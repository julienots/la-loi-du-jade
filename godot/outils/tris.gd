extends SceneTree
func _init():
	var o:={}
	for f in DirAccess.get_files_at("res://mesh"):
		if not f.ends_with(".res"):continue
		var m=load("res://mesh/"+f)
		if not(m is Mesh):continue
		var n:=0;var s:=[]
		for i in m.get_surface_count():
			var a=m.surface_get_arrays(i);n+=(a[12].size() if a[12] else a[0].size())/3
		var k=f.trim_suffix(".res");var b=k.substr(0,k.length()-2) if k[-2]=="_" else k
		if not o.has(b):o[b]=[]
		o[b].append(n)
	for k in o:if not k.begins_with("sol"):print(k," ",o[k])
	quit()
