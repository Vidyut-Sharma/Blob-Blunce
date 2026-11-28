
extends Area2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collect_sound: AudioStreamPlayer2D = $CollectSound

var collected := false

func _ready():
	sprite.play("Spin")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D):
	if collected:
		return

	if body is CharacterBody2D:
		collected = true

		# Disable further collection
		$CollisionShape2D.set_deferred("disabled", true)

		# Hide the coin
		sprite.hide()

		# Play collection sound
		collect_sound.play()
		collect_sound.volume_db=-20
	
	

		# Remove coin after sound finishes
		await collect_sound.finished
		queue_free()
  
