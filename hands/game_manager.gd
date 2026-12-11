extends Node3D

@export var card_scene: PackedScene
@export var box_scene: PackedScene
@export var words_path := "res://hands/bus_trip.json"
@export var card_count := 8          # cards dropped each round
@export var box_count := 3           # boxes shown at once
@export var matches_to_advance := 1  # correct matches needed to finish a learn & test phase
@export var bus: Node3D 
@export var menu: Node3D        

# where the row of boxes goes iva Marker3D
@export var box_anchor: Node3D
@export var box_spacing := 0.7

# boss stage
@export var words_before_boss := 4    #<----------               words passed in TEST before the boss
@export var boss_sequence: Array[int] = [13, 11, 9, 14, 8, 19, 15]   # word ids, in order
@export var sequence_label: Label3D                           # shows the sequence above the boxes

# enemies and powers
@export var enemy_scene: PackedScene
@export var enemy_spawn: Node3D        # Marker3D with child Marker3Ds = possible enemy start spots
@export var enemies_per_round := 4
@export var power_respawn_time := 2.0  # seconds before a used power card comes back
@export var floor_height := 0.0        # y of the floor (raycast hits on the floor showed y = 0)
@export var freeze_time := 5.0         # seconds enemies stay frozen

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
var round_id := 0              # goes up every round, so old card-drop loops know to stop
var advancing := false         # true while waiting to start the next round/step
var freeze_charges := 0        # earned by hitting an enemy with a power card, 1 per hit
var started := false           # stops PLAY starting the game twice

func _ready() -> void:
	add_to_group("game_manager")   # so hand.gd can find the manager
	words = load_words(words_path)
	for w in words:
		words_by_id[int(w.id)] = w
	print("Words loaded: ", words.size())
	if sequence_label:
		sequence_label.hide()
	if bus:
		bus.hide()
		
# connected in the editor to the PLAY button's 
func _on_play_button_value_changed(new_value: bool) -> void:
	if new_value and not started:
		started = true
		menu.queue_free()
		start_round()
	

func load_words(path: String) -> Array:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open " + path)
		return []
	return JSON.parse_string(file.get_as_text())

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F:
		try_freeze()   # TEMP: test freeze without VR
# ---------------- rounds ----------------

func start_round() -> void:
	round_id += 1
	advancing = false
	clear_cards()
	clear_boxes()
	clear_enemies()
	print("Phase: ", Phase.keys()[phase], "  learned: ", learned_count)
	if bus:
		bus.visible = phase == Phase.BOSS
	spawn_enemy()
	spawn_power_card()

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

func clear_enemies() -> void:
	for e in get_tree().get_nodes_in_group("enemy"):
		e.queue_free()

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
	var my_round := round_id   # remember which round this drop belongs to
	var center := get_viewport().get_camera_3d().global_position
	var order := words_for_cards.duplicate()
	order.shuffle()   # so the matching cards aren't always in the same spots
	for i in order.size():
		# a newer round has started while we were waiting: stop dropping old cards
		if my_round != round_id:
			return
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

func spawn_enemy() -> void:
	if enemy_scene == null or enemy_spawn == null:
		return
	# spawn spots = the children of EnemySpawn (or EnemySpawn itself if it has none)
	var points: Array = enemy_spawn.get_children()
	if points.is_empty():
		points = [enemy_spawn]
	for i in enemies_per_round:
		var spot: Node3D = points[i % points.size()]   # reuse spots if there are fewer than enemies, if needed
		var enemy := enemy_scene.instantiate()
		enemy.speed *= randf_range(0.2, 0.5)   # slightly different speeds so they don't arrive together
		add_child(enemy)
		enemy.global_position = spot.global_position
		enemy.reached_player.connect(_on_enemy_reached_player)

# one POWER card, popped onto the floor right under the player
func spawn_power_card() -> void:
	var card := card_scene.instantiate() as Card
	card.is_power = true
	card.text_value = "POWER"   # word_id stays -1, so it never matches a box
	add_child(card)
	round_cards.append(card)
	card.sleeping = false
	var head := get_viewport().get_camera_3d().global_position
	# same x/z as the player, but just above the floor so it barely drops
	card.global_position = Vector3(head.x, floor_height + 0.25, head.z)

# called by card.gd when the power card destroys an enemy
func power_card_used() -> void:
	freeze_charges += 1   # each power card hit earns one freeze (peace sign)
	print("Freeze charges: ", freeze_charges)
	var my_round := round_id
	await get_tree().create_timer(power_respawn_time).timeout
	if my_round == round_id:   # don't respawn into a newer round (it already has its own)
		spawn_power_card()

# ---------------- enemies ----------------

func _on_enemy_reached_player() -> void:
	if advancing:
		return
	print("Caught by enemy")
	lose("Caught! Back to learning...")

# called by hand.gd on the peace gesture
func try_freeze() -> void:
	if freeze_charges <= 0:
		print("No freeze charges, hit an enemy with a power card first")
		return
	freeze_charges -= 1
	for e in get_tree().get_nodes_in_group("enemy"):
		e.freeze(freeze_time)
	print("Enemies frozen, charges left: ", freeze_charges)

# ---------------- answers ----------------

func _on_box_answered(word_id: int, correct: bool) -> void:
	print("word ", word_id, " correct: ", correct)
	if advancing:
		return   # already moving on, ignore anything else until the next round starts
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
		advancing = true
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
	advancing = true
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
			advancing = false
	else:
		print("Boss failed")
		lose("Wrong! Back to learning...")

func end_boss() -> void:
	sequence_label.hide()
	learned_count = 0
	phase = Phase.LEARN
	start_round()

# lose: show a message, reset progress and go back to LEARN (same as failing the boss)
func lose(message: String) -> void:
	advancing = true
	sequence_label.text = message
	sequence_label.show()
	await get_tree().create_timer(2.0).timeout
	end_boss()
