shader_type spatial;
uniform sampler2D atlas : source_color,filter_linear_mipmap;
uniform vec2 tile=vec2(1.,1.);
vec3 sample_grid(vec2 cell,vec2 uv){
 float lod=clamp(log2(length(fwidth(uv))*440.),0.,4.);
 return textureLod(atlas,(cell+.03+fract(uv)*.94)/3.,lod).rgb;
}
varying vec2 coord;
void vertex(){
	coord=VERTEX.xz;
}
float h(vec2 p){
	vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p){
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);
}
void fragment(){
	vec2 p=coord;
	float cloud=noise2(p*.45)*.48+noise2(p*1.8)*.26+noise2(p*6.)*.16+noise2(p*25.)*.10;
	float dust=noise2(p*32.);
	vec2 dist=abs(fract((p+2.)/4.)-.5)*4.;
	float groove=smoothstep(.004,.028,min(dist.x,dist.y)+dust*.008);
	float trail=min(abs(abs(p.x)-1.05),abs(abs(p.y)-1.05));
	float track=smoothstep(.09,.20,trail);
	vec3 stone=mix(vec3(.23,.27,.29),vec3(.61,.55,.45),cloud);
	ALBEDO=sample_grid(tile,p*.25)*(.55+.27*cloud)*(.85+.25*dust)*(.58+.42*groove)*(.81+.19*track);
	ROUGHNESS=.89;
}
