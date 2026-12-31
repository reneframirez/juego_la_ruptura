shader_type spatial;
uniform float amber=0.;
uniform float night=0.;
uniform float rain=0.;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
void fragment(){
 float w=sin(p.x*4.-TIME*1.7+p.y*11.)+sin(p.x*6.3-TIME*2.+p.y*4.);
 float v=sin(p.y*35.+sin(p.x*2.+w*.75-TIME*2.)*2.7);
 float reflectivity=pow(1.-abs(dot(VIEW,NORMAL)),3.);
 ALBEDO=mix(vec3(.035,.155,.15),vec3(.33,.51,.55),reflectivity)+smoothstep(.84,1.,v)*(.085+.047*w);
 float wave=sin(p.y*17.+w+.34*sin(p.x*8.-TIME*1.8));
 ALBEDO=mix(ALBEDO,vec3(.99,.43,.14),amber*(.21+.48*smoothstep(.71,.99,wave))*(1.-rain));
 ALBEDO*=1.-night*.56;
 ROUGHNESS=.23+rain*.11;
 NORMAL=normalize(NORMAL+vec3(w*.029,v*.053,0.));
}
