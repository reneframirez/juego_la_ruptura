shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D agujas:source_color,repeat_disable,filter_linear_mipmap;
uniform sampler2D corteza:source_color,repeat_enable,filter_linear_mipmap;
// Noche de El Ultimo Tren: oscurece el mapa horneado y le suma linterna y fogatas
global uniform float noche13;
global uniform vec4 linterna13;
global uniform vec3 mira13;
global uniform vec4 fuego13_0;
global uniform vec4 fuego13_1;
global uniform vec4 fuego13_2;
global uniform vec4 fuego13_3;
vec3 brasa13(vec4 f, vec3 p, vec3 n){ vec3 q = f.xyz - p; float d = dot(q, q); return vec3(1., .46, .15) * f.w * max(.3 + .7 * dot(n, q / sqrt(d + .01)), 0.) * max(1. - d / 324., 0.) / (1. + d * .10); }
vec3 luces13(vec3 p, vec3 n){
	vec3 r = p - linterna13.xyz; float d = length(r) + .01; r /= d;
	vec3 l = vec3(1., .94, .80) * linterna13.w * smoothstep(.885, .972, dot(r, mira13)) * max(.12 - .88 * dot(n, r), 0.) * max(1. - d / 42., 0.) / (1. + d * d * .010);
	return l + brasa13(fuego13_0, p, n) + brasa13(fuego13_1, p, n) + brasa13(fuego13_2, p, n) + brasa13(fuego13_3, p, n);
}
const vec3 LUNA13 = vec3(.150, .200, .300);
varying vec3 p;
varying vec3 tinte;
varying float sombra;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float r=fract(MODEL_MATRIX[3].x*.918+MODEL_MATRIX[3].z*.427);
 tinte=mix(vec3(.78,.97,.86),vec3(1.22,1.12,.76),r);
 sombra=.80+.34*clamp(dot(normalize(p.xz-MODEL_MATRIX[3].xz+vec2(1e-3)),normalize(vec2(-.5,-.645))),-1.,1.);
 if(r<.145)tinte=vec3(2.21,1.07,.39);
}
void fragment(){
 if(UV.x<-.5){
  ALBEDO=texture(corteza,vec2(p.x+p.z,p.y*.247)).rgb*vec3(.87,.69,.59);
 }else{
  vec4 a=texture(agujas,UV);
  if(a.a<.42)discard;
  vec3 c=a.rgb*tinte;c=mix(vec3(dot(c,vec3(.3,.55,.15))),c,.66);
  ALBEDO=c*vec3(1.02,.95,.86)*(1.14-.62*UV.y)*sombra;
 }
 if(noche13>0.) ALBEDO=ALBEDO*mix(vec3(1.),LUNA13,noche13)+ALBEDO*vec3(.06,.09,.14)*noche13+ALBEDO*luces13(p,normalize(linterna13.w>0.?linterna13.xyz-p:vec3(0.,1.,0.)))*.55;
}
