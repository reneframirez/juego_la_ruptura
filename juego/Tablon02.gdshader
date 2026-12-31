shader_type spatial;
render_mode unshaded,cull_back;
uniform sampler2D grain :repeat_enable,filter_linear_mipmap;
varying vec3 pt;
varying float kind;
varying float light;
void vertex(){
 pt=VERTEX;
 kind=INSTANCE_CUSTOM.r;
 light=.86+.21*NORMAL.y+.08*NORMAL.x;
}
void fragment(){
 float z=abs(pt.z);
 float y=abs(pt.y);
 float seed=texture(grain,pt.zy*vec2(.91,5.81)).r;
 float groove=abs(fract(pt.z*1.869)-.5);
 float bar=smoothstep(.39,.455,groove);
 float lip=smoothstep(.17,.21,y);
 bool iron=kind>.5;
 vec3 base=iron?vec3(.186,.26,.304):vec3(.565,.311,.157);
 vec3 stripe=iron?vec3(.47,.85,.94):vec3(.998,.73,.357);
 vec3 col=base*(.60+.72*seed);
 col*=1.-.27*max(bar,lip);
 if(y<.021 && groove<.283)col=stripe*.95;
 if(abs(z-.965)<.046){
  vec2 d=vec2(z-.965,y-.165);
  col=(dot(d,d)<.00058)?vec3(.71,.72,.67):vec3(.107,.14,.17);
 }
 ALBEDO=col*light;
}
