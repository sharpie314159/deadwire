class_name EnemySim
extends CharacterBody3D
## An enemy body. Pooled: `reset_for_spawn` to use it, `release` to put it back.

signal spawned
signal died(killer_id: int)

const BODY_LAYER: int = 1 << 2
const HITBOX_LAYER: int = 1 << 3
const CRAWLING_HEIGHT: float = 0.8
## Lies the hitboxes forward and down for a crawler.
const CRAWL_POSE: Transform3D = Transform3D(
		Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(0, 0.35, 0.8))

@export var health: HealthComponent
@export var brain: EnemyBrain
@export var hitboxes: Node3D
@export var agent: NavigationAgent3D
@export var dismember: DismemberComponent
@export var shape: CollisionShape3D

var net_id: int = 0
## Set by the match, for behaviours that reach beyond their own body.
var lobs: LobSystem
var allies: EnemyRegistry
## Seconds of a Screamer's push left.
var haste_left: float = 0.0
var data: EnemyData
var speed: float = 0.0
## The element chart row in force; a boss may change it by phase.
var affinity_id: StringName
var active: bool = false
var status: StatusComponent = StatusComponent.new()
## Below 1 while time is bent.
var time_scale: float = 1.0


func _ready() -> void:
	health.died.connect(_on_died)
	dismember.severed.connect(_on_part_severed)
	# Each enemy changes its own height.
	shape.shape = shape.shape.duplicate()
	release()


func reset_for_spawn(id: int, enemy: EnemyData, max_health: float, move_speed: float,
		at: Vector3, barricade: Barricade) -> void:
	net_id = id
	data = enemy
	affinity_id = enemy.id
	speed = move_speed
	active = true
	process_mode = Node.PROCESS_MODE_INHERIT
	global_position = at
	velocity = Vector3.ZERO
	status.clear()
	haste_left = 0.0
	health.max_health = max_health
	health.reset()
	dismember.reset(enemy.dismember, max_health)
	_set_height(enemy.height)
	var capsule: CapsuleShape3D = shape.shape
	capsule.radius = 0.35 * enemy.body_scale
	hitboxes.transform = Transform3D.IDENTITY.scaled(Vector3.ONE * enemy.body_scale)
	_set_solid(true)
	for child: Node in hitboxes.get_children():
		var hitbox: HitboxComponent = child as HitboxComponent
		hitbox.owner_id = id
		hitbox.dismember = dismember
	brain.reset(barricade)
	reset_physics_interpolation()
	show()
	spawned.emit()


func release() -> void:
	active = false
	_set_solid(false)
	hide()
	# Disabled nodes also leave the physics world.
	process_mode = Node.PROCESS_MODE_DISABLED


func is_dead() -> bool:
	return health.is_dead()


func _on_died(killer_id: int) -> void:
	_set_solid(false)
	brain.die()
	died.emit(killer_id)
	Events.enemy_died.emit(data, global_position, killer_id)


func _set_solid(solid: bool) -> void:
	collision_layer = BODY_LAYER if solid else 0
	for child: Node in hitboxes.get_children():
		var hitbox: HitboxComponent = child as HitboxComponent
		var gone: bool = dismember.is_severed(hitbox.location)
		hitbox.collision_layer = HITBOX_LAYER if solid and not gone else 0


func _set_height(height: float) -> void:
	var capsule: CapsuleShape3D = shape.shape
	capsule.height = height
	shape.position.y = height * 0.5


func _on_part_severed(part: StringName, hit_position: Vector3, direction: Vector3) -> void:
	if dismember.is_crawling():
		_set_height(CRAWLING_HEIGHT)
		hitboxes.transform = CRAWL_POSE
	_set_solid(not is_dead())
	# On a client the host sends the debris itself.
	if NetSession.is_authority():
		Events.part_severed.emit(net_id, part, hit_position, direction, brain.floor_height())
