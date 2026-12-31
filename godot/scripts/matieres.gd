# Matieres des personnages
class_name Matieres
static var M:={}
static func t(n:String)->Texture2D:return load("res://tex/"+n+".png")
# nom : shader, texture, relief, rugosite, metal, speculaire, grossit, devant, lisere, extras
const L:={"peau":["peau","duan_peau","peau_n",.50,0.0,.42,0.0,0.0,.55],"veste":["brocart","brocart","brocart_n",.8,0.0,.4,0.0,.012,.55],"dragon":["decoupe","dragon","",.42,.40,.5,.002,.026,.2],"toile":["tissu","toile","toile_n",.88,0.0,.35,0.0,0.0,.5],"bord":["tissu","toile","toile_n",.85,0.0,.35,.0015,.018,.5],"ceinture":["tissu","toile","toile_n",.85,0.0,.35,.003,.028,.5],"metal":["lisse","","",.36,.55,.5,.002,.024,.1],"arme":["lisse","","",.30,.6,.5,0.0,0.0,.1],"cheveux":["cheveux","","",.82,0.0,.10,0.0,.004,.10],"yeux":["decoupe","oeil","",.12,0.0,.5,0.0,0.0,0.0],"poils":["poils","poils","",.9,0.0,.06,0.0,.006,0.0]}
static func de(k:String)->Material:
	if M.has(k):return M[k]
	var d:Array=L[k] if L.has(k)else["decoupe",k,"",.78,0.0,.35,0.0,.010,.35] if k.begins_with("atlas")else["lisse",k,"",.55,0.0,.4,0.0,0.0,.5];var m:=ShaderMaterial.new();m.shader=load("res://shaders/%s.gdshader"%d[0])
	if d[1]!="":m.set_shader_parameter("tex",t(d[1]))
	if d[2]!="":m.set_shader_parameter("rel",t(d[2]));m.set_shader_parameter("relief",{"peau":.55,"veste":1.1}.get(k,.8))
	if k=="veste":m.set_shader_parameter("rug",t("brocart_r"))
	var N:=["rugo","metal","spec","grossit","devant","lisere"]
	for i in 6:m.set_shader_parameter(N[i],d[3+i])
	if k.begins_with("peau"):m.set_shader_parameter("lis_c",Vector3(1.5,.62,.40));m.set_shader_parameter("teinte",Vector3(1.04,.93,.84) if k=="peau" else Vector3(.98,.92,.86))
	if k=="veste":m.set_shader_parameter("teinte",Vector3(.86,.80,.82))
	if k=="yeux":m.set_shader_parameter("teinte",Vector3(.62,.72,.78));m.set_shader_parameter("seuil",.5)
	M[k]=m;return m

const TE:=[null,Vector3(.50,.55,.72),Vector3(1,.80,.62),Vector3(.42,.42,.46),Vector3(.72,.86,.70),Vector3(1,.58,.54),Vector3(.80,.72,.95)]
static func teint(k:String,te:int)->Material:
	var n:=k+"_t%d"%te
	if not M.has(n):M[n]=de(k).duplicate();M[n].set_shader_parameter("teinte",TE[te])
	return M[n]
