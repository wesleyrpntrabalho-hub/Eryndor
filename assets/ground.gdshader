shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D detail_noise : repeat_enable, filter_linear_mipmap;
uniform int biome = 0;
uniform bool room_layout = false;
varying vec3 surface_pos;

void vertex() {
	surface_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float edge(float v, float w) {
	return 1.0 - smoothstep(w, w + 0.015, abs(fract(v + 0.5) - 0.5));
}

void fragment() {
	vec2 p = surface_pos.xz;
	float fine = texture(detail_noise, p * 0.92).r;
	float med = texture(detail_noise, p * 0.19).r;
	float broad = texture(detail_noise, p * 0.047).r;
	float cx = sin(-p.y * .053) * 4.0 + sin(p.y * .12) * 1.55;
	float distance_to_trail = abs(p.x - cx);
	vec3 color;
	float wet = 0.0;
	if (biome == 0) {
		float track = room_layout ? smoothstep(.27,.66,broad + med*.10) : 1.0 - smoothstep(3.65, 6.2, distance_to_trail + (med - .5) * 2.7);
		vec3 moss = mix(vec3(.075,.17,.125), vec3(.24,.33,.20), med);
		vec3 earth = mix(vec3(.16,.18,.15), vec3(.39,.35,.25), med);
		color = mix(moss, earth, track);
		float puddle = smoothstep(.60,.75,broad + med*.13) * track;
		wet = puddle * .86 + .18;
		color = mix(color, vec3(.105,.19,.21), puddle*.65);
		float groove_distance = (distance_to_trail - 1.8 + (med-.5)*.4)*4.0;
		float grooves = exp(-groove_distance*groove_distance);
		if (!room_layout) { color *= 1.0 - grooves*.21*track; }
	} else if (biome == 1) {
		vec3 slate = mix(vec3(.16,.13,.16), vec3(.43,.32,.29), med);
		float organic = smoothstep(.48,.69,broad + (med-.5)*.22);
		color = mix(slate,vec3(.25,.10,.105) * (.75 + med*.55),organic*.72);
		float veins = 1.0-smoothstep(.018,.047,abs(med-.52));
		color += vec3(.11,.034,.025)*veins*organic;
		wet = organic*.64;
	} else {
		cx = sin(p.y*.042)*4.2;
		float x = room_layout ? p.x : p.x - cx;
		vec2 grid = vec2(x/1.7, p.y/2.0);
		float seams = max(edge(grid.x,.012),edge(grid.y,.012));
		float bevels = max(edge(grid.x,.048),edge(grid.y,.042));
		float plate = texture(detail_noise, floor(grid)*.09 + vec2(.23)).r;
		color = mix(vec3(.18,.24,.28),vec3(.35,.41,.43),plate);
		color += vec3(.025)*sin(p.x*155.0)*fine;
		color = mix(color, color*.46, bevels*.65);
		color *= 1.0-seams*.63;
		float rail = 1.0-smoothstep(.16,.21,abs(abs(x)-5.25));
		float hazard = step(.5,fract(p.y*.9+x*.8));
		if (!room_layout) { color = mix(color,mix(vec3(.095,.12,.13),vec3(.57,.40,.15),hazard),rail); }
		float grate = (1.0-smoothstep(.38,.50,abs(x))) * step(.71,fract(p.y*5.0));
		color *= 1.0-grate*.56;
		float border = smoothstep(5.83,6.6,abs(x));
		if (!room_layout) { color = mix(color,vec3(.10,.13,.15),border); }
		float slime = smoothstep(.68,.85,broad+med*.08)*smoothstep(1.4,5.9,abs(x));
		color = mix(color,vec3(.17,.22,.165),slime*.7);
		wet = .33 + slime*.34;
	}
	ALBEDO = color * (.74+fine*.48);
	ROUGHNESS = clamp(.98-wet*.80,.16,.98);
	METALLIC = biome==2 ? .45 : .04;
	SPECULAR = .42;
}
