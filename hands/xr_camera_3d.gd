extends XRCamera3D

@export var distance_in_front = 0

@export var spawn_in_front:Node3D 

@export var fingertip: Area3D

@export var card_scene: PackedScene

@export var carry_distance := 0.2

@onready var reticle: MeshInstance3D = $Reticle

# mouse camera controls
const SENSITIVITY := 0.003
var yaw := 0.0
var pitch := 0.0


var cards: Array[Card] = []

# Fake fingertips position when not in use
const PARKED := Vector3(0, -1000, 0)

var pressing := false

var finger_distance := 0.0
var carried_card: Node = null


# ---------------- keyboard input ----------------
# input to pick up card via keyboard
func _unhandled_input(event):
	if event is InputEventKey and event.keycode == KEY_SPACE and not event.echo:
		pressing = event.pressed
		if event.pressed:
			_press()
		else:
			_release()
# moving camera press down right click
func _input(event):
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x * SENSITIVITY
		pitch -= event.relative.y * SENSITIVITY
		basis = Basis.from_euler(Vector3(pitch, yaw, 0.0))
		

# laser that detects collision with Area3D
func _raycast() -> Dictionary:
	var from := global_position
	var to := from + -global_transform.basis.z * 10.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.exclude = [fingertip.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)

# ---------------- nearest card assist ----------------
# cover look direction
func _find_card_in_view(max_angle_deg := 15.0, max_dist := 5.0) -> Node:
	var forward := -global_transform.basis.z
	var best: Node = null
	var best_angle := deg_to_rad(max_angle_deg)
	for c in get_tree().get_nodes_in_group("card"):
		var to_card: Vector3 = c.global_position - global_position
		if to_card.length() > max_dist:
			continue
		var angle := forward.angle_to(to_card)
		if angle < best_angle:
			best_angle = angle
			best = c
	return best
# cover ray hit
func _find_card_near(point: Vector3, radius := 0.35) -> Node:
	var best: Node = null
	var best_dist := radius
	for c in get_tree().get_nodes_in_group("card"):
		var d: float = c.global_position.distance_to(point)
		if d < best_dist:
			best_dist = d
			best = c
	return best

func _update_reticle():
	var hit := _raycast()
	if hit:
		reticle.global_position = hit.position # place where ray ends
	else:
		reticle.global_position = global_position + -global_transform.basis.z * 2.0

	# scale with distance so it looks the same size near or far
	var d := global_position.distance_to(reticle.global_position)
	reticle.scale = Vector3.ONE * d

func center():
	var projected = global_basis.z
	projected.y = 0
	projected = projected.normalized()
	var in_front = global_position + (projected * distance_in_front)
	
	spawn_in_front.global_position = in_front
	var y_rotation = global_basis.get_euler().y
	spawn_in_front.global_basis = Basis(Vector3.UP, y_rotation).scaled(spawn_in_front.scale)

func _press():
	var hit := _raycast()
	print("hit: ", hit)
	var node: Node = null
	if hit:
		node = hit.collider # get raycast collider node
		if not node.is_in_group("card"):
			node = node.get_parent() # set to parent so we parent node can be checked
	# ray missed a card? fall back to the closest one in view
	if not (node and node.is_in_group("card")):
		node = _find_card_near(hit.position) if hit else null
		if node == null:
			node = _find_card_in_view(25.0)
	print("cards: ", get_tree().get_nodes_in_group("card").size(), "  picked: ", node)
	
	# carry card if you found card tag and node not null
	if node and node.is_in_group("card"):
		carried_card = node
		carried_card.begin_carry()
	elif hit:
		# buttons / slider: same fingertip behaviour as before card
		fingertip.global_position = hit.position
		finger_distance = global_position.distance_to(hit.position)

func _release():
	if not is_instance_valid(carried_card): carried_card = null
	
	fingertip.global_position = PARKED
	finger_distance = 0.0
	if carried_card:
		carried_card.end_carry()
		carried_card = null

func _process(_delta):
	if not is_instance_valid(carried_card): carried_card = null
	
	_update_reticle()
	if not pressing:
		return
	var forward := -global_transform.basis.z
	if carried_card:
		carried_card.carry_to(global_position + forward * carry_distance + Vector3.DOWN * 0.1)
	elif finger_distance > 0.0:
		fingertip.global_position = global_position + forward * finger_distance

func _ready() -> void:
	reticle.top_level = true
	fingertip.top_level = true # so it doesnt move the camera
	fingertip.global_position = PARKED
	await get_tree().process_frame # pause for 1 process frame
	center()
	
