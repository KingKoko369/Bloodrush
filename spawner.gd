extends Node3D

@export var radius: int = 0
var enemies: Array[Node] = []
var done: bool = false
var spawned: Array[Node] = []
var has_spawned: bool = false

func spawn() -> void:
	if has_spawned or len(spawned) > 0:
		return
	for enemy in enemies:
		add_child(enemy)
		spawned.append(enemy)
	has_spawned = true

func _ready() -> void:
	for child in get_children():
		if not child.is_in_group("spawner"):
			enemies.append(child)
			remove_child(child)
	if radius <= 0:
		$Area3D/CollisionShape3D.queue_free()
	else:
		$Area3D/CollisionShape3D.shape.radius = radius


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if get_parent() is Node3D and get_parent().get("done") == true:
		spawn()
	spawned = spawned.filter(func(enemy): return is_instance_valid(enemy))
	if has_spawned and spawned.size() == 0:
		done = true
	if get_children().size() == 0:
		queue_free()

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		spawn()
