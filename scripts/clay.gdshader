shader_type spatial;
render_mode unshaded;
uniform float half_straight;
uniform float radius;
uniform vec2 car;
uniform vec2 forward_axis;

float hash(vec2 p) {
	vec3 q = fract(p.xyx * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(vec2(0.), vec2(1.), fract(p));
	return mix(mix(hash(i), hash(i+vec2(1,0)), f.x),
		mix(hash(i+vec2(0,1)), hash(i+vec2(1,1)), f.x), f.y);
}

void fragment() {
	vec2 p = UV * 300.0 - 150.0;
	float lane = length(vec2(max(abs(p.x)-half_straight,0.),p.y))-radius;
	float pool = noise(p * 0.08);
	float grain = noise(p * 23.);
	float groove = lane + noise(p * 0.15)*0.18;
	float rut = noise(vec2(groove * 12., pool*3.));
	float streak = noise(vec2(groove * 44., noise(p * 0.6)*2.));
	vec3 clay = mix(vec3(.31,.113,.058), vec3(.69,.32,.15), rut*.48 + streak*.24 + grain*.28);
	clay += .09 * noise(vec2(lane * 1.6, pool));
	clay *= .76 + .33 * pool;
	clay += vec3(.18,.093,.03)*smoothstep(6.9,8.7,abs(lane)+grain);
	// Checker stripe across the front straight, centered on the timing plane.
	if (p.y > 0. && abs(p.x) < .6 && abs(lane) < 9.) {
		float square = mod(floor(p.x / .3) + floor(p.y / .3), 2.);
		clay = mix(clay, mix(vec3(.04,.06,.09), vec3(1.,.94,.81), square), .88);
	}
	vec3 grass = vec3(.21,.25,.12) * (.56 + grain*.6 + pool*.44);
	vec2 delta = p - car;
	vec2 local = vec2(dot(delta,forward_axis),dot(delta,vec2(-forward_axis.y,forward_axis.x)));
	float shadow = length(max(abs(local)-vec2(1.85,.84),vec2(0.)));
	float arc = min(abs(p.x),half_straight) + radius * atan(max(0.,abs(p.x)-half_straight),abs(p.y)+.001);
	float light = .82 + .18*cos(arc*.24986);
	ALBEDO = mix(clay,grass,smoothstep(8.95,9.15,abs(lane)+grain*.16))
		* light * mix(.22,1.,smoothstep(.02,.83,shadow));
}
