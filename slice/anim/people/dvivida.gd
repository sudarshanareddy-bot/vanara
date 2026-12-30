extends RefCounted
## Dvivida: his twin's reflection. Whatever Mainda does with one hand, he does with the other, a little faster.

const LIFE := {"breath": 2.7, "deep": 0.9, "sway": 5.0, "wide": 0.014}
const TEMPER := {"slow": 0.9, "soft": 1.1}


static func clips() -> Dictionary:
	return SliceGestures.other_side(SliceManners.file_of("mainda").clips())
