
extends CharacterBody2D

# Horizontal movement
@export var forward_speed: float = 120.0

# Normal vertical physics
@export var gravity: float = 800.0
@export var jump_force: float = -290.0

# Glide physics
@export var glide_gravity: float = 320.0
@export var glide_max_fall_speed: float = 90.0

# Animation and audio
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound

# Jump sound volume system
@export var jump_volume_step: float = 0.25
@export var jump_volume_reset_time: float = 0.4

var current_jump_volume: float = 1.0
var jump_release_timer: float = 0.0


func _ready():
	sprite.play("Fly")


func _physics_process(delta: float):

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

	# Reset volume after 2 seconds without pressing Space
	if not Input.is_action_pressed("flap"):

		jump_release_timer += delta

		if jump_release_timer >= jump_volume_reset_time:
			current_jump_volume = 1.0

	else:
		jump_release_timer = 0.0

	# Apply movement and collision
	move_and_slide()
