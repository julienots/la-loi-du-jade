shader_type spatial;
render_mode cull_back,specular_disabled,shadows_disabled,depth_draw_never;
#include "commun.gdshaderinc"
uniform sampler2D rides : repeat_enable,filter_linear_mipmap;
uniform sampler2D courant : repeat_disable,filter_linear;
uniform sampler2D refl : repeat_disable,filter_linear;uniform mat4 refm;uniform float ref_on=0.0;global uniform float expo;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
varying float so;varying vec3 nw;varying float ec;
void fragment(){
	vec2 p=wp.xz;float d=max(-haut(p),0.0);if(d<=0.0)discard;vec3 ey=CAMERA_POSITION_WORLD-wp;float l=length(ey);ey/=l;
	vec3 F=texture(courant,(p+320.0)/640.0).rgb;vec2 fl=(F.rg*2.0-1.0)*1.35+vec2(0.05,0.03);float cou=F.b,a=fract(TIME*0.33),b=fract(TIME*0.33+0.5),w=abs(a*2.0-1.0);vec2 q=p*0.115;
	vec3 rr=mix(texture(rides,q-fl*a*0.30).rgb,texture(rides,q-fl*b*0.30+0.37).rgb,w),r3=texture(rides,p*0.031+TIME*vec2(0.006,0.004)).rgb;
	vec2 g=(rr.rg-0.5)*(0.55+0.9*cou)+(r3.rg-0.5)*0.7;g*=mix(1.0,0.30,smoothstep(12.0,110.0,l))*(0.55+0.45*smoothstep(0.0,0.6,d));float nf=texture(bruit,p*0.055-fl*TIME*0.025).r,ng=texture(bruit,p*0.35).g;
	vec3 N=normalize(vec3(-g.x,1.0,-g.y));float f=0.02+0.98*pow(1.0-max(dot(N,ey),0.0),5.0);vec3 K=reflect(-ey,normalize(vec3(-g.x*0.38,1.0,-g.y*0.38)));vec3 re=mix(ciel_bas,ciel_haut,1.0-exp(-max(K.y,0.0)*3.0));
	// le miroir quand il est rendu ; sinon le rayon reflechi remonte le relief
	if(ref_on>0.5){vec4 k=refm*vec4(wp,1.0);vec2 u=k.xy/k.w*vec2(0.5,-0.5)+0.5+g*vec2(0.10,-0.16)*smoothstep(0.0,0.5,d);re=textureLod(refl,clamp(u,vec2(0.003),vec2(0.997)),0.0).rgb/expo;}
	else{float ky=max(K.y,0.03),T=0.0,pas=1.6;vec2 kd=K.xz;vec4 to=vec4(0.0);
		for(int i=0;i<9;i++){T+=pas;pas*=1.72;vec2 r=p+kd*T;if(abs(r.x)>318.0||abs(r.y)>318.0)break;float bo=texture(val_b,(r+320.5)/641.0).b,hh=haut(r)+bo*bo*11.0*(0.55+0.9*texture(bruit,r*0.045).g),y=ky*T;
			if(hh>y){float e=clamp((hh-y)/(pas*0.35+0.4),0.0,1.0);vec2 g2=vec2(haut(r-vec2(3.0,0.0))-haut(r+vec2(3.0,0.0)),haut(r-vec2(0.0,3.0))-haut(r+vec2(0.0,3.0)));vec3 nn=normalize(vec3(g2.x,6.0,g2.y));
				vec3 al=mix(teinte_herbe(r)*0.8,vec3(0.21,0.20,0.18),smoothstep(0.80,0.62,nn.y));al=mix(al,vec3(0.035,0.060,0.020),clamp(bo*bo*2.0,0.0,0.85));
				float s=1.0-smoothstep(-0.4,2.4,texture(ombre_loin,(r+320.5)/641.0).r-hh);vec3 cc=al*(ciel_bas*1.2+soleil_col*max(dot(nn,soleil_dir),0.0)*s/PI);
				float br=1.0-exp(-T*0.0022);to=vec4(mix(cc,ciel_bas*0.9,br),e);break;}}
		re=mix(re,to.rgb,to.a);}
	so=1.0-smoothstep(-0.2,1.1,texture(ombre_loin,(p+320.5)/641.0).r);so*=nuage(p);nw=N;vec3 H=normalize(ey+soleil_dir);re+=soleil_col*pow(max(dot(N,H),0.0),700.0)*14.0*so;
	vec3 lu=ciel_bas*1.35+soleil_col*max(soleil_dir.y,0.05)*so/PI,fd=vec3(0.020,0.052,0.044)*lu*1.6;
	float al=1.0-exp(-d*1.45),bord=smoothstep(0.34,0.0,d+(rr.b-0.5)*0.30)*smoothstep(0.0,0.03,d)*(0.25+0.5*cou),ra=smoothstep(0.50,0.78,rr.b*0.75+nf*0.45)*smoothstep(0.35,0.95,cou)*smoothstep(1.7,0.4,d)*0.85,ch=smoothstep(20.0,3.0,length(p-vec2(-73.5,-272.0)))*smoothstep(0.25,0.7,rr.b+0.25*nf);
	ec=clamp(bord+ra+ch,0.0,1.0)*(0.55+0.45*ng);vec3 c=mix(fd,re,f)/max(mix(al,1.0,f),0.02);float A=mix(al,1.0,f);c=mix(c,lu*0.80,ec*0.8);A=max(A,ec*0.85);
	ALBEDO=vec3(0.0);EMISSION=c;ALPHA=A*smoothstep(0.0,0.05,d);ROUGHNESS=1.0;
}
void light(){DIFFUSE_LIGHT+=vec3(0.0);}
