#THIS TAKES A SNIPPET OF CODE FROM https://forum.godotengine.org/t/how-to-spawn-something-inside-a-node-like-area2d/141567
#I HAVE MODIFIED IT A LITTLE CUS IT DIDNT WORK
#THANK YOU ASAGO !!!!!

extends Area2D


@onready var enemy_scene:= preload("res://scenes/enemy.tscn")
@onready var spawn_shape: CollisionShape2D = $CollisionShape2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("g"):
		spawn_enemy()


func spawn_enemy() -> void:
	var rectangle = spawn_shape.shape as RectangleShape2D
	var half_size = rectangle.size * 0.5

	var enemy = enemy_scene.instantiate() as Node2D
	get_tree().current_scene.add_child(enemy)

	var random_point = Vector2(randf_range(-half_size.x, half_size.x), randf_range(-half_size.y, half_size.y))
	enemy.global_position = spawn_shape.to_global(random_point)
