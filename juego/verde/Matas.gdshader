shader_type spatial;
render_mode cull_disabled,unshaded;
// Vegetacion en laminas. INSTANCE_CUSTOM: celda x, celda y, tono, balanceo
uniform sampler2D hojas:source_color,filter_linear_mipmap,repeat_disable;
uniform float viento=1.;
uniform float escarcha=0.;
uniform float alcance=40.;
uniform vec3 sol=vec3(1.);
varying vec3 tinte;
varying vec2 uv;
void vertex(){
 vec3 raiz=MODEL_MATRIX[3].xyz;
 uv=(INSTANCE_CUSTOM.xy+vec2(.006)+UV*.988)*.5;
 float punta=INSTANCE_CUSTOM.w>.5?UV.y:1.-UV.y;
 float s=sin(TIME*(1.1+viento*.5)+raiz.x*.53+raiz.z*.61)+.4*sin(TIME*2.7-raiz.x*.9);
 float d=length(raiz.xz-CAMERA_POSITION_WORLD.xz);
 VERTEX.x+=punta*punta*(.03+.075*s)*viento;
 VERTEX.y*=1.-smoothstep(alcance*.76,alcance,d);
 float n=INSTANCE_CUSTOM.z;
 tinte=mix(vec3(.72,.98,.62),vec3(1.12,1.03,.7),n)*mix(.46,1.16,INSTANCE_CUSTOM.w>.5?.75:punta)*sol;
}
void fragment(){
 vec4 t=texture(hojas,uv);
 if(t.a<.42)discard;
 ALBEDO=mix(mix(vec3(dot(t.rgb*tinte,vec3(.3,.55,.15))),t.rgb*tinte,.66)*.86,vec3(.7,.8,.86)*sol,escarcha*.5);
}
