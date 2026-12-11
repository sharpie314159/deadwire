class_name TrailView
extends CPUParticles3D
## Light left behind a player who is moving fast.

const FAST: float = 5.0

var _player: PlayerSim


func bind(player: PlayerSim, colour: Color) -> void:
	_player = player
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(colour, 0.6)
	var speck: BoxMesh = BoxMesh.new()
	speck.size = Vector3(0.07, 0.02, 0.07)
	speck.material = material
	mesh = speck
	amount = 48
	lifetime = 0.6
	local_coords = false
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(0.22, 0.04, 0.22)
	gravity = Vector3.ZERO
	scale_amount_min = 0.4
	scale_amount_max = 1.0
	emitting = false


func _process(_delta: float) -> void:
	if _player == null:
		return
	global_position = _player.get_global_transform_interpolated().origin + Vector3.UP * 0.15
	var speed: float = Vector2(_player.velocity.x, _player.velocity.z).length()
	emitting = speed > FAST or _player.movement.state == PlayerMovement.State.SLIDE \
			or _player.movement.state == PlayerMovement.State.MANTLE
