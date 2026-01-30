shader_type canvas_item;

uniform float amount : hint_range(0.0, 10.0) = 2.0;
uniform float speed : hint_range(0.0, 20.0) = 10.0;

float rand(vec2 co) {
    return fract(sin(dot(co.xy ,vec2(12.9898,78.233))) * 43758.5453);
}

void vertex() {
    float time_step = floor(TIME * speed);
    vec2 offset = vec2(
        rand(vec2(time_step, VERTEX.y)),
        rand(vec2(time_step, VERTEX.x))
    );
    
    // Remap from [0, 1] to [-0.5, 0.5] then scale by amount
    VERTEX += (offset - 0.5) * amount;
}
