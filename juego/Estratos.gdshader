shader_type spatial;
uniform sampler2D fichas:source_color,filter_linear_mipmap;
uniform vec2 cell;
uniform vec3 pigment;
uniform float repeat_u;
uniform float lift;
varying vec3 p;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 uv=UV*vec2(repeat_u,1.);
 float lod=clamp(log2(max(.001,length(fwidth(uv))*440.)),0.,4.);
 vec3 tex=textureLod(fichas,cell*.5+.006+.488*fract(uv),lod).rgb;
 float shade=mix(.53,1.,smoothstep(.0,.3,UV.y)*smoothstep(0.,.21,1.-UV.y));
 vec3 alb=tex*pigment*shade;
 ALBEDO=alb;
 EMISSION=alb*lift;
 ROUGHNESS=.85;
}
