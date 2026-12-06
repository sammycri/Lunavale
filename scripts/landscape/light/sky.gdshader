shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D footprint : filter_linear, repeat_disable;
uniform vec2 dimensions;
uniform bool room = false;
uniform sampler2D wardrobe : filter_nearest, repeat_disable;
uniform vec4 wardrobe_cell = vec4(0.0);
uniform vec4 body = vec4(0.0);
uniform vec2 mineral = vec2(-9999.0);
uniform vec2 feet = vec2(0.0);
uniform vec3 exposure = vec3(1.0);
uniform vec3 scatter = vec3(0.0);
uniform float desaturate = 0.0;
uniform float night = 0.0;
uniform float rays = 0.0;
varying vec2 field_uv;

void vertex() {
	field_uv = VERTEX / dimensions;
}

void fragment() {
	vec3 original = texture(screen, SCREEN_UV).rgb;
	vec4 map = texture(footprint,field_uv);
	float y = dot(original,vec3(.23,.65,.12));
	vec3 pigment = mix(original,vec3(y),desaturate);
	vec3 day = pigment * exposure + scatter * (.43 + .72*y);
	if (room) {
		vec3 gold = original * vec3(1.31,1.15,.90) + vec3(.31,.24,.115);
		day = mix(day, gold, min(1.,rays*map.a*(1.-map.r*.64)));
	} else {
		day += map.a * rays * vec3(.253,.192,.082) * (1.-map.r*.37);
	}
	// Night light comes back from the surface itself. The pattern of the
	// paving or the grain of the timber survives across the entire pool.
	vec3 lit = original * vec3(1.20, 1.03, .78) + vec3(.104,.051,.014) * (.44+.56*y);
	if (room) {
		lit = original * vec3(1.19,.99,.79) + vec3(.120,.070,.024) * (.40+.60*y);
	}
	if (mineral.x > -1.0) {
		vec2 rel = abs(field_uv * dimensions - mineral);
		float amethyst = 1.0-smoothstep(74.,103.,max(rel.x,rel.y));
		vec3 crystal = original * vec3(1.08,.89,1.21) + vec3(.13,.065,.188) * (.49 + y*.58);
		lit = mix(lit,crystal,amethyst);
	}
	float irradiance = max(0.0, map.b*night);
	// The head is 47 px higher on screen than the feet. Evaluate light
	// at the same place on the ground across the visible body, so stepping
	// near a lamp reaches the face. Compare with the actual costume pixel
	// to leave any foreground leaf, roof, or other resident untouched.
	vec2 p = field_uv * dimensions - body.xy;
	if (night > 0.01 && all(greaterThanEqual(p, vec2(0.0))) && all(lessThan(p, body.zw))) {
		vec4 cloth = texture(wardrobe, wardrobe_cell.xy + p/body.zw*wardrobe_cell.zw);
		vec3 diff = abs(cloth.rgb-original);
		float visible = cloth.a * (1.-smoothstep(.08,.42,max(diff.r,max(diff.g,diff.b))));
		float arrival = texture(footprint, feet/dimensions).b;
		irradiance = mix(irradiance, max(irradiance, night*arrival), visible);
		// Gentle reflected sky preserves the face in the transition out of
		// a pool. The silhouette gates the effect, avoiding a moving halo.
		day = mix(day,original * vec3(.87,.90,.95),.32*visible*night);
	}
	COLOR = vec4(mix(day,lit,min(irradiance,.97)),1.0);
}
