shader_type spatial;
render_mode unshaded,cull_disabled;
// INSTANCE_CUSTOM: fase, radio, altura, sentido
void vertex(){
	float s=INSTANCE_CUSTOM.w>.5?1.:-1.;
	float a=INSTANCE_CUSTOM.x*6.283+s*TIME*(.12+.10*INSTANCE_CUSTOM.x);
	float ale=sin(TIME*(5.+3.*INSTANCE_CUSTOM.x)+INSTANCE_CUSTOM.x*40.)*smoothstep(-.2,.5,sin(TIME*.5+INSTANCE_CUSTOM.x*17.));
	vec3 v=VERTEX;
	v.y+=abs(v.x)*(.16+.62*ale);
	v.y-=max(0.,abs(v.x)-.38)*(.3+.5*ale);
	v.xy=mat2(vec2(.94,-.34*s),vec2(.34*s,.94))*v.xy;
	float c=cos(a);float q=sin(a);float r=9.+26.*INSTANCE_CUSTOM.y;
	vec3 t=vec3(-q*s,0.,c*s);vec3 l=vec3(t.z,0.,-t.x);
	VERTEX=vec3(c*r*1.5,INSTANCE_CUSTOM.z*13.+1.4*sin(TIME*.33+INSTANCE_CUSTOM.x*20.),q*r)+l*v.x+t*v.z+vec3(0.,v.y,0.);
}
void fragment(){ALBEDO=COLOR.rgb;}
