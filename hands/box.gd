class_name WordBox
extends Area3D

# tells the game manager whether a card dropped in was right or wrong
signal answered(word_id: int, correct: bool)

@export var explosion_scene: PackedScene   # burst of particles on a correct answer


var word_id := -1 # empty placeholder
var english_text := ""
var irish_text := ""      # left empty in the test phase, so only the English shows
var is_decoy := false     # boss stage: a decoy box never accepts any card

var mat: StandardMaterial3D
var base_color: Color

func _ready() -> void:
	$EnglishLabel.text = english_text
	$IrishLabel.text = irish_text
	$IrishLabel.visible = irish_text != ""

	# give each box its own copy of the material so flashing one doesn't flash all
	var source: Material = $MeshInstance3D.material_override
	mat = source.duplicate() if source else StandardMaterial3D.new()
	$MeshInstance3D.material_override = mat
	base_color = mat.albedo_color

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("card"):
		return
	var correct: bool = body.word_id == word_id and not is_decoy
	answered.emit(word_id, correct) # yell result of interaction
	if correct:
		$CorrectSound.play()
		body.queue_free() # free card
		_explode()
		await _flash(Color(0, 1, 0, base_color.a))
		queue_free() # free box
	else:
		$WrongSound.play()
		_flash(Color(1, 0, 0, base_color.a))

func _explode() -> void:
	if explosion_scene == null:
		return
	var e := explosion_scene.instantiate()
	e.color = Color(0, 1, 0)
	# add to the parent, not the box, so it keeps playing after the box is freed
	get_parent().add_child(e)
	e.global_position = global_position

func _flash(color: Color) -> Signal:
	mat.albedo_color = color
	var tw := create_tween()
	tw.tween_property(mat, "albedo_color", base_color, 0.5)
	return tw.finished
