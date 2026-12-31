shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D turbulencia:filter_linear_mipmap,repeat_enable;
void fragment(){
 float a=texture(turbulencia,UV*vec2(3.,1.)+vec2(TIME*.18,TIME*.24)).r;
 float b=texture(turbulencia,UV*vec2(5.,4.)-vec2(TIME*.33,TIME*.16)).r;
 float v=abs(dot(NORMAL,VIEW));
 float light=pow(1.-v,2.)+smoothstep(.44,.72,.54*a+.46*b)+.22*pow(v,6.);
 ALBEDO=mix(vec3(.021,.155,.279),vec3(.08,.82,1.),light)+vec3(.91)*pow(max(light,.0),3.);
}
