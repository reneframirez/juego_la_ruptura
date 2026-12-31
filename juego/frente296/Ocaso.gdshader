shader_type spatial;
render_mode unshaded,cull_back;
uniform sampler2D cal:repeat_enable,filter_linear_mipmap;
uniform sampler2D metal:repeat_enable,filter_linear_mipmap;
uniform sampler2D sombra:repeat_disable,filter_linear;
uniform bool detail=true;
uniform bool extra=false;
uniform vec4 apagones299=vec4(0.0);
varying vec3 p;
varying vec2 uv;
varying vec3 base;
varying vec3 amb;
varying float sun;
varying float kind;
void vertex(){
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 n=MODEL_NORMAL_MATRIX*NORMAL;
 vec3 a=abs(n);
 uv=(a.y>.72?p.xz:(a.x>a.z?p.zy:p.xy))*vec2(.22,-.22);
 base=sqrt(max(COLOR.rgb,vec3(.006)));
 kind=extra?COLOR.a:(COLOR.a>.8?1.:(base.b>base.r+.01?.72:.49));
 amb=vec3(.55,.61,.73)*(.86+.18*n.y);
 sun=max(dot(n,vec3(-.50,.58,-.645)),0.);
}
void fragment(){
 vec3 t=base;
 if(kind>.954 || (kind>.61 && kind<.66))t=base*1.31;
 else{
  bool plate=kind>.68 && kind<.8;
  vec3 tex=texture(cal,uv).rgb;
  if(plate){
   vec3 steel=texture(metal,uv).rgb;
   vec2 q=abs(fract(uv*vec2(1.65,2.36))-.5);
   float rivet=dot(q-.407,q-.407);
   float edge=max(q.x,q.y);
   t*=.34+1.34*steel.r;
   t*=1.-.52*smoothstep(.465,.496,edge);
   t+=.11*(1.-smoothstep(.0,.014,abs(edge-.445)))+.15*(1.-smoothstep(.0002,.001,rivet));
   t=mix(t,vec3(.48,.186,.071),steel.b*.51);
  }else if(kind>.268 && kind<.36)t*=.28+1.4*texture(metal,uv).g;
  else t*=.29+1.34*tex.r;
  vec2 su=(p.xz+p.y*vec2(.87,1.12))/vec2(224.,112.)+.5;
  float light=extra?1.:(1.-smoothstep(.09,.33,texture(sombra,su).r*31.875-5.-p.y));
  t*=amb+vec3(1.24,.78,.42)*sun*light;
  t*=.62+.38*smoothstep(.01,1.16,p.y);
  if(detail)t+=vec3(.13,.098,.071)*pow(1.-abs(dot(NORMAL,VIEW)),2.);
 }
 if(apagones299.z+apagones299.w>0.0){
  vec2 dz=p.zz-apagones299.xy;
  vec2 d2=dz*dz+vec2(p.x*p.x);
  vec2 a=(vec2(1.0)-smoothstep(vec2(164.0),vec2(430.0),d2))*apagones299.zw;
  float k=max(a.x,a.y);
  t=mix(t,t*vec3(.18,.28,.49)+vec3(.006,.016,.026),k);
 }
 ALBEDO=t;
}
