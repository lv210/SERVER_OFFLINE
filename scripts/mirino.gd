
extends Node2D
@onready var mouseMotion = InputEventMouse
@onready var player = $"../player"
@onready var crosshairBig = $mirino

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _process(delta: float) -> void:
	position =  get_global_mouse_position()
	scale_self()



func scale_self():
	var playerPos = player.get_position()
	crosshairBig.scale = Vector2((global_position.distance_to(playerPos) * 0.0005) + 0.25, (global_position.distance_to(playerPos) * 0.0005) + 0.25)
