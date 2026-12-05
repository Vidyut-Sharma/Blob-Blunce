
extends CharacterBody2D

# Horizontal movement
@export var forward_speed: float = 120.0

# Background music
@onready var background_music: AudioStreamPlayer = $"../background music"

# Normal vertical physics
@export var gravity: float = 800.0
@export var jump_force: float = -290.0

# Glide physics
@export var glide_gravity: float = 320.0
@export var glide_max_fall_speed: float = 90.0

# Animation and audio
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound
@onready var death_sound: AudioStreamPlayer2D = $DeathSound

# Start screen label
@onready var start_label: Label = $"../Canvaslayer/StartLabel"

# Start prompt animation
@onready var animation_player: AnimationPlayer = $"../Canvaslayer/AnimationPlayer"

# Jump sound volume system
@export var jump_volume_step: float = 0.25
@export var jump_volume_reset_time: float = 0.4

var current_jump_volume: float = 1.0
var jump_release_timer: float = 0.0

# Game state
var game_started: bool = false
var just_started: bool = false
var is_dead: bool = false


func _ready():
	sprite.play("Fly")
	start_label.show()
	animation_player.play("Glow")


func _unhandled_input(event):

	# Start the game when Space is pressed
	if not game_started and event.is_action_pressed("flap"):

		game_started = true
		just_started = true
		start_label.hide()
		animation_player.stop()


func _physics_process(delta: float):

	# Stop movement if the player has died
	if is_dead:
		return

	# Wait for the player to start the game
	if not game_started:
		velocity = Vector2.ZERO
		return

	# Don't jump on the same press that starts the game
	if just_started:
		just_started = false
		return

	# Always move forward
	velocity.x = forward_speed

	# Jump when Space is first pressed
	if Input.is_action_just_pressed("flap"):

		velocity.y = jump_force

		# Apply current jump sound volume
		jump_sound.volume_db = linear_to_db(
			max(current_jump_volume, 0.001)
		)

		jump_sound.play()

		# Reduce volume for the next jump
		current_jump_volume = max(
			current_jump_volume - jump_volume_step,
			0.0
		)

		# Reset silence timer
		jump_release_timer = 0.0

	# Glide while Space is held and player is falling
	if Input.is_action_pressed("flap") and velocity.y >= 0:

		velocity.y += glide_gravity * delta
		velocity.y = min(velocity.y, glide_max_fall_speed)

		if sprite.animation != "Glide":
			sprite.play("Glide")

	else:

		# Apply normal gravity
		velocity.y += gravity * delta

		# Select animation based on vertical movement
		if velocity.y > 0:
			if sprite.animation != "Fall":
				sprite.play("Fall")
		else:
			if sprite.animation != "Fly":
				sprite.play("Fly")

	# Reset volume after time without pressing Space
	if not Input.is_action_pressed("flap"):

		jump_release_timer += delta

		if jump_release_timer >= jump_volume_reset_time:
			current_jump_volume = 1.0

	else:
		jump_release_timer = 0.0

	# Apply movement and collision
	move_and_slide()

	# Check collisions with pillars
	for i in get_slide_collision_count():

		var collision = get_slide_collision(i)
		var collider = collision.get_collider()

		if collider is TileMapLayer:
			die()
			return

	# Check if player has left the camera view
	var screen_position = get_viewport().get_canvas_transform() * global_position

	if not get_viewport().get_visible_rect().has_point(screen_position):
		die()


func die():

	if is_dead:
		return

	is_dead = true

	print("Player died!")

	# Stop background music
	background_music.stop_music()

	# Play death sound
	death_sound.play()

	# Wait for the death sound to finish
	await death_sound.finished

	# Restart the level
	get_tree().reload_current_scene()
