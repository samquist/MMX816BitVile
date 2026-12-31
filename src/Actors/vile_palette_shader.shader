shader_type canvas_item;

uniform float Flash = 0.0;
uniform float Charge = 0.0;
uniform vec4 Color : hint_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float Alert = 0.0;
uniform float Alpha = 1.0;
uniform float tolerance = 0.01;

uniform vec4 MainColor1 : hint_color;
uniform vec4 MainColor2 : hint_color;
uniform vec4 MainColor3 : hint_color;
uniform vec4 MainColor4 : hint_color;
uniform vec4 MainColor5 : hint_color;
uniform vec4 MainColor6 : hint_color;

uniform vec4 R_MainColor1 : hint_color;
uniform vec4 R_MainColor2 : hint_color;
uniform vec4 R_MainColor3 : hint_color;
uniform vec4 R_MainColor4 : hint_color;
uniform vec4 R_MainColor5 : hint_color;
uniform vec4 R_MainColor6 : hint_color;

uniform vec4 CrystalColor1 : hint_color;
uniform vec4 CrystalColor2 : hint_color;
uniform vec4 CrystalColor3 : hint_color;
uniform vec4 R_CrystalColor1 : hint_color;
uniform vec4 R_CrystalColor2 : hint_color;
uniform vec4 R_CrystalColor3 : hint_color;

uniform bool use_palette_swap = false;
uniform sampler2D base_palette;
uniform sampler2D swap_palette;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 col = tex.rgb;

	if (use_palette_swap) {
		ivec2 psize = textureSize(base_palette, 0);
		bool swapped = false;
		for (int y = 0; y < 2; y++) {
			for (int x = 0; x < 9; x++) {
				if (!swapped && x < psize.x && y < psize.y) {
					vec2 puv = (vec2(float(x), float(y)) + vec2(0.5)) / vec2(psize);
					vec4 bcol = texture(base_palette, puv);
					if (bcol.a > 0.5 && distance(col, bcol.rgb) < 0.02) {
						col = texture(swap_palette, puv).rgb;
						swapped = true;
					}
				}
			}
		}
	}

	if (Alert > 0.5 && mod(TIME * 120.0, 2.0) >= 1.0) {
		col = mix(col, vec3(1.0, 0.2, 0.2), 0.5);
	}
	if (Charge > 0.3 && sin(TIME * 120.0) > 0.0) {
		col = mix(col, Color.rgb, 0.5);
	}
	if (Flash > 0.5) {
		col = vec3(1.0, 1.0, 1.0);
	}

	COLOR = vec4(col, tex.a * Alpha);
}
