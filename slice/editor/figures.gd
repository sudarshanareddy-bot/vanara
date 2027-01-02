class_name SliceEditorFigures
extends Node3D
## The people of a level while it is being built: every rakshasa, companion and friend stands where he was
## placed, at his true height. They only stand there; whoever is moved is not made anew.

const MOST := 40 ## so many at once
## kind of guard -> name of the model, right hand, left hand, height
const FOES := {"grunt": ["r_warrior", "khadga", "", 1.9], "scout": ["r_scout", "spear", "", 1.72], "archer": ["r_archer", "", "bow", 2.0],
	"bruiser": ["r_brute", "club", "", 2.65], "spy": ["r_sorcerer", "staff", "", 1.95], "ghoul": ["r_ghoul", "", "", 1.72],
	"shield": ["r_warrior", "khadga", "shield", 1.95], "captain": ["r_general", "parashu", "", 2.3], "stalker": ["r_scout", "khadga", "", 1.74]}
const ARMED := {"chapala": "spear", "hanuman": "gada", "jambavan": "sapling"}

var _here := {} ## "model" -> those that are made
var angada: Node3D


func show_all(d: Dictionary, w: SliceWorld) -> void:
	if not PolyGame.on:
		return
	var want := [[["angada", "angada_gada", "", 0.0], d.start, 0.0]]
	for c: Dictionary in d.camps:
		_guards(c.guards, want)
	for s in d.tasks:
		_guards(s.get("guards", []), want)
	for l: Dictionary in d.allies:
		if l.has("at"):
			want.append([[l.who, ARMED.get(l.who, ""), "", 0.0], l.at, float(l.get("yaw", 180.0))])
	for f: Dictionary in d.folk:
		if f.has("who"):
			want.append([[f.who, "", "", 0.0], f.at, float(f.get("yaw", 180.0))])
	var used := {}
	for q in want.slice(0, MOST):
		var who: String = q[0][0]
		if SliceCharacters.card(who).is_empty():
			continue
		var n: int = used.get(who, 0)
		used[who] = n + 1
		if not _here.has(who):
			_here[who] = []
		if _here[who].size() <= n:
			_here[who].append(_make(q[0]))
		var fig: Node3D = _here[who][n]
		fig.show()
		fig.position = Vector3(q[1][0], w.height(q[1][0], q[1][1]), q[1][1])
		fig.rotation.y = deg_to_rad(q[2])
	for who in _here:
		for i in range(used.get(who, 0), _here[who].size()):
			_here[who][i].hide()


func _guards(list: Array, want: Array) -> void:
	for g: Dictionary in list:
		var kind := SlicePlan.rakshasa(g.kind)
		if FOES.has(kind):
			var looks: Array = g.get("looks", [])
			want.append([FOES[kind], g.beat[0] if g.get("beat", []) else g.at, float(looks[0]) if looks else 180.0])


func _make(q: Array) -> Node3D:
	var who: String = q[0]
	var c := SliceCharacters.card(who)
	var tall: float = q[3] if q[3] > 0.0 else float(c.tall)
	var n := PolyAngada.figure(c.body, "Idle", ["grip" if q[2] != "" else "open", "grip" if q[1] != "" else "open"])
	for m in SliceActor._all(n, "MeshInstance3D"):
		m.set_meta("dressed", true)
	add_child(n)
	n.scale = Vector3.ONE * tall / PolyDemon.MAN
	var sk: Skeleton3D = SliceActor._find(n, "Skeleton3D")
	var anim := n.get_meta("anim") as AnimationPlayer
	anim.remove_animation_library("")
	anim.add_animation_library("", PolyDemon.clips(sk))
	sk.set_meta("player", anim)
	if who.begins_with("r_"):
		PolyDemon.paint(sk.get_node("PolyBody"))
	for side in [[q[1], "R"], [q[2], "L"]]:
		if side[0] != "":
			SliceRakshasa.give(sk, side[0], side[1])
	if c.has("bearing"):
		PolyStance.take(sk, who, anim)
	anim.play("Idle")
	return n
