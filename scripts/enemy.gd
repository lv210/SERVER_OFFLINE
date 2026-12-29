extends CharacterBody2D
#This is the script for evnetual enemies. I believe i will have to make different enemies, but a base is always good.
#All this does is it points the RayCast towards the player and lerps to him 

@export var dropScene : PackedScene
@export var bulletScene : PackedScene
@onready var player = $"../player"
@onready var scene = load("res://scenes/enemy_drop.tscn")
@onready var plyrNode = get_tree().get_first_node_in_group("player")
@onready var rayc = $laptop/RayCast2D
@onready var wormColl = $worm/ShapeCast2D
@onready var timer = $"../Timer"

var health = 100
var canHit = true
var dead = false


func _ready():
	plyrNode.hit_rfl.connect(_on_hit_RFL)
	plyrNode.hit_RFL.connect(_on_hit_rfl)
	plyrNode.hitShtgn.connect(_on_hit_Shtgn)
	plyrNode.hitMelee.connect(_on_hit_Melee)

	add_to_group("enemy")


func _physics_process(delta: float) -> void: 
	rayc.target_position = - player.to_local(global_position)

	handleLaptop()


	if health <= 0 and dead == false:
		dead = true
		death()

	if Input.is_action_just_pressed("y"):
		laptShoot()

func _on_hit_RFL(target: Object):
	if target == self:
		health -= 20

func _on_hit_rfl(target: Object):
	if target == self:
		health -= 15

	
func _on_hit_Shtgn(target: Object):
	if target == self:
		health -= 40


func _on_hit_Melee(target: Object):
	if target == self:
		health -= 15


func handleLaptop():
	lerp(self.get_position(), player.get_position() + Vector2(100, 0), 0.03)
	if canHit == true:
		canHit = false
		laptShoot()
		await get_tree().create_timer(Global.diff).timeout
		canHit = true


func laptShoot():
	var bullet = bulletScene.instantiate()
	bullet.global_position = rayc.global_position
	bullet.target_point = rayc.to_global(rayc.target_position)
	get_parent().add_child(bullet)
	


func death():
	var drop = randi_range(1, 3)
	if drop == 1:
		Global.ram += 1
	if drop == 2:
		Global.cpu += 1
	if drop == 3:
		Global.gpu += 1
	
	queue_free()


func _on_timer_timeout() -> void:
	get_tree().current_scene.add_child(scene) # Replace with function body.
	timer.start()
