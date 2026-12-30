extends RefCounted
## The other half of the women in a crowd: woman.gd with left and right changed.

const LIFE := {"breath": 3.3, "deep": 0.9, "sway": 6.2, "wide": 0.010}


static func clips() -> Dictionary:
	return SliceGestures.other_side(SliceManners.file_of("woman").clips())
