shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D agujas:source_color,repeat_disable,filter_linear_mipmap;
uniform sampler2D corteza:source_color,repeat_enable,filter_linear_mipmap;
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
}
