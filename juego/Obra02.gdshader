shader_type spatial;
render_mode unshaded,cull_back;
uniform sampler2D coarse:repeat_enable,filter_linear_mipmap;
uniform vec3 lamp;
uniform vec2 origin;
uniform bool exterior=false;
varying vec3 dye;
varying vec3 pos;
void vertex(){
 dye=COLOR.rgb;
 pos=VERTEX;
}
void fragment(){
 vec3 q=vec3(pos.x-origin.x,pos.y,pos.z-origin.y);
 vec2 panel=abs(fract(UV*2.56)-.5);
 float grain=texture(coarse,UV).g;
 float seam=smoothstep(.476,.499,max(panel.x,panel.y));
 float glow=smoothstep(.84,.96,max(dye.r,max(dye.g,dye.b)));
 vec3 color=dye*(.77+.40*grain-.15*seam);
 if(!exterior){
  float y=clamp((q.y-.69)*.45,0.,1.);
  vec2 light=vec2(abs(q.x)-4.2,abs(q.z)-7.8);
  float cone=1./(1.+.14*dot(light,light));
  float core=1./(1.+.17*(q.x*q.x+q.z*q.z));
  color*=vec3(.45+.26*y)+lamp*(.24+1.1*cone+.88*core);
  color+=lamp*(.07*cone+.04*core);
 }else{
  color*=.74+.23*clamp(pos.y/6.,0.,1.);
 }
 ALBEDO=mix(color,dye,glow);
}
