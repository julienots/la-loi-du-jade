shader_type spatial;
render_mode cull_back,specular_disabled;
#include "commun.gdshaderinc"
uniform sampler2DArray tc : source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D zones : repeat_disable,filter_linear;
uniform sampler2DArray tn : repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 wp;varying vec3 wn;varying float di;
void vertex(){if(CAMERA_POSITION_WORLD.y<0.0)VERTEX.y=max(VERTEX.y,0.0-MODEL_MATRIX[3].y); // vue du miroir : ce qui est sous l eau ne doit pas la masquer
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;wn=NORMAL;di=distance(wp,CAMERA_POSITION_WORLD);}
varying float so;varying float mouille;
void couche(float i,vec2 u,float w,vec3 t,float hk,bool loin,inout vec3 c,inout vec3 n,inout float W){
	if(w<0.03)return;
	vec3 q=texture(tc,vec3(u,i),-0.4).rgb/0.30;if(i<0.5)q=mix(vec3(dot(q,vec3(0.33))),q,0.45)*vec3(1.08,1.02,0.95); // la prairie prend la teinte de ses brins
	vec3 k=loin?vec3(0.5,0.5,0.85):texture(tn,vec3(u,i)).rgb;
	float l=dot(q,vec3(0.33));w=max(w*(1.0+hk*(l-1.0)*1.4),0.0001);w*=w;c+=q*t*w;n+=vec3(k.rg*2.0-1.0,k.b)*w;W+=w;
}
void fragment(){
	vec2 p=wp.xz,uv=(p+320.5)/641.0;vec4 a=texture(val_a,uv),b=texture(val_b,uv);vec3 N0=normalize(wn),Ng=normalize(cross(dFdy(wp),dFdx(wp)));Ng*=sign(Ng.y+1e-5);
	// paroi : la normale du triangle evite les dents de scie au pied des falaises
	N0=normalize(mix(N0,Ng,smoothstep(0.62,0.40,Ng.y)*0.8));bool loin=di>34.0;
	vec4 z=texture(bruit,p*0.021),y=texture(bruit,p*0.11);float f1=z.g,f2=y.g,f3=y.b;
	float raide=smoothstep(0.80,0.66,N0.y+(f1-0.5)*0.16),chem=smoothstep(0.30,0.62,a.g+(f2-0.5)*0.34+(f3-0.5)*0.18),herbe=smoothstep(0.04,0.30,a.r+(f2-0.5)*0.2),riz=smoothstep(0.4,0.6,b.r),gal=smoothstep(0.25,0.6,b.g+(f2-0.5)*0.4),dal=smoothstep(0.62,0.80,b.b+(f3-0.5)*0.10),foret=clamp(b.b*2.2,0.0,1.0)*(1.0-dal),eau=smoothstep(0.30,-0.10,wp.y);
	vec3 c=vec3(0.0),n=vec3(0.0);float W=0.0,roc=raide*(1.0-dal),r2=1.0-roc,solg=herbe*(1.0-chem)*(1.0-gal)*(1.0-dal)*(1.0-riz);
	vec3 th=solg*r2>0.02?teinte_herbe(p):vec3(0.0);float pres=smoothstep(58.0,14.0,di);
	couche(0.0,p*0.42,solg*(1.0-foret*0.55)*r2,th*mix(1.05,0.52,pres),0.3,loin,c,n,W);
	couche(2.0,p*0.30,(solg*foret*0.55+(1.0-herbe)*(1.0-chem)*(1.0-gal)*(1.0-dal)*(1.0-riz)*(0.35+0.65*foret))*r2,vec3(0.150,0.125,0.080),0.6,loin,c,n,W);
	float pl=smoothstep(0.45,0.55,texture(zones,uv).b+(f2-0.5)*0.22);mat2 to=mat2(vec2(0.166,0.224),vec2(-0.224,0.166));
	float wt=(chem*(1.0-dal)*(1.0-gal*0.6)+(1.0-herbe)*(1.0-foret)*(1.0-chem)*(1.0-gal)*(1.0-dal)*(1.0-riz)*0.75+riz)*r2;vec3 tt=mix(vec3(0.250,0.208,0.160),vec3(0.080,0.065,0.045),riz)*(0.84+0.32*z.r);
	couche(1.0,p*0.36,wt*(1.0-pl),tt,0.6,loin,c,n,W);
	couche(1.0,to*p,wt*pl,tt,0.6,loin,c,n,W);
	couche(4.0,p*0.34,gal*(1.0-dal)*r2,vec3(0.215,0.200,0.175),0.8,loin,c,n,W);
	couche(5.0,p*0.38,dal,vec3(0.270,0.262,0.235),0.7,loin,c,n,W);
	if(roc>0.02){vec3 w=abs(N0);w*=w;w*=w*w;w/=w.x+w.y+w.z;vec2 ux=wp.zy*0.11,uz=wp.xy*0.11;vec3 tr=mix(vec3(0.235,0.225,0.205),vec3(0.300,0.280,0.245),f1)*(0.8+0.4*texture(bruit,vec2(wp.y*0.05,f1*0.1)).r);tr=mix(tr,vec3(0.105,0.135,0.055),smoothstep(0.55,0.85,N0.y+f2*0.35-0.1)*0.8);
		float s1=smoothstep(0.47,0.59,texture(bruit,p*0.0062+wp.y*0.0041).r);couche(3.0,ux,roc*w.x*(1.0-s1),tr,0.5,di>130.0,c,n,W);couche(15.0,ux,roc*w.x*s1,tr,0.5,di>130.0,c,n,W);couche(3.0,uz,roc*w.z*(1.0-s1),tr,0.5,di>130.0,c,n,W);couche(15.0,uz,roc*w.z*s1,tr,0.5,di>130.0,c,n,W);couche(3.0,p*0.13,roc*w.y,tr,0.5,loin,c,n,W);}
	c/=max(W,1e-4);n/=max(W,1e-4);c*=0.80+0.40*z.r;
	{float lo=smoothstep(24.0,70.0,di)*solg;if(lo>0.01){vec4 g4=texture(bruit,p*0.04);float g3=texture(bruit,p*0.0078+0.2).r;c*=1.0+lo*((g4.r-0.5)*0.55+(y.g-0.5)*0.45*smoothstep(170.0,60.0,di)+(g3-0.5)*0.5);c=mix(c,c*vec3(1.5,1.18,0.75),lo*smoothstep(0.58,0.78,g3)*0.6);}}
	c*=mix(1.0,0.52,a.b*0.85);
	float mo=max(eau,smoothstep(0.5,0.1,wp.y)*0.7*(1.0-raide));if(riz>0.3)mo=max(mo,0.92);c*=mix(1.0,0.48,mo);
	vec2 d=n.xy*mix(1.1,mix(0.0,0.45,roc),smoothstep(8.0,mix(34.0,60.0,roc),di))*(1.0-mo*0.7);vec3 N=normalize(vec3(N0.x+d.x*N0.y,N0.y,N0.z-d.y*N0.y));
	NORMAL=normalize((VIEW_MATRIX*vec4(N,0.0)).xyz);ALBEDO=c;AO=1.0-a.b*0.45;ROUGHNESS=0.95;so=soleil_loin(wp,di);mouille=riz*0.9;
}
void light(){float s=LIGHT_IS_DIRECTIONAL?so:1.0;DIFFUSE_LIGHT+=max(dot(NORMAL,LIGHT),0.0)*ATTENUATION*s*LIGHT_COLOR/PI;
	if(mouille>0.2){vec3 h=normalize(LIGHT+VIEW);SPECULAR_LIGHT+=pow(max(dot(NORMAL,h),0.0),120.0)*mouille*ATTENUATION*s*LIGHT_COLOR*0.3;}}
