
extends Camera2D

@export var player: CharacterBody2D
@export var follow_offset: float = 60.0

func _process(_delta):
	if player:
		global_position.x = player.global_position.x + follow_offset
