class_name Hud
extends Control
## Health, ammunition, round, points and prompts for the local player. Only listens.

const MARKER_SECONDS: float = 0.12
const ANNOUNCE_SECONDS: float = 2.5
const KILL_COLOUR: Color = Color(1.0, 0.23, 0.19)

@onready var _health_label: Label = %HealthLabel
@onready var _ammo_label: Label = %AmmoLabel
@onready var _reload_label: Label = %ReloadLabel
@onready var _hit_marker: Label = %HitMarker
@onready var _hurt_tint: ColorRect = %HurtTint
@onready var _round_label: Label = %HudRoundLabel
@onready var _points_label: Label = %PointsLabel
@onready var _prompt_label: Label = %PromptLabel
@onready var _crosshair: ColorRect = %Crosshair
@onready var _timer_label: Label = %TimerLabel

const RETICLE_COLOURS: Array[Color] = [
	Color(1.0, 0.2, 0.2), Color(0.3, 1.0, 0.4), Color(0.2, 0.9, 1.0), Color(1.0, 0.3, 0.9)]

## Which device's button names the prompts use.
var gamepad: bool = false:
	set(value):
		gamepad = value
		if _player != null:
			_on_prompt_changed(_player.interactor.prompt)

var _player: PlayerSim
var _marker_left: float = 0.0
var _ammo_text: String = ""
var _element_text: String = ""
var _reticle: ColorRect
var _grenades: int = 0
var _banner: Label
var _banner_left: float = 0.0


func _ready() -> void:
	_banner = Label.new()
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_theme_font_size_override(&"font_size", 34)
	_banner.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_banner.offset_top = 110.0
	_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner.hide()
	add_child(_banner)
	Events.announced.connect(_on_announced)
	Events.damage_dealt.connect(_on_damage_dealt)
	Events.round_started.connect(_on_round_started)
	Events.course_timed.connect(_on_course_timed)


func bind(player: PlayerSim, economy: Economy, show_combat: bool) -> void:
	_player = player
	_round_label.text = ""
	_timer_label.text = ""
	_points_label.visible = economy.enabled
	_ammo_label.visible = show_combat
	_health_label.visible = show_combat
	if economy.enabled:
		economy.points_changed.connect(_on_points_changed)
		_on_points_changed(player.net_id, economy.get_points(player.net_id))
	player.interactor.prompt_changed.connect(_on_prompt_changed)
	_on_prompt_changed(player.interactor.prompt)
	player.health.changed.connect(_on_health_changed)
	player.weapons.ammo_changed.connect(_on_ammo_changed)
	player.inventory.weapon_changed.connect(_show_element)
	_show_element(player.inventory.current())
	player.inventory.grenades_changed.connect(_on_grenades_changed)
	_grenades = player.inventory.grenades
	player.weapons.reload_started.connect(_on_reload_started)
	player.weapons.reload_ended.connect(_reload_label.hide)
	_on_health_changed(player.health.current, player.health.maximum())
	var state: WeaponState = player.inventory.current()
	if state != null:
		_on_ammo_changed(state.ammo, state.reserve)


func _process(delta: float) -> void:
	_update_reticle()
	_marker_left = maxf(_marker_left - delta, 0.0)
	_hit_marker.visible = _marker_left > 0.0
	_banner_left = maxf(_banner_left - delta, 0.0)
	_banner.visible = _banner_left > 0.0


func _on_announced(text: String) -> void:
	_banner.text = text
	_banner_left = maxf(ANNOUNCE_SECONDS, text.length() * 0.07)


## In third person the shot comes from the player, not the camera: the crosshair is
## drawn where it will actually land. A point of INF centres it.
func aim_at(on_screen: Vector2) -> void:
	var centre: Vector2 = (size - _crosshair.size) / 2.0
	_crosshair.position = centre if on_screen == Vector2.INF else on_screen - _crosshair.size / 2.0


## The gun's sights replace the crosshair.
func set_aiming(aiming: bool) -> void:
	_crosshair.visible = not aiming


func _on_health_changed(current: float, maximum: float) -> void:
	_health_label.text = "HP %d" % ceili(current)
	_hurt_tint.color.a = 0.35 * (1.0 - current / maximum)


func _on_course_timed(seconds: float, best: float) -> void:
	_timer_label.text = "%.2f s" % seconds
	if best > 0.0:
		_timer_label.text += "   best %.2f s" % best


func _on_round_started(round_number: int) -> void:
	_round_label.text = "Round %d" % round_number


func _on_points_changed(player_id: int, points: int) -> void:
	if player_id == _player.net_id:
		_points_label.text = str(points)


func _on_prompt_changed(text: String) -> void:
	_prompt_label.text = text.replace(
			"{interact}", "[%s]" % InputGlyphs.label(&"interact", gamepad))


func _on_ammo_changed(ammo: int, reserve: int) -> void:
	_ammo_text = "%d / %d" % [ammo, reserve]
	_show_ammo()


func _on_grenades_changed(count: int) -> void:
	_grenades = count
	_show_ammo()


## The element loaded, coloured to match.
func _show_element(state: WeaponState) -> void:
	var element: ElementSubtypeData = null if state == null else state.weapon.element
	_element_text = "" if element == null else "%s   " % element.display_name.to_upper()
	_ammo_label.modulate = Color.WHITE if element == null else element.element.colour
	_show_ammo()


## A dot in the chosen colour while aiming through an optic.
func _update_reticle() -> void:
	if _reticle == null:
		_reticle = ColorRect.new()
		_reticle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_reticle.size = Vector2(4.0, 4.0)
		add_child(_reticle)
	var state: WeaponState = null if _player == null else _player.inventory.current()
	var weapon: ResolvedWeapon = null if state == null else state.weapon
	var shown: bool = WeaponAssembler.optic(weapon) != null and _player.weapons.aim_amount > 0.85
	_reticle.visible = shown
	if shown:
		_reticle.color = RETICLE_COLOURS[weapon.reticle % RETICLE_COLOURS.size()]
		_reticle.position = (size - _reticle.size) / 2.0


func _show_ammo() -> void:
	_ammo_label.text = "%s%s   G %d" % [_element_text, _ammo_text, _grenades]


func _on_reload_started(_seconds: float) -> void:
	_reload_label.show()


func _on_damage_dealt(attacker_id: int, _victim_id: int, _zone: StringName, killed: bool) -> void:
	if _player == null or attacker_id != _player.net_id:
		return
	_marker_left = MARKER_SECONDS
	var kill: Color = Color.YELLOW if Settings.colour_safe else KILL_COLOUR
	_hit_marker.modulate = kill if killed else Color.WHITE
