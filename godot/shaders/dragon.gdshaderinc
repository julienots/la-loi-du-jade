render_mode cull_disabled;
// acier vieilli, or en fusion entre les ecailles, dissolution de la tete a la queue
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform float uV=0.0;uniform float uM=0.0;uniform float uF=0.0;
varying vec3 lo;varying float vl;
#ifdef CORPS
uniform vec4 C[108];uniform vec4 N[108];varying vec2 vs;
#else
varying vec4 vc;instance uniform float us=0.0;
#endif
float fb(vec2 p){return texture(bruit,p*0.13).r;}
vec2 ecaille(vec2 a){float h=0.0,r=0.0;for(int k=0;k<2;k++){vec2 f=fract(a+float(k)*0.5)-0.5;float d=length(vec2(f.x,(f.y+0.12)*0.82)),q=(0.56-d)+f.y*0.34;if(q>h){h=q;r=f.x;}}return vec2(h,r);}
void vertex(){lo=VERTEX;
#ifdef CORPS
	int i=int(VERTEX.x+0.5);vs=UV;vl=UV.x;float a=UV.y*6.28318;vec3 c=C[i].xyz,u=N[i].xyz,t=normalize(C[max(i-1,0)].xyz-C[min(i+1,107)].xyz),x=normalize(cross(u,t));u=cross(t,x);vec3 n=x*sin(a)+u*cos(a);VERTEX=c+n*C[i].w*(cos(a)<-0.5?0.93:1.0);NORMAL=n;lo=VERTEX;
#else
	vc=COLOR;vl=us+INSTANCE_CUSTOM.x;
#endif
}
void fragment(){
	float ds=fb(lo.xy*9.0+lo.z*7.0)*0.75+fb(vec2(vl*60.0,lo.y*5.0))*0.25,bo=uV*1.35-vl*0.35-ds;if(bo<0.0)discard;float mt=0.0,ao,h,cr;
#ifdef CORPS
	float ven=smoothstep(-0.52,-0.70,cos(vs.y*6.28318)),pl=fract(vs.x*95.0);h=mix(clamp(ecaille(vec2(vs.y*22.0,vs.x*190.0)).x*2.1,0.0,1.0),smoothstep(0.0,0.10,pl)*smoothstep(1.0,0.86,pl)*0.8,ven);cr=1.0-smoothstep(0.02,0.30,h);ao=0.35+0.65*h;
#else
	mt=floor(vc.g*4.0+0.5);ao=vc.r;float pe=step(mt,0.5);h=mix(1.0,clamp(ecaille(vec2(atan(lo.x,lo.y+0.02)*7.0,lo.z*24.0)).x*2.1,0.0,1.0),pe*smoothstep(0.55,0.40,abs(lo.z-0.02)));cr=max(smoothstep(0.40,0.16,vc.b),(1.0-smoothstep(0.02,0.26,h))*pe*0.8);ao*=0.45+0.55*h;
#endif
	float us_=fb(lo.xz*6.0+lo.y*5.0+vl*30.0);vec3 a=mix(vec3(0.20,0.185,0.17),vec3(0.62,0.57,0.50),us_)*(0.35+0.75*ao);if(mt>0.5&&mt<1.5)a=mix(vec3(0.42,0.33,0.20),vec3(0.95,0.86,0.66),ao);float br=1.0;
	if(mt>2.5&&mt<3.5){vec2 f=vl<0.01?vec2(atan(lo.x,lo.y)*26.0,lo.z*5.0):vec2(dot(lo,vec3(60.0,46.0,54.0)),dot(lo,vec3(0.0,3.4,-3.0)));br=fb(f)*0.6+fb(f*vec2(2.7,1.0))*0.4;h*=br;a*=vec3(0.80,0.40,0.20)*(0.25+1.1*br);}if(mt>3.5)a=vec3(0.10,0.02,0.01);
	float on=pow(0.5+0.5*sin(vl*24.0-TIME*7.0),4.0),g=cr*(0.50+1.5*on)+smoothstep(0.09,0.0,bo)*2.6+uF*0.5*cr;if(mt>2.5&&mt<3.5)g=g*0.35+smoothstep(0.56,0.80,br)*(0.55+0.6*on)+0.10;if(mt>3.5)g=1.3+uM;if(mt>1.5&&mt<2.5)g=3.4;
	vec3 n=normalize(NORMAL);if(!FRONT_FACING)n=-n;vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX),r1=cross(dy,n),r2=cross(n,dx);float dt=dot(dx,r1);vec3 q=abs(dt)*n-sign(dt)*(dFdx(h)*r1+dFdy(h)*r2)*0.026;if(dot(q,q)>1e-18)n=normalize(q);NORMAL=n;
	ALBEDO=a;METALLIC=0.92;ROUGHNESS=clamp(0.24+0.34*us_+0.18*cr,0.1,1.0);float fr=pow(1.0-abs(dot(n,VIEW)),3.0);EMISSION=mix(vec3(1.0,0.20,0.02),vec3(1.0,0.66,0.24),smoothstep(0.35,1.6,g))*g*1.35+vec3(1.0,0.40,0.10)*fr*0.4;
}
