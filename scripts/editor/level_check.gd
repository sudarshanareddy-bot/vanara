class_name LevelCheck
extends RefCounted
## Finds common mistakes in a level file. Used by the editor's
## "Check level" button and by the automatic tests.


static func check(lv: Dictionary) -> Array:
	var out := []
	for k in ["name", "number", "chapter", "size", "terrain", "entities", "story"]:
		if not lv.has(k):
			out.append("Missing '%s'." % k)
	if not out.is_empty():
		return out
	var t := Terrain.new()
	t.build(lv)
	var tags := {}
	var starts := 0
	var types: Dictionary = Game.catalog.get("types", {})
	for e in lv.entities:
		var ty := str(e.get("type", ""))
		if not types.has(ty):
			out.append("Unknown thing type '%s' at %d,%d." % [ty, int(e.get("x", 0)), int(e.get("y", 0))])
			continue
		var vs: Dictionary = Game.catalog.get(ty + "_variants", {})
		if vs.size() > 0 and e.has("variant") and not vs.has(str(e.variant)):
			out.append("%s at %d,%d has unknown kind '%s'." % [ty, int(e.x), int(e.y), e.variant])
		if str(e.get("tag", "")) != "":
			tags[str(e.tag)] = true
		if ty == "player_start":
			starts += 1
			var k := t.kind(Vector2(float(e.x), float(e.y)))
			if not t.walkable_kind(k):
				out.append("The player starts on ground you cannot walk on (%s)." % Terrain.KIND_NAMES[k])
		if ty in ["enemy", "boss", "npc", "shrine", "pebble", "pickup", "bench"]:
			var k2 := t.kind(Vector2(float(e.x), float(e.y)))
			if not t.walkable_kind(k2):
				out.append("%s '%s' at %d,%d stands on %s." % [ty, e.get("variant", ""), int(e.x), int(e.y), Terrain.KIND_NAMES[k2]])
	if starts == 0:
		out.append("No player start. Place one (Place things > Player start).")
	elif starts > 1:
		out.append("More than one player start.")
	var i := 0
	for st in lv.story:
		i += 1
		var when := str(st.get("when", ""))
		for pre in ["talk:", "defeat:", "reach:", "break:"]:
			if when.begins_with(pre):
				var tg := when.substr(pre.length())
				if tg != "exit" and not tags.has(tg):
					out.append("Story step %d waits for '%s' but nothing has the tag '%s'." % [i, when, tg])
		for a in st.get("then", []) + st.get("start", []):
			var s := str(a)
			for pre in ["open:", "wake:"]:
				if s.begins_with(pre) and not tags.has(s.substr(pre.length())):
					out.append("Story step %d does '%s' but nothing has that tag." % [i, s])
	return out
