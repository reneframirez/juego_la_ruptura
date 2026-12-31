shader_type spatial;
render_mode unshaded, cull_back;
uniform float pulse=0.;
uniform vec3 cold:source_color=vec3(.06,.82,1.);
uniform vec3 warm:source_color=vec3(1.,.46,.12);
varying vec3 local;
void vertex(){local=normalize(VERTEX);}
void fragment(){
 vec3 v=normalize(local);
 float t=TIME*.73;
 float n=sin(6.*v.y+t+sin(v.x*4.+t))+cos(v.z*7.-t*2.+sin(4.*v.y-t));
 float veins=abs(sin(v.y*13.+n*2.4+sin(12.*v.x+t)+t));
 float rim=pow(1.-max(0.,dot(NORMAL,VIEW)),2.);
 vec3 plasma=mix(cold,warm,pulse*smoothstep(-.15,.15,v.x+.07*n));
 float arc=.06/(.058+veins);
 ALBEDO=plasma*(.105+.08*n+arc*1.55+1.75*rim)+vec3(pow(arc,3.)*.8+rim*.66);
}
