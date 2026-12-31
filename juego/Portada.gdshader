shader_type canvas_item;
void fragment(){
 vec2 p=.5+(UV-.5)*(.982+.007*sin(TIME*.15));
 vec3 base=texture(TEXTURE,p).rgb;
 float flame=exp(-abs(p.x-.742)*76.)*(.5+.5*sin(3.*TIME+16.*p.y));
 base+=vec3(.102,.047,.012)*flame*smoothstep(.19,.46,p.y)*(1.-smoothstep(.59,.89,p.y));
 float v=length((UV-.5)*vec2(.93,1.21));
 base*=1.-smoothstep(.45,.91,v)*.49;
 float cover=1.-smoothstep(.045,.499,UV.x);
 COLOR=vec4(mix(base,vec3(.014,.042,.051),cover*.9),1.);
}
