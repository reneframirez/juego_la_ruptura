shader_type spatial;
render_mode unshaded;
uniform sampler2D albedo:source_color,filter_linear_mipmap,repeat_enable;
uniform vec3 hue;
uniform int zone;
varying vec3 p;
void vertex() {
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec3 tex=texture(albedo,p.xz*.22).rgb;
 float x=abs(p.x);
 if(zone==2) {
  float station=mod(p.z-26.5,7.)-3.5;
  float fall=(x-5.)*(x-5.)+.65*station*station;
  vec3 light_color=mix(vec3(.045,.41,.76),vec3(.88,.115,.042),step(.5,fract((p.z-26.5)/14.)));
  float glint=1./(1.+7.*abs(x-5.19+tex.r-.36));
  ALBEDO=tex*vec3(.13,.21,.265)+light_color*(.87/(1.+fall*.62)+glint*.7)*(.14+tex.g);
 }else{
  vec2 q=vec2(x-21.,mod(p.z+4.,8.)-4.);
  float shadow=mix(.33,1.,smoothstep(.39,10.,dot(q,q)));
  float sun=.84+.16*cos(x*.72+p.z*.36);
  vec3 light_color=p.x>0.?vec3(.014,.042,.061):vec3(.056,.018,.006);
  ALBEDO=(tex*vec3(1.39,1.21,1.03)*sun+light_color*tex.b)*shadow;
 }
}
