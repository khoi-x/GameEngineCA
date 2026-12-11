<img width="1919" height="1079" alt="Screenshot 2026-12-11 191848" src="https://github.com/user-attachments/assets/5c1a564f-03da-4abd-be1d-ef42663cd98e" />

# Card Escape
Student Number: A00085105

Class Group: TU856

Video: tbd before 11:59pm

# Description of the project
Card Escape is an XR vocabulary game for the Meta Quest that teaches everyday Irish words from a Dublin Bus trip (getting on, tapping your card, taking a seat, pressing the stop button, thanking the driver, getting off).

Irish word cards drop on the floor around the player. The player picks them up with hand gestures and places them into the box with the matching meaning. Each word goes through a **Learn** stage (the box shows the Irish and the English), then a **Test** phase (the box shows only the English). After enough words are learned, a "**Boss**" phase asks the player to match a whole bus-trip sequence in order, with no mistakes.

The game teaches through recall and repetition: you see a word with its translation, then have to recall it without help, then use it in context as part of a sequence. During the boss stage the player is placed inside a bus, so the sequence is practised in the setting it describes.

To add mild pressure, enemies fly towards the player every round. If one reaches you, you lose your progress and go back to learning. A **POWER** card can be shot at an enemy to destroy it, and each hit earns a **freeze** that stops all enemies for a few seconds. All sound effects were recorded with my own voice, and the enemies play a warning note that rises in pitch as they get closer.

# Instructions for use

CARD ESCAPE
**Starting:** a menu in front of you explains the gestures. Touch **PLAY** with your fingertip (or aim at it and press **Space** on desktop) to start.

**In VR (hand tracking):**
- Look at a card: **a white dot in the centre of your view shows what you are aiming at**.
- **INDEX PINCH** to pick up the card you are **LOOKING AT**, and release the pinch to drop it.
- <img width="1919" height="1079" alt="Screenshot 2026-12-11 191950" src="https://github.com/user-attachments/assets/ff7f8910-9188-40a4-a3b1-27b996aa5b21" />

- You can also grab a card by touching it with your fingertip.
- Shoot/Carry the card into the box with the matching word.
- Make a **FIST** to shoot the card you are holding.
- <img width="1919" height="1079" alt="Screenshot 2026-12-11 192018" src="https://github.com/user-attachments/assets/cc447a68-f547-4f49-93ff-2eec8fc70cad" />

- Make a **PEACE SIGN** to freeze all enemies (needs a freeze charge, see below).
- <img width="1919" height="1079" alt="Screenshot 2026-12-11 191848" src="https://github.com/user-attachments/assets/63dea797-4d78-4b0c-a96d-f61f1d081d49" />


**On desktop (keyboard and mouse):**
- Hold **right mouse button** and move the mouse to look around.
- Hold **Space** to pick up the card under the crosshair, and release to drop it.
- Press the **left mouse button** key to fire the held card. 
- Press **F** to freeze
  ( tbd - need imahes; showing gestures)

Touch PLAY to start
<img width="1919" height="1079" alt="Screenshot 2026-12-11 200628" src="https://github.com/user-attachments/assets/b5a15212-1c46-4d81-b054-07867fc5903f" />



Look around and pick up a card via gesture or keyboard & mouse and match it with the correct word
# How it works
**Game loop:**
1. **Learn:** 8 Irish cards drop around you. 3 boxes show an Irish word and its English meaning. Match one.
2. **Test:** the same cards return, but the box now shows only the English. Find the Irish card you just learned.
3. **Boss:** after 8 learned words, you are placed inside a bus and a sequence appears above the boxes (e.g. *get up -> press -> stop button -> walk -> stairs -> thank you -> get off*). Match each word in order. One mistake sends you back to the Learn stage.

**Enemies and powers:**
- Every round, enemies fly towards you from around the room. If one reaches you, you go back to the Learn stage. A rising warning note plays as they get close.
- A **POWER** card appears on the floor under you. Pick it up and shoot it (fist) at an enemy to destroy it. A new POWER card appears 2 seconds after it is used.
- Each enemy destroyed with a POWER card gives you one **freeze charge**. Make a **peace sign** to use a charge and freeze all enemies for 5 seconds.


**GameManager (game_manager.gd):** Runs the game loop across three phases using an enum (LEARN, TEST, BOSS) that repeats LEARN -> TEST n times before advancing to the BOSS stage. In each round, it picks 8 shuffled word cards to drop/spawn onto the floor in a ring around the player and spawns 3 matching target boxes (with images/prompts) in a row at a Marker3D (BoxAnchor).

**Boxes (box.gd):** Area3D targets that detect incoming cards via body_entered, compare the card's word_id with their own, and emit an answered signal to the GameManager. A correct match flashes the box green, plays a sound, and progresses the round, while a mismatch flashes red with an error sound.

**Cards (card.gd):** RigidBody3D objects displaying word/image prompts that spawn from above onto the floor. While carried, they switch to kinematic mode and smoothly follow the player's hand or crosshair; when released or shot, they retain their throw velocity.

**Words:** Stored in bus_trip.json, where each entry contains an id, irish, english, category, and difficulty (extra are features for future use). The GameManager loads this file using FileAccess and JSON.parse_string().

**Start menu:** Godó Hands 3D button (button.tscn) used to displays PLAY and emits signal when pressed which starts the first round and removes the menu; the game instructions are also displays via text.

# List of classes/assets in the project
**`game_manager.gd/tscn`** - Self written (with AI assistance) 
**`box.gd/tscn`** -  Self written 
**`card.gd/tscn`** -  Self written (with AI assistance) 
**`xr_camera_3d.gd`** - Modified from [Hands repo](https://github.com/skooter500/hands) 
**`hand.gd`**  - Modified from [Hands repo](https://github.com/skooter500/hands)
**`enemy.gd/tscn`** - Self written based on the lecture
**`explosion.gd`** - Self written based on the explosion in [Alien Hordz](https://github.com/skooter500/adrift)
**Bus** (CSG shapes in the main scene) - Self made 
**`control.gd`** (crosshair) - Self written 
**(`vc_whoosh.ogg`, `hit_click.ogg`, `hit_mxm3F.ogg`, `v_frezze.ogg`)** Sound effects - Self-recorded with my own voice excluding `piano_c.ogg` (warning note)
**`bus_trip.json`** - Self written word list
**Google Sans Flex font** - [Google Fonts](https://fonts.google.com/), OFL licence
- Godot XR Hand Pose Detector
- OpenXR hand tracking

# References
- Hands Repo: https://github.com/skooter500/hands
- Godot XR Hand Pose Detector: https://github.com/Malcolmnixon/GodotXRHandPoseDetector (withs hands)
- OpenXR hand tracking: https://docs.godotengine.org/en/stable/tutorials/xr/openxr_hand_tracking.html
- Ray-casting: https://docs.godotengine.org/en/stable/tutorials/physics/ray-casting.html
- Vector math: https://docs.godotengine.org/en/stable/tutorials/math/vector_math.html
- RigidBody3D: https://docs.godotengine.org/en/stable/classes/class_rigidbody3d.html
- Area3D: https://docs.godotengine.org/en/stable/classes/class_area3d.html
- Signals: https://docs.godotengine.org/en/stable/getting_started/step_by_step/signals.html
- Groups: https://docs.godotengine.org/en/stable/tutorials/scripting/groups.html
- Nodes and scene instances: https://docs.godotengine.org/en/stable/tutorials/scripting/nodes_and_scene_instances.html
- FileAccess: https://docs.godotengine.org/en/stable/classes/class_fileaccess.html
- JSON: https://docs.godotengine.org/en/stable/classes/class_json.html
- Tween: https://docs.godotengine.org/en/stable/classes/class_tween.html
- GDScript reference: https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html
- Label3D: https://docs.godotengine.org/en/stable/classes/class_label3d.html
- Alien Hordz: https://github.com/skooter500/adrift
- CharacterBody3D: https://docs.godotengine.org/en/stable/classes/class_characterbody3d.html
- GPUParticles3D: https://docs.godotengine.org/en/stable/classes/class_gpuparticles3d.html
- AudioStreamPlayer3D: https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer3d.html
- CSG (prototyping with CSG): https://docs.godotengine.org/en/stable/tutorials/3d/csg_tools.html

# What I am most proud of in the assignment
What i Like proud of most is the project accomplished what it set out to achieve, acquiring vocabulary of the target language. There were a few issues with how I expected something to work vs what the implication or
the plausibility of the project was but i am proud of the feel of the game.


# What I learned
I learned VR can be a fun and exceptional way to learn being able use your whole body to achieve a goal can feel more immersive and give the feeling of manipulating reality with you hands.
- The Learn -> Test -> Loop forced the brain to recall each word and failures aided in adding repetition
- Godot's difficulty to learn was surprisingly easier than expect
- Godot's map editor is a great prototyping tool when you are running out of time
- Recording sound effects with my own voice was more effective than I thought
- The pitch rising as the enemies get closer oddly added a perfect fear factor
- Better time management is needed, maybe sacrificing perfect functionality for a better look to the project
- solidified manipulating objects with math

# Proposal submitted earlier can go here:

**Summary**

Vocabulary recall while under pressure from enemies. Players must look around for cards and rapidly pick up vocabulary cards scattered around them on the floor and assign them to the correct target boxes before an approaching enemy attacks/reaches them. By immersing the player with physical movement (looking for cards, enemies and picking up cards) and creating an environment for repetition and recall, the game reinforces vocabulary acquisition through high-stakes repetition.

**Gameplay Mechanics & Core Loop**

_Core Loop_

1.	Spawn Cards: cards with images and words, target words, non-target words and power cards
2.	Monitor target boxes and enemies: through visually looking and sound they make
3.	Shoot: shoot at target box or enemy
4.	Success: next level removes 1 of the training wheels

_Controls_

Primary: pick up hand-gesture and release to shoot(tbd) 

Secondary: mouse and keyboard

_Power Cards:_

•	Freeze card

•	Destroy

•	Tbd

**Learning objective**

Vocabulary acquisition while under fun and engaging mild pressure

_Technologies and libraries:_

•	skooter500 Hands repository for hands & Godot XR Hand Pose Detector 

•	Json for word storage

•	Blender to make assets

•	GDFXR for sound effects / Spatial audio3D?

•	Digital drawing software for art

_(Visual Example)_ 

<img width="719" height="619" alt="Screenshot 2026-10-25 003218" src="https://github.com/user-attachments/assets/0bd3d055-5cb7-40bb-9e65-234c37f436ed" />

**Development goals**
1.	Spawn cards: spawn logic
2.	Picking up and throwing cards: physics and raycasting
3.	Matching cards: data store
4.	Enemies and power cards: path to player
5.	Audio and visuals: Sfx and 2/3D assets creation
   
Team: Me
