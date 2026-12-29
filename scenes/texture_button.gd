extends TextureButton



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if self.is_pressed() and Global.ram > 20 and Global.cpu > 20 and Global.gpu > 20:
		Input.MOUSE_MODE_VISIBLE
		Global.upg = true 
		Global.ram = 0
		Global.cpu = 0
		Global.gpu = 0
		await get_tree().create_timer(15)
		Global.upg = false
