shader_type sky;
uniform sampler2D ridge:source_color,filter_linear_mipmap,repeat_disable;
void sky(){
 vec3 d=EYEDIR;
 float x=abs(fract(atan(d.x,-d.z)/6.283185+.269)*2.-1.);
 float y=.758-asin(clamp(d.y,-1.,1.))*.93;
 vec3 cloud=texture(ridge,vec2(.012+x*.976,clamp(y,.01,.99))).rgb;
 float r=length(d-normalize(vec3(-.38,.238,-1.)));
 vec3 c=mix(vec3(.08,.125,.246),cloud*vec3(.95,.79,.81),smoothstep(.015,.15,y));
 c=mix(c,vec3(.18,.22,.35),smoothstep(.84,1.13,y));
 c+=vec3(.49,.28,.095)*exp(-2.76*r)+vec3(.5,.48,.33)*(1.-smoothstep(.038,.042,r));
 COLOR=c;
}
