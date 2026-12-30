extends RefCounted
## The other half of the men in a crowd: young.gd with left and right changed.

const LIFE := {"breath": 3.1, "deep": 0.9, "sway": 6.2, "wide": 0.010}
const TEMPER := {}


static func clips() -> Dictionary:
	return SliceGestures.other_side(SliceManners.file_of("young").clips())
