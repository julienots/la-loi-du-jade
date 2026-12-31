shader_type spatial;
render_mode cull_disabled,specular_disabled;
// meches : un seul point par pixel ne peut pas lisser un reflet par cheveu, la lumiere enveloppe donc toute la masse
#include "corps.gdshaderinc"
void light(){float w=(dot(NORMAL,LIGHT)+0.75)/1.75;DIFFUSE_LIGHT+=max(w,0.0)*0.62*ATTENUATION*LIGHT_COLOR/PI;}
