extends GPUParticles3D

# tint of the particles, set before add_child
@export var color := Color(0.2, 1.0, 0.3)

func _ready() -> void:
	# own copy of the material so recolouring one explosion doesn't recolour all
	var mat := material_override.duplicate() as StandardMaterial3D
	mat.albedo_color = color
	material_override = mat

	# fire once, all particles at the same time (don't rely on the Inspector)
	one_shot = true
	explosiveness = 1.0

	# delete the node once the one-shot burst has finished
	finished.connect(queue_free)
	emitting = true


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
