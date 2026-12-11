class_name AvLivery
extends Node
## Paints the AV on the pad in whatever livery is worn.

@export var av: Node3D


func _ready() -> void:
	var livery: CosmeticData = Wardrobe.worn(ProgressionService.profile, &"livery")
	ChromePaint.apply(av, livery, null)
