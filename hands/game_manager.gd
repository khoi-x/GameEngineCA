extends Node3D

@export var card_scene: PackedScene
@export var box_scene: PackedScene
@export var words_path := "res://hands/bus_trip.json"
@export var card_count := 8          # cards dropped each round
@export var box_count := 3           # boxes shown at once
@export var matches_to_advance := 1  # correct matches needed to finish a learn & test phase

# where the row of boxes goes iva Marker3D
@export var box_anchor: Node3D
@export var box_spacing := 0.7

# boss stage
@export var words_before_boss := 2                            # words passed in TEST before the boss
@export var boss_sequence: Array[int] = [13, 11, 9, 14, 8, 19, 15]   # word ids, in order
@export var sequence_label: Label3D                           # shows the sequence above the boxes

# card drop
@export var ring_radius := 0.7
@export var drop_height := 0.6
@export var drop_interval := 0.12

enum Phase { LEARN, TEST, BOSS } # game state
var phase := Phase.LEARN

var words: Array = []
var words_by_id := {}          # id -> word, for quick lookup
var round_words: Array = []    # the 8 words for this set (kept for both phases)
var box_words: Array = []      # the 3 that get a box in LEARN
var learned_words: Array = []  # answered correctly in LEARN -> tested in TEST
var learned_count := 0         # words passed in TEST since the last boss attempt
var boss_step := 0             # which word in the sequence the player is on
var remaining := 0
var round_cards: Array = []    # spawned cards, so leftovers can be cleared
var round_boxes: Array = []    # spawned boxes, so leftovers can be cleared

func _ready() -> void:
	words = load_words(words_path)
	for w in words:
		words_by_id[int(w.id)] = w
	print("Words loaded: ", words.size())
	if sequence_label:
		sequence_label.hide()
	await get_tree().process_frame   # wait for the XR camera to have its real position
	start_round()

func load_words(path: String) -> Array:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open " + path)
		return []
	return JSON.parse_string(file.get_as_text())

# ---------------- rounds ----------------

func start_round() -> void:
	clear_cards()
	clear_boxes()
	print("Phase: ", Phase.keys()[phase], "  learned: ", learned_count)

	if phase == Phase.BOSS:
		start_boss()
		return

	var boxes_this_round: Array
	if phase == Phase.LEARN:
		var pool := words.duplicate()
		pool.shuffle()
		round_words = pool.slice(0, card_count) # slice first 8 cards after shuffle from pool
		box_words = round_words.slice(0, box_count)   # out of the 8 words pick your box words; the rest are distractors
		learned_words.clear() 
		boxes_this_round = box_words 
	else:
		# TEST: only box the words that were just learned, same 8 cards
		boxes_this_round = learned_words

	remaining = min(matches_to_advance, boxes_this_round.size())
	spawn_boxes(boxes_this_round)
	spawn_cards(round_words)

func clear_cards() -> void:
	for c in round_cards:
		if is_instance_valid(c):
			c.queue_free()
	round_cards.clear()

func clear_boxes() -> void:
	for b in round_boxes:
		if is_instance_valid(b):
			b.queue_free()
	round_boxes.clear()

func disable_other_boxes(keep_id: int) -> void:
	for b in round_boxes:
		if is_instance_valid(b) and b.word_id != keep_id:
			b.set_deferred("monitoring", false)
			b.hide()

# ---------------- spawning ----------------

# target_id= -1 = not in the boss; in boss,only that box can be correct; the others are decoys
func spawn_boxes(words_for_boxes: Array, target_id := -1) -> void:
	var order := words_for_boxes.duplicate()
	order.shuffle()
	var right := box_anchor.global_transform.basis.x   # the marker's own "right" direction
	for i in order.size():
		var w: Dictionary = order[i]
		var box := box_scene.instantiate() as WordBox # WordBox = autocomplete / error protection / performance /
		box.word_id = int(w.id) # set ID
		box.english_text = w.english # set word
		if phase == Phase.LEARN:
			box.irish_text = w.irish    # LEARN: box shows Irish + English (allow irish word to be visible)
		box.is_decoy = target_id != -1 and int(w.id) != target_id # set box to decoy if in boss stage and not the target word
		add_child(box)
		round_boxes.append(box) # track box for round cleanup
		# box spacing and positioning 
		var side := (i - (order.size() - 1) / 2.0) * box_spacing
		box.global_position = box_anchor.global_position + right * side
		box.answered.connect(_on_box_answered)

func spawn_cards(words_for_cards: Array) -> void:
	var center := get_viewport().get_camera_3d().global_position
	var order := words_for_cards.duplicate()
	order.shuffle()   # so the matching cards aren't always in the same spots
	for i in order.size():
		var w: Dictionary = order[i]
		var angle := TAU * i / order.size() # angle to place cards in circle, no overlap
		var offset := Vector3(cos(angle), 0.0, sin(angle)) * ring_radius # where on circle edge

		var card := card_scene.instantiate() as Card # Card = autocomplete / error protection / performance /
		card.word_id = int(w.id)
		card.text_value = w.irish       # cards only ever show the Irish
		add_child(card)
		round_cards.append(card) #  track card for clean up
		card.sleeping = false # calculate gravity, collision and bouncing every physics tick
		card.global_position = center + offset + Vector3.UP * drop_height  # now set cards pos on spawn
		# small random tilt so each one tumbles and lands flat
		card.rotation = Vector3(randf_range(-0.7, 0.7), randf() * TAU, randf_range(-0.7, 0.7))

		await get_tree().create_timer(drop_interval).timeout

# ---------------- answers ----------------

func _on_box_answered(word_id: int, correct: bool) -> void:
	print("word ", word_id, " correct: ", correct)
	if phase == Phase.BOSS:
		_on_boss_answer(word_id, correct)
		return
	if not correct:
		return

	# remember which word was learned, so TEST asks for that one again 
	if phase == Phase.LEARN:
		for w in box_words:
			if int(w.id) == word_id:
				learned_words.append(w)
# track rounds
	remaining -= 1
	if remaining == 0:
		disable_other_boxes(word_id)
		if phase == Phase.LEARN:
			phase = Phase.TEST
		else:
			learned_count += learned_words.size()
			phase = Phase.BOSS if learned_count >= words_before_boss else Phase.LEARN
		await get_tree().create_timer(1.5).timeout
		start_round()

# ---------------- boss ----------------

func start_boss() -> void:
	boss_step = 0
	# cards: every word in the sequence, topped up with random others to card_count
	var boss_cards: Array = []
	for id in boss_sequence:
		boss_cards.append(words_by_id[id]) # build list of words to spawn as cards
	# lambda function to collect unused words into others for distractors & filter out boss sequence words
	var others := words.filter(func(w): return not boss_sequence.has(int(w.id)))
	others.shuffle()
	while boss_cards.size() < card_count and others.size() > 0:
		boss_cards.append(others.pop_back()) # pop off others into boss cards until 8 cards

	sequence_label.show()
	spawn_boss_step()
	spawn_cards(boss_cards)

func spawn_boss_step() -> void:
	update_sequence_label()
	var target_id: int = boss_sequence[boss_step]
	# decoy boxes are other words from the sequence, so they tempt you out of order
	var decoys: Array = []
	for id in boss_sequence:
		if id != target_id:
			decoys.append(words_by_id[id]) # set decoys
	decoys.shuffle()
	var options: Array = [words_by_id[target_id]] + decoys.slice(0, box_count - 1) # real word + (box_count - 1) decoy words
	spawn_boxes(options, target_id)

func update_sequence_label() -> void:
	var parts := PackedStringArray()
	for i in boss_sequence.size():
		var english: String = words_by_id[boss_sequence[i]].english # english word in sequence
		if i == boss_step:
			parts.append("[ " + english.to_upper() + " ]")   # emphasise current word
		else:
			parts.append(english)
	sequence_label.text = " -> ".join(parts)

func _on_boss_answer(word_id: int, correct: bool) -> void:
	disable_other_boxes(word_id)
	if correct:
		boss_step += 1
		if boss_step == boss_sequence.size():
			print("Boss defeated!")
			sequence_label.text = "BOSS DEFEATED!"
			await get_tree().create_timer(2.0).timeout # for visual coherence 
			end_boss()
		else:
			await get_tree().create_timer(0.6).timeout
			clear_boxes()
			spawn_boss_step()
	else:
		print("Boss failed")
		sequence_label.text = "Wrong! Back to learning..."
		await get_tree().create_timer(2.0).timeout
		end_boss()

func end_boss() -> void:
	sequence_label.hide()
	learned_count = 0
	phase = Phase.LEARN
	start_round()
