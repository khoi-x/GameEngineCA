extends XRCamera3D

@export var distance_in_front = 0

@export var spawn_in_front:Node3D 

@export var fingertip: Area3D

@export var card_scene: PackedScene

@export var carry_distance := 0.2

# card drop controls
@export var card_count := 8
@export var ring_radius := 0.7    # metres from the player; keep within arm's reach
@export var drop_height := 0.6    # metres above head level
@export var drop_interval := 0.12 # seconds between each card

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

func spawn_card_ring(values: Array = []) -> void:
	# capture the centre now, so it stays put even if the player moves during the drops
	var center := global_position
	for i in card_count:
		var angle := TAU * i / card_count
		var offset := Vector3(cos(angle), 0.0, sin(angle)) * ring_radius

		var card := card_scene.instantiate() as Card
		if i < values.size():
			card.text_value = str(values[i])  # set before add_child
			
		get_tree().current_scene.add_child(card)
		card.sleeping = false

		card.global_position = center + offset + Vector3.UP * drop_height
		# small random tilt so each one tumbles and lands flat
		card.rotation = Vector3(randf_range(-0.7, 0.7), randf() * TAU, randf_range(-0.7, 0.7))
		cards.append(card)

		await get_tree().create_timer(drop_interval).timeout
	#await get_tree().create_timer(1.5).timeout
	#for c in cards:
	#	print("y=", c.global_position.y, " freeze=", c.freeze, " gravity=", c.gravity_scale, " sleeping=", c.sleeping)


func _unhandled_input(event):
	if event is InputEventKey and event.keycode == KEY_SPACE and not event.echo:
		pressing = event.pressed
		if event.pressed:
			_press()
		else:
			_release()

func _raycast() -> Dictionary:
	var from := global_position
	var to := from + -global_transform.basis.z * 10.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = true
	query.exclude = [fingertip.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)

func _press():
	var hit := _raycast()
	print("hit", hit)
	if not hit:
		return
	# did we hit a card (its body or its grab area)
	var node: Node = hit.collider
	if not node.is_in_group("card"):
		node = node.get_parent()
	if node and node.is_in_group("card"):
		carried_card = node
		carried_card.begin_carry()
	else:
		# buttons / slider: same fingertip behaviour as before
		fingertip.global_position = hit.position
		finger_distance = global_position.distance_to(hit.position)

func _release():
	fingertip.global_position = PARKED
	finger_distance = 0.0
	if carried_card:
		carried_card.end_carry()
		carried_card = null

func _process(_delta):
	if not pressing:
		return
	var forward := -global_transform.basis.z
	if carried_card:
		carried_card.carry_to(global_position + forward * carry_distance + Vector3.DOWN * 0.1)
	elif finger_distance > 0.0:
		fingertip.global_position = global_position + forward * finger_distance
########################################
func center():
	# var y = spawn_in_front.global_position.y
	# print("Head pos" + str(global_position))
	var projected = global_basis.z
	projected.y = 0
	projected = projected.normalized()
	var in_front = global_position + (projected * distance_in_front)
	# in_front.y = y
	
	
	spawn_in_front.global_position = in_front
	# boid.global_position = in_front
	var y_rotation = global_basis.get_euler().y
	spawn_in_front.global_basis = Basis(Vector3.UP, y_rotation).scaled(spawn_in_front.scale)

func _ready() -> void:
	fingertip.top_level = true # so it doesnt move the camera
	fingertip.global_position = PARKED
	await get_tree().process_frame
	center()
	# for later
	spawn_card_ring(["C1", "C2", "C3", "C4", "C5", "C6", "C7", "C8"])
	
func _input(event):
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x * SENSITIVITY
		pitch -= event.relative.y * SENSITIVITY
		basis = Basis.from_euler(Vector3(pitch, yaw, 0.0))
		
