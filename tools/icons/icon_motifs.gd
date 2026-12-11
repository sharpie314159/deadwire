class_name IconMotifs
extends RefCounted
## Reusable pieces for the icon glyphs, in the painter's 0..100 unit box.

const NONE: Color = Color(0, 0, 0, 0)


static func bolt(p: IconPainter, centre: Vector2, size: float, tint: Color = NONE,
		alpha: float = 0.35) -> void:
	var s: float = size / 40.0
	var points: PackedVector2Array = [Vector2(6, -20), Vector2(-9, 3), Vector2(0, 3),
			Vector2(-6, 20), Vector2(10, -4), Vector2(1, -4), Vector2(6, -20)]
	var placed: PackedVector2Array = []
	for point: Vector2 in points:
		placed.append(centre + point * s)
	placed.remove_at(placed.size() - 1)
	p.shape(placed, alpha, tint)


static func chevron(p: IconPainter, centre: Vector2, size: float, turn_degrees: float = 0.0,
		tint: Color = NONE, stroke: float = -1.0) -> void:
	var points: PackedVector2Array = [Vector2(-size * 0.4, -size * 0.5), Vector2(size * 0.2, 0.0),
			Vector2(-size * 0.4, size * 0.5)]
	var turned: PackedVector2Array = []
	for point: Vector2 in points:
		turned.append(centre + point.rotated(deg_to_rad(turn_degrees)))
	p.path(turned, false, tint, stroke)


static func arrow(p: IconPainter, from: Vector2, to: Vector2, head: float = 7.0,
		tint: Color = NONE, stroke: float = -1.0) -> void:
	p.line(from, to, tint, stroke)
	var back: Vector2 = (from - to).normalized() * head
	p.path(PackedVector2Array([to + back.rotated(0.6), to, to + back.rotated(-0.6)]), false,
			tint, stroke)


static func plus(p: IconPainter, centre: Vector2, size: float, tint: Color = NONE,
		stroke: float = -1.0) -> void:
	p.line(centre + Vector2(-size, 0), centre + Vector2(size, 0), tint, stroke)
	p.line(centre + Vector2(0, -size), centre + Vector2(0, size), tint, stroke)


static func heart_points(centre: Vector2, size: float) -> PackedVector2Array:
	var s: float = size / 40.0
	var out: PackedVector2Array = []
	var left: PackedVector2Array = IconPainter.curve(Vector2(0, 18), Vector2(-22, 2),
			Vector2(-26, -18), Vector2(-12, -19))
	var top_left: PackedVector2Array = IconPainter.curve(Vector2(-12, -19), Vector2(-4, -20),
			Vector2(0, -12), Vector2(0, -9), 8)
	var top_right: PackedVector2Array = IconPainter.curve(Vector2(0, -9), Vector2(0, -12),
			Vector2(4, -20), Vector2(12, -19), 8)
	var right: PackedVector2Array = IconPainter.curve(Vector2(12, -19), Vector2(26, -18),
			Vector2(22, 2), Vector2(0, 18))
	for part: PackedVector2Array in [left, top_left, top_right, right]:
		for i: int in part.size() - 1:
			out.append(centre + part[i] * s)
	return out


static func heart(p: IconPainter, centre: Vector2, size: float, alpha: float = 0.35,
		tint: Color = NONE) -> void:
	p.shape(heart_points(centre, size), alpha, tint)


static func eye(p: IconPainter, centre: Vector2, w: float, h: float, tint: Color = NONE,
		iris: float = -1.0) -> void:
	var upper: PackedVector2Array = IconPainter.curve(centre + Vector2(-w, 0),
			centre + Vector2(-w * 0.45, -h * 1.3), centre + Vector2(w * 0.45, -h * 1.3),
			centre + Vector2(w, 0))
	var lower: PackedVector2Array = IconPainter.curve(centre + Vector2(w, 0),
			centre + Vector2(w * 0.45, h * 1.3), centre + Vector2(-w * 0.45, h * 1.3),
			centre + Vector2(-w, 0))
	var outline: PackedVector2Array = upper.duplicate()
	outline.append_array(lower.slice(1, lower.size() - 1))
	p.shape(outline, 0.18, tint)
	var r: float = h * 0.8 if iris < 0.0 else iris
	p.circle(centre, r, tint)
	p.disc(centre, r * 0.38, tint)


static func gear(p: IconPainter, centre: Vector2, radius: float, teeth: int = 8,
		tint: Color = NONE, alpha: float = 0.25) -> void:
	var out: PackedVector2Array = []
	for i: int in teeth:
		var a: float = TAU * i / teeth
		var half: float = PI / teeth
		for step: Array in [[-half * 0.95, 0.78], [-half * 0.45, 1.0], [half * 0.45, 1.0],
				[half * 0.95, 0.78]]:
			var angle: float = a + float(step[0])
			out.append(centre + Vector2(cos(angle), sin(angle)) * radius * float(step[1]))
	p.shape(out, alpha, tint)
	p.circle(centre, radius * 0.36, tint)


static func crosshair(p: IconPainter, centre: Vector2, radius: float, tint: Color = NONE,
		stroke: float = -1.0) -> void:
	p.circle(centre, radius, tint, stroke)
	for turn: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		p.line(centre + turn * radius * 0.45, centre + turn * radius * 1.35, tint, stroke)
	p.disc(centre, radius * 0.12, tint)


## A cartridge pointing along `turn_degrees` (0 = up).
static func bullet(p: IconPainter, base: Vector2, length: float, turn_degrees: float = 0.0,
		tint: Color = NONE) -> void:
	var w: float = length * 0.18
	var points: PackedVector2Array = [Vector2(-w, 0), Vector2(-w, -length * 0.6),
			Vector2(-w * 0.75, -length * 0.82), Vector2(0, -length), Vector2(w * 0.75,
			-length * 0.82), Vector2(w, -length * 0.6), Vector2(w, 0)]
	var turned: PackedVector2Array = []
	for point: Vector2 in points:
		turned.append(base + point.rotated(deg_to_rad(turn_degrees)))
	p.shape(turned, 0.3, tint)
	var band_a: Vector2 = base + Vector2(-w, -length * 0.6).rotated(deg_to_rad(turn_degrees))
	var band_b: Vector2 = base + Vector2(w, -length * 0.6).rotated(deg_to_rad(turn_degrees))
	p.line(band_a, band_b, tint, p.width * 0.6)


static func magazine(p: IconPainter, x: float, y: float, w: float, h: float,
		tint: Color = NONE) -> void:
	var body: PackedVector2Array = [Vector2(x, y), Vector2(x + w, y), Vector2(x + w + h * 0.12,
			y + h), Vector2(x + h * 0.12, y + h)]
	p.shape(body, 0.25, tint)
	for i: int in 3:
		var ry: float = y + 4.0 + i * 5.0
		p.line(Vector2(x + 4.0, ry), Vector2(x + w - 4.0, ry), tint, p.width * 0.5)
	p.line(Vector2(x + w * 0.2, y - 4.0), Vector2(x + w * 0.8, y - 4.0), tint)


static func grenade(p: IconPainter, centre: Vector2, radius: float, tint: Color = NONE) -> void:
	p.circle(centre, radius, tint, -1.0, 0.3)
	p.line(centre + Vector2(-radius * 0.7, 0), centre + Vector2(radius * 0.7, 0), tint,
			p.width * 0.5)
	p.line(centre + Vector2(0, -radius * 0.7), centre + Vector2(0, radius * 0.7), tint,
			p.width * 0.5)
	var cap: PackedVector2Array = IconPainter.rect(centre.x - radius * 0.35,
			centre.y - radius * 1.45, radius * 0.7, radius * 0.45)
	p.shape(cap, 0.4, tint)
	p.arc(centre + Vector2(radius * 0.7, -radius * 1.25), radius * 0.35, 180.0, 450.0, tint,
			p.width * 0.6)


static func shield_points(centre: Vector2, w: float, h: float) -> PackedVector2Array:
	var top: float = centre.y - h * 0.5
	var out: PackedVector2Array = [Vector2(centre.x, top), Vector2(centre.x + w * 0.5,
			top + h * 0.12)]
	out.append_array(IconPainter.curve(Vector2(centre.x + w * 0.5, top + h * 0.12),
			Vector2(centre.x + w * 0.5, top + h * 0.6), Vector2(centre.x + w * 0.2,
			top + h * 0.85), Vector2(centre.x, top + h), 12).slice(1))
	out.append_array(IconPainter.curve(Vector2(centre.x, top + h), Vector2(centre.x - w * 0.2,
			top + h * 0.85), Vector2(centre.x - w * 0.5, top + h * 0.6),
			Vector2(centre.x - w * 0.5, top + h * 0.12), 12).slice(1))
	return out


static func shield(p: IconPainter, centre: Vector2, w: float, h: float, alpha: float = 0.25,
		tint: Color = NONE) -> void:
	p.shape(shield_points(centre, w, h), alpha, tint)


## An integrated circuit seen from above, pins on every side.
static func chip(p: IconPainter, centre: Vector2, size: float, tint: Color = NONE) -> void:
	var half: float = size * 0.5
	p.shape(IconPainter.chamfer(centre.x - half, centre.y - half, size, size, size * 0.12), 0.18,
			tint)
	for i: int in 4:
		var offset: float = lerpf(-half * 0.6, half * 0.6, i / 3.0)
		for side: Vector2 in [Vector2.UP, Vector2.DOWN]:
			p.line(centre + Vector2(offset, side.y * half), centre + Vector2(offset,
					side.y * (half + 6.0)), tint, p.width * 0.6)
		for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT]:
			p.line(centre + Vector2(side.x * half, offset), centre + Vector2(side.x * (half + 6.0),
					offset), tint, p.width * 0.6)
	p.path(IconPainter.rect(centre.x - half * 0.6, centre.y - half * 0.6, size * 0.6,
			size * 0.6), true, tint, p.width * 0.45)


static func footprint(p: IconPainter, centre: Vector2, size: float, turn_degrees: float = 0.0,
		tint: Color = NONE) -> void:
	var s: float = size / 30.0
	var sole: PackedVector2Array = IconPainter.ellipse(Vector2.ZERO, 6.0 * s, 11.0 * s)
	var heel: PackedVector2Array = IconPainter.ellipse(Vector2(0, 16.0 * s), 4.5 * s, 5.0 * s)
	var a: float = deg_to_rad(turn_degrees)
	var placed: PackedVector2Array = []
	for point: Vector2 in sole:
		placed.append(centre + point.rotated(a))
	p.shape(placed, 0.3, tint, p.width * 0.7)
	placed.clear()
	for point: Vector2 in heel:
		placed.append(centre + point.rotated(a))
	p.shape(placed, 0.3, tint, p.width * 0.7)


static func boot(p: IconPainter, x: float, y: float, s: float, tint: Color = NONE) -> void:
	var points: PackedVector2Array = [Vector2(0, 0), Vector2(14, 0), Vector2(14, 22),
			Vector2(30, 28), Vector2(32, 36), Vector2(0, 36)]
	var placed: PackedVector2Array = []
	for point: Vector2 in points:
		placed.append(Vector2(x, y) + point * s)
	p.shape(placed, 0.28, tint)
	p.line(Vector2(x, y + 30.0 * s), Vector2(x + 32.0 * s, y + 30.0 * s), tint, p.width * 0.6)
	for i: int in 3:
		p.line(Vector2(x + 3.0 * s, y + (6.0 + i * 5.0) * s), Vector2(x + 11.0 * s,
				y + (6.0 + i * 5.0) * s), tint, p.width * 0.45)


static func coil(p: IconPainter, top: Vector2, bottom: Vector2, radius: float, turns: int = 5,
		tint: Color = NONE) -> void:
	var points: PackedVector2Array = []
	var steps: int = turns * 16
	for i: int in steps + 1:
		var t: float = float(i) / steps
		var a: float = t * TAU * turns
		points.append(top.lerp(bottom, t) + Vector2(cos(a) * radius, sin(a) * radius * 0.25))
	p.path(points, false, tint)


static func card(p: IconPainter, centre: Vector2, w: float, h: float, turn_degrees: float,
		tint: Color = NONE, alpha: float = 0.22) -> void:
	var points: PackedVector2Array = IconPainter.chamfer(centre.x - w * 0.5, centre.y - h * 0.5,
			w, h, w * 0.12)
	p.shape(IconPainter.moved(points, Vector2.ZERO, turn_degrees, centre), alpha, tint)


static func circular_arrow(p: IconPainter, centre: Vector2, radius: float,
		from_degrees: float = -60.0, to_degrees: float = 220.0, tint: Color = NONE) -> void:
	p.arc(centre, radius, from_degrees, to_degrees, tint)
	var end: float = deg_to_rad(to_degrees)
	var tip: Vector2 = centre + Vector2(cos(end), sin(end)) * radius
	var tangent: Vector2 = Vector2(-sin(end), cos(end))
	var normal: Vector2 = Vector2(cos(end), sin(end))
	p.path(PackedVector2Array([tip - tangent * 6.0 + normal * 5.0, tip + tangent * 2.0,
			tip - tangent * 6.0 - normal * 5.0]), false, tint)


static func wave(p: IconPainter, from: Vector2, to: Vector2, amplitude: float,
		cycles: float, tint: Color = NONE, stroke: float = -1.0) -> void:
	var points: PackedVector2Array = []
	for i: int in 61:
		var t: float = i / 60.0
		points.append(from.lerp(to, t) + Vector2(0, sin(t * TAU * cycles) * amplitude))
	p.path(points, false, tint, stroke)


static func flame(p: IconPainter, centre: Vector2, size: float, tint: Color = NONE) -> void:
	var s: float = size / 40.0
	var outer: PackedVector2Array = IconPainter.curve(Vector2(0, 20), Vector2(-20, 18),
			Vector2(-16, -4), Vector2(-4, -22))
	outer.append_array(IconPainter.curve(Vector2(-4, -22), Vector2(-2, -8), Vector2(6, -10),
			Vector2(8, -16)).slice(1))
	outer.append_array(IconPainter.curve(Vector2(8, -16), Vector2(20, -2), Vector2(18, 18),
			Vector2(0, 20)).slice(1, -1))
	var placed: PackedVector2Array = []
	for point: Vector2 in outer:
		placed.append(centre + point * s)
	p.shape(placed, 0.35, tint)
	var inner: PackedVector2Array = IconPainter.curve(Vector2(0, 16), Vector2(-9, 14),
			Vector2(-6, 2), Vector2(0, -6))
	inner.append_array(IconPainter.curve(Vector2(0, -6), Vector2(6, 2), Vector2(9, 14),
			Vector2(0, 16)).slice(1, -1))
	placed.clear()
	for point: Vector2 in inner:
		placed.append(centre + point * s)
	p.shape(placed, 0.5, p.accent, p.width * 0.6)


static func snowflake(p: IconPainter, centre: Vector2, radius: float, tint: Color = NONE,
		stroke: float = -1.0) -> void:
	for i: int in 6:
		var dir: Vector2 = Vector2.UP.rotated(TAU * i / 6.0)
		p.line(centre, centre + dir * radius, tint, stroke)
		var mid: Vector2 = centre + dir * radius * 0.6
		p.line(mid, mid + dir.rotated(0.7) * radius * 0.28, tint, stroke)
		p.line(mid, mid + dir.rotated(-0.7) * radius * 0.28, tint, stroke)


## The electrical earth symbol.
static func earth(p: IconPainter, top: Vector2, size: float, tint: Color = NONE) -> void:
	p.line(top, top + Vector2(0, size * 0.5), tint)
	for i: int in 3:
		var half: float = size * (0.5 - i * 0.16)
		var y: float = top.y + size * (0.5 + i * 0.18)
		p.line(Vector2(top.x - half, y), Vector2(top.x + half, y), tint)


static func planks(p: IconPainter, x: float, y: float, w: float, count: int, tint: Color = NONE
		) -> void:
	for i: int in count:
		var py: float = y + i * 11.0
		var tilt: float = 3.0 if i % 2 == 0 else -3.0
		var board: PackedVector2Array = [Vector2(x, py - tilt), Vector2(x + w, py + tilt),
				Vector2(x + w, py + tilt + 8.0), Vector2(x, py - tilt + 8.0)]
		p.shape(board, 0.25, tint, p.width * 0.8)
		p.disc(Vector2(x + 5.0, py - tilt + 4.0), 1.2, tint)
		p.disc(Vector2(x + w - 5.0, py + tilt + 4.0), 1.2, tint)


static func padlock(p: IconPainter, centre: Vector2, size: float, tint: Color = NONE) -> void:
	var half: float = size * 0.5
	p.shape(IconPainter.chamfer(centre.x - half, centre.y - half * 0.3, size, size * 0.75,
			size * 0.1), 0.3, tint)
	p.arc(centre + Vector2(0, -half * 0.3), half * 0.62, 180.0, 360.0, tint)
	p.disc(centre + Vector2(0, half * 0.2), size * 0.08, tint)
	p.line(centre + Vector2(0, half * 0.25), centre + Vector2(0, half * 0.5), tint)


static func speed_lines(p: IconPainter, x: float, y: float, length: float, count: int = 3,
		tint: Color = NONE) -> void:
	for i: int in count:
		var shrink: float = length * (1.0 - 0.25 * (i % 2))
		p.line(Vector2(x + length - shrink, y + i * 7.0), Vector2(x + length, y + i * 7.0), tint,
				p.width * 0.6)


static func burst(p: IconPainter, centre: Vector2, inner: float, outer: float, spikes: int = 8,
		tint: Color = NONE, alpha: float = 0.3) -> void:
	var points: PackedVector2Array = []
	for i: int in spikes * 2:
		var r: float = outer if i % 2 == 0 else inner
		var a: float = PI * i / spikes - PI * 0.5
		points.append(centre + Vector2(cos(a), sin(a)) * r)
	p.shape(points, alpha, tint)


static func spark(p: IconPainter, centre: Vector2, size: float, tint: Color = NONE) -> void:
	var points: PackedVector2Array = [centre + Vector2(0, -size),
			centre + Vector2(size * 0.22, -size * 0.22), centre + Vector2(size, 0),
			centre + Vector2(size * 0.22, size * 0.22), centre + Vector2(0, size),
			centre + Vector2(-size * 0.22, size * 0.22), centre + Vector2(-size, 0),
			centre + Vector2(-size * 0.22, -size * 0.22)]
	p.shape(points, 0.6, tint, p.width * 0.5)


## A head in profile facing right, for headshot icons.
static func head(p: IconPainter, centre: Vector2, size: float, tint: Color = NONE) -> void:
	var s: float = size / 40.0
	var points: PackedVector2Array = IconPainter.curve(Vector2(-6, 22), Vector2(-20, 10),
			Vector2(-22, -20), Vector2(0, -22))
	points.append_array(IconPainter.curve(Vector2(0, -22), Vector2(14, -22), Vector2(18, -10),
			Vector2(16, -2)).slice(1))
	points.append_array(PackedVector2Array([Vector2(21, 7), Vector2(16, 8), Vector2(16, 14),
			Vector2(10, 16), Vector2(8, 22)]))
	var placed: PackedVector2Array = []
	for point: Vector2 in points:
		placed.append(centre + point * s)
	p.shape(placed, 0.22, tint)


## Roman-numeral pips for second and third ranks.
static func rank(p: IconPainter, count: int, tint: Color = NONE) -> void:
	for i: int in count:
		var x: float = 92.0 - i * 7.0
		p.line(Vector2(x, 82), Vector2(x, 96), tint, p.width * 0.9)
