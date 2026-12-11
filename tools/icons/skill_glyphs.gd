class_name SkillGlyphs
extends RefCounted
## One glyph per skill node, in the painter's 0..100 unit box. Returns false for an id with
## no glyph yet, so the builder can draw a stand-in. Ranked nodes (ids ending in 2) reuse
## their first rank's glyph; the builder adds the rank pips.

const NONE: Color = Color(0, 0, 0, 0)


static func draw(id: StringName, p: IconPainter) -> bool:
	var key: String = String(id)
	if key.ends_with("2") and key != "tink_ammo2":
		key = key.left(key.length() - 1)
	var a: Color = p.accent
	var w: Color = Color.WHITE
	match key:
		# ---- marksman ---------------------------------------------------------------
		"aim_ads":
			IconMotifs.crosshair(p, Vector2(58, 50), 26)
			IconMotifs.speed_lines(p, 4, 36, 26, 4, a)
			p.arc(Vector2(58, 50), 36, 280, 340, a, 1.4)
		"aim_choice_hit":
			IconMotifs.bullet(p, Vector2(50, 70), 52)
			for i: int in 3:
				IconMotifs.chevron(p, Vector2(50, 76 + i * 8), 14, 90.0, a, 1.6)
			IconMotifs.burst(p, Vector2(50, 12), 4, 9, 6, a, 0.4)
		"aim_choice_rate":
			p.path(IconPainter.curve(Vector2(30, 24), Vector2(30, 60), Vector2(44, 76),
					Vector2(60, 76)), false, NONE, 3.4)
			p.shape(IconPainter.chamfer(22, 12, 48, 14, 3), 0.25)
			p.path(IconPainter.curve(Vector2(46, 26), Vector2(34, 44), Vector2(42, 60),
					Vector2(56, 56)), false, NONE, 1.4)
			for i: int in 3:
				IconMotifs.chevron(p, Vector2(70 + i * 9, 42), 14, 0.0, a)
		"aim_dead":
			for i: int in 3:
				p.circle(Vector2(50, 54), 34.0 - i * 11.0, NONE if i != 1 else a, 1.8)
			p.disc(Vector2(50, 54), 5, a)
			IconMotifs.circular_arrow(p, Vector2(50, 54), 44, 200, 330, w)
			IconMotifs.bullet(p, Vector2(82, 30), 16, 40, a)
		"aim_hands":
			p.path(PackedVector2Array([Vector2(8, 22), Vector2(92, 46)]), false, NONE, 1.2)
			p.path(PackedVector2Array([Vector2(8, 78), Vector2(92, 54)]), false, NONE, 1.2)
			p.fill(PackedVector2Array([Vector2(8, 22), Vector2(92, 46), Vector2(92, 54),
					Vector2(8, 78)]), 0.15)
			for i: int in 4:
				var x: float = 30 + i * 18
				var spread: float = 22.0 - i * 6.0
				p.disc(Vector2(x, 50 - spread * 0.4), 2.2, a)
				p.disc(Vector2(x, 50 + spread * 0.3), 2.2, a)
			IconMotifs.crosshair(p, Vector2(86, 50), 9, a, 1.4)
		"aim_head":
			IconMotifs.head(p, Vector2(42, 52), 70)
			IconMotifs.crosshair(p, Vector2(44, 34), 14, a, 1.8)
		"aim_mags":
			IconMotifs.magazine(p, 22, 24, 30, 60)
			IconMotifs.magazine(p, 40, 30, 30, 60, a)
			IconMotifs.plus(p, Vector2(82, 20), 8, a)
		"aim_range":
			IconMotifs.bullet(p, Vector2(16, 60), 22, 90.0)
			for i: int in 7:
				p.line(Vector2(38 + i * 7, 52), Vector2(41 + i * 7, 52), a, 1.4)
			for i: int in 3:
				p.circle(Vector2(88, 52), 10.0 - i * 3.5, a if i == 1 else NONE, 1.4)
			p.arc(Vector2(50, 52), 46, 200, 340, NONE, 1.0)
		"aim_recoil":
			p.shape(PackedVector2Array([Vector2(10, 52), Vector2(66, 52), Vector2(66, 60),
					Vector2(40, 60), Vector2(36, 76), Vector2(24, 76), Vector2(26, 60),
					Vector2(10, 60)]), 0.28)
			IconMotifs.circular_arrow(p, Vector2(40, 52), 26, 170, 250, a)
			p.shape(IconPainter.chamfer(74, 30, 14, 52, 3), 0.35, a)
			p.line(Vector2(66, 56), Vector2(74, 56), a)
		"aim_reload":
			IconMotifs.magazine(p, 36, 30, 28, 46)
			IconMotifs.circular_arrow(p, Vector2(50, 52), 38, -50, 230, a)
		"aim_side":
			p.shape(IconPainter.chamfer(8, 38, 84, 24, 6), 0.18)
			p.shape(IconPainter.chamfer(36, 42, 28, 16, 4), 0.25, a)
			p.disc(Vector2(50, 50), 4, a)
			p.line(Vector2(42, 34), Vector2(42, 66), NONE, 1.2)
			p.line(Vector2(58, 34), Vector2(58, 66), NONE, 1.2)
			IconMotifs.arrow(p, Vector2(24, 80), Vector2(8, 80), 5, a, 1.4)
			IconMotifs.arrow(p, Vector2(76, 80), Vector2(92, 80), 5, a, 1.4)
		# ---- survivor ---------------------------------------------------------------
		"live_arc":
			IconMotifs.bolt(p, Vector2(50, 28), 46, a)
			IconMotifs.earth(p, Vector2(50, 52), 44)
		"live_blast":
			IconMotifs.burst(p, Vector2(36, 40), 14, 30, 10, a, 0.3)
			IconMotifs.shield(p, Vector2(62, 58), 40, 50, 0.35)
		"live_breath":
			IconMotifs.heart(p, Vector2(50, 44), 64, 0.25)
			p.path(PackedVector2Array([Vector2(4, 74), Vector2(36, 74), Vector2(42, 60),
					Vector2(48, 88), Vector2(54, 66), Vector2(58, 74), Vector2(96, 74)]), false, a,
					1.8)
		"live_choice_fast":
			IconMotifs.footprint(p, Vector2(42, 62), 26, -12)
			IconMotifs.footprint(p, Vector2(66, 34), 26, 12)
			IconMotifs.speed_lines(p, 4, 38, 22, 3, a)
		"live_choice_wall":
			for row: int in 5:
				var offset: float = 0.0 if row % 2 == 0 else 10.0
				for col: int in 4:
					var x: float = 10 + offset + col * 20
					if x + 18 > 92:
						continue
					p.shape(IconPainter.rect(x, 14 + row * 15, 18, 12), 0.3 if (row + col) % 3 == 0
							else 0.12, a if (row + col) % 3 == 0 else NONE, 1.4)
		"live_knife":
			p.shape(PackedVector2Array([Vector2(14, 86), Vector2(68, 20), Vector2(78, 14),
					Vector2(76, 26), Vector2(24, 92)]), 0.3)
			p.line(Vector2(22, 80), Vector2(66, 26), w, 0.8)
			p.shape(IconPainter.moved(IconPainter.rect(6, 82, 18, 8), Vector2.ZERO, -50,
					Vector2(15, 86)), 0.4, a)
			IconMotifs.spark(p, Vector2(78, 14), 7, w)
			IconMotifs.spark(p, Vector2(44, 50), 4, a)
		"live_nade":
			p.path(IconPainter.curve(Vector2(4, 40), Vector2(30, 70), Vector2(70, 70),
					Vector2(96, 40)), false, a, 4.0)
			for i: int in 3:
				IconMotifs.grenade(p, Vector2(26 + i * 24, 66 - (8 if i == 1 else 0)), 10)
		"live_plank":
			IconMotifs.planks(p, 10, 26, 64, 4)
			IconMotifs.plus(p, Vector2(84, 76), 9, a)
		"live_regen":
			for i: int in 3:
				var y: float = 30 + i * 16
				p.path(IconPainter.curve(Vector2(6, y), Vector2(40, y - 10), Vector2(60, y + 10),
						Vector2(76 - i * 8, y)), false, NONE, 2.4 - i * 0.4)
			p.arc(Vector2(72, 24), 8, 90, 360, NONE, 2.0)
			IconMotifs.plus(p, Vector2(80, 76), 10, a)
		"live_tough":
			IconMotifs.shield(p, Vector2(50, 50), 72, 84, 0.12)
			IconMotifs.shield(p, Vector2(50, 52), 52, 62, 0.25, a)
			IconMotifs.plus(p, Vector2(50, 50), 10)
		# ---- runner -----------------------------------------------------------------
		"run_choice_air":
			p.path(IconPainter.curve(Vector2(28, 90), Vector2(20, 50), Vector2(50, 18),
					Vector2(84, 8)), false, NONE, 2.0)
			for i: int in 6:
				var t: float = 0.25 + i * 0.12
				var base: Vector2 = Vector2(lerpf(28, 84, t), lerpf(90, 8, t))
				p.line(base, base + Vector2(-16, 4), a, 1.2)
				p.line(base, base + Vector2(10, 12), a, 1.2)
			IconMotifs.arrow(p, Vector2(70, 60), Vector2(70, 30), 6, w, 1.6)
		"run_choice_ground":
			IconMotifs.boot(p, 20, 14, 1.7, NONE)
			p.shape(IconPainter.rect(12, 82, 76, 6), 0.4, a)
			for i: int in 3:
				IconMotifs.chevron(p, Vector2(84, 20 + i * 10), 12, 90.0, a, 1.6)
		"run_dodge":
			for i: int in 3:
				var x: float = 22 + i * 18
				var tint: Color = Color(p.color, 0.3 + i * 0.35)
				p.circle(Vector2(x, 24), 7, tint, 1.6)
				p.path(PackedVector2Array([Vector2(x, 32), Vector2(x - 2, 58), Vector2(x - 10, 80)]),
						false, tint, 1.8)
				p.line(Vector2(x - 2, 58), Vector2(x + 8, 78), tint, 1.8)
				p.line(Vector2(x - 10, 42), Vector2(x + 10, 44), tint, 1.8)
			IconMotifs.arrow(p, Vector2(64, 90), Vector2(96, 90), 6, a)
		"run_legs":
			p.shape(PackedVector2Array([Vector2(30, 6), Vector2(50, 6), Vector2(54, 48),
					Vector2(48, 82), Vector2(62, 92), Vector2(30, 92), Vector2(34, 50)]), 0.22)
			p.shape(IconPainter.chamfer(68, 20, 18, 64, 3), 0.1, a)
			for i: int in 5:
				p.shape(IconPainter.rect(71, 70 - i * 12, 12, 8), 0.6, a, 1.0)
			IconMotifs.bolt(p, Vector2(76, 10), 16, w, 0.5)
		"run_low":
			p.shape(IconPainter.rect(8, 22, 84, 8), 0.3, a)
			p.circle(Vector2(30, 48), 7)
			p.path(PackedVector2Array([Vector2(36, 52), Vector2(60, 58), Vector2(66, 76),
					Vector2(82, 80)]), false)
			p.path(PackedVector2Array([Vector2(52, 58), Vector2(44, 80), Vector2(30, 82)]))
			IconMotifs.speed_lines(p, 4, 66, 18, 3, a)
		"run_pace":
			for i: int in 3:
				IconMotifs.chevron(p, Vector2(30 + i * 20, 50), 40, 0.0,
						Color(p.color, 0.45 + i * 0.27), 3.0)
			p.line(Vector2(8, 82), Vector2(92, 82), a, 1.2)
		"run_pound":
			IconMotifs.arrow(p, Vector2(50, 6), Vector2(50, 58), 10)
			p.line(Vector2(8, 72), Vector2(92, 72), NONE, 2.4)
			for i: int in 3:
				p.arc(Vector2(50, 72), 14.0 + i * 12.0, 200, 340, a, 2.0 - i * 0.4)
			for x: float in [20.0, 80.0]:
				p.path(PackedVector2Array([Vector2(x - 6, 92), Vector2(x, 80), Vector2(x + 6, 92)]),
						false, a, 1.4)
		"run_slide":
			p.circle(Vector2(78, 40), 7)
			p.path(PackedVector2Array([Vector2(72, 48), Vector2(46, 62), Vector2(18, 64)]))
			p.line(Vector2(60, 54), Vector2(76, 66))
			p.line(Vector2(4, 74), Vector2(96, 74), a, 1.4)
			for i: int in 4:
				p.line(Vector2(6 + i * 8, 80 + i % 2 * 4), Vector2(30 + i * 8, 80 + i % 2 * 4), a,
						0.8)
		"run_spring":
			IconMotifs.coil(p, Vector2(50, 40), Vector2(50, 84), 20, 5)
			p.shape(IconPainter.rect(24, 86, 52, 6), 0.4)
			IconMotifs.arrow(p, Vector2(50, 34), Vector2(50, 4), 8, a)
		"run_stride":
			IconMotifs.footprint(p, Vector2(18, 70), 22, 80)
			IconMotifs.footprint(p, Vector2(84, 70), 22, 80)
			p.path(IconPainter.curve(Vector2(26, 58), Vector2(40, 20), Vector2(62, 20),
					Vector2(76, 58)), false, a, 1.4)
			for i: int in 5:
				p.disc(Vector2(34 + i * 8, 86), 1.4, a)
		"run_tactical":
			IconMotifs.chevron(p, Vector2(30, 50), 46, 0.0, NONE, 3.4)
			IconMotifs.chevron(p, Vector2(52, 50), 46, 0.0, NONE, 3.4)
			IconMotifs.burst(p, Vector2(80, 50), 6, 16, 8, a, 0.4)
		"run_wake":
			IconMotifs.arrow(p, Vector2(30, 50), Vector2(94, 50), 9)
			for i: int in 3:
				var r: float = 10.0 + i * 8.0
				p.arc(Vector2(26 - i * 6, 50), r, 100, 260, a, 2.0 - i * 0.4)
			IconMotifs.spark(p, Vector2(12, 20), 5, a)
			IconMotifs.spark(p, Vector2(14, 82), 4, a)
		# ---- seeker -----------------------------------------------------------------
		"seek_card":
			IconMotifs.card(p, Vector2(40, 52), 36, 52, -14, NONE, 0.12)
			IconMotifs.card(p, Vector2(50, 50), 36, 52, -4, NONE, 0.16)
			IconMotifs.card(p, Vector2(60, 48), 36, 52, 8, a, 0.25)
			IconMotifs.spark(p, Vector2(60, 48), 10, w)
		"seek_choice_hoard":
			p.shape(IconPainter.chamfer(12, 50, 76, 40, 4), 0.25)
			p.line(Vector2(12, 62), Vector2(88, 62), NONE, 1.2)
			for i: int in 5:
				IconMotifs.bullet(p, Vector2(24 + i * 13, 52), 30, -10 + i * 5, a)
		"seek_choice_light":
			p.shape(IconPainter.chamfer(28, 30, 40, 52, 8), 0.22)
			p.arc(Vector2(48, 30), 12, 180, 360)
			p.shape(IconPainter.rect(34, 56, 28, 14), 0.3, a)
			IconMotifs.arrow(p, Vector2(70, 84), Vector2(96, 84), 6, a)
			IconMotifs.speed_lines(p, 4, 40, 18, 3, a)
		"seek_climb":
			p.line(Vector2(34, 6), Vector2(34, 94))
			p.line(Vector2(66, 6), Vector2(66, 94))
			for i: int in 6:
				p.line(Vector2(34, 12 + i * 16), Vector2(66, 12 + i * 16), NONE, 1.6)
			IconMotifs.arrow(p, Vector2(84, 70), Vector2(84, 16), 7, a)
		"seek_eye":
			IconMotifs.eye(p, Vector2(50, 54), 42, 20)
			IconMotifs.spark(p, Vector2(80, 18), 9, a)
			IconMotifs.spark(p, Vector2(20, 22), 5, a)
		"seek_feet":
			IconMotifs.footprint(p, Vector2(36, 62), 26, -10)
			IconMotifs.footprint(p, Vector2(64, 40), 26, 10)
			for i: int in 3:
				p.path(IconPainter.curve(Vector2(70, 72 + i * 7), Vector2(80, 68 + i * 7),
						Vector2(88, 76 + i * 7), Vector2(96, 72 + i * 7), 10), false, a, 1.0)
		"seek_pockets":
			var pocket: PackedVector2Array = [Vector2(18, 30), Vector2(82, 30), Vector2(82, 70)]
			pocket.append_array(IconPainter.curve(Vector2(82, 70), Vector2(82, 90),
					Vector2(18, 90), Vector2(18, 70)).slice(1, -1))
			pocket.append(Vector2(18, 70))
			p.shape(pocket, 0.22)
			p.path(IconPainter.curve(Vector2(18, 40), Vector2(40, 52), Vector2(60, 52),
					Vector2(82, 40)), false, NONE, 1.2)
			for i: int in 3:
				IconMotifs.bullet(p, Vector2(34 + i * 16, 44), 30, 0.0, a)
		"seek_prep":
			IconMotifs.grenade(p, Vector2(42, 56), 24)
			p.path(PackedVector2Array([Vector2(66, 26), Vector2(76, 36), Vector2(94, 14)]), false,
					a, 3.0)
		"seek_reroll":
			IconMotifs.card(p, Vector2(42, 50), 34, 50, -10, NONE, 0.15)
			IconMotifs.card(p, Vector2(58, 50), 34, 50, 10, a, 0.25)
			IconMotifs.circular_arrow(p, Vector2(50, 50), 44, 190, 330, w)
			IconMotifs.circular_arrow(p, Vector2(50, 50), 44, 10, 150, w)
		"seek_scrounge":
			IconMotifs.card(p, Vector2(40, 46), 36, 52, -8, NONE, 0.18)
			p.circle(Vector2(60, 56), 18, a, -1.0, 0.2)
			p.line(Vector2(73, 69), Vector2(90, 88), a, 4.0)
			IconMotifs.spark(p, Vector2(60, 56), 8, w)
		"seek_wind":
			p.circle(Vector2(50, 50), 38, NONE, -1.0, 0.12)
			for i: int in 8:
				var dir: Vector2 = Vector2.UP.rotated(TAU * i / 8.0)
				p.line(Vector2(50, 50) + dir * (30 if i % 2 == 0 else 33), Vector2(50, 50) + dir * 38,
						NONE, 1.2)
			p.shape(PackedVector2Array([Vector2(50, 18), Vector2(58, 50), Vector2(50, 82),
					Vector2(42, 50)]), 0.3, a)
			p.disc(Vector2(50, 50), 3)
		# ---- tinkerer ---------------------------------------------------------------
		"tink_ammo":
			IconMotifs.bullet(p, Vector2(34, 90), 56)
			p.shape(PackedVector2Array([Vector2(56, 30), Vector2(82, 30), Vector2(92, 44),
					Vector2(82, 58), Vector2(56, 58)]), 0.3, a)
			p.disc(Vector2(84, 44), 2.4, w)
			p.line(Vector2(62, 52), Vector2(74, 36), a, 1.4)
		"tink_ammo2":
			for i: int in 3:
				IconMotifs.bullet(p, Vector2(18 + i * 14, 92 - i * 4), 50, 0.0,
						NONE if i < 2 else p.color)
			p.shape(PackedVector2Array([Vector2(62, 22), Vector2(84, 22), Vector2(94, 36),
					Vector2(84, 50), Vector2(62, 50)]), 0.3, a)
			p.disc(Vector2(86, 36), 2.4, w)
			p.line(Vector2(67, 44), Vector2(78, 28), a, 1.4)
		"tink_budget":
			IconMotifs.gear(p, Vector2(40, 58), 24, 9)
			p.shape(IconPainter.moved(PackedVector2Array([Vector2(46, 10), Vector2(54, 10),
					Vector2(54, 80), Vector2(46, 80)]), Vector2.ZERO, 40, Vector2(50, 45)), 0.3, a)
			p.arc(IconPainter.moved(PackedVector2Array([Vector2(50, 10)]), Vector2.ZERO, 40,
					Vector2(50, 45))[0], 9, 0, 300, a)
		"tink_charge":
			p.line(Vector2(6, 50), Vector2(40, 50))
			p.line(Vector2(60, 50), Vector2(94, 50))
			p.line(Vector2(40, 26), Vector2(40, 74), NONE, 3.6)
			p.line(Vector2(60, 26), Vector2(60, 74), a, 3.6)
			IconMotifs.plus(p, Vector2(24, 30), 5, NONE)
			IconMotifs.bolt(p, Vector2(78, 76), 22, a)
		"tink_choice_calm":
			IconMotifs.earth(p, Vector2(50, 50), 40)
			IconMotifs.wave(p, Vector2(10, 30), Vector2(90, 30), 5, 2.0, a)
		"tink_choice_charge":
			p.arc(Vector2(50, 66), 38, 180, 360)
			for i: int in 9:
				var dir: Vector2 = Vector2.LEFT.rotated(PI * i / 8.0)
				p.line(Vector2(50, 66) + dir * 30, Vector2(50, 66) + dir * 36,
						a if i > 5 else NONE, 1.4)
			p.arc(Vector2(50, 66), 44, 300, 360, a, 3.0)
			p.line(Vector2(50, 66), Vector2(78, 42), w, 2.0)
			p.disc(Vector2(50, 66), 5)
		"tink_clinic":
			p.shape(PackedVector2Array([Vector2(38, 14), Vector2(62, 14), Vector2(62, 38),
					Vector2(86, 38), Vector2(86, 62), Vector2(62, 62), Vector2(62, 86),
					Vector2(38, 86), Vector2(38, 62), Vector2(14, 62), Vector2(14, 38),
					Vector2(38, 38)]), 0.25)
			p.circle(Vector2(78, 78), 12, a, -1.0, 0.3)
			p.line(Vector2(72, 84), Vector2(84, 72), a, 1.4)
		"tink_decay":
			p.path(IconPainter.curve(Vector2(28, 70), Vector2(4, 60), Vector2(10, 22),
					Vector2(40, 20)), false)
			p.path(IconPainter.curve(Vector2(40, 20), Vector2(70, 10), Vector2(82, 50),
					Vector2(60, 62)), false)
			p.path(IconPainter.curve(Vector2(28, 70), Vector2(36, 66), Vector2(50, 70),
					Vector2(60, 62)), false)
			p.path(IconPainter.curve(Vector2(40, 22), Vector2(34, 34), Vector2(48, 40),
					Vector2(44, 56)), false, NONE, 1.2)
			for i: int in 3:
				IconMotifs.wave(p, Vector2(10, 80 + i * 6), Vector2(90, 80 + i * 6),
						3.0 - i * 1.2, 3.0, Color(a, 1.0 - i * 0.3), 1.0)
		"tink_frame":
			for i: int in 6:
				p.shape(IconPainter.chamfer(30, 8 + i * 14, 20, 10, 3), 0.3)
			IconMotifs.plus(p, Vector2(74, 50), 16, a, 4.0)
		"tink_load":
			for i: int in 6:
				p.shape(IconPainter.chamfer(40, 8 + i * 14, 20, 10, 3), 0.3)
			for side: float in [-1.0, 1.0]:
				p.line(Vector2(50 + side * 22, 10), Vector2(50 + side * 22, 86), a, 2.0)
				for i: int in 4:
					p.line(Vector2(50 + side * 12, 18 + i * 20), Vector2(50 + side * 22, 24 + i * 20),
							a, 1.2)
		"tink_mag":
			IconMotifs.magazine(p, 34, 6, 28, 84)
			p.line(Vector2(20, 60), Vector2(20, 90), a, 1.4)
			IconMotifs.arrow(p, Vector2(20, 60), Vector2(20, 94), 5, a, 1.4)
			IconMotifs.plus(p, Vector2(80, 76), 8, a)
		"tink_static":
			IconMotifs.shield(p, Vector2(40, 50), 56, 72, 0.25)
			p.path(PackedVector2Array([Vector2(96, 24), Vector2(84, 34), Vector2(92, 42),
					Vector2(76, 50), Vector2(84, 58), Vector2(72, 66)]), false, a, 1.8)
			IconMotifs.spark(p, Vector2(70, 68), 5, w)
		_:
			return false
	return true
