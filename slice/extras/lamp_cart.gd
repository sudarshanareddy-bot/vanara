extends SliceExtra
## A bronze lamp on wheels: he pushes it along its track, and lightning lights it for twelve seconds.
## "way": [[x, z], [x, z]] the track, "stops": [metres along it], "start": metres, "y": its floor (nothing: the ground),
## "at_stop": the stop where its light has something to show; lit there, its part is done ("extra:<id>").
## "says": the line on the screen when that happens. "keeps": false: it can never be done (only a lamp).

class Wagon extends SliceWaterCart:
	var lamp: SliceBronzeLamp

	func _look() -> void:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		SliceBronze.block(st, Vector3(0, 0.42, 0), Vector3(LONG - 0.2, 0.09, HALF - 0.1), 0.0, 0.85, 0.03)
		SliceBronze.block(st, Vector3(0, 0.56, 0), Vector3(0.62, 0.07, 0.62), 0.0, 1.05, 0.03)
		for s in [-1.0, 1.0]: # a bar at each end to push it by
			for q in [-1.0, 1.0]:
				SliceBronze.block(st, Vector3(q * 0.85, 0.86, s * (HALF - 0.06)), Vector3(0.05, 0.42, 0.05), 0.0, 0.9, 0.02)
				SliceBronze.block(st, Vector3(q * 0.85, 1.30, s * (HALF - 0.06)), Vector3(0.09, 0.06, 0.09), 0.0, 1.1, 0.03)
			SliceBronze.block(st, Vector3(0, 1.20, s * (HALF - 0.06)), Vector3(0.95, 0.045, 0.045), 0.0, 1.05, 0.02)
		_put(st.commit(), SliceBronze.bronze(0.12))
		for z in [-0.6, 0.6]:
			for x in [-1.08, 1.08]:
				var hub := Node3D.new()
				add_child(hub)
				hub.position = Vector3(x, 0.27, z)
				var disc := CylinderMesh.new()
				disc.top_radius = 0.27
				disc.bottom_radius = 0.27
				disc.height = 0.12
				disc.radial_segments = 18
				_put(disc, SliceBronze.bronze(0.3), Vector3.ZERO, hub).rotation.z = PI / 2
				for k in 2:
					var bar := BoxMesh.new()
					bar.size = Vector3(0.16, 0.46, 0.06)
					_put(bar, SliceBronze.bronze(0.05), Vector3.ZERO, hub).rotation.x = k * PI / 2
				_rolls.append(hub)
		lamp = SliceBronzeLamp.new()
		add_child(lamp)
		lamp.position.y = 0.62
		lamp.setup(lv, 0.62, false)


var cart: Wagon


func first() -> Dictionary:
	return {"way": [], "stops": [], "start": 0.0, "y": null, "at_stop": -1, "says": ""}


func keeps_clear(x: float, z: float) -> bool:
	var a := Vector2(d.way[0][0], d.way[0][1])
	var b := Vector2(d.way[1][0], d.way[1][1])
	return Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b).distance_to(Vector2(x, z)) < 3.4


func begin() -> void:
	cart = Wagon.new()
	add_child(cart)
	var y: float = d.y if d.y != null else lv.height_at(d.way[0][0], d.way[0][1])
	cart.setup(lv, self, {"id": id, "way": d.way, "stops": d.stops, "start": d.start}, y)


func lamp() -> SliceBronzeLamp:
	return cart.lamp


func tick(dt: float) -> void:
	cart.tick(dt)
	cart.lamp.tick(dt)
	if not on and int(d.at_stop) >= 0 and cart.state == int(d.at_stop) and cart.lamp.lit > 0.0:
		finish()
		if d.says != "":
			lv.hud.toast(d.says)


func gift_spots(what: String) -> Array:
	return [cart.lamp.global_position] if what == "indra" and cart.lamp.lit <= 0.0 and not cart.lamp.fallen else []


func gifted(what: String, from: Vector3, _dir: Vector3, _reach: float) -> void:
	if what == "indra":
		cart.lamp.takes(from, 2.6)


func again() -> void:
	cart.lamp.lit = 0.0


func memory() -> Dictionary:
	return super().merged({"m": cart.m})


func recall(m: Dictionary) -> void:
	super(m)
	if m.has("m"):
		cart.m = float(m.m)
		cart._settle()
