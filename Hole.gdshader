shader_type canvas_item;

uniform vec4 hole_rect; // x, y, width, height (in UV coordinates, 0-1)
uniform vec4 color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
    vec2 uv = UV;
    // Check if we are inside the hole rectangle
    // We can also add soft edges or rounded corners if needed, but for now simple rect.
    
    // Convert hole_rect from specific coords if needed, but let's assume normalized 0-1 for now.
    // Actually, passing screen coords might be easier for the script, but UV is standard.
    
    bool inside_x = uv.x >= hole_rect.x && uv.x <= (hole_rect.x + hole_rect.z);
    bool inside_y = uv.y >= hole_rect.y && uv.y <= (hole_rect.y + hole_rect.w);
    
    if (inside_x && inside_y) {
        COLOR = vec4(0.0); // Transparent
    } else {
        COLOR = color;
    }
}
