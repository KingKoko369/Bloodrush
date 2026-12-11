extends Control

@export_group("Health")
@export_range(0,100,1,"or_greater") var health:= 100.0
@export_range(0,100,1,"or_greater") var max_health:= 100.0
@export_group("Overheal")
@export_range(0,100,1,"suffix:%","prefer_slider") var overheal_decay:= 10
@export_group("Difficulty")
@export var difficulty: float = 1
@onready var label: Label = $TextureProgressBar/Label
@onready var bar: TextureProgressBar = $TextureProgressBar
@onready var death: ColorRect = $Death
@onready var player: CharacterBody3D = TreeSearch.parent(self,3)
@onready var states = player.state
@onready var hp_pos = $TextureProgressBar.position
var shake: float = 0
var timer = 1
var wasshown := false
@onready var bleed_mult:Dictionary = {
	states.idle: 1,
	states.slide: 1.5,
	states.crouch: 0.75,
	states.sprint: 2
}

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	$TextureProgressBar.position = hp_pos + Vector2(randf_range(-shake,shake),randf_range(-shake,shake))
	shake *= 0.8
	if shake > 0.1:
		$Damaged.show()
	else:
		$Damaged.hide()
	var modifier = bleed_mult.get(player.current_state) * difficulty
	if TreeSearch.parent(self,2).current:
		show()
	else:
		hide()
	var checkpoint: bool = player.checkpoint
	if health > max_health:
		health -= health-max_health * overheal_decay * 0.01
	if health <= 0:
		death.show()
		label.hide()
		player.set("dead",true)
		Engine.time_scale = max(Engine.time_scale,1)
		shake = 10
		$TextureProgressBar/Label.hide()
		$TextureProgressBar/Label.scale = Vector2(randf_range(0.8,1.5),randf_range(0.8,1.5))
	else:
		player.set("dead",false)
		death.hide()
		label.show()
		label.set("text",str(int(health*10)/10.0)+"/"+str(int(max_health)))
		bar.set("value",health)
		bar.set("max_value",max_health)
		if not checkpoint:
			health -= delta * modifier
		Engine.time_scale = min(0.5+(health/max_health*2),1)
