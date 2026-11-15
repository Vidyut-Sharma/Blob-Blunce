
extends Area2D

@export var minimum_speed: float = 250.0
@export var maximum_speed: float = 550.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

var enemy_index: int = 0
var speed: float = 350.0
var sound_started: bool = false

var animations: Array[String] = [
	"meme_1",
	"meme_2",
	"meme_3",
	"meme_4",
	"meme_5",
    "meme_6"
]

var enemy_sounds: Array[AudioStream] = [
	preload("res://Assets/SFX/fh.mp3"),
	preload("res://Assets/SFX/sheru-bhai.mp3"),
	preload("res://Assets/SFX/fh.mp3"),
	preload("res://Assets/SFX/raaar_FerSY7o.mp3"),
	preload("res://Assets/SFX/sheru-bhai.mp3"),
	preload("res://Assets/SFX/vine-boom.mp3")
]


func _ready():
	randomize()

	enemy_index = clampi(enemy_index, 0, 5)
	speed = randf_range(minimum_speed, maximum_speed)

	sprite.play(animations[enemy_index])

	body_entered.connect(_on_body_entered)


func _process(delta):
	position.x -= speed * delta

	if not sound_started and position.x <= 1280:
		audio.stream = enemy_sounds[enemy_index]
		audio.play()
		sound_started = true

	if position.x < -200:
		queue_free()


func _on_body_entered(body):
	if body.is_in_group("player"):
		body.die(enemy_sounds[enemy_index])
