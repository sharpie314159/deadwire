class_name CamoData
extends Resource
## A recolour: three colours and a pattern, plus how it is earned.

enum Pattern { SOLID, STRIPES, TIGER, DIGITAL, HEX, CIRCUIT, SIGNAL }

@export var id: StringName
@export var display_name: String
@export var pattern: Pattern = Pattern.SOLID
@export var base: Color = Color.GRAY
@export var accent: Color = Color.DIM_GRAY
@export var detail: Color = Color.BLACK
@export var metallic: float = 0.0
## kills, headshots, slide_kills, overclocked_kills, level, all_camos or secret.
@export var requirement: StringName = &"kills"
@export var amount: int = 0
## Listing order.
@export var order: int = 0
