class_name Fx
extends Node2D
## Short-lived effects: dust bursts, shockwave rings, floating text,
## lightning, and flying projectiles (stones, arrows, darts, nets, fire).

var parts: Array = []
var rings: Array = []
var texts: Array = []
var bolts: Array = []
var shots: Array = []
var world: Node


func burst(at: Vector2, c: Color, n := 10, sp := 200.0) -> void:
	for i in n:
		var a := randf() * TAU
		var v := sp * (0.3 + randf())
		parts.append({"p": at, "v": Vector2(cos(a) * v, sin(a) * v * 0.6 - 120.0), "life": 0.5 + randf() * 0.4, "c": c, "r": 3.0 + randf() * 3.0})


func ring(at: Vector2, max_r: float, c: Color, dur := 0.5) -> void:
	rings.append({"p": at, "t": 0.0, "max": max_r, "c": c, "d": dur})


func text(at: Vector2, s: String, c: Color) -> void:
	texts.append({"p": at, "s": s, "c": c, "t": 0.0})


func lightning(at: Vector2) -> void:
	bolts.append({"p": at, "t": 0.0})


func shot(from: Vector2, vel: Vector2, dmg: int, owner: Node, kind: String) -> void:
	shots.append({"p": from, "v": vel, "dmg": dmg, "owner": owner, "kind": kind, "t": 0.0, "z": 40.0})


func _process(dt: float) -> void:
	var running: bool = world != null and world.running()
	for p in parts:
		p.life -= dt
		p.v.y += 500.0 * dt
		p.p += p.v * dt
	parts = parts.filter(func(p): return p.life > 0.0)
	for r in rings:
		r.t += dt
	rings = rings.filter(func(r): return r.t < r.d)
	for t in texts:
		t.t += dt
		t.p.y -= 40.0 * dt
	texts = texts.filter(func(t): return t.t < 1.0)
	for b in bolts:
		b.t += dt
	bolts = bolts.filter(func(b): return b.t < 0.4)
	if running:
		_shots(dt)
	queue_redraw()


func _shots(dt: float) -> void:
	var pl: Player = world.player
	for s in shots:
		s.t += dt
		s.p += s.v * dt
		var ground: Vector2 = s.p + Vector2(0, s.z)
		if s.owner is Player:
			for e in world.ents:
				if e.hostile() and e.active and e.position.distance_to(ground) < e.radius + 16.0:
					e.hit(s.dmg, ground - s.v.normalized() * 20.0, 120.0)
					s.t = 99.0
					Sfx.play("hit")
					break
		elif pl and not pl.dead and pl.position.distance_to(ground) < 20.0 and pl.z < 40.0:
			var kind := ""
			if s.kind == "net" or s.kind == "serpent":
				kind = "net"
			elif s.kind == "dart":
				kind = "poison_bite"
			if Game.progress.get("gear", {}).get("teakshield", false) and pl.face.dot(-s.v.normalized()) > 0.3 and s.kind != "boulder":
				world.fx.text(pl.position + Vector2(0, -90 - pl.elev), "blocked", Color("ffd24a"))
				Sfx.play("hit", 1.4)
				s.t = 99.0
				continue
			pl.hurt(s.dmg, ground - s.v.normalized() * 20.0, 120.0, kind)
			s.t = 99.0
		if world.terrain.kind(ground) == Terrain.CLIFF and s.kind != "boulder":
			s.t = 99.0
	shots = shots.filter(func(s): return s.t < 2.2)


func _draw() -> void:
	for s in shots:
		var p: Vector2 = s.p
		Look.shadow(self, p + Vector2(0, s.z), 6.0, s.z)
		match str(s.kind):
			"stone": Look.ellipse(self, p, 7, 6, Color("c8c2b8"), 2.2)
			"boulder", "rock", "tree":
				Look.ellipse(self, p, 20 if s.kind != "rock" else 11, 16 if s.kind != "rock" else 9, Color("a8a29a") if s.kind != "tree" else Color("7a5030"), 3.0, s.t * 6.0)
			"fire": Look.circ(self, p, 9, Color("ff8a2a"), 2.4)
			"net": draw_arc(p, 12, 0, TAU, 12, Color("6b8a2a"), 3.0, true)
			"serpent": Look.line(self, [p - s.v.normalized() * 16, p], Color("4a8a3a"), 4.0, 1)
			"coconut": Look.circ(self, p, 7, Color("7a4a22"), 2.2)
			_:
				var d: Vector2 = s.v.normalized()
				draw_line(p - d * 16, p, Look.INK, 3.0, true)
				draw_line(p, p - d * 4 + d.orthogonal() * 3, Look.INK, 2.0, true)
	for p in parts:
		draw_circle(p.p, p.r, p.c)
	for r in rings:
		var k: float = r.t / r.d
		draw_arc(r.p, r.max * k, 0, TAU, 40, Color(r.c, 1.0 - k), 5.0 * (1.0 - k) + 1.0, true)
	for b in bolts:
		var pts := PackedVector2Array()
		var x: float = b.p.x
		for i in 9:
			pts.append(Vector2(x + randf_range(-14, 14), b.p.y - 600 + i * 75))
		draw_polyline(pts, Color(1, 1, 0.7, 1.0 - b.t * 2.0), 6.0, true)
		draw_polyline(pts, Color.WHITE, 2.0, true)
	for t in texts:
		var c: Color = t.c
		c.a = 1.0 - t.t
		draw_string(ThemeDB.fallback_font, t.p + Vector2(1.5, 1.5), t.s, HORIZONTAL_ALIGNMENT_CENTER, -1, 20, Color(0.17, 0.11, 0.08, c.a))
		draw_string(ThemeDB.fallback_font, t.p, t.s, HORIZONTAL_ALIGNMENT_CENTER, -1, 20, c)
