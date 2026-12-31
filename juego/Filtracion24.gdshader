shader_type spatial;
render_mode unshaded, cull_back;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=world.xz;
 float u=sin(p.y*9.+TIME*2.+sin(p.x*4.+TIME));
 float v=cos(p.x*12.-TIME*1.9+1.5*u);
 float shine=pow(max(0.,(u+v)*.5),4.);
 float edge=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
 vec3 ink=mix(vec3(.08,.46,.49),vec3(.84,.15,.065),smoothstep(-.4,.7,sin(p.y*.51)));
 ALBEDO=vec3(.007,.018,.027)+ink*(.032+shine*.27);
 ALPHA=(.56+shine*.34)*smoothstep(0.,.16,edge+.035*v);
}
