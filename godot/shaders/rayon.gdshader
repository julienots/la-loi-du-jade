shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;
// faisceau : ruban qui fait face a l'oeil, coeur blanc, gaine violette qui file, tresse autour
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform vec3 a;uniform vec3 b;uniform float l=0.3;uniform float f=0.0;varying vec2 v;varying float L;
void vertex(){vec3 A=(VIEW_MATRIX*vec4(a,1.0)).xyz,B=(VIEW_MATRIX*vec4(b,1.0)).xyz;float y=VERTEX.y+0.5;vec3 P=mix(A,B,y),d=normalize(B-A),s=cross(d,normalize(P+vec3(0.0,0.0,1e-4)));float ls=length(s);s=ls>1e-3?s/ls:vec3(1.0,0.0,0.0);v=vec2(VERTEX.x*2.0,y);L=distance(a,b);P+=s*VERTEX.x*2.0*l*(0.55+0.45*smoothstep(0.0,0.05,y));POSITION=PROJECTION_MATRIX*vec4(P,1.0);}
void fragment(){float x=abs(v.x),d=v.y*L,t=TIME;float n=texture(bruit,vec2(d*0.10-t*2.6,v.x*0.22)).r,m=texture(bruit,vec2(d*0.27-t*4.4,v.x*0.6+n*0.4)).r;
	float w=0.13+0.05*n+0.03*sin(t*47.0),co=smoothstep(w,w*0.25,x),ga=pow(max(1.0-x,0.0),2.6)*(0.45+1.1*m),h1=smoothstep(0.10,0.0,abs(v.x-0.46*sin(d*4.2-t*26.0)))*step(0.0,cos(d*4.2-t*26.0)+0.9),h2=smoothstep(0.09,0.0,abs(v.x+0.40*sin(d*3.3-t*21.0)));
	float bt=smoothstep(0.0,0.02,v.y);ALBEDO=(vec3(0.95,0.86,1.0)*co*3.0+vec3(0.45,0.10,1.0)*ga*1.15+vec3(0.72,0.38,1.0)*(h1+h2)*0.85*(1.0-x))*f*bt*expo;}
