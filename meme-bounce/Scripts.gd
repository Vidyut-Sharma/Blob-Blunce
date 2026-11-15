
extends CharacterBody2D

@export var gravity: float = 1200.0
@export var normal_jump_force: float = -500.0
@export var maximum_jump_force: float = -950.0
@export var max_charge_time: float = 0.65

var is_charging: bool = false
var charge_time: float = 0.0
var is_dead: bool = false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _physics_process(delta: float):

	if is_dead:
		return

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# SPACE: Start charging on the ground
	if Input.is_action_just_pressed("charge_jump") and is_on_floor():
		is_charging = true
		charge_time = 0.0

	# SPACE: Continue charging
	if is_charging and Input.is_action_pressed("charge_jump"):
		charge_time = min(charge_time + delta, max_charge_time)

	# SPACE: Release and charged jump
	if is_charging and Input.is_action_just_released("charge_jump"):
		var ratio = charge_time / max_charge_time

		velocity.y = lerp(
			normal_jump_force,
			maximum_jump_force,
			ratio
		)

		is_charging = false
		charge_time = 0.0

	# V: Jump anytime, including while airborne
	if Input.is_action_just_pressed("jump"):
		is_charging = false
		charge_time = 0.0
		velocity.y = normal_jump_force

	# Animations
	if is_charging:
		if sprite.animation != "Charge":
			sprite.play("Charge")

	elif velocity.y > 0 and not is_on_floor():
		if sprite.animation != "Drop":
			sprite.play("Drop")

	else:
		if sprite.animation != "Idle":
			sprite.play("Idle")

	move_and_slide()


func die(death_sound: AudioStream):

	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)

	# Stop enemy spawning
	var spawner = get_tree().current_scene.get_node_or_null("EnemySpawner")

	if spawner:
		spawner.set_process(false)

	# Play death sound again
	var death_player = AudioStreamPlayer.new()
	get_tree().current_scene.add_child(death_player)

	death_player.stream = death_sound
	death_player.volume_db = 6.0
	death_player.play()

	# Close game after sound finishes
	await death_player.finished
	get_tree().quit()
