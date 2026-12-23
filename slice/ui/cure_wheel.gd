class_name SliceCureWheel
extends SliceWheel
## The same wheel for medicine: a quick press takes the chosen one, holding
## the button chooses another (and takes nothing).


func button() -> String:
	return "s_heal"


func items() -> Array:
	return hud.level.bag.cures()


func held() -> String:
	return hud.level.bag.d.cure


func choose(id: String) -> void:
	hud.level.bag.choose(id)


func tap() -> void:
	hud.level.bag.use()


func numbers() -> bool:
	return false


func count(id: String) -> int:
	return hud.level.bag.has(id)


func tell(id: String) -> Array:
	var m: Dictionary = SliceBag.book.medicines[id]
	return [m.name, m.tell]
