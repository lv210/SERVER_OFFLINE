extends Node2D

var target_point : Vector2
var direction: Vector2 = Vector2(0, 0)
var speed = 1500

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var to_target = target_point - global_position
	
	if to_target.length() <= speed * delta:
		global_position = target_point
		queue_free()
		return
		
	var direction = to_target.normalized()
	global_position += direction * speed * delta
	rotation = direction.angle()
