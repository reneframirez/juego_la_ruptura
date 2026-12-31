shader_type canvas_item;
void fragment(){
 vec3 paint=texture(TEXTURE,UV).rgb;
 float shadow=max(1.-smoothstep(.0,.245,UV.y),smoothstep(.395,.765,UV.y));
 shadow+=.12*pow(abs(UV.x*2.-1.),3.);
 COLOR=vec4(mix(paint,vec3(.012,.031,.047),min(shadow*.93,.967)),1.);
}
