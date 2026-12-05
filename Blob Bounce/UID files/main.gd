
extends Node2D

var score: int = 0

@onready var score_label: Label = $Canvaslayer/ScoreLabel


func _ready():
	update_score_label()


func add_coin():
	score += 1
	print("Coin collected! Score: ", score)
	update_score_label()


func update_score_label():
	score_label.text = "Coins: " + str(score)
