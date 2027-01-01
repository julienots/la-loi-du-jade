shader_type spatial;
render_mode cull_back;
uniform sampler2D tc : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D tn : hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D td : repeat_enable,filter_linear_mipmap;
uniform float en=0.62;uniform vec3 e1=vec3(1.0,0.34,0.035);uniform vec3 e2=vec3(1.0,0.80,0.42);uniform vec3 e3=vec3(1.9,1.02,0.34);uniform vec3 teinte=vec3(1.0);
varying vec2 w;varying float qe;varying float id;
void vertex(){id=INSTANCE_CUSTOM.x;qe=INSTANCE_CUSTOM.z;float a=UV.x*6.2831853;VERTEX+=vec3(cos(a),0.0,-sin(a))*INSTANCE_CUSTOM.y;TANGENT=vec3(-sin(a),0.0,-cos(a));BINORMAL=cross(NORMAL,TANGENT);w=vec2(UV.x*max(1.0,INSTANCE_CUSTOM.w),(id+clamp(UV.y,0.004,0.996))/10.0);}
void fragment(){
	vec3 d=texture(td,w).rgb;ALBEDO=texture(tc,w).rgb*teinte;NORMAL_MAP=texture(tn,w).rgb;NORMAL_MAP_DEPTH=1.1;ROUGHNESS=clamp(d.g,0.12,1.0);METALLIC=d.b;
	float e=d.r,pH=id*0.137,u=w.x,fx=pow(0.5+0.5*cos(6.28318*(u*2.0-TIME*0.16+pH)),4.0)+0.35*pow(0.5+0.5*cos(6.28318*(u*5.0+TIME*0.23+pH*3.0)),6.0),ch=clamp(e*(0.55+0.75*fx*en)+qe*0.5*e,0.0,1.6);
	vec3 em=mix(e1,e2,smoothstep(0.62,1.25,ch))*e*sqrt(max(e,0.0))*en*(1.6+4.6*en+5.0*fx*en+9.0*qe);
	// en vol, tout l'anneau vire a l'or, reflets compris
	float k=clamp(qe*1.5,0.0,0.85);vec3 or_=e3;EMISSION=mix(min(em,vec3(2.0)),min(dot(em,vec3(0.34)),1.1)*or_,k);EMISSION+=e3*max(qe-1.0,0.0)*0.55;ALBEDO=mix(ALBEDO,min(dot(ALBEDO,vec3(0.34))*or_,vec3(1.0)),k);
}
