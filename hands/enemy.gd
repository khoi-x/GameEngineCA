extends CharacterBody3D

# tells the game manager the enemy reached the player
signal reached_player

@export var speed := 0.15            # metres per second
@export var reach_distance := 0.4    # this close to your head = caught
@export var warn_distance := 1.5     # start the warning notes inside this distance
@export var explosion_scene: PackedScene

var frozen_time := 0.0   # seconds left frozen
var caught := false
var note_timer := 0.0

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var note: AudioStreamPlayer3D = get_node_or_null("Note")
var mat: StandardMaterial3D
var base_color: Color

func _ready() -> void:
	add_to_group("enemy")
	# own copy of the material so freezing one enemy only recolours that one
	mat = mesh.material_override.duplicate() if mesh.material_override else StandardMaterial3D.new()
	mesh.material_override = mat
	base_color = mat.albedo_color

func _physics_process(delta: float) -> void:
	if caught:
		return

	if frozen_time > 0.0:
		frozen_time -= delta
		if frozen_time <= 0.0:
			mat.albedo_color = base_color   # thawed
		return
	# distance to player
	var head := get_viewport().get_camera_3d().global_position
	var to_player := head - global_position
	var dist := to_player.length()

	if dist < reach_distance:
		caught = true
		reached_player.emit()
		return

	# move straight towards the player's head
	velocity = to_player.normalized() * speed
	move_and_slide()
	look_at(head, Vector3.UP)

	_play_warning(dist, delta)

# one note, pitched up a semitone at a time as the enemy gets closer
func _play_warning(dist: float, delta: float) -> void:
	if note == null or dist > warn_distance:
		return
	note_timer -= delta
	if note_timer > 0.0:
		return
	note_timer = 0.4
	# 0 semitones at warn_distance up to 11 semitones at reach_distance
	var semitone := int(remap(dist, warn_distance, reach_distance, 0, 11))
	semitone = clamp(semitone, 0, 11)
	note.pitch_scale = pow(2.0, semitone / 12.0)
	note.play()

func freeze(seconds: float) -> void:
	frozen_time = seconds
	mat.albedo_color = Color(0.5, 0.8, 1.0)   # icy blue while frozen
	$FreezeSound.play()

func destroy() -> void:
	if explosion_scene:
		var e := explosion_scene.instantiate()
		e.color = Color(1, 0.3, 0.1)
		get_parent().add_child(e)
		e.global_position = global_position
	queue_free()
