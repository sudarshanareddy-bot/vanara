class_name SlicePlayed
extends RefCounted
## Whom the player plays: Angada, or for a while somebody else (Hanuman, Jatayu). All that differs
## is written in players.json; the movements, blows and weapons themselves are the same for all.
##   name       as the texts call him
##   body       whose card and model (slice/characters); left out: his own
##   bird       one of the great birds instead of a man (vulture, garuda, eagle)
##   size       1 as he is; Hanuman makes himself small with 0.5
##   weapons    what he may hold, first the one he begins with; left out: all that Angada owns
##   gifts      may the gods lend him their powers?
##   fights     false: nothing in his hands, no blow, no parry; he hides, leaps and climbs
##   own_moves  he stands, walks and speaks in his own way (slice/anim/manners)
##   speed, health   times Angada's
## A level says "player": "hanuman"; so does any of its steps, and from there on it holds.
## In place of the name one may write {"who": "hanuman", "size": 0.5, "fights": false}: that differs only here.
## In a step {"who": "hanuman", "at": [x, z]} also puts him there, behind a dark picture.

const FIRST := {"who": "angada", "name": "Angada", "body": "", "bird": "", "size": 1.0, "weapons": [], "gifts": true, "own_moves": false, "fights": true, "speed": 1.0, "health": 1.0, "tint": "ffffff"}

static var _book := {}


static func book() -> Dictionary:
	if _book.is_empty():
		_book = JSON.parse_string(FileAccess.get_file_as_string("res://slice/players.json"))
	return _book


## Everything about him. `v`: a name, or {"who": name, and what is different this time}.
static func of(v: Variant) -> Dictionary:
	var own: Dictionary = v if v is Dictionary else {"who": String(v)}
	var who: String = own.get("who", "angada")
	if not book().has(who):
		push_error("Nobody can play \"%s\": he is not in slice/players.json" % who)
		return FIRST.duplicate()
	var out := FIRST.merged(book()[who], true).merged(own, true)
	if out.body == "":
		out.body = who
	return out


## Whom one plays at this moment: the last one named by a step that is done or under way.
static func now(level: SliceLevel) -> Variant:
	var out: Variant = level.plan.d.player
	for m in level.missions:
		if m.d.has("player") and (m.done or not m.waits()):
			out = m.d.player
	return out
