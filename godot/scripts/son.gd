# Musique, nature, voix, sons fabriques a la volee ; chaque famille a sa piste et son reglage
class_name Son extends Node
const NOMS:=["claque","ricochet","coup","geste","pas","pas_dur","pas_eau","pas_herbe","pas_bois","sort","onde","parade","bond","charge","cri","trait","objectif","clic","entaille","tir","rugit","sanglot","crie","friture","aspire","feuilles","soufflevol","chante","feu","bavarde","poule","coq","grillon","grenouille","oiseau0","oiseau1","oiseau2","oiseau3"]
var J;var mu:=[];var niv:=-1;var na:={};var vo:AudioStreamPlayer;var cr:AudioStreamPlayer3D;var vx:Dictionary;var fv:FileAccess;var cache:={};var ch:AudioStreamPlayer;var pl:=[];var ip:=0;var gen:={};var ri:=0;var att:=[];var inte:=false
func bus(n:String,ef:=[],vers:="Master")->void:var i:=AudioServer.bus_count;AudioServer.add_bus(i);AudioServer.set_bus_name(i,n);AudioServer.set_bus_send(i,vers);for e in ef:AudioServer.add_bus_effect(i,e)
func _filtre(hp:bool,f:float)->AudioEffect:
	var e:AudioEffectFilter=AudioEffectHighPassFilter.new() if hp else AudioEffectLowPassFilter.new();e.cutoff_hz=f;e.resonance=.6;return e
func _rev(w:float,t:=.7)->AudioEffectReverb:var e:=AudioEffectReverb.new();e.wet=w;e.dry=1;e.room_size=t;e.damping=.55;e.hipass=.12;return e
func _init(j)->void:
	J=j;var lim:=AudioEffectHardLimiter.new();lim.ceiling_db=-.5;lim.pre_gain_db=0
	if AudioServer.get_bus_index("Bruits")<0:
		AudioServer.add_bus_effect(0,lim);bus("Musique");bus("Nature",[_filtre(false,20000)]);bus("Bruits",[_rev(.10,.6)]);bus("Voix");bus("Fil",[_rev(.04)],"Voix");var di:=AudioEffectDistortion.new();di.mode=AudioEffectDistortion.MODE_OVERDRIVE;di.drive=.35;di.post_gain=-3;bus("Radio",[_filtre(true,480),_filtre(false,2900),di],"Voix");bus("Memoire",[_rev(.55,.9)],"Voix")
	vx=JSON.parse_string(FileAccess.get_file_as_string("res://mesh/voix.json"));fv=FileAccess.open("res://mesh/voix.bin",FileAccess.READ)
	for n in["musique","mus1","mus2","mus3"]:mu.append(_boucle(n,"Musique"))
	for n in["brise","eau","cascade","vent"]:na[n]=_boucle(n,"Nature")
	ch=_boucle("chant","Bruits") if ResourceLoader.exists("res://son/chant.ogg") else null
	vo=AudioStreamPlayer.new();add_child(vo);cr=AudioStreamPlayer3D.new();cr.unit_size=9;cr.max_distance=60;cr.bus="Voix";add_child(cr)
	for i in 14:var a:=AudioStreamPlayer.new();a.bus="Bruits";add_child(a);pl.append(a)
	volumes()
func _boucle(n:String,b:String)->AudioStreamPlayer:
	var a:=AudioStreamPlayer.new();var s:AudioStreamOggVorbis=load("res://son/%s.ogg"%n);s.loop=true;a.stream=s;a.bus=b;a.volume_db=-80;add_child(a);return a
func volumes()->void:
	var v:=func(b:String,x:float):var i:=AudioServer.get_bus_index(b);AudioServer.set_bus_volume_db(i,linear_to_db(maxf(.0001,x)));AudioServer.set_bus_mute(i,x<=.001)
	v.call("Master",J.reg.son*1.15);v.call("Musique",J.reg.mus*.62);v.call("Voix",J.reg.voix*1.25)
func interieur(v:bool)->void:
	inte=v;(AudioServer.get_bus_effect(AudioServer.get_bus_index("Nature"),0) as AudioEffectFilter).cutoff_hz=420.0 if v else 20000.0;(AudioServer.get_bus_effect(AudioServer.get_bus_index("Bruits"),0) as AudioEffectReverb).wet=.24 if v else .10;(AudioServer.get_bus_effect(AudioServer.get_bus_index("Fil"),0) as AudioEffectReverb).wet=.16 if v else .04
var cn:={"brise":.3,"eau":0.0,"cascade":0.0,"vent":.12};var ta:=0.0
func nature(v:float,e:float,c:float)->void:cn.brise=.42*v;cn.eau=.30*e;cn.cascade=.75*c;cn.vent=.10+.10*v if J.V.h.nuit<.6 else 0.0
func _vers(a:AudioStreamPlayer,x:float,dt:float,k:float)->void:
	var v:=db_to_linear(a.volume_db);v+=(x-v)*(1-exp(-dt*k))
	if x<=0 and v<.003:
		if a.playing:a.stop();a.volume_db=-80
		return
	a.volume_db=linear_to_db(maxf(.0001,v))
	if not a.playing:a.play(randf()*3 if a.bus=="Nature" else 0.0)
func maj(dt:float)->void:
	_jade(dt);ta+=dt;var raf:=.55+.3*sin(ta*.37)+.15*sin(ta*.83+1);for k in cn:_vers(na[k],cn[k]*(.35 if inte and k!="vent" else 0.0 if inte else 1.0)*(raf if k=="brise" else 1.0),dt,1.6)
	var n:=0
	if J.en_jeu and not J.cine and not J.calme:
		n=1;if J.combat:n=3 if J.boss!=null or J.E.filter(func(e):return e.vivant and e.gr.alerte).size()>5 else 2
	var d:=.35 if occupe()else 1.0;for i in 4:_vers(mu[i],([.62,.55,.72,.8][i] if i==n else 0.0)*d,dt,1.2 if i!=n else 2.4)
	for i in range(att.size()-1,-1,-1):att[i][0]-=dt;if att[i][0]<=0:_joue_g(att[i][1],att[i][2]);att.remove_at(i)
func bref(n:String,v:=1.0,h:=1.0)->void:if J.sons.has(n):_joue_g(J.sons[n],v,h)
func _joue_g(s:AudioStream,v:float,h:=1.0)->void:var a:AudioStreamPlayer=pl[ip];ip=(ip+1)%pl.size();a.stream=s;a.volume_db=linear_to_db(maxf(.0001,v));a.pitch_scale=h;a.play()
# ---- voix : un seul fichier, chaque replique est lue au moment de la dire
func duree(k:String)->float:return vx[k][2] if J.reg.voix>0 and vx.has(k) else 0.0
func _mp3(k:String)->AudioStreamMP3:
	if cache.has(k):return cache[k]
	if not vx.has(k):return null
	fv.seek(int(vx[k][0]));var s:=AudioStreamMP3.new();s.data=fv.get_buffer(int(vx[k][1]));if cache.size()>16:cache.erase(cache.keys()[0])
	cache[k]=s;return s
func parle(k:String,o:={})->void:
	var s:=_mp3(k);if s==null:return
	if o.get("fil",true)==false:cr.stream=s;cr.position=o.ou+Vector3(0,1.5,0);cr.volume_db=linear_to_db(maxf(.05,o.get("v",1.0)*1.3));cr.play();return
	vo.stream=s;vo.bus="Radio" if o.get("radio",false) else "Memoire" if o.get("off",false) else "Fil";vo.play();if o.get("radio",false):bref("friture",.6)
func tais()->void:vo.stop()
func occupe()->bool:return vo.playing
func bouche()->float:
	if not vo.playing:return 0.0
	var i:=AudioServer.get_bus_index("Voix");return clampf(db_to_linear(maxf(AudioServer.get_bus_peak_volume_left_db(i,0),AudioServer.get_bus_peak_volume_right_db(i,0)))*1.15/maxf(.2,J.reg.voix*1.25),0,1)
func rire(P:Vector3,v:=1.0)->void:ri=1-ri;parle("Rire|<laugh> Hi hi hi !" if ri else "Rire|<laugh>",{"fil":false,"ou":P,"v":v})
# ---- sons courts fabriques a la demande (coffre, burin, anneaux qui s'eveillent), hors du fil principal
func ton(o:Dictionary)->void:_fab(o,true)
func bruit(o:Dictionary)->void:_fab(o,false)
func _fab(o:Dictionary,tn:bool)->void:
	var q:=o.duplicate();var t:float=q.get("t",0.0);q.erase("t");var k:=str(tn)+str(q)
	if gen.has(k):att.append([t,gen[k],1.0]);return
	WorkerThreadPool.add_task(func():var s:=_synth(q,tn);(func():gen[k]=s;att.append([t,s,1.0])).call_deferred())
static func _synth(o:Dictionary,tn:bool)->AudioStreamWAV:
	const F:=32000.0;var a:float=o.get("a",.002);var d:float=o.get("d",.2 if tn else .12);var v:float=o.get("v",.3);var f:float=o.f;var f2:float=o.get("f2",f);var q:float=o.get("q",.8);var n:=int((a+d+.02)*F);var B:=PackedByteArray();B.resize(n*2);var ph:=0.0;var y1:=0.0;var y2:=0.0;var x1:=0.0;var x2:=0.0;var b0:=0.0;var a1:=0.0;var a2:=0.0;var fr:=f;var scie:bool=o.get("ty",0)==1
	for i in n:
		var t:=i/F
		if i&63==0:
			fr=f*pow(f2/f,minf(1,t/(a+d)));if not tn:var w:=TAU*minf(fr,14000)/F;var al:=sin(w)/2/q;var c:=1+al;b0=al/c;a1=-2*cos(w)/c;a2=(1-al)/c
		var y:=0.0
		if tn:ph+=fr/F;y=(fposmod(ph,1)*2-1) if scie else sin(ph*TAU)
		else:var x:=randf()*2-1;y=b0*(x-x2)-a1*y1-a2*y2;x2=x1;x1=x;y2=y1;y1=y;y*=1.8
		B.encode_s16(i*2,int(clampf(y*v*(t/a if t<a else exp(-(t-a)/d*7)),-1,1)*32000))
	var s:=AudioStreamWAV.new();s.format=AudioStreamWAV.FORMAT_16_BITS;s.mix_rate=int(F);s.data=B;return s

# le chant du jade : une note tenue qui monte avec la main
var jd:AudioStreamPlayer;var jv:=0.0;var jf:=330.0
func guide(on:bool,v:=0.0)->void:jv=.05+.05*minf(1,v/20) if on else 0.0;jf=200+v*9
func jade(on:bool,v:=0.0)->void:jv=.06+.07*minf(1,v) if on else 0.0;jf=330+v*260
func _jade(dt:float)->void:
	if jd==null:
		if jv<=0:return
		var B:=PackedByteArray();B.resize(294*20*2)
		for i in 294*20:
			var t:=i/44100.0;var y:=0.0
			for k in[1,3,5]:y+=sin(TAU*300*k*t)/(k*k)*(1 if k!=3 else -1)*.81*[0,.30,0,1.0,0,.62][k]
			B.encode_s16(i*2,int((y+sin(TAU*450*t)*.49)*20000))
		var s:=AudioStreamWAV.new();s.format=AudioStreamWAV.FORMAT_16_BITS;s.mix_rate=44100;s.data=B;s.loop_mode=AudioStreamWAV.LOOP_FORWARD;s.loop_end=294*20;jd=AudioStreamPlayer.new();jd.stream=s;jd.bus="Bruits";jd.volume_db=-80;add_child(jd)
	jd.pitch_scale=lerpf(jd.pitch_scale,jf/300,1-exp(-dt/.06));_vers(jd,jv*1.6,dt,18)
