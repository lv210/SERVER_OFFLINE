extends Node2D
#drop nemici here
#lets go
#Da un array con i nomi dei vari drop (che stanno sotto al nodo root) ne prendiamo uno a caso e lo mettiamo visibile (oppure instanziamo solo quello che droppa)

@onready var drop1 = $Sprite2D
@onready var drop2 = $Sprite2D2
@onready var drop3 = $Sprite2D3
@onready var player = $"../player"

var drop = 0

func _ready() -> void:
	player.pickup.connect(pickedUp)
	drop1.visible = false
	drop2.visible = false 
	drop3.visible = false

func _process(delta: float) -> void:
	match drop:
		0: drop1.visible = true
		1: drop2.visible = true
		2: drop3.visible = true


func pickedUp():
	match drop:
		0: Global.ram += 1
		1: Global.cpu += 1
		2: Global.gpu += 1
	queue_free()
