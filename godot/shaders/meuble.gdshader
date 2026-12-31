shader_type spatial;
render_mode cull_disabled;
// mobilier tourne et pierre taillee : douze matieres, choisies par type ou par teinte
global uniform sampler2D bruit : repeat_enable, filter_linear_mipmap;
uniform sampler2DArray tc : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2DArray tn : repeat_enable,filter_linear_mipmap;
varying flat vec2 vA;varying vec3 wp;varying vec3 wn;
void vertex(){vA=UV2;wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;wn=mat3(MODEL_MATRIX)*NORMAL;}
void fragment(){
	float ty=floor(vA.x+0.5),se=vA.y;vec3 base=COLOR.rgb;vec3 nm=normalize(wn);if(!FRONT_FACING)nm=-nm;vec3 ng=abs(normalize(cross(dFdx(wp),dFdy(wp))));bool plat=ng.y>0.6;vec2 mp=plat?wp.xz:vec2(ng.z>ng.x?wp.x:wp.z,wp.y);
	float cr=texture(bruit,(mp*0.21+se)*0.25).r,co=2.0,ta=4.0,mx=max(base.r,max(base.g,base.b)),sat=(mx-min(base.r,min(base.g,base.b)))/max(mx,0.001),me=0.0,ru=0.86;
	if(ty==0.0){if(base.r>base.g*1.12&&base.g>base.b*1.08&&mx<0.27&&sat<0.86){co=9.0;ta=1.6;}else if(sat>0.22){co=4.0;ta=2.6;}}
	else if(ty==6.0){co=6.0;ta=2.2;}else if(ty==9.0){co=10.0;ta=2.5;}else if(ty==7.0){co=7.0;ta=1.0;}else if(ty==8.0){co=5.0;ta=2.4;}else if(ty==10.0){co=8.0;ta=2.6;}else if(ty==5.0){co=0.0;ta=2.6;}
	vec3 e=vec3(0.0),N=nm;
	if(ty==4.0){e=base*se;base*=0.1;}
	else{
		vec2 u=(ty==7.0?UV*vec2(0.30,0.42):mp/ta)*vec2(1.0,-1.0);if(co==9.0&&!plat)u=mp.yx/ta*vec2(1.0,-1.0);
		vec3 tx=texture(tc,vec3(u,co)).rgb/0.30,k=texture(tn,vec3(u,co)).rgb;vec3 gr=texture(tc,vec3(u*0.23+0.37,2.0)).rgb/0.30;float l=dot(base,vec3(0.2126,0.7152,0.0722));
		if(co==9.0||co==5.0)base=mix(vec3(l),base,0.72)*0.8;
		base*=mix(vec3(1.0),tx,co==4.0?0.8:1.0)*mix(0.62,1.16,cr)*mix(1.0,dot(gr,vec3(0.2126,0.7152,0.0722)),0.45);ru=clamp(k.b*(co==5.0||co==8.0?0.72:co==9.0?0.62:1.02),0.08,1.0);if(ty==6.0||ty==9.0)me=0.35;
		vec2 d=(k.rg*2.0-1.0)*(co==4.0?0.7:1.25);vec3 a=plat?vec3(1.0,0.0,0.0):ng.z>ng.x?vec3(1.0,0.0,0.0):vec3(0.0,0.0,1.0),b=plat?vec3(0.0,0.0,1.0):vec3(0.0,1.0,0.0);if(co==9.0&&!plat){vec3 q=a;a=b;b=q;}N=normalize(nm+a*d.x-b*d.y);
	}
	ALBEDO=base;EMISSION=e+base*vec3(0.100,0.070,0.045);ROUGHNESS=ru;METALLIC=me;SPECULAR=0.5;NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz);
}
