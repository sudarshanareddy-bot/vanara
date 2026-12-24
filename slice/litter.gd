class_name SliceLitter
extends Object
## What a battle leaves lying about: broken chariots, standards, arrows in the
## ground, small fires. In a level file: "litter": [[kind, x, z, degrees], ...]
## with the kinds of tasks/props.gd, or "fire". Nothing here is solid.


static func build(l: Node3D) -> void:
	for q in l.plan.d.get("litter", []):
		var n: Node3D
		if q[0] == "fire":
			n = SliceFx.fire(0.55, false)
		else:
			n = SliceProps.make(q[0])
			n.rotation.y = deg_to_rad(q[3])
			for m in n.get_children():
				if m is GeometryInstance3D:
					m.visibility_range_end = 60.0
		l.add_child(n)
		n.position = Vector3(q[1], l.height_at(q[1], q[2]), q[2])
