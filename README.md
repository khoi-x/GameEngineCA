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

Look around and pick up a card via gesture or keyboard & mouse and match it with the correct word
# How it works
Spawns cards with images/words to the floor that the user has to match with one of the boxes with images. 
initial - Read instruction and select play
Cards spawn from above with 8 shuffled word cards; 3 of these word cards appear as boxes that must be matched with the fallen cards.
The user can either gesture a pitch to "summon" the card to them or collide with it using VR hands.
when a card is pinched or collided with, it allows the player to be able to shoot using a Fist gesture. Using this combo you can shot the cards into the Boxes.
If the card does not match then the boxes words then it flashes red and plays a sound effect, but if the card does match then you move to the next phase.
Phases: LEARN -> TEST - > REPEAT (n) Times -> Testing Rounding
The Phases above show where the player starts and their entire learning gameplay loop.
The difference between the LEARN and TEST phases is, in the learning phase the boxes display the answer; all the user has to do is pick up the card and match it before enemies reach them.
Testing phase the the cards boxes remove their Irish word and you must match the Irish card to the English on the box. Upon completing LEARN & TEST phase the player is sent to a
testing round where predetermined words are listed and the player must get each one correctly or they will be sent back to the start of the game loop. The goal is to defeat that stage.
Text above boxes will be displayed letting the player what they need to answer next; no assistance is given.

Lastly
The user gets POWER cards, these cards help them deal with enemies approaching the player.
The enemies move towards the player and play a sound when they get close; if they reach your location then it's game over.
Power card, when shot it destroys enemies if the player destroys an enemy they get a freeze stack to help player stop the enemies from approaching.
If the player has a freeze point they can use the PEACE SIGN gesture to freeze all enemies

# List of classes/assets in the project
 - Card Class
 - WordBox
 - Holobutton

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
