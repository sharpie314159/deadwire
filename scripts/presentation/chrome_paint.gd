class_name ChromePaint
extends RefCounted
## Puts a chrome finish on bare metal and a trim colour on anything that glows.

const SHADER: Shader = preload("res://assets/shaders/chrome.gdshader")


## Either colour may be left alone by passing null.
static func apply(model: Node, finish: CosmeticData, trim: CosmeticData) -> void:
	if finish == null and trim == null:
		return
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = node as MeshInstance3D
		for surface: int in mesh.mesh.get_surface_count():
			var used: BaseMaterial3D = mesh.get_active_material(surface) as BaseMaterial3D
			if used == null:
				continue
			if used.emission_enabled:
				if trim != null:
					mesh.set_surface_override_material(surface, _lit(trim.colour))
			elif finish != null:
				var metal: ShaderMaterial = ShaderMaterial.new()
				metal.shader = SHADER
				metal.set_shader_parameter(&"palette_texture", used.albedo_texture)
				metal.set_shader_parameter(&"finish", finish.colour)
				mesh.set_surface_override_material(surface, metal)


## What the local player has on.
static func apply_worn(model: Node) -> void:
	apply(model, Wardrobe.worn(ProgressionService.profile, &"finish"),
			Wardrobe.worn(ProgressionService.profile, &"trim"))


static func _lit(colour: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = colour
	material.emission_enabled = true
	material.emission = colour
	material.emission_energy_multiplier = 1.8
	return material
