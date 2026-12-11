class_name LayoutShuffler
extends RefCounted
## Static Run's changing map: the same stations, dealt to different places from the seed.


## Returns what ended up where, for checks and replays.
static func shuffle(map: GameMap, rng: RandomNumberGenerator) -> PackedStringArray:
	var buys: Array[WallBuy] = []
	var clinics: Array[Clinic] = []
	var doors: Array[Door] = []
	var caches: Array[SupplyCache] = []
	for node: Node in map.find_children("*", "Node3D", true, false):
		if node is WallBuy:
			buys.append(node as WallBuy)
		elif node is Clinic:
			clinics.append(node as Clinic)
		elif node is Door:
			doors.append(node as Door)
		elif node is SupplyCache:
			caches.append(node as SupplyCache)
	var layout: PackedStringArray = []
	var offers: Array = []
	for buy: WallBuy in buys:
		offers.append([buy.weapon, buy.cost])
	_deal(offers, rng)
	for i: int in buys.size():
		buys[i].weapon = offers[i][0]
		buys[i].cost = offers[i][1]
		layout.append("buy %s" % buys[i].weapon.id)
	var implants: Array = []
	for clinic: Clinic in clinics:
		implants.append(clinic.implant)
	_deal(implants, rng)
	for i: int in clinics.size():
		clinics[i].implant = implants[i]
		layout.append("clinic %s" % clinics[i].implant.id)
	for door: Door in doors:
		# Prices move by up to a fifth either way, to the nearest fifty.
		door.cost = roundi(door.cost * rng.randf_range(0.8, 1.2) / 50.0) * 50
		layout.append("door %d" % door.cost)
	for cache: SupplyCache in caches:
		if cache.locations.size() > 1:
			var start: int = rng.randi_range(0, cache.locations.size() - 1)
			var spots: Array[Marker3D] = cache.locations.duplicate()
			var first: Marker3D = spots[start]
			spots[start] = spots[0]
			spots[0] = first
			cache.locations = spots
			cache.global_transform = first.global_transform
			layout.append("cache %s" % first.name)
	return layout


## Fisher-Yates with the run's generator; Array.shuffle would use the global one.
static func _deal(items: Array, rng: RandomNumberGenerator) -> void:
	for i: int in range(items.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held
