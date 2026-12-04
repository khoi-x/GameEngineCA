extends Control

@export var arm_length := 10.0
@export var gap := 4.0
@export var thickness := 2.0
@export var color := Color.WHITE
@export var follow_mouse := false

func _process(_delta):
	queue_redraw()

# Draws Crosshair
func _draw():
	var c := get_local_mouse_position() if follow_mouse else size / 2.0
	draw_line(c + Vector2(gap, 0), c + Vector2(gap + arm_length, 0), color, thickness)
	draw_line(c - Vector2(gap, 0), c - Vector2(gap + arm_length, 0), color, thickness)
	draw_line(c + Vector2(0, gap), c + Vector2(0, gap + arm_length), color, thickness)
	draw_line(c - Vector2(0, gap), c - Vector2(0, gap + arm_length), color, thickness)
