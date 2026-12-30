class_name SliceTrapWheel
extends SliceCureWheel
## And for the traps he has made: a quick press sets the chosen one at his
## feet, holding the button chooses another.


func button() -> String:
	return "s_trap"


func pressed() -> bool:
	return SliceKeys.just("s_trap") and not hud.level.gifts.aiming()


func items() -> Array:
	return hud.level.bag.traps()


func held() -> String:
	return hud.level.bag.d.trap


func choose(id: String) -> void:
	hud.level.bag.d.trap = id


func tap() -> void:
	hud.level.traps.lay(hud.level.hero)


func holds() -> bool:
	return false


func tell(id: String) -> Array:
	var r := SliceBag.recipe(id)
	return [r.name, r.tell]
