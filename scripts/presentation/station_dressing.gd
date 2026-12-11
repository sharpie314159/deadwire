class_name StationDressing
extends RefCounted
## Gives each map station its model, sign and small reactions. Only listens.

const BENCH: PackedScene = preload("res://assets/models/props/prop_overclock_bench.glb")
const SHUTTER: PackedScene = preload("res://assets/models/props/prop_shutter.glb")
const SWITCH: PackedScene = preload("res://assets/models/props/prop_power_switch.glb")
const LEVER: PackedScene = preload("res://assets/models/props/prop_power_lever.glb")
const CACHE: PackedScene = preload("res://assets/models/props/prop_supply_cache.glb")
const BOOTH: PackedScene = preload("res://assets/models/props/prop_clinic_booth.glb")
const SIGN: PackedScene = preload("res://assets/models/props/prop_clinic_sign.glb")
## Prop fronts are modelled towards -Y, which imports facing +Z: into the room.
const LEVER_OFF: float = -0.5
const LEVER_ON: float = -2.4


static func dress(node: Interactable, map: GameMap) -> void:
	if node is Door:
		_door(node as Door)
	elif node is PowerSwitch:
		_switch(node as PowerSwitch, map)
	elif node is SupplyCache:
		_cache(node as SupplyCache)
	elif node is OverclockBench:
		node.add_child(BENCH.instantiate())
		node.add_child(_label("OVERCLOCK\n%d" % (node as OverclockBench).cost, Vector3(0.0, 2.3, 0.4)))
	elif node is Workbench:
		node.add_child(BENCH.instantiate())
		node.add_child(_label("WORKBENCH\n%d" % (node as Workbench).cost, Vector3(0.0, 2.3, 0.4)))
	elif node is TuneUp:
		node.add_child(_label("TUNE-UP\n%d" % (node as TuneUp).cost, Vector3(0.0, 2.0, 0.2)))
	elif node is Clinic:
		_clinic(node as Clinic, map)


static func _door(door: Door) -> void:
	# Parented to the blocker, so it vanishes when the door is bought.
	door.blocker.add_child(SHUTTER.instantiate())
	for face: float in [1.0, -1.0]:
		var label: Label3D = _label("%d" % door.cost, Vector3(0.0, 1.75, 0.11 * face))
		label.rotation.y = 0.0 if face > 0.0 else PI
		label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		door.blocker.add_child(label)


static func _switch(node: PowerSwitch, map: GameMap) -> void:
	node.add_child(SWITCH.instantiate())
	var lever: Node3D = LEVER.instantiate()
	node.add_child(lever)
	lever.position = Vector3(0.0, 1.2, 0.22)
	lever.rotation.x = LEVER_ON if map.powered else LEVER_OFF
	map.power_restored.connect(func() -> void:
		lever.create_tween().tween_property(lever, ^"rotation:x", LEVER_ON, 0.4))


static func _cache(cache: SupplyCache) -> void:
	cache.add_child(CACHE.instantiate())
	var title: Label3D = _label("SUPPLY CACHE", Vector3(0.0, 1.7, 0.0))
	cache.add_child(title)
	var display: Node3D = Node3D.new()
	display.position = Vector3(0.0, 1.15, 0.0)
	display.rotation.y = PI / 2.0
	display.scale = Vector3.ONE * 1.4
	cache.add_child(display)
	cache.state_changed.connect(_show_cache.bind(cache, title, display))


static func _show_cache(cache: SupplyCache, title: Label3D, display: Node3D) -> void:
	for child: Node in display.get_children():
		child.queue_free()
	match cache.state:
		SupplyCache.State.IDLE:
			title.text = "SUPPLY CACHE"
		SupplyCache.State.ROLLING:
			title.text = "..."
		SupplyCache.State.OFFER:
			title.text = cache.offer.display_name
			var model: Node = cache.offer.view_model.instantiate()
			display.add_child(model)


static func _clinic(clinic: Clinic, map: GameMap) -> void:
	clinic.add_child(BOOTH.instantiate())
	var sign_light: Node3D = SIGN.instantiate()
	clinic.add_child(sign_light)
	sign_light.visible = map.powered
	map.power_restored.connect(sign_light.show)
	var label: Label3D = _label(
			"%s\n%d" % [clinic.implant.display_name, clinic.implant.install_cost],
			Vector3(0.0, 2.9, 0.7))
	clinic.add_child(label)


static func _label(text: String, at: Vector3) -> Label3D:
	var label: Label3D = Label3D.new()
	label.text = text
	label.position = at
	label.pixel_size = 0.004
	label.font_size = 56
	label.modulate = Color(0.55, 0.95, 1.0)
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	return label
