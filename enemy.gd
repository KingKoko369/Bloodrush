extends CharacterBody3D

@export_group("Combat")
@export var health: float = 10
@export var damage: float = 5
@export var drops: Array[PackedScene] = [preload("res://blood.tscn"),preload("res://blood.tscn"),preload("res://blood.tscn")]
@export var knockback: float = 1
@export var attack_cooldown: float = 1
@export var attack_windup: float = 0.1
@export_group("Logic")
@export var back_dist: float
@export var advance_dist: float
@export_group("Movement")
@export_range(0,100,1,"suffix:%","prefer_slider") var friction:= 75.0
@export var base_speed:= 5.0
@export var jump_velocity:= 5.0
@onready var home:= self.position
var target_name: String = "Player"
var target: Node3D
var attack_cd: float = 0
var attack_wu: float = 0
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
		var input_dir: Vector2
		if target.checkpoint == true:
			look_at(home)
			var distance = global_position.distance_to(home)
			#print(distance)
			rotation.y += randf_range(-1,1)
			if distance < 1:
				input_dir=Vector2(0,0)
			else:
				input_dir=Vector2(0,-1)
		else:
			var target_basis := global_transform.looking_at(target.global_position, Vector3.UP).basis
			global_basis = global_basis.slerp(target_basis, 0.1)
			var distance = PointEdit.align(global_position).distance_to(PointEdit.align(target.global_position))
			#print(distance)
			if distance > advance_dist:
				input_dir=Vector2(0,-1)
			elif distance < back_dist:
				input_dir=Vector2(0,1)
			else:
				input_dir=Vector2(0,0)
			if target.global_position.y - global_position.y > 1 and is_on_floor():
				velocity.y = jump_velocity
		rotation.x = 0
		rotation.z = 0
		var direction = (transform.basis * Vector3(input_dir.x,0,input_dir.y)).normalized()
		velocity.x *= (100-friction)/100
		velocity.z *= (100-friction)/100
		velocity.x += direction.x * speed
		velocity.z += direction.z * speed 
	if attack_cd <= 0:
		if player_in_range and not target.checkpoint:
			if attack_wu > attack_windup:
				target.health.health -= damage
				target.health.shake = 5*damage
				var knockback_dir := (target.global_position - global_position)
				knockback_dir.y = 0
				knockback_dir = knockback_dir.normalized()
				target.velocity += knockback_dir * knockback * 10
				target.velocity.y += knockback * 0.4
				attack_cd = attack_cooldown
			else:
				attack_wu += delta
	else:
		attack_cd -= delta
		attack_wu = 0
	if position.y < -5:
		position = home
		health *= 0.9
	if health <= 0:
		#print("AAAAAAAAA")

		var level: Node = self
		while level != null and not level.is_in_group("Level"):
			level = level.get_parent()

		if level != null:
			for drop in drops:
				var drop_node := drop.instantiate()
				level.add_child(drop_node)
				drop_node.global_position = global_position
				var spread := Vector3(randf_range(-2.0, 2.0),randf_range(3.0, 6.0),randf_range(-2.0, 2.0))
				if drop_node is RigidBody3D:
					drop_node.apply_central_impulse(spread)
				elif "velocity" in drop:
					drop_node.velocity = spread

		queue_free()
	move_and_slide()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = true


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
