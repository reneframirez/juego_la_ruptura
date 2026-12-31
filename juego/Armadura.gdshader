shader_type spatial;
uniform sampler2D atlas:source_color,filter_linear_mipmap;
varying vec3 local;
varying vec3 face;
void vertex(){
 local=VERTEX;
 face=abs(NORMAL);
}
void fragment(){
 vec2 uv=(face.y>.74?local.xz:(face.x>face.z?local.zy:local.xy))*1.4;
 float lod=clamp(log2(length(fwidth(uv))*440.),0.,4.);
 vec3 tex=textureLod(atlas,(vec2(1.,2.)+.04+fract(uv)*.92)/3.,lod).rgb;
 vec3 base=COLOR.rgb;
 float glow=step(.89,max(base.r,max(base.g,base.b)))*step(.19,abs(base.b-base.r));
 ALBEDO=base*(.66+tex*2.3);
 METALLIC=.32;
 ROUGHNESS=.48+tex.r;
 EMISSION=base*glow*.48;
 RIM=.21;
 RIM_TINT=.55;
}
