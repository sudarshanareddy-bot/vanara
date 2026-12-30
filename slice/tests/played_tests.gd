extends RefCounted
## Checks that somebody else than Angada can be played (played.gd): tools/check.sh played.
## With "look" and a screen it saves pictures of each to shots/played/.

var t: Node
var lv: SliceLevel


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	var h := lv.hero
	var parts := h.get_child_count()
	t._check(h.me.who == "angada" and h.weapons() == SliceMoves.ORDER, "one begins as Angada, with all he owns")
	await _look("angada")
	h.become("hanuman")
	await t._frames(20)
	t._check(h.me.name == "Hanuman" and h.skel.get_meta("who", "") in ["hanuman", ""], "Hanuman takes his place")
	t._check(h.weapons() == ["gada"] and h.weapon == "gada", "he has his mace and nothing else")
	t._check(lv.gifts.now() == "", "the gods lend him nothing")
	t._check(lv.story.fig_of("hanuman") == h and lv.story.fig_of("angada") != h, "in a talk Hanuman's words are his")
	var y := h.position.y
	h.mover.press_jump()
	await t._frames(12)
	t._check(h.position.y > y + 0.8, "he leaps")
	await t._frames(60)
	h.start_attack()
	await t._frames(8)
	t._check(h.attacking(), "he strikes")
	await _look("hanuman")
	h.become({"who": "hanuman", "size": 0.5, "fights": false})
	await t._frames(10)
	t._check(absf(h.model.scale.y - 0.5) < 0.01, "he makes himself small")
	h.start_attack()
	t._check(not h.attacking() and not h.arsenal.hand.is_visible_in_tree(), "and where he must not fight he holds nothing and strikes nobody")
	await _look("hanuman_small")
	h.become("jatayu")
	await t._frames(20)
	t._check(h.bird != null and h.bird.fig.anim.is_playing(), "Jatayu has the body of a bird, and it moves")
	t._check(SliceActor._all(h.model, "MeshInstance3D").all(func(m): return not m.is_visible_in_tree()), "nothing of a man is to be seen on him")
	await _look("jatayu")
	h.mover._go("fly")
	h.flying = true
	h.mover.vel = Vector3(0, 6, 0)
	await t._frames(20)
	await _look("jatayu_flying")
	h.flying = false
	h.mover._go("air")
	await t._frames(90)
	h.become("angada")
	await t._frames(5)
	t._check(h.me.who == "angada" and h.bird == null and h.get_child_count() == parts, "and Angada comes back, with nothing left over (%d, %d)" % [h.get_child_count(), parts])
	t._check(h.max_hp == 100.0 and h.weapon == "gada", "as he was")
	await _look("angada_again")
	# the way a level does it: a step that names him
	lv.missions[0].d.player = "hanuman"
	lv.missions[0].d.after = ""
	await t._frames(20)
	t._check(h.me.who == "hanuman", "a step of the level hands him over")
	lv.missions[0].d.erase("player")
	await t._frames(20)
	t._check(h.me.who == "angada", "and without it one plays whom the level names")


func _look(as_: String) -> void:
	if not "look" in OS.get_cmdline_user_args():
		return
	RenderingServer.render_loop_enabled = true # drawn only for the pictures; needs --fixed-fps
	await t._frames(4)
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://shots/played")
	var i := lv.get_viewport().get_texture().get_image()
	var s := i.get_size()
	i = i.get_region(Rect2i(s.x / 4, s.y / 6, s.x / 2, s.y * 2 / 3))
	i.save_jpg("res://shots/played/%s.jpg" % as_, 0.9)
	RenderingServer.render_loop_enabled = false
