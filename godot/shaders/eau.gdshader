shader_type spatial;
render_mode cull_back,specular_disabled,shadows_disabled,depth_draw_never;
#include "commun.gdshaderinc"
uniform sampler2D courant : repeat_disable,filter_linear;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
varying float so;varying vec3 nw;varying float ec;
void fragment(){
	vec2 p=wp.xz;float d=max(-haut(p),0.0);if(d<=0.0)discard;vec3 ey=CAMERA_POSITION_WORLD-wp;float l=length(ey);ey/=l;
	vec3 F=texture(courant,(p+320.0)/640.0).rgb;vec2 fl=(F.rg*2.0-1.0)*1.35+vec2(0.05,0.03);float cou=F.b,a=fract(TIME*0.33),b=fract(TIME*0.33+0.5),w=abs(a*2.0-1.0);vec2 q=p*0.045;
	vec4 r1=texture(bruit,q-fl*a*0.12),r2=texture(bruit,q-fl*b*0.12+0.37);vec4 rr=mix(r1,r2,w),r3=texture(bruit,p*0.012+TIME*vec2(0.004,0.003));
	vec2 e=vec2(0.004,0.0);float h0=mix(texture(bruit,q-fl*a*0.12+e.xy).a,texture(bruit,q-fl*b*0.12+0.37+e.xy).a,w),h1=mix(texture(bruit,q-fl*a*0.12+e.yx).a,texture(bruit,q-fl*b*0.12+0.37+e.yx).a,w);
	vec2 g=vec2(rr.a-h0,rr.a-h1)*(0.62+1.5*cou)+(r3.rg-0.5)*0.05+(texture(bruit,p*0.19-fl*0.10*TIME*0.2).ga-0.5+texture(bruit,p.yx*0.27+TIME*0.017).ag-0.5)*0.13*smoothstep(26.0,3.0,l);g*=mix(1.0,0.30,smoothstep(6.0,80.0,l))*(0.55+0.45*smoothstep(0.0,0.6,d));
	vec3 N=normalize(vec3(-g.x,1.0,-g.y));float f=0.02+0.98*pow(1.0-max(dot(N,ey),0.0),5.0);vec3 K=reflect(-ey,N);vec3 re=mix(ciel_bas,ciel_haut,1.0-exp(-max(K.y,0.0)*3.0));
	// les rives et la foret se devinent dans le reflet
	vec2 rp=p+K.xz/max(length(K.xz),0.01)*14.0;float rh=haut(rp);re=mix(re,vec3(0.020,0.028,0.012)*2.2,smoothstep(0.0,0.35,(rh+5.0)/14.0-K.y*1.0)*0.75);
	so=1.0-smoothstep(-0.2,1.1,texture(ombre_loin,(p+320.5)/641.0).r);nw=N;vec3 H=normalize(ey+soleil_dir);re+=soleil_col*pow(max(dot(N,H),0.0),500.0)*5.0*so;
	vec3 lu=mix(ciel_bas,ciel_haut,0.5)*2.2+soleil_col*max(soleil_dir.y,0.05)*so*0.5,fd=vec3(0.020,0.052,0.044)*lu;
	float al=1.0-exp(-d*1.45),bord=smoothstep(0.34,0.0,d+(rr.g-0.5)*0.30)*(0.25+0.5*cou),ra=smoothstep(0.50,0.72,rr.g*0.6+rr.b*0.45)*smoothstep(0.35,0.95,cou)*smoothstep(1.7,0.4,d)*0.85,ch=smoothstep(20.0,3.0,length(p-vec2(-73.5,-272.0)));
	ec=clamp(bord+ra+ch*rr.b,0.0,1.0)*(0.4+0.6*rr.b);vec3 c=mix(fd,re,f)/max(mix(al,1.0,f),0.02);float A=mix(al,1.0,f);c=mix(c,lu*0.30,ec*0.8);A=max(A,ec*0.85);
	ALBEDO=vec3(0.0);EMISSION=c;ALPHA=A*smoothstep(0.0,0.05,d);ROUGHNESS=1.0;
}
void light(){DIFFUSE_LIGHT+=vec3(0.0);}
