shader_type canvas_item;
render_mode unshaded;

// Geological samples: one walkable sheet, one roof sheet and the
// exposed front wall. All registered to 32 px world units.
uniform sampler2D pigment : filter_nearest, repeat_disable;
uniform sampler2D stone : filter_nearest, repeat_disable;
uniform sampler2D plan : filter_linear, repeat_disable;
uniform vec2 shift;
uniform vec3 darkness;
uniform int theme;
uniform float seconds;
uniform float motion = 1.;
varying vec2 pixel;
const vec2 extent=vec2(448.,648.);

void vertex(){pixel=VERTEX;}

vec3 tint(vec2 coord,float bank){
	float index=round(255.*texture(stone,coord/extent).r);
	return texture(pigment,vec2((index+.5)/256.,(bank+.5)/3.)).rgb;
}
vec3 sample_bed(vec2 p, bool upper) {
	vec2 u=mod(floor(p),vec2(448.,288.)) +vec2(.5,upper?288.5:.5);
	return tint(u,upper?1.:0.);
}
vec3 sample_face(float x, float z){
	float y=576.5+clamp(round(z*71.),0.,71.);
	return tint(vec2(mod(floor(x),448.)+.5,y),2.);
}
vec3 brighten(vec3 raw,float amber,float mineral){
	vec3 gold=vec3(.41,.218,.057);
	vec3 cool=theme==5 ? vec3(.25,.11,.32) : vec3(.066,.26,.28);
	float light=max(amber,mineral);
	return raw*(1.+.32*light)+amber*gold+mineral*cool;
}

void fragment(){
	vec2 p=floor(pixel);
	vec2 raw=p+shift;
	float angle= (theme==1 || theme==4)?1.2:2.85;
	vec2 nick=sin(raw.yx*.087+sin(raw*.121)*1.26)+.40*sin(raw.yx*.283+raw*.093);
	vec2 worn=p+round(nick*angle);
	vec2 cell=floor(worn/32.);
	vec2 q=worn-cell*32.;
	vec2 dims=vec2(textureSize(plan,0));
	vec2 address=(cell+vec2(4.5))/dims;
	int key=int(round(texture(plan,address).r*255.));
	vec4 halo=texture(plan,((p+.5)/32.+4.)/dims);
	vec2 xy=p+shift;
	float tint_wave= .5*sin(xy.x*.014+xy.y*.009) + .3*cos(xy.y*.019 - xy.x*.007);
	// The mineral layer lies under both the wall face and any chipped
	// corners of the working floor. Recesses catch little lantern light.
	vec3 rock=sample_bed(p+shift+vec2(round(p.y*.14),0.),true);
	float contour=dot(rock,vec3(.325,.47,.205));
	float reach=1.-smoothstep(.03,.73,halo.g);
	vec3 roof=rock*vec3(.39,.42,.46)*(.29+reach*.81)+darkness*(.70-.18*reach);
	float amber=halo.b;
	float cold=halo.a;
	float shimmer= .55*sin(seconds*2.6+xy.x*.020) + .28*sin(seconds*5.31+xy.y*.024);
	amber*=1.+.07*motion*shimmer;
	cold*=1.+.064*motion*sin(seconds*1.63+xy.y*.025);
	vec3 body=roof;
	float exposure=.17;
	if((key&1)!=0){
		vec2 at=xy+round(vec2(tint_wave,cos(xy.x*.011+xy.y*.008))*1.1);
		vec3 first=sample_bed(at,false);
		vec3 other=sample_bed(at*.86+vec2(175.,104.),false);
		vec3 grain=mix(first,other,smoothstep(-.20,.15,tint_wave));
		float v=.82+.095*tint_wave;
		float near_n=(key&2)!=0?48.:q.y;
		float near_s=(key&4)!=0?48.:31.-q.y;
		float near_e=(key&8)!=0?48.:31.-q.x;
		float near_w=(key&16)!=0?48.:q.x;
		float edge=min(min(near_n,near_s),min(near_e,near_w));
		float cast=mix(.37,1.,smoothstep(0.,19.+contour*6.,near_n));
		cast*=mix(.53,1.,smoothstep(.5,16.,near_w));
		cast*=mix(.79,1.,smoothstep(0.,5.,near_e));
		cast*=mix(.72,1.,smoothstep(0.,7.,near_s));
		body=grain*v*cast;
		float corner=min(near_n,near_s)+min(near_e,near_w);
		float chisel=max(0.,(contour-.41)*5.)+(1.-smoothstep(1.,5.,corner))*2.6;
		if (edge<chisel)body=rock*.34+darkness*.41;
		exposure=.82;
	} else {
		// A north-facing cut can span two blocked cells above a room.
		// Where upper workings are just one tile distant, reduce height
		// so it cannot cover walkable ground on the far side.
		float distance=999.;
		float h=57.;
		if((key&4)!=0){
			distance=32.-q.y;
			if((key&2)!=0)h=25.;
		} else if((key&32)!=0){
			distance=64.-q.y;
		}
		// Slightly spalled returns beyond either end of a rock cut.
		float erode=1.5+min(.86,contour)*3.;
		if (distance>128. && (((key&64)!=0 && q.x<erode) || ((key&128)!=0 && q.x>31.-erode))){
			distance=32.-q.y;
			h=34.;
		}
		float lip=h+sin(xy.x*.085)*2.8+(contour-.4)*9.;
		float sidestroke=999.;
		if((key&4)!=0){
			if((key&64)==0 || (key&16)!=0)sidestroke=q.x;
			if((key&128)==0 || (key&8)!=0)sidestroke=min(sidestroke,31.-q.x);
		} else if((key&32)!=0) {
			int west=int(round(texture(plan,address-vec2(1./dims.x,0.)).r*255.));
			int east=int(round(texture(plan,address+vec2(1./dims.x,0.)).r*255.));
			if ((west&32)==0 || (west&1)!=0)sidestroke=q.x;
			if ((east&32)==0 || (east&1)!=0)sidestroke=min(sidestroke,31.-q.x);
		}
		lip-=max(0.,9.-sidestroke);
		if(distance<=lip){
			float u=clamp(distance/h,0.,1.);
			vec3 face=sample_face(xy.x+floor((p.y+distance)*.71),1.-u);
			float fill=.76+.10*tint_wave;
			fill*=.73+.27*smoothstep(0.,.24,u);
			body=face*fill+darkness*.24;
			body=mix(rock*.55,body,smoothstep(.0,8.,sidestroke));
			exposure=.75;
			if(distance>lip-3.)body=mix(roof,body,.46)+vec3(.025);
		} else {
			float rim=999.;
			if((key&2)!=0)rim=q.y;
			if((key&8)!=0)rim=min(rim,31.-q.x);
			if((key&16)!=0)rim=min(rim,q.x);
			float bright=1.-smoothstep(.0,18.+contour*18.,rim);
			body=mix(body,rock*.97,bright);
			exposure+=bright*.53;
		}
	}
	COLOR=vec4(brighten(body,amber*exposure,cold*exposure),1.);
}
