shader_type spatial;
render_mode unshaded,blend_premul_alpha,cull_disabled,depth_draw_never,shadows_disabled,fog_disabled;global uniform float expo;
// singularite : coeur noir, anneau de lumiere, matiere qui s'enroule
global uniform sampler2D bruit : repeat_enable,filter_linear_mipmap;
uniform float f=0.0;uniform float k=0.0;varying vec2 q;
void vertex(){q=VERTEX.xy;vec4 o=VIEW_MATRIX*vec4(MODEL_MATRIX[3].xyz,1.0);o.xy+=VERTEX.xy*length(MODEL_MATRIX[0].xyz);POSITION=PROJECTION_MATRIX*o;}
void fragment(){float r=length(q);if(r>1.0)discard;float a=atan(q.y,q.x),lr=log(r+0.02),t=TIME;
	float n=texture(bruit,vec2(a*0.318+lr*0.55+t*0.55,lr*0.42+t*0.75)).r,m=texture(bruit,vec2(a*0.955+lr*1.6+t*0.9,lr*0.8+t*1.3)+n*0.25).r;
	float co=smoothstep(0.250,0.225,r),ph=smoothstep(0.040,0.0,abs(r-0.262))+0.6*smoothstep(0.015,0.0,abs(r-0.262)),br=smoothstep(1.0,0.30,r)*smoothstep(0.22,0.30,r),sp=smoothstep(0.42,0.85,n*0.7+m*0.5)*br*br;
	float fil=smoothstep(0.05,0.0,abs(m-0.5))*br*br*0.9,ha=pow(max(1.0-r,0.0),3.0)*0.5*(1.0-co);
	vec3 c=vec3(0.85,0.66,1.0)*ph*2.2+mix(vec3(0.20,0.03,0.75),vec3(0.72,0.30,1.0),smoothstep(0.9,0.28,r))*(sp*1.7+fil*1.4)+vec3(0.32,0.08,0.95)*ha;c*=1.0+k*1.6;ALPHA=clamp(co+sp*0.55,0.0,1.0)*f;ALBEDO=c*(1.0-co)*f*expo;}
