shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D roca:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D patina:repeat_enable,filter_linear_mipmap;
uniform float night=0.;
uniform float ocaso=0.;
uniform bool hielo=false;
varying vec3 p;
varying vec3 normal;
varying vec3 tint;
void vertex(){
 p=VERTEX;normal=NORMAL;tint=sqrt(max(COLOR.rgb,vec3(.005)));
}
void fragment(){
 vec3 n=abs(normal);
 vec2 uv=n.y>.69?p.xz:(n.x>n.z?p.zy:p.xy);
 vec4 s=texture(patina,uv*vec2(.114,.073));
 vec3 tex=texture(roca,uv*.222+s.r*.08).rgb;
 float z=abs(p.z);
 float tunnel=(1.-smoothstep(19.6,23.26,z))*(1.-smoothstep(6.4,7.7,abs(p.x)))*(1.-smoothstep(7.8,9.6,p.y));
 float warm=mod(p.z+3.5,7.)-3.5;
 vec3 delta=vec3(abs(p.x)-3.74,p.y-2.23,warm);
 float bulb=2.7/(1.55+dot(delta,delta))+.51/(1.+.59*warm*warm+.36*(p.y-3.8)*(p.y-3.8));
 vec3 light=hielo?vec3(.25,.78,1.2):vec3(1.26,.68,.28);
 vec3 base=tint*(.41+1.35*tex)*(.58+.71*s.r+.24*s.b);
 if(COLOR.a>.55 && COLOR.a<.64){
  float strata=abs(fract(p.y*.76+p.z*.13+p.x*.18+s.r*.48+s.b*.22)-.5);
  base*=.87+.16*strata+.19*s.b-.22*smoothstep(.42,.49,strata);
  base*=.81+.33*s.g;
 }
 float moss=smoothstep(.45,.73,s.r+.22*n.y-.012*p.y)*(1.-tunnel);
 if(COLOR.a>.55 && COLOR.a<.64)base=mix(base,base*vec3(.6,.87,.54),moss);
 float diffuse=.38+.65*abs(dot(normal,vec3(-.49,.72,.49)));
 vec3 sun=mix(vec3(1.07,1.,.92),vec3(1.4,.75,.4),ocaso)*mix(vec3(1.),vec3(.14,.23,.38),night);
 base*=mix(sun*diffuse,vec3(.23,.25,.32)+bulb*light,tunnel);
 ALBEDO=COLOR.a>.95?tint*1.66:base;
}
