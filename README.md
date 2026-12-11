
# Card Escape
Student Number: A00085105

Class Group: TU856

Video:

# Description of the project
Vocabulary matching game, where the user picks up a card and matches to one of 3 Boxes before an enemy attacks the player / while preventing an attack.
The user will learn vocabulary through recall and repetition 
# Instructions for use
Look around and pick up a card via gesture or keyboard & mouse and match it with the correct word
# How it works
Spawns cards with images/words to the floor that the user has to match with one of the boxes with images. Potentially with extra "power" cards to e.g. freeze the enemy
# List of classes/assets in the project
Card Class

- Hands Repo: https://github.com/skooter500/hands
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
the plausibility of the project but i am proud of the feel of the game.


# What I learned
I learned VR can be a fun and exceptional way to learn being able use your whole body to achieve a goal can feel more immersive and give the feeling of manipulating reality with you hands.
- The Learn -> Test -> Loop forced the brain to recall each word and failures aided in adding repetition
- Godot's difficulty to learn was surprisingly easier than expect
- Godot's map editor is a great prototyping tool when you are running out of time
- Recording sound effects myself was more effective than I thought
- The pitch rising as the enemies get closer oddly added a perfect fear factor
- Better time management is needed, maybe sacrificing perfect functionality for a better look to the project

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
