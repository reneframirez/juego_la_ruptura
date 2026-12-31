shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec4 tint:source_color;
void vertex(){
 float t=UV.x;
 VERTEX.z += .27*t*sin(6.*t-TIME*4.1)+.06*t*cos(14.*t+TIME*1.9);
 VERTEX.y += .1*t*sin(4.*t-TIME*3.);
}
void fragment(){
 if(UV.x>.78+.42*abs(UV.y-.5))discard;
 vec2 q=abs(UV-vec2(.426,.5));
 float d=q.x*1.55+q.y;
 float icon=1.-smoothstep(.037,.052,abs(d-.303));
 float border=step(.45,q.y);
 float stripe=step(.164,UV.x)*step(UV.x,.195);
 ALBEDO=mix(tint.rgb*(.55+.17*sin(UV.x*14.-TIME*3.+UV.y)),vec3(.98,.95,.77),max(max(icon,border),stripe));
}
