extends CharacterBody3D

@export_group("Logic")
@export var back_dist: float
@export var advance_dist: float
@export_group("Movement")
@export_range(0,100,1,"suffix:%","prefer_slider") var friction:= 75.0
@export var base_speed:= 5.0
@onready var home:= self.position
var target_name: String = "Player"
var target: Node3D
var attack_cd: float = 0
var player_in_range: bool = false

func _ready() -> void:
	target = self
	while not target.is_in_group("Level"):
		target = target.get_parent()
	target = target.find_child(target_name)

func _process(delta: float) -> void:
	var speed = base_speed
	if not is_on_floor():
		velocity += get_gravity() * delta
	if target:
		if target.checkpoint == true:
			look_at(home)
		else:
			look_at(target.global_position)
		rotation.x = 0
		var distance = global_position.distance_to(target.global_position)
		print(distance)
		var input_dir: Vector2
		if distance > advance_dist:
			input_dir=Vector2(0,-1)
		elif distance < back_dist:
			input_dir=Vector2(0,1)
		else:
			input_dir=Vector2(0,0)
		var direction = (transform.basis * Vector3(input_dir.x,0,input_dir.y)).normalized()
		velocity.x *= (100-friction)/100
		velocity.z *= (100-friction)/100
		velocity.x += direction.x * speed
		velocity.z += direction.z * speed 
	if attack_cd <= 0:
		if player_in_range:
			target.health.health -= 10
			target.health.shake = 50
			attack_cd = 1
	else:
		attack_cd -= delta
	move_and_slide()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = true


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
