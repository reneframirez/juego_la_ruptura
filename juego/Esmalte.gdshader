shader_type spatial;
uniform sampler2D placas:source_color,filter_linear_mipmap;
uniform sampler2D rust:source_color,filter_linear_mipmap;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=vec2(world.z*.43,1.-world.y*.61);
 vec3 grain=texture(rust,p*.49).rgb;
 vec3 base=texture(placas,vec2(.512+fract(p.x)*.034,.019+max(0.,p.y)*.39)).rgb;
 vec3 coat=world.y<1.24 && world.y>.68?vec3(.41,.052,.036):vec3(.67,.68,.58);
 vec3 patina=base*coat*(.54+.85*grain.r);
 float seam=step(.98,fract(p.x+.05))+.35*step(.966,fract(world.y*3.1));
 ALBEDO=mix(patina,grain,.14+.34*seam);
 ROUGHNESS=.51;
 METALLIC=.27;
 EMISSION=patina*.21;
}
