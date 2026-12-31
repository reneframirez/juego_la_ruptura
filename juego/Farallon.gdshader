shader_type sky;
uniform sampler2D range_map:source_color,filter_linear_mipmap,repeat_disable;
uniform vec3 grade=vec3(1.);
void sky(){
 float x=abs(fract(atan(EYEDIR.x,-EYEDIR.z)/6.2831853+.235)*2.-1.);
 float y=.899-asin(clamp(EYEDIR.y,-1.,1.))*.845;
 vec3 color=texture(range_map,vec2(.014+x*.972,clamp(y,.01,.99))).rgb;
 COLOR=grade*mix(vec3(.066,.11,.199),color,smoothstep(-.02,.14,y));
}
