shader_type canvas_item;

uniform vec4 hole_rect1; // x, y, width, height
uniform vec4 hole_rect2; // x, y, width, height
uniform vec4 color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

bool is_inside(vec2 uv, vec4 rect) {
    return uv.x >= rect.x && uv.x <= (rect.x + rect.z) &&
           uv.y >= rect.y && uv.y <= (rect.y + rect.w);
}

void fragment() {
    vec2 uv = UV;
    
    // Check if inside either hole
    bool inside1 = is_inside(uv, hole_rect1);
    bool inside2 = is_inside(uv, hole_rect2);
    
    if (inside1 || inside2) {
        COLOR = vec4(0.0); // Transparent
    } else {
        COLOR = color;
    }
}