shader_type canvas_item;

uniform float height = 1.0;
uniform float speed = 10.0;

void vertex() {
	VERTEX.x += sin(TIME * speed + VERTEX.y) * height;
	VERTEX.y += cos(TIME * speed + VERTEX.x) * height;
}
