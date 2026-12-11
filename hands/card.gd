class_name Card
extends RigidBody3D

var text_value := ""
var word_id := -1

const FOLLOW_SPEED := 15.0
const MAX_THROW_SPEED := 4.0

var finger: Area3D = null    # real XR fingertip, if one is holding the card
var carried := false
var target_pos := Vector3.ZERO
var velocity := Vector3.ZERO
var last_pos := Vector3.ZERO

# card point to center screen
@export var distance := 10.0
@export var turn_speed := 8.0
# shoot speed
@export var shoot_speed := 20.0

# power card
var is_power := false   # Power card destroys an enemy when shot into it
var was_shot := false

func _ready() -> void:
	add_to_group("card")
	$Label3D.text = text_value
	# continuous collision Detection
	continuous_cd = true
	# change freeze mode of rigidbody to act like kinematic (controlled by code)
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	
	contact_monitor = true
	max_contacts_reported = 4


func shoot() -> void:
	if not carried:
		return

	# aim at the same screen-center point the card already faces
	var dir := -global_transform.basis.z
	var cam := get_viewport().get_camera_3d()
	if cam:
		var center := get_viewport().get_visible_rect().size / 2.0
		var target := cam.project_position(center, distance)
		dir = (target - global_position).normalized()
		
	was_shot = true
	$ShootSound.play()
	
	finger = null
	carried = false
	set_deferred("freeze", false)
	set_deferred("linear_velocity", dir * shoot_speed)
	set_deferred("angular_velocity", Vector3.ZERO)

func _unhandled_input(event: InputEvent) -> void:
	if carried and event.is_action_pressed("shoot"):
		shoot()
	

# called by the camera (fake fingertip) or by real fingers below 
func begin_carry() -> void:
	was_shot = false
	
	carried = true
	velocity = Vector3.ZERO
	last_pos = global_position
	target_pos = global_position
	set_deferred("freeze", true)

func carry_to(pos: Vector3) -> void:
	target_pos = pos

func end_carry() -> void:
	carried = false
	set_deferred("freeze", false)
	set_deferred("linear_velocity", velocity.limit_length(MAX_THROW_SPEED))

# - real XR fingertips -
func _on_grab_entered(area: Area3D) -> void:
	#print("grab entered by ", area.get_path(), " groups=", area.get_groups())
	if finger != null or carried:
		return
	if not area.is_in_group("finger_tip") or area.is_in_group("fake_fingertip"):
		return
	finger = area
	begin_carry()


func _on_grab_exited(area: Area3D) -> void:
	if area != finger:
		return
	finger = null
	end_carry()

func _physics_process(delta: float) -> void:
	if finger:
		target_pos = finger.global_position
	if carried:
		global_position = global_position.lerp(target_pos, 1.0 - exp(-FOLLOW_SPEED * delta))
		velocity = (global_position - last_pos) / delta
		last_pos = global_position
		
		var cam := get_viewport().get_camera_3d()
		if cam:
			var center := get_viewport().get_visible_rect().size / 2.0
			var target := cam.project_position(center, distance)
			var look_crosshair := global_transform.looking_at(target, Vector3.UP).basis
			global_transform.basis = global_transform.basis.slerp(look_crosshair, 1.0 - exp(-turn_speed * delta))
			
func _on_body_hit(body: Node) -> void:
	if is_power and was_shot and body.is_in_group("enemy"):
		body.destroy()
		get_tree().get_first_node_in_group("game_manager").power_card_used()
		queue_free()
