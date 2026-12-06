shader_type canvas_item;
render_mode unshaded;
uniform float night = 0.;
uniform vec3 horizon = vec3(.9,.93,.94);
uniform vec2 weather = vec2(0.);
uniform float second = 0.;
uniform bool reduced = false;

varying vec2 world_pos;
void vertex() {world_pos=VERTEX;}

float noise(vec2 x) {
	vec3 p = fract(vec3(x.xyx)*.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	float pane = texture(TEXTURE,UV).a;
	if (pane < .008) discard;
	vec2 p = floor(world_pos);
	float time = second;
	vec3 blue = vec3(.18,.32,.64);
	float a = mix(.64, .92, night);
	float clear = 1.-max(weather.x,weather.y);
	vec3 tint = mix(horizon, blue, night*.94);
	float star = noise(p);
	if (star > .993 && clear > .05) {
		tint = mix(tint, vec3(.85,.83,1.), clear*night);
	}
	// On wet glass, narrow runs appear and fade inside the leading.
	if (!reduced && weather.x>.02) {
		float lane = floor(p.x/6.);
		float jitter = noise(vec2(lane,4.));
		float col = abs(mod(p.x,6.)-floor(5.*jitter));
		float tail = mod(p.y-time*(9.+19.*jitter)+jitter*51.,37.);
		float droplet = step(col,.4) * (1.-smoothstep(0.,6.,tail));
		tint += vec3(.29,.35,.37)*droplet*weather.x;
	}
	if (!reduced && weather.y>.02) {
		vec2 pos = floor(p - vec2(3.*sin(time*.76)+time*4.,time*15.));
		float fleck = step(.982, noise(pos));
		tint = mix(tint,vec3(.97,1.,1.),fleck*weather.y);
	}
	COLOR = vec4(tint,pane*a);
}

