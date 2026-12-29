extends CharacterBody2D

@export var bullet_scene : PackedScene

@onready var audiorfl = $RayCast2D/rifle/AudioStreamPlayer2D
@onready var audioRFL = $RayCast2D/rifleSmall/AudioStreamPlayer2D
@onready var audioShtgn = $RayCast2D/shotgun/AudioStreamPlayer2D

@onready var rayc = $RayCast2D
@onready var aim = $"../mirino"
@onready var cam = $Camera2D
@onready var RFLAnim = $RayCast2D/rifle
@onready var rflAnim = $RayCast2D/rifleSmall
@onready var shtgnAnim = $RayCast2D/shotgun
@onready var meleeAnim = $RayCast2D/melee
@onready var plrAnim = $playerChar
@onready var winBul = get_node_or_null("res://scenes/enemyBullet")
@onready var ammo_label = $"../CanvasLayer/AmmoUI/Label"
@onready var health_label = $"../CanvasLayer/HealthUI/Label"
@onready var rayc_rfl = $RayCast2D/rifle/bullet
@onready var rayc_rflSmall = $RayCast2D/rifleSmall/bullet
@onready var rayc_shtgn = $RayCast2D/shotgun/bullet
@onready var rayc_mel = $RayCast2D/melee/meleeHitArea
@onready var rflCone = $RayCast2D/rifle/Area2D/CollisionPolygon2D
@onready var rflBullet = $RayCast2D/rifle/bullet2
@onready var pickupArea = $RayCast2D2
@onready var droplabel = $"../CanvasLayer/DropsUI/Label"
var animspeed = 1
var SprintMOD = 1
const SPEED = 300.0
var health = 100
var zoom = 1.00
var ammoRifle = 30
var ammorfl = 20
var ammoSht = 2
var canShoot = true
var rifle_fr = 0.1
var rfl_fr = 0.1
var shtgn_fr = 2
var rifle_rldTime = 1.0
var rfl_rldTime = 1.0
var shtgn_rldTime = 3.0
var rldng = false
var weapons = ["rfl", "RFL"]
var activeWeap = "rfl"
signal pickup (item: Object)
signal hit_rfl (enemy: Object)
signal hit_RFL (enemy: Object)
signal hitShtgn (enemy: Object)
signal hitMelee (enemy: Object)


func _ready():
	rflAnim.visible = true
	RFLAnim.visible = false
	shtgnAnim.visible = false
	meleeAnim.visible = false
	add_to_group("player")



func _physics_process(delta: float) -> void:

	handleUpg()
	health = 100 - (Global.plyrHitLapt * 15)
	handlePickups()
	handleLook()
	handleWeapVis()
	handleLabel()

	health_label.text = (str(health) + "/¹⁰⁰")
	droplabel.text = (str(Global.ram) + " ram/" + str(Global.cpu) + " cpu/" + str(Global.ram) + " gpu/")
	if canShoot and  weapons.has("rfl") and (Input.is_action_just_pressed("m1") or Input.is_action_pressed("m1")) and activeWeap == "rfl":
		if ammorfl > 0:
			audiorfl.play()
			handleShoot()
	if canShoot and  weapons.has("RFL") and (Input.is_action_just_pressed("m1") or Input.is_action_pressed("m1")) and activeWeap == "RFL":
		if ammoRifle > 0:
			audioRFL.play()
			handleShoot()
	if canShoot and  weapons.has("shtgn") and Input.is_action_just_pressed("m1") and activeWeap == "shtgn":
		if ammoSht > 0:
			audioShtgn.play()
			handleShoot()
	if canShoot and  weapons.has("mel") and Input.is_action_just_pressed("m1") and activeWeap == "mel":
		handleShoot()

	if Input.is_action_pressed("shift"):
		SprintMOD = 2
	else:
		SprintMOD = 1
	
	handleReload()


	if rldng == false:
		rayc.look_at(aim.get_position())
	elif RFLAnim.flip_v == false and rldng == true:
		rayc.look_at(Vector2(self.position.x + 1, self.position.y))
	else:
		rayc.look_at(Vector2(self.position.x -1, self.position.y))

	if self.position.x > aim.get_position().x:
		RFLAnim.flip_v = true
		shtgnAnim.flip_v = true
		rflAnim.flip_v = true
		meleeAnim.flip_v = true
	elif self.position.x <= aim.get_position().x:
		RFLAnim.flip_v = false
		shtgnAnim.flip_v = false
		rflAnim.flip_v = false
		meleeAnim.flip_v = false

	flipChecks()
	camera_zoomInOut()

	var direction := Input.get_axis("left", "right") #left right movement
	if direction:
		velocity.x = direction * SPEED * SprintMOD
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	var direction1 := Input.get_axis("up", "down") #up down movement
	if direction1:
		velocity.y = direction1 * SPEED * SprintMOD
	else:
		velocity.y = move_toward(velocity.y, 0, SPEED)

	move_and_slide()

func camera_zoomInOut():
	if Input.is_action_just_pressed("scrolldown"):
		if zoom > 0.2:
			zoom -= 0.05
	if Input.is_action_just_pressed("scrollup"):
		zoom += 0.05
	cam.zoom = Vector2(zoom, zoom)


func flipChecks():
	if RFLAnim.flip_v == true:
		RFLAnim.offset.y = -7.5
	else:
		RFLAnim.offset.y = 7.5

func _on_laptHit():
	health -= 10

func bulletShoot():
	var bullet = bullet_scene.instantiate()
	bullet.global_position = rayc_rfl.global_position
	bullet.target_point = rayc_rfl.to_global(rayc_rfl.target_position)
	get_parent().add_child(bullet)

func handleShoot():
	if rayc_rfl.is_colliding():
		var target = rayc_rfl.get_collider()
		if target.is_in_group("enemy"):
			if activeWeap == "RFL":
				hit_RFL.emit(target)
			if activeWeap == "rfl":
				hit_rfl.emit(target)
			if activeWeap == "shtgn":
				hitShtgn.emit(target)
			if activeWeap == "mel":
				hitMelee.emit(target)
	rayc_rfl.look_at(RFLAnim.to_global(Vector2(1000, randf_range(rflCone.polygon[1].y, rflCone.polygon[2].y))))
	if activeWeap == "RFL":
		RFLAnim.play("shootRifle")
	if activeWeap == "rfl":
		rflAnim.play("shootRifleSmall")
	if activeWeap == "shtgn":
		shtgnAnim.play("shootShotgun")
	if activeWeap == "mel":
		pass
	canShoot = false
	if activeWeap == "rfl":
		bulletShoot()
		ammorfl -= 1
		await get_tree().create_timer(rfl_fr).timeout
		canShoot = true
		rflAnim.play("idleRifleSmall")
	if  activeWeap == "RFL":
		bulletShoot()
		ammoRifle -= 1
		await get_tree().create_timer(rifle_fr).timeout
		canShoot = true
		RFLAnim.play("idleRifle")
	if activeWeap == "shtgn" :
		bulletShoot()
		rayc_rfl.look_at(RFLAnim.to_global(Vector2(1000, randf_range(rflCone.polygon[1].y, rflCone.polygon[2].y))))
		bulletShoot()
		rayc_rfl.look_at(RFLAnim.to_global(Vector2(1000, randf_range(rflCone.polygon[1].y, rflCone.polygon[2].y))))
		bulletShoot()
		ammoSht -= 1
		await get_tree().create_timer(shtgn_fr).timeout
		canShoot = true
		shtgnAnim.play("idleShotgun")

	

func handleLook():
	var mouseDir = get_global_mouse_position() - global_position
	var angle = rad_to_deg(mouseDir.angle())
	var dir = wrapi(roundi(angle / 45), 0 , 8)
	match dir:
		0: 
			if Input.is_action_pressed("up") or Input.is_action_pressed("down") or Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				plrAnim.play("walkR")
			else:
				plrAnim.play("idleR")
		1: 
			if Input.is_action_pressed("up") or Input.is_action_pressed("down") or Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				plrAnim.play("walkBotR")
			else:
				plrAnim.play("idleBotR")
		2: 
			if Input.is_action_pressed("up") or Input.is_action_pressed("down") or Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				plrAnim.play("walkBot")
			else:
				plrAnim.play("idleBot")
		3: 
			if Input.is_action_pressed("up") or Input.is_action_pressed("down") or Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				plrAnim.play("walkBotL")
			else:
				plrAnim.play("idleBotL")
		4: 
			if Input.is_action_pressed("up") or Input.is_action_pressed("down") or Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				plrAnim.play("walkL")
			else:
				plrAnim.play("idleL")
		5: 
			if Input.is_action_pressed("up") or Input.is_action_pressed("down") or Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				plrAnim.play("walkTopL")
			else:
				plrAnim.play("idleTopL")
		6: 
			if Input.is_action_pressed("up") or Input.is_action_pressed("down") or Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				plrAnim.play("walkTop")
			else:
				plrAnim.play("idleTop")
		7: 
			if Input.is_action_pressed("up") or Input.is_action_pressed("down") or Input.is_action_pressed("left") or Input.is_action_pressed("right"):
				plrAnim.play("walkTopR")
			else:
				plrAnim.play("idleTopR")

func handleWeapVis():
	if Input.is_action_just_pressed("1") and weapons.has("rfl"):
		rflAnim.visible = true
		RFLAnim.visible = false
		shtgnAnim.visible = false
		meleeAnim.visible = false
		activeWeap = "rfl"
	if Input.is_action_just_pressed("2") and weapons.has("RFL"):
		rflAnim.visible = false
		RFLAnim.visible = true
		shtgnAnim.visible = false
		meleeAnim.visible = false
		activeWeap = "RFL"
	if Input.is_action_just_pressed("3") and weapons.has("shtgn"):
		rflAnim.visible = false
		RFLAnim.visible = false
		shtgnAnim.visible = true
		meleeAnim.visible = false
		activeWeap = "shtgn"
	if Input.is_action_just_pressed("4") and weapons.has("mel"):
		rflAnim.visible = false
		RFLAnim.visible = false
		shtgnAnim.visible = false
		meleeAnim.visible = true

func handlePickups():
	pass



func handleLabel():
	match activeWeap:
		"rfl":
			ammo_label.text = (str(ammorfl) + "/20")
		"RFL":
			ammo_label.text = (str(ammoRifle) + "/30")

func handleReload():
	if Input.is_action_just_pressed("r"):
		canShoot = false
		rldng = true
		match activeWeap:
			"RFL":
				RFLAnim.play("reloadRifle", animspeed)
				await get_tree().create_timer(rifle_rldTime).timeout
				ammoRifle = 30
				rldng = false
				canShoot = true
			"rfl": 
				rflAnim.play("reloadRifleSmall", animspeed)
				await get_tree().create_timer(rfl_rldTime).timeout
				ammorfl = 20
				rldng = false
				canShoot = true
			"shtgn": 
				shtgnAnim.play("reloadShotgun", animspeed)
				await get_tree().create_timer(shtgn_rldTime).timeout
				ammorfl = 20
				rldng = false
				canShoot = true


func handleUpg():
	if Global.upg == true:
		rifle_fr =0.05
		rfl_fr = 0.05
		rifle_rldTime = 0.5
		rfl_rldTime = 0.5
		animspeed = 2
	else:
		rifle_fr =0.1
		rifle_rldTime = 1
		animspeed = 1

		
