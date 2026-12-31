shader_type sky;
uniform sampler2D ridge:source_color,repeat_disable,filter_linear_mipmap;
uniform int region;
uniform sampler2D vapor:repeat_enable,filter_linear_mipmap;
uniform sampler2D montes:source_color,repeat_enable,filter_linear_mipmap;
void sky(){
 vec3 d=EYEDIR;
 float x=abs(fract(atan(d.x,-d.z)/6.283185+.269)*2.-1.);
 float y=.758-asin(clamp(d.y,-1.,1.))*.93;
 vec3 cloud=texture(ridge,vec2(.012+x*.976,clamp(y,.01,.98))).rgb;
 vec3 day=mix(vec3(.055,.22,.38),vec3(.89,.8,.66),exp(-max(.0,d.y)*3.8));
 float r=length(d-normalize(vec3(-.38,.285,-1.)));
 vec3 c=mix(day,cloud,region==3?.22:.18);
 if(region==5)c=mix(c,vec3(.77,.815,.78),.18);
 c+=vec3(.51,.37,.18)*exp(-2.8*r)+vec3(.65,.58,.43)*(1.-smoothstep(.03,.037,r));
 if(region==4||region==2){
  c=mix(vec3(.044,.056,.142),vec3(.007,.011,.035),smoothstep(.01,.73,d.y))+.062*cloud;
  c+=vec3(.68,.89,1.)*(1.-smoothstep(.065,.066,r))+.075*exp(-7.*r);
 }
 vec2 q=d.xz/(.18+max(.0,d.y))*vec2(.32,.48);
 float a=smoothstep(.44,.7,.7*texture(vapor,q).r+.3*texture(vapor,q*2.93+.27).r)*smoothstep(.04,.29,d.y);
 bool dark=region==4||region==2;
 if(dark)c+=step(.9986,fract(sin(dot(floor(d*401.),vec3(18.5,91.7,4.33)))*32715.))*smoothstep(.14,.4,d.y)*.62;
 if(!dark)c=mix(c,vec3(.51,.647,.701),region==3?.33:.18);
 COLOR=mix(c,dark?vec3(.076,.106,.171):(region==5?vec3(.93,.88,.75):vec3(.86,.9,.92)),a*.73);
 if((region==5 || region==3 || region==1)&&d.y<.64){
 vec4 range_color=texture(montes,vec2(atan(d.x,-d.z)/6.283185+.5,clamp(1.-(d.y+.05)*1.51,.003,.998)));
 COLOR=mix(COLOR,range_color.rgb,range_color.a*.92);
 }
}
