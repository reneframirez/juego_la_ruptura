shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D mosaico:source_color,filter_linear_mipmap,repeat_disable;
uniform vec4 apagones299=vec4(0.0);
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec3 col=texture(mosaico,UV).rgb*COLOR.a;
 if(apagones299.z+apagones299.w>0.0){
  vec2 dz=pos.zz-apagones299.xy;
  vec2 a=(vec2(1.0)-smoothstep(vec2(164.),vec2(430.),dz*dz+vec2(pos.x*pos.x)))*apagones299.zw;
  col*=1.-.81*max(a.x,a.y);
 }
 ALBEDO=col;
}
