extends Control

var corner_radius = 8.0
var state = "inactive" # inactive, active, correct, wrong
var border_color = Color(0.6, 0.6, 0.6, 0.5)
var border_width = 2.0
var visual_offset = Vector2.ZERO : set = set_visual_offset

func set_visual_offset(value):
	visual_offset = value
	queue_redraw()

func set_state(new_state):
	state = new_state
	match state:
		"inactive":
			border_color = Color(0.6, 0.6, 0.6, 0.5)
			border_width = 2.0
		"active":
			border_color = Color(0.4, 0.6, 0.9, 0.8) # Blue
			border_width = 3.0
		"correct":
			border_color = Color(0.4, 0.8, 0.4, 1.0) # Green
			border_width = 3.0
		"wrong":
			border_color = Color(0.9, 0.4, 0.4, 1.0) # Red
			border_width = 3.0
	queue_redraw()

func _draw():
	var rect = Rect2(visual_offset, size)
	var dash_length = 6.0
	
	draw_dashed_rounded_rect(rect, border_color, border_width, dash_length, corner_radius)

func draw_dashed_rounded_rect(r: Rect2, color: Color, width: float, dash: float, radius: float):
	# Straight parts
	# Top
	draw_dashed_line(r.position + Vector2(radius, 0), r.position + Vector2(r.size.x - radius, 0), color, width, dash)
	# Bottom
	draw_dashed_line(r.position + Vector2(radius, r.size.y), r.position + Vector2(r.size.x - radius, r.size.y), color, width, dash)
	# Left
	draw_dashed_line(r.position + Vector2(0, radius), r.position + Vector2(0, r.size.y - radius), color, width, dash)
	# Right
	draw_dashed_line(r.position + Vector2(r.size.x, radius), r.position + Vector2(r.size.x, r.size.y - radius), color, width, dash)
	
	# Corners
	draw_dashed_arc(r.position + Vector2(radius, radius), radius, PI, 1.5 * PI, color, width) # Top Left
	draw_dashed_arc(r.position + Vector2(r.size.x - radius, radius), radius, 1.5 * PI, 2 * PI, color, width) # Top Right
	draw_dashed_arc(r.position + Vector2(r.size.x - radius, r.size.y - radius), radius, 0, 0.5 * PI, color, width) # Bottom Right
	draw_dashed_arc(r.position + Vector2(radius, r.size.y - radius), radius, 0.5 * PI, PI, color, width) # Bottom Left

func draw_dashed_arc(center: Vector2, radius: float, start_angle: float, end_angle: float, color: Color, width: float):
	var points = 4
	var angle_step = (end_angle - start_angle) / points
	var current_angle = start_angle
	
	for i in range(points):
		if i % 2 == 0:
			var p1 = center + Vector2(cos(current_angle), sin(current_angle)) * radius
			var p2 = center + Vector2(cos(current_angle + angle_step), sin(current_angle + angle_step)) * radius
			draw_line(p1, p2, color, width)
		current_angle += angle_step
