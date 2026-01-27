shader_type canvas_item;

uniform vec4 base_color : source_color = vec4(0.96, 0.94, 0.92, 1.0);
uniform float grain_amount : hint_range(0.0, 0.1) = 0.05;
uniform float variation_amount : hint_range(0.0, 0.1) = 0.02;

float random(vec2 uv) {
    return fract(sin(dot(uv.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

void fragment() {
    vec2 uv = UV;
    
    // Add subtle large-scale variation (splotches)
    float variation = random(floor(uv * 5.0)) * variation_amount;
    
    // Add fine-grained noise
    float grain = (random(uv) - 0.5) * grain_amount;
    
    vec4 color = base_color;
    color.rgb += variation;
    color.rgb += grain;
    
    COLOR = color;
}
