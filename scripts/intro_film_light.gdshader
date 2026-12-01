shader_type canvas_item;
render_mode unshaded;

uniform int shot_id = 0;
uniform float film_time = 0.0;
uniform float motion = 1.0;
varying vec4 ink;

void vertex() {
	ink = COLOR;
}

float wet(vec3 rgb) {
	return smoothstep(0.025,0.12,rgb.b-rgb.r) * smoothstep(0.10,0.28,rgb.b);
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 source = texture(TEXTURE,uv);
	vec3 lit = source.rgb;
	float t = film_time;
	if (all(lessThan(abs(vec2(1.0) / px - vec2(768.0,432.0)), vec2(0.5))) && motion > 0.5) {
		if (shot_id == 0 || shot_id == 1) {
			// Only the cool phosphor on the angled CRT face receives the moving raster.
			float mask = step(0.65,uv.x)*step(uv.x,0.715)*step(0.28,uv.y)*step(uv.y,0.55);
			mask *= smoothstep(0.015,0.07,source.g-source.r);
			float raster = exp(-abs(fract(uv.y*2.0-t*0.34)-0.5)*22.0);
			lit += mask * (0.02+0.11*raster) * vec3(0.22,0.93,0.79);
		} else if (shot_id == 2 || shot_id == 3) {
			float screen = step(0.33,uv.x)*step(uv.x,0.89)*step(0.07,uv.y)*step(uv.y,0.61);
			float circuitry = smoothstep(0.32,0.66,source.g-source.r)*smoothstep(0.48,0.70,source.g);
			float wave = pow(max(0.0,sin(uv.x*21.0-uv.y*5.0-t*3.2)),7.0);
			lit += vec3(0.07,0.12,0.15)*wave*screen*circuitry;
		} else if (shot_id == 4) {
			// A second plane of rain beyond the workstations. The window frames remain dry.
			float glass = step(uv.x,0.73)*step(uv.y,0.318)*wet(source.rgb);
			vec2 cell = vec2(floor((uv.x+uv.y*0.045)*325.0),uv.y*8.5-t*1.29);
			float lane = fract(sin(cell.x*1.723)*1623.24);
			float drop = step(0.88,lane)*smoothstep(0.73,0.94,fract(cell.y+lane*43.0));
			lit += vec3(0.13,0.17,0.20)*drop*glass;
			float displays = step(0.27,uv.x)*step(uv.x,0.69)*step(0.32,uv.y)*step(uv.y,0.49);
			float nodes = smoothstep(0.31,0.56,source.g-source.r);
			lit += displays*nodes*vec3(0.02,0.08,0.07)*(0.5+0.5*sin(uv.x*33.0+t*1.5));
		} else if (shot_id == 6) {
			// One-pixel lateral refraction along the painted surface of the river.
			float water = smoothstep(0.72,0.87,uv.y)*wet(source.rgb);
			float ripple = sin(floor(uv.y/px.y)*0.33+t*1.8+uv.x*5.0);
			vec3 displaced = texture(TEXTURE,uv+vec2(px.x*round(ripple*1.15),0.0)).rgb;
			lit = mix(lit,displaced,water*0.87);
			lit += water*vec3(0.055,0.045,0.043)*pow(max(0.0,ripple),12.0);
		} else if (shot_id == 7) {
			float canopy = step(uv.y,0.235)*step(uv.x,0.59)*smoothstep(-0.014,0.06,source.g-source.r);
			float breeze = sin(t*1.1+uv.x*19.0)*sin(t*0.45+uv.y*10.0);
			lit = mix(lit,texture(TEXTURE,uv+vec2(px.x*round(breeze*1.28),0.0)).rgb,canopy*0.8);
		}
	}
	COLOR = vec4(lit,source.a)*ink;
}
