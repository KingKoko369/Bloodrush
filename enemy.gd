extends CharacterBody3D

@export_group("Combat")
@export var health: float = 10
@export var damage: float = 5
@export var drops: Array[PackedScene] = [preload("res://blood.tscn"),preload("res://blood.tscn"),preload("res://blood.tscn")]
@export var hit_drop: PackedScene = preload("res://blood.tscn")
@export var knockback: Vector3 = Vector3(0,0.25,2.5)
@export var attack_cooldown: float = 1
@export var attack_windup: float = 0.1
@export var stun_time: float = 1
@export_group("Logic")
@export var back_dist: float = 1
@export var advance_dist: float = 1
@export_group("Movement")
@export_range(0,100,1,"suffix:%","prefer_slider") var friction:= 75.0
@export var base_speed:= 5.0
@export var jump_velocity:= 5.0
var target_name: String = "Player"
var target: Node3D
var attack_cd: float = 1
var attack_wu: float = 1
var player_in_range: bool = false
var stun : float = 0.25

func find_level():
	var level: Node = self
	while level != null and not level.is_in_group("Level"):
		level = level.get_parent()
	return level

func _ready() -> void:
	target = find_level().get_parent()
	target = target.find_child(target_name)

func _process(delta: float) -> void:
	var speed = base_speed
	if not is_on_floor():
		velocity += get_gravity() * delta
	if target:
		var input_dir: Vector2
		if target.checkpoint == true:
			var parent:Node3D = get_parent()
			look_at(parent.global_position)
			var distance = global_position.distance_to(parent.global_position)
			#print(distance)
			rotation.y += randf_range(-0.01,0.01)
			if distance < 1:
				input_dir=Vector2(0,0)
			else:
				input_dir=Vector2(0,-1)
		else:
			var dir_to_target := target.global_position - global_position
			var target_angle := atan2(-dir_to_target.x, -dir_to_target.z)
			rotation.y = lerp_angle(rotation.y, target_angle, 0.1)
			rotation.y += randf_range(-0.01, 0.01)
			var distance = PointEdit.align(global_position).distance_to(PointEdit.align(target.global_position))
			#print(distance)
			rotation.y += randf_range(-0.01,0.01)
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
		if player_in_range and not target.checkpoint and not stun:
			if attack_wu > attack_windup:
				target.health.health -= damage
				target.health.shake = 5*damage
				var knockback_dir := (target.global_position - global_position)
				knockback_dir.y = 1
				knockback_dir = knockback_dir.normalized()
				target.velocity += knockback_dir * knockback * 10
				attack_cd = attack_cooldown
			else:
				attack_wu += delta
	else:
		attack_cd -= delta
		attack_wu = 0
	if position.y < -5:
		var parent:Node3D = get_parent()
		position = parent.global_position
		health *= 0.9
	if health <= 0:
		#print("AAAAAAAAA")

		var level = find_level()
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
	if stun:
		stun = max(stun-delta,0)
	else:
		move_and_slide()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = true


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		player_in_range = false


func _on_area_3d_2_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		if body.current_state == body.state.slide:
			stun = stun_time
