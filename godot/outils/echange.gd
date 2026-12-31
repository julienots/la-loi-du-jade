# Maillages <-> JSON pour les retouches en Python. -- sort|entre dossier_res dossier_json noms...
extends SceneTree
func _init():
	var a:=OS.get_cmdline_user_args()
	for n in a.slice(3):
		var f:=a[1]+"/"+n+".res";var m:ArrayMesh=ResourceLoader.load(f,"",ResourceLoader.CACHE_MODE_IGNORE);var A:=m.surface_get_arrays(0);var fl:int=m.surface_get_format(0)&Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS;var fo:Array=[]
		if m.get_blend_shape_count():fo=m.surface_get_blend_shape_arrays(0)
		if a[0]=="sort":
			var h:=FileAccess.open(a[2]+"/"+n+".bin",FileAccess.WRITE);h.store_line(JSON.stringify({"nv":A[0].size(),"ni":A[12].size(),"nb":A[10].size()/A[0].size(),"nf":fo.size(),"cou":A[3]!=null,"tan":A[2]!=null,"uv2":A[5]!=null}))
			h.store_buffer(A[0].to_byte_array());h.store_buffer(A[1].to_byte_array());h.store_buffer(A[4].to_byte_array());h.store_buffer(A[12].to_byte_array());h.store_buffer(PackedInt32Array(A[10]).to_byte_array());h.store_buffer(PackedFloat32Array(A[11]).to_byte_array())
			if A[3]!=null:
				for c in A[3]:h.store_buffer(PackedFloat32Array([c.r,c.g,c.b,c.a]).to_byte_array())
			for x in fo:h.store_buffer(x[0].to_byte_array());h.store_buffer(x[1].to_byte_array())
			h.close()
		else:
			var h:=FileAccess.open(a[2]+"/"+n+".bin",FileAccess.READ);var e:Dictionary=JSON.parse_string(h.get_line());var nv:=int(e.nv);var l3:=func()->PackedVector3Array:return h.get_buffer(nv*12).to_vector3_array()
			var B:=[];B.resize(Mesh.ARRAY_MAX);B[0]=l3.call();B[1]=l3.call();B[4]=h.get_buffer(nv*8).to_vector2_array();B[12]=h.get_buffer(int(e.ni)*4).to_int32_array();B[10]=h.get_buffer(nv*4*int(e.nb)).to_int32_array();B[11]=h.get_buffer(nv*4*int(e.nb)).to_float32_array()
			if e.cou:B[3]=h.get_buffer(nv*16).to_color_array()
			var im:=ImporterMesh.new();var F:=[]
			if int(e.nf):
				im.set_blend_shape_mode(Mesh.BLEND_SHAPE_MODE_NORMALIZED)
				for x in["bouche","clin","triste","colere","sourire"]:im.add_blend_shape(x)
			if e.tan:
				var st:=SurfaceTool.new();st.create_from_arrays(B);st.generate_tangents();B[2]=st.commit_to_arrays()[2]
			for i in int(e.nf):
				var x:=[];x.resize(Mesh.ARRAY_MAX);x[0]=l3.call();x[1]=l3.call()
				if e.tan:x[2]=B[2]
				F.append(x)
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES,B,F,{},null,"",fl);ResourceSaver.save(im.get_mesh(),f,ResourceSaver.FLAG_COMPRESS)
		print(a[0]," ",n," ",A[0].size()," ",A[12].size()/3," 8os ",fl!=0," tan ",A[2]!=null," uv2 ",A[5]!=null)
	quit()
