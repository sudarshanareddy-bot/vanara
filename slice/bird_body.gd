class_name SliceBirdBody
extends Node3D
## The player as one of the great birds (Jatayu): the bird stands, walks, beats his wings and
## glides in place of the man, whose own body goes on unseen underneath and does the moving.

var hero: SliceHero
var fig: SliceVanara
var weary := 1.0 ## how fast his wings still beat (extras/sky_chase.gd)
var _clip := ""


func setup(h: SliceHero, me: Dictionary) -> void:
	hero = h
	fig = SliceVanara.new()
	fig.set_meta("who", "")
	add_child(fig)
	fig.tint = Color(me.tint)
	fig._bird(float(me.size) * float(SliceVanara.LOOKS[me.bird].bird), me.bird)
	fig.look = me.bird
	fig.set_process(false)
	for n in SliceActor._all(h.model, "MeshInstance3D"):
		n.visible = false
	for n in [h.arsenal.hand, h.arsenal.back, h.arsenal.left]: # he has claws and a beak
		n.visible = false


func _process(_dt: float) -> void:
	var want := "idle"
	var going := hero.velocity_flat()
	var up := hero.mover.vel.y
	var pace := 1.0
	if hero.mover.state in ["air", "fly", "vault"]:
		want = "flap" if up > -1.0 or hero.mover.state == "fly" and going < 5.0 else "glide"
		pace = 1.5 if up > 3.0 else 1.0
	elif hero.attacking() and fig.anim.has_animation("spread"):
		want = "spread"
	elif going > 0.4:
		want = "walk" if fig.anim.has_animation("walk") else "hop" if fig.anim.has_animation("hop") else "flap"
		pace = clampf(going / 2.2, 0.7, 2.2)
	elif hero.crouching:
		want = "crouch" if fig.anim.has_animation("crouch") else "idle"
	fig.anim.speed_scale = pace * weary
	if want != _clip and fig.anim.has_animation(want):
		_clip = want
		fig.anim.play(want, 0.22)
