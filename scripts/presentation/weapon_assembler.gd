class_name WeaponAssembler
extends RefCounted
## Builds a weapon's model from its parts and camo, for the hands and the preview.

const SKIN_PATH: String = "res://assets/models/skins/skin_%s_%s.glb"
const CHARM_PATH: String = "res://assets/models/charms/%s.glb"
const CAMO_SHADER: Shader = preload("res://assets/shaders/camo.gdshader")


static func build(weapon: ResolvedWeapon) -> Node3D:
	if weapon == null or weapon.view_model == null:
		return null
	var model: Node3D = weapon.view_model.instantiate()
	if weapon.camo != null:
		_paint(model, weapon.camo)
	for part: AttachmentData in weapon.attachments:
		if part.model == null:
			continue
		var attached: Node3D = part.model.instantiate()
		model.add_child(attached)
		attached.position = socket_position(model, weapon, part.slot)
		if part.slot == &"optic":
			for sights: Node in model.find_children("*Sights", "Node3D", true, false):
				(sights as Node3D).hide()
	_dress(model, weapon)
	return model


## The skin's extra geometry, and the worn charm hanging off the side.
static func _dress(model: Node3D, weapon: ResolvedWeapon) -> void:
	var stem: String = weapon.view_model.resource_path.get_file().get_basename() \
			.trim_prefix("weapon_").trim_suffix("_base")
	if not weapon.skin.is_empty():
		var path: String = SKIN_PATH % [stem, weapon.skin]
		if ResourceLoader.exists(path):
			model.add_child((load(path) as PackedScene).instantiate())
	var charm: CosmeticData = Wardrobe.worn(ProgressionService.profile, &"charm")
	if charm != null:
		var hung: Node3D = (load(CHARM_PATH % charm.id) as PackedScene).instantiate()
		model.add_child(hung)
		hung.position = Vector3(-0.035, weapon.sight_height - 0.045, 0.02)


## Where a slot's part goes, in the model's space.
static func socket_position(model: Node3D, weapon: ResolvedWeapon, slot: StringName) -> Vector3:
	var socket: Node3D = model.find_child("socket_%s*" % slot, true, false) as Node3D
	if socket != null:
		return _local(model, socket)
	match slot:
		&"muzzle":
			return weapon.muzzle_offset
		&"underbarrel":
			return Vector3(0.0, weapon.muzzle_offset.y - 0.035,
					lerpf(weapon.left_hand.z, weapon.muzzle_offset.z, 0.4))
	return Vector3(0.0, weapon.sight_height, 0.0)


## Height of the sight line, which an optic raises or lowers.
static func sight_height(model: Node3D, weapon: ResolvedWeapon) -> float:
	for part: AttachmentData in weapon.attachments:
		if part.slot == &"optic" and model != null:
			return socket_position(model, weapon, &"optic").y + part.aim_height
	return weapon.sight_height


static func optic(weapon: ResolvedWeapon) -> AttachmentData:
	if weapon != null:
		for part: AttachmentData in weapon.attachments:
			if part.slot == &"optic":
				return part
	return null


static func _local(root: Node3D, node: Node3D) -> Vector3:
	var transform: Transform3D = node.transform
	var parent: Node = node.get_parent()
	while parent != null and parent != root:
		if parent is Node3D:
			transform = (parent as Node3D).transform * transform
		parent = parent.get_parent()
	return transform.origin


## Recolours every surface; the shader leaves the lit texels alone.
static func _paint(model: Node3D, camo: CamoData) -> void:
	var plain: ShaderMaterial = _material(camo)
	var lit: ShaderMaterial = _material(camo)
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = node as MeshInstance3D
		for surface: int in mesh.mesh.get_surface_count():
			var used: BaseMaterial3D = mesh.get_active_material(surface) as BaseMaterial3D
			if used == null or not used.emission_enabled:
				mesh.set_surface_override_material(surface, plain)
				continue
			lit.set_shader_parameter(&"keep_lights", true)
			lit.set_shader_parameter(&"light_albedo", used.albedo_texture)
			lit.set_shader_parameter(&"light_emission", used.emission_texture)
			mesh.set_surface_override_material(surface, lit)


static func _material(camo: CamoData) -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = CAMO_SHADER
	material.set_shader_parameter(&"base_colour", camo.base)
	material.set_shader_parameter(&"accent_colour", camo.accent)
	material.set_shader_parameter(&"detail_colour", camo.detail)
	material.set_shader_parameter(&"pattern", camo.pattern)
	material.set_shader_parameter(&"metallic_amount", camo.metallic)
	return material
