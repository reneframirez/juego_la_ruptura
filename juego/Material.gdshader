shader_type spatial;
uniform sampler2D atlas : source_color,filter_linear_mipmap;
uniform vec2 cell;
uniform float freq;
uniform vec3 tint : source_color;
varying vec3 pos;
varying vec3 norm;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 norm=abs(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec2 uv=(norm.y>.69?pos.xz:(norm.x>norm.z?pos.zy:pos.xy))*vec2(freq,-freq);
 float lod=clamp(log2(length(fwidth(uv))*440.),0.,4.);
 ALBEDO=textureLod(atlas,(cell+.03+fract(uv)*.94)/3.,lod).rgb*tint;
 ROUGHNESS=.86;
}
