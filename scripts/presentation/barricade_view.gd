extends Node3D
## Shows one child plank per plank left.

@export var barricade: Barricade


func _ready() -> void:
	barricade.planks_changed.connect(_show_planks)
	_show_planks(barricade.planks)


func _show_planks(planks: int) -> void:
	for i: int in get_child_count():
		(get_child(i) as Node3D).visible = i < planks
