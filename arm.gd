extends Node3D

@onready var start_pos: Vector3 = position
@onready var start_rot: Vector3 = rotation
var target_pos: Vector3 = Vector3(0,0,0)
var target_rot: Vector3 = Vector3(0,0,0)
@onready var weapons: Array = get_children().filter(func(child): return child.is_in_group("weapons"))
@onready var weapon = weapons[0]

var stab_tween: Tween
var is_attacking: bool = false

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("attack_main") and not is_attacking:
		attack()

func attack():
	if weapon == self.find_child("Knife",false):
		knife_attack()

func knife_attack() -> void:
	is_attacking = true
	$Knife/Area3D/CollisionShape3D.set("disabled",false)
	var target_rot = start_rot + Vector3(0.2, -0.5, 0)
	var target_pos = start_pos + Vector3(0, 0, -0.1)
	rotation = start_rot + Vector3(0, 0.1, 0)
	var tween_rot = create_tween()
	tween_rot.tween_property(self, "rotation", target_rot, 0.15).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_IN)
	tween_rot.tween_property(self, "rotation", start_rot, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var tween_pos = create_tween()
	tween_pos.tween_property(self, "position", target_pos, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween_pos.tween_property(self, "position", start_pos, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween_pos.tween_callback(func():$Knife/Area3D/CollisionShape3D.set("disabled",true))
	tween_pos.tween_callback(func():is_attacking = false)


func _on_area_3d_body_shape_entered(body_rid: RID, body: Node3D, body_shape_index: int, local_shape_index: int) -> void:
	if weapon == self.find_child("Knife",false):
		if body is not Node:
			return
		if find_parent("Player").jumps == 0:
			find_parent("Player").jumps = 1
		if body.is_in_group("enemies"):
			#print("Enemy:", body)
			if body.is_in_group("bosses"):
				body.health -= 10
				var drop: PackedScene = body.hit_drop
				var dropnode:Node3D=drop.instantiate()
				body.find_level().add_child(dropnode)
				dropnode.global_position=body.global_position
			else:
				#print("stabbed ", body)
				body.health = 0
