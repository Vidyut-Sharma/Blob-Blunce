
extends Node2D

const ENEMY_SCENE = preload("res://enemy.tscn")

@export var minimum_spawn_time: float = 1.5
@export var maximum_spawn_time: float = 5.0

@export var spawn_x_min: float = 1400.0
@export var spawn_x_max: float = 1750.0

var timer: float = 0.0
var next_spawn_time: float = 2.0


func _ready():
	randomize()
	set_next_spawn_time()


func _process(delta):
	timer += delta

	if timer >= next_spawn_time:
		timer = 0.0
		spawn_enemy()
		set_next_spawn_time()


func set_next_spawn_time():
	next_spawn_time = randf_range(
		minimum_spawn_time,
		maximum_spawn_time
	)


func spawn_enemy():
	var index = randi_range(0, 5)
	var x_position = randf_range(spawn_x_min, spawn_x_max)

	var enemy = ENEMY_SCENE.instantiate()
	enemy.enemy_index = index
	enemy.position = Vector2(x_position, 570)

	add_child(enemy)
