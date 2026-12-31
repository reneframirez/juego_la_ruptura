shader_type spatial;
uniform sampler2D contact:filter_linear_mipmap,repeat_disable;

render_mode unshaded;
uniform sampler2D rock:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D floor_map:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D panel:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D sun_map:filter_linear,repeat_disable;
uniform bool light=true;
uniform bool detail=true;
varying vec3 q;
varying vec3 n;
varying vec2 coord;
varying vec3 pigment;
void vertex(){
 q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 n=MODEL_NORMAL_MATRIX*NORMAL;
 vec3 d=abs(n);
 coord=(d.y>.7?q.xz:(d.x>d.z?q.zy:q.xy))*vec2(.25,-.25);
 pigment=sqrt(max(COLOR.rgb,vec3(.008)));
}
void fragment(){
 vec3 c=pigment;
 if(COLOR.a>.8){
  c=c*1.43+vec3(.035);
 }else{
  bool metal=c.b>c.r+.013;
  vec3 tex;
  if(metal){tex=texture(panel,coord*.92).rgb;}
  else if(abs(n.y)>.7){tex=texture(floor_map,coord*.64).rgb;}
  else{tex=texture(rock,coord*.8).rgb;}
  vec2 sample_uv=(q.xz+vec2(.87,1.12)*q.y)/vec2(224.,112.)+.5;
  float sh=texture(sun_map,sample_uv).r*31.875-5.-q.y;
  float open=1.-smoothstep(.08,.32,sh);
  float lam=clamp(dot(n,vec3(-.50,.58,-.645)),0.,1.)*open;
  if(!light)lam=clamp(dot(n,vec3(-.50,.58,-.645)),0.,1.);
  vec3 shade=vec3(.48,.54,.69)*(.85+.17*n.y)+vec3(1.27,.83,.47)*lam;
  c*=shade*(metal?mix(vec3(.52),tex*3.23,.71):mix(vec3(.38),tex*1.97,.83));
  if(detail){
   if(metal){
    vec2 cut=abs(fract(coord*vec2(1.48,2.35))-.5);
    float edge=smoothstep(.468,.494,max(cut.x,cut.y));
    float trim=1.-smoothstep(.0,.018,abs(max(cut.x,cut.y)-.452));
    c+=max(0.,1.-distance(q,CAMERA_POSITION_WORLD)*.024)*(vec3(.055,.079,.09)*trim-c*.5*edge);
   }
   vec2 hot=vec2(length(q-vec3(0.,2.,-20.)),length(q-vec3(0.,2.,20.)));
   c+=vec3(.34,.18,.06)*max(0.,1.-hot.x*.20)+vec3(.035,.19,.28)*max(0.,1.-hot.y*.19);
   float spec=max(dot(reflect(normalize(q-CAMERA_POSITION_WORLD),n),normalize(vec3(-.87,1.,-1.12))),0.);
   c+=pow(spec,14.)*vec3(.52,.32,.19)*open*tex.r;
   if(q.y<-.5&&q.z>31.&&abs(q.x)<65.)c+=vec3(.08,.15,.18)*smoothstep(.42,.68,tex.g);
  }
 }
 vec3 oc=texture(contact,q.xz/200.+.5).rgb;
 float yard=1.-smoothstep(.05,1.11,abs(q.y));
 float wash=smoothstep(.17,.78,texture(rock,coord*.31).r);
 c*=1.-yard*(.74-.71*oc.r);
 c*=1.-.32*yard*wash;
 c=mix(c,vec3(dot(c,vec3(.28,.54,.18))),.17);
 ALBEDO=c*vec3(.84,.89,.938);
}
