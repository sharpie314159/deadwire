class_name CyberwareGlyphs
extends RefCounted
## One glyph per implant, in the painter's 0..100 unit box. Returns false for an id with no
## glyph yet, so the builder can fall back to the slot glyph.



static func draw(id: StringName, p: IconPainter) -> bool:
	var a: Color = p.accent
	match id:
		&"adrenal_pump":
			IconMotifs.wave(p, Vector2(4, 62), Vector2(96, 62), 0.0, 1.0, a, 1.2)
			p.path(PackedVector2Array([Vector2(4, 62), Vector2(24, 62), Vector2(30, 46),
					Vector2(37, 80), Vector2(43, 56), Vector2(47, 62), Vector2(96, 62)]), false, a,
					1.6)
			p.shape(IconPainter.chamfer(38, 14, 24, 58, 4), 0.32)
			for i: int in 4:
				p.line(Vector2(42, 26 + i * 10), Vector2(50, 26 + i * 10), IconMotifs.NONE, 1.0)
			p.shape(IconPainter.rect(32, 8, 36, 6), 0.4)
			p.line(Vector2(50, 8), Vector2(50, 0))
			p.line(Vector2(42, 0), Vector2(58, 0))
			p.line(Vector2(50, 72), Vector2(50, 90))
			p.disc(Vector2(50, 94), 2.0, a)
		&"arc_knuckles":
			for i: int in 4:
				p.circle(Vector2(26 + i * 16, 56), 7.0, IconMotifs.NONE, -1.0, 0.25)
			p.shape(PackedVector2Array([Vector2(18, 64), Vector2(82, 64), Vector2(76, 82),
					Vector2(24, 82)]), 0.25)
			p.line(Vector2(30, 73), Vector2(70, 73), IconMotifs.NONE, 1.0)
			IconMotifs.bolt(p, Vector2(30, 26), 28, a)
			IconMotifs.bolt(p, Vector2(62, 22), 34, a)
			p.path(PackedVector2Array([Vector2(44, 40), Vector2(48, 30), Vector2(44, 24),
					Vector2(49, 14)]), false, a, 1.2)
			p.path(PackedVector2Array([Vector2(80, 44), Vector2(88, 36), Vector2(84, 30),
					Vector2(92, 22)]), false, a, 1.2)
		&"backup_heart":
			IconMotifs.heart(p, Vector2(40, 46), 56, 0.12, a)
			IconMotifs.heart(p, Vector2(56, 56), 62, 0.38)
			p.path(PackedVector2Array([Vector2(36, 56), Vector2(46, 56), Vector2(50, 46),
					Vector2(56, 66), Vector2(60, 56), Vector2(76, 56)]), false, Color.WHITE, 1.3)
			IconMotifs.plus(p, Vector2(84, 20), 7, a)
		&"ballast_frame":
			for i: int in 6:
				p.shape(IconPainter.chamfer(42, 8 + i * 13, 16, 9, 2), 0.3)
			p.line(Vector2(50, 4), Vector2(50, 90), IconMotifs.NONE, 1.0)
			for side: float in [-1.0, 1.0]:
				var x: float = 50 + side * 28
				p.line(Vector2(50, 34), Vector2(x, 34), a)
				p.shape(IconPainter.chamfer(x - 9, 36, 18, 24, 3), 0.35, a)
				p.line(Vector2(x - 5, 44), Vector2(x + 5, 44), a, 1.0)
				p.line(Vector2(x - 5, 50), Vector2(x + 5, 50), a, 1.0)
			IconMotifs.arrow(p, Vector2(50, 70), Vector2(50, 96), 6, a)
		&"ballistics_daemon":
			IconMotifs.chip(p, Vector2(50, 50), 52)
			IconMotifs.crosshair(p, Vector2(50, 50), 13, a)
			p.path(IconPainter.curve(Vector2(6, 92), Vector2(30, 60), Vector2(60, 30), Vector2(94, 8)), false,
					a, 1.0)
			IconMotifs.bullet(p, Vector2(86, 22), 14, 50, a)
		&"barter_daemon":
			IconMotifs.chip(p, Vector2(36, 54), 44)
			p.circle(Vector2(70, 34), 18, a, -1.0, 0.3)
			p.circle(Vector2(70, 34), 13, a, 1.0)
			p.line(Vector2(63, 42), Vector2(77, 26), a)
			p.disc(Vector2(64, 28), 2.4, a)
			p.disc(Vector2(76, 40), 2.4, a)
			p.disc(Vector2(36, 54), 4)
		&"coolant_loop":
			var loop: PackedVector2Array = IconPainter.chamfer(12, 18, 76, 64, 20)
			p.path(loop, true, IconMotifs.NONE, 6.0)
			p.path(loop, true, a, 1.4)
			IconMotifs.snowflake(p, Vector2(50, 50), 18, a)
			for at: Array in [[Vector2(50, 18), 0.0], [Vector2(50, 82), 180.0],
					[Vector2(12, 50), 270.0], [Vector2(88, 50), 90.0]]:
				IconMotifs.chevron(p, at[0], 8, float(at[1]), Color.WHITE, 1.4)
		&"gyro_stabilisers":
			p.path(IconPainter.ellipse(Vector2(50, 50), 40, 14), true)
			p.path(IconPainter.moved(IconPainter.ellipse(Vector2(50, 50), 40, 14), Vector2.ZERO, 60), true, a)
			p.path(IconPainter.moved(IconPainter.ellipse(Vector2(50, 50), 40, 14), Vector2.ZERO, -60), true, a)
			p.circle(Vector2(50, 50), 10, IconMotifs.NONE, -1.0, 0.4)
			p.disc(Vector2(50, 50), 4)
			p.line(Vector2(50, 4), Vector2(50, 96), IconMotifs.NONE, 1.0)
		&"hack_arc_jolt":
			IconMotifs.crosshair(p, Vector2(62, 62), 22)
			IconMotifs.bolt(p, Vector2(36, 34), 56, a, 0.45)
			p.arc(Vector2(62, 62), 30, 200, 250, a, 1.2)
			p.arc(Vector2(62, 62), 30, 20, 70, a, 1.2)
		&"hack_cold_boot":
			p.arc(Vector2(50, 54), 30, -60, 240)
			p.line(Vector2(50, 12), Vector2(50, 50))
			IconMotifs.snowflake(p, Vector2(50, 54), 14, a, 1.4)
			for at: Vector2 in [Vector2(14, 18), Vector2(86, 22), Vector2(84, 86)]:
				IconMotifs.spark(p, at, 5, a)
		&"hack_decoy":
			p.shape(PackedVector2Array([Vector2(50, 34), Vector2(64, 90), Vector2(36, 90)]), 0.25)
			p.line(Vector2(43, 62), Vector2(57, 62), IconMotifs.NONE, 1.0)
			p.line(Vector2(40, 76), Vector2(60, 76), IconMotifs.NONE, 1.0)
			p.disc(Vector2(50, 30), 5, a)
			for i: int in 3:
				var r: float = 14.0 + i * 11.0
				p.arc(Vector2(50, 30), r, 200, 250, a, 2.0 - i * 0.3)
				p.arc(Vector2(50, 30), r, -70, -20, a, 2.0 - i * 0.3)
		&"hack_feedback":
			var points: PackedVector2Array = []
			for i: int in 41:
				var t: float = i / 40.0
				var x: float = 4.0 + t * 92.0
				var y: float = 60.0 + sin(t * TAU * 4.0) * 5.0
				if i == 22:
					y = 6.0
				elif i == 23:
					y = 92.0
				points.append(Vector2(x, y))
			p.path(points, false, IconMotifs.NONE, 2.2)
			IconMotifs.spark(p, Vector2(28, 26), 8, a)
			IconMotifs.spark(p, Vector2(78, 28), 6, a)
			IconMotifs.spark(p, Vector2(70, 84), 5, a)
		&"hack_flashburn":
			IconMotifs.flame(p, Vector2(50, 54), 76)
			IconMotifs.spark(p, Vector2(20, 22), 6, a)
			IconMotifs.spark(p, Vector2(82, 30), 5, a)
		&"hack_ghost_ping":
			for i: int in 4:
				p.arc(Vector2(50, 86), 20.0 + i * 18.0, 200, 340, IconMotifs.NONE, 2.2 - i * 0.3)
			p.line(Vector2(50, 86), Vector2(86, 30), a, 1.4)
			for at: Vector2 in [Vector2(30, 44), Vector2(66, 32), Vector2(74, 60), Vector2(24, 66)]:
				p.circle(at, 4.5, a, 1.2)
				p.disc(at, 1.8, a)
		&"hack_lockdown":
			IconMotifs.planks(p, 10, 22, 80, 4)
			IconMotifs.padlock(p, Vector2(50, 54), 30)
		&"hack_pulse_wipe":
			p.disc(Vector2(50, 50), 7)
			for i: int in 3:
				p.circle(Vector2(50, 50), 16.0 + i * 12.0, a if i == 1 else IconMotifs.NONE, 1.6 - i * 0.3)
			for i: int in 8:
				var dir: Vector2 = Vector2.RIGHT.rotated(TAU * i / 8.0 + PI / 8.0)
				IconMotifs.arrow(p, Vector2(50, 50) + dir * 40, Vector2(50, 50) + dir * 50, 4, a, 1.4)
		&"heat_sink_weave":
			for i: int in 7:
				p.shape(IconPainter.rect(14 + i * 11, 40, 6, 46), 0.25)
			p.shape(IconPainter.rect(10, 84, 80, 8), 0.4)
			for i: int in 3:
				var pts: PackedVector2Array = []
				for j: int in 21:
					var t: float = j / 20.0
					pts.append(Vector2(24 + i * 22 + sin(t * TAU * 1.5) * 4.0, 34 - t * 28))
				p.path(pts, false, a, 1.4)
		&"holster_frame":
			var gun: PackedVector2Array = [Vector2(20, 30), Vector2(74, 30), Vector2(74, 40),
					Vector2(48, 40), Vector2(44, 46), Vector2(36, 46), Vector2(34, 66),
					Vector2(22, 66), Vector2(26, 40), Vector2(20, 40)]
			p.shape(IconPainter.moved(gun, Vector2(0, 4), -12), 0.3)
			p.shape(PackedVector2Array([Vector2(14, 52), Vector2(46, 52), Vector2(42, 92),
					Vector2(20, 92)]), 0.18, a)
			for i: int in 3:
				p.shape(IconPainter.chamfer(64, 56 + i * 12, 22, 8, 2), 0.6 if i < 2 else 0.1,
						a if i == 2 else IconMotifs.NONE)
		&"insulated_skin":
			p.shape(IconPainter.rect(8, 66, 84, 10), 0.3)
			p.shape(IconPainter.rect(8, 78, 84, 10), 0.15, a)
			p.arc(Vector2(50, 70), 38, 200, 340, a, 2.4)
			IconMotifs.bolt(p, Vector2(30, 18), 34)
			IconMotifs.bolt(p, Vector2(70, 16), 30)
			IconMotifs.spark(p, Vector2(40, 40), 5, Color.WHITE)
			IconMotifs.spark(p, Vector2(64, 38), 4, Color.WHITE)
		&"palm_launcher":
			var palm: PackedVector2Array = [Vector2(14, 92), Vector2(12, 60), Vector2(16, 44),
					Vector2(22, 44), Vector2(24, 58), Vector2(26, 30), Vector2(32, 30),
					Vector2(34, 54), Vector2(36, 26), Vector2(42, 26), Vector2(44, 54),
					Vector2(46, 32), Vector2(52, 32), Vector2(52, 66), Vector2(42, 92)]
			p.shape(palm, 0.25)
			p.circle(Vector2(32, 72), 5, a, 1.2)
			IconMotifs.grenade(p, Vector2(76, 30), 11, a)
			IconMotifs.speed_lines(p, 48, 44, 18, 3, a)
		&"piston_arms":
			p.shape(IconPainter.chamfer(6, 40, 34, 22, 4), 0.25)
			p.shape(IconPainter.rect(40, 44, 22, 14), 0.3)
			p.shape(IconPainter.rect(62, 47, 14, 8), 0.4, a)
			p.line(Vector2(14, 46), Vector2(30, 46), IconMotifs.NONE, 1.0)
			p.line(Vector2(14, 56), Vector2(30, 56), IconMotifs.NONE, 1.0)
			IconMotifs.burst(p, Vector2(84, 51), 6, 16, 8, a, 0.35)
			IconMotifs.speed_lines(p, 6, 70, 28, 3, a)
		&"rapid_pulse":
			p.circle(Vector2(36, 50), 26, IconMotifs.NONE, -1.0, 0.18)
			p.path(PackedVector2Array([Vector2(14, 50), Vector2(24, 50), Vector2(30, 34),
					Vector2(38, 68), Vector2(44, 44), Vector2(48, 50), Vector2(58, 50)]), false,
					Color.WHITE, 1.4)
			for i: int in 3:
				IconMotifs.chevron(p, Vector2(70 + i * 10, 50), 18, 0.0, a)
		&"razor_rails":
			p.shape(IconPainter.chamfer(8, 56, 56, 20, 5), 0.25)
			for i: int in 3:
				p.shape(PackedVector2Array([Vector2(16 + i * 12, 54), Vector2(92, 22 + i * 10),
						Vector2(30 + i * 12, 58)]), 0.3, a, 1.4)
			p.line(Vector2(16, 66), Vector2(56, 66), IconMotifs.NONE, 1.0)
		&"scavenger_daemon":
			IconMotifs.chip(p, Vector2(30, 34), 36)
			for i: int in 4:
				IconMotifs.bullet(p, Vector2(46 + i * 12, 92), 34, 0.0, a)
		&"scope_lens":
			p.circle(Vector2(50, 50), 40, IconMotifs.NONE, 1.2)
			p.circle(Vector2(50, 50), 30, IconMotifs.NONE, -1.0, 0.15)
			p.circle(Vector2(50, 50), 18, a, -1.0, 0.3)
			p.disc(Vector2(50, 50), 6, a)
			for i: int in 12:
				var dir: Vector2 = Vector2.RIGHT.rotated(TAU * i / 12.0)
				p.line(Vector2(50, 50) + dir * 33, Vector2(50, 50) + dir * 39, IconMotifs.NONE, 1.0)
			p.arc(Vector2(50, 50), 24, 200, 250, Color.WHITE, 1.4)
		&"servo_hands":
			p.shape(IconPainter.chamfer(22, 54, 40, 34, 6), 0.28)
			for i: int in 4:
				var x: float = 24 + i * 10
				p.shape(IconPainter.rect(x, 36, 7, 16), 0.3)
				p.shape(IconPainter.rect(x, 20 + i % 2 * 4, 7, 14), 0.3)
				p.disc(Vector2(x + 3.5, 52), 1.6, a)
			p.shape(IconPainter.moved(IconPainter.rect(62, 56, 8, 22), Vector2.ZERO, -35, Vector2(62, 70)), 0.3)
			IconMotifs.circular_arrow(p, Vector2(78, 26), 14, -40, 250, a)
			p.disc(Vector2(42, 70), 4, a)
		&"shock_boots":
			IconMotifs.boot(p, 26, 8, 1.6)
			for i: int in 3:
				p.arc(Vector2(50, 70), 22.0 + i * 12.0, 20, 160, a, 2.0 - i * 0.4)
		&"sniffer_daemon":
			p.circle(Vector2(42, 42), 26, IconMotifs.NONE, -1.0, 0.18)
			p.line(Vector2(60, 60), Vector2(88, 88), IconMotifs.NONE, 5.0)
			IconMotifs.spark(p, Vector2(42, 42), 12, a)
			IconMotifs.spark(p, Vector2(28, 30), 4, a)
			IconMotifs.spark(p, Vector2(54, 54), 3, a)
		&"spring_legs":
			p.shape(IconPainter.chamfer(36, 4, 22, 30, 4), 0.28)
			IconMotifs.coil(p, Vector2(47, 36), Vector2(47, 72), 11, 5, a)
			p.shape(PackedVector2Array([Vector2(38, 74), Vector2(56, 74), Vector2(74, 90),
					Vector2(74, 96), Vector2(34, 96)]), 0.28)
		&"subdermal_plating":
			var plates: Array[Vector2] = [Vector2(50, 22), Vector2(32, 32), Vector2(68, 32),
					Vector2(50, 42), Vector2(32, 52), Vector2(68, 52), Vector2(50, 62),
					Vector2(50, 82), Vector2(32, 72), Vector2(68, 72)]
			for i: int in plates.size():
				p.shape(IconPainter.regular(plates[i], 10.5, 6, 30), 0.38 if i % 3 == 0 else 0.15,
						a if i % 3 == 0 else IconMotifs.NONE, 1.6)
		&"tempo_governor":
			p.circle(Vector2(50, 50), 36, IconMotifs.NONE, -1.0, 0.15)
			for i: int in 12:
				var dir: Vector2 = Vector2.UP.rotated(TAU * i / 12.0)
				p.line(Vector2(50, 50) + dir * 29, Vector2(50, 50) + dir * (33 - i % 3 * 0.0),
						IconMotifs.NONE, 1.2)
			p.line(Vector2(50, 50), Vector2(50, 24), a)
			p.line(Vector2(50, 50), Vector2(66, 60), a)
			p.disc(Vector2(50, 50), 3.5, a)
			p.arc(Vector2(50, 50), 44, -80, 20, a, 1.2)
			p.arc(Vector2(50, 50), 44, 100, 200, a, 1.2)
		&"threat_overlay":
			for i: int in 4:
				p.line(Vector2(8 + i * 26, 10), Vector2(8 + i * 26, 90), IconMotifs.NONE, 0.8)
			IconMotifs.head(p, Vector2(56, 50), 54, a)
			p.path(IconPainter.chamfer(26, 22, 56, 60, 8), true, IconMotifs.NONE, 1.6)
			for corner: Vector2 in [Vector2(22, 18), Vector2(86, 18), Vector2(22, 86),
					Vector2(86, 86)]:
				p.disc(corner, 2.0)
		_:
			return false
	return true
