shader_type canvas_item;
uniform float shift=0.0;
uniform float tint=0.;
void fragment(){
 vec2 p=(UV-.5)*(.973+.006*sin(TIME*.21))+.5;
 p.x+=shift*.01;
 vec3 c=texture(TEXTURE,p).rgb;
 c=mix(c,c*vec3(.76,1.06,1.09),tint);
 float v=length((UV-.5)*vec2(.75,1.25));
 float night=.94-.93*smoothstep(.07+tint*.33,.68+tint*.15,UV.x);
 float low=smoothstep(.47,.88,UV.y)*.96;
 float upper=1.-smoothstep(-.06,.24,UV.y);
 float shadow=max(max(night,low),upper*.91);
 vec3 deep=mix(vec3(.018,.051,.069),vec3(.026,.078,.09),1.-UV.x);
 c*=1.04-.34*smoothstep(.45,.87,v);
 c=mix(c,deep,shadow);
 COLOR=vec4(c,1.);
}
