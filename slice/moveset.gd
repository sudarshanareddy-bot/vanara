class_name SliceMoves
extends RefCounted
## Every blow Angada knows. One line each, so that feel can be tuned here.
##   clip, from, hit, out, to   moments in the clip (seconds): where it starts,
##       when the blow lands, from when the next blow may follow, where it ends
##   wind, snap, rest   playing speed while he draws back, strikes, recovers
##   shape    arc (in front), ring (all round), slam (ahead of him), line (a thrust), shot
##   range, arc (degrees), dmg, power (how far it throws them), poise (wears down bosses)
##   lunge    how far he may step in to reach his target
##   effect   "" stagger, launch, down, pin
##   spin     [from, to, turns]: his body whirls between those moments
##   glow     how wide and long the golden band behind the gada is, 1 for a good plain blow
##   hold     the moment at which a held button keeps him charging

const M := {
	# the gada: heavy, round blows that build to a slam
	"g1": {"clip": "Blows_1_2", "back": 0.25, "from": 0.0, "hit": 0.42, "out": 0.62, "to": 0.75, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 2.5, "arc": 150.0, "dmg": 17.0, "power": 1.0, "poise": 6.0, "lunge": 2.2, "glow": 0.8, "sound": "swing0"},
	"g2": {"clip": "Blows_1_2", "back": 0.88, "from": 0.75, "hit": 1.0, "out": 1.25, "to": 1.75, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 2.5, "arc": 150.0, "dmg": 19.0, "power": 1.0, "poise": 6.0, "lunge": 1.8, "glow": 0.85, "sound": "swing1"},
	"g3": {"clip": "Sweep", "back": 0.38, "from": 0.0, "hit": 0.58, "out": 0.9, "to": 1.6, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 2.4, "arc": 170.0, "dmg": 18.0, "power": 2.0, "poise": 8.0, "lunge": 1.8, "glow": 1.0, "sound": "swing1"},
	"g4": {"clip": "Slam", "back": 0.46, "from": 0.0, "hit": 0.79, "out": 1.15, "to": 1.77, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "slam", "range": 3.3, "dmg": 34.0, "power": 1.8, "poise": 16.0, "lunge": 2.0, "effect": "down", "glow": 1.5, "sound": "swing2"},
	"g_over": {"clip": "Gada_Over", "from": 0.0, "hold": 0.34, "hit": 0.66, "out": 0.9, "to": 1.45, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "slam", "range": 3.0, "dmg": 34.0, "power": 1.8, "poise": 24.0, "lunge": 2.6, "effect": "down", "glow": 1.6, "sound": "swing2", "charge": 1.4},
	"g_spin": {"clip": "Gada_Whirl", "from": 0.0, "hit": 0.42, "out": 0.74, "to": 1.15, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "ring", "range": 2.9, "dmg": 22.0, "power": 2.4, "poise": 14.0, "lunge": 1.2, "glow": 1.1, "sound": "swing2", "spin": [0.10, 0.74, 2.0], "again": 0.58},
	"g_launch": {"clip": "Gada_Rise", "from": 0.0, "hit": 0.34, "out": 0.56, "to": 1.0, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 2.8, "arc": 130.0, "dmg": 20.0, "power": 0.5, "poise": 18.0, "lunge": 2.0, "effect": "launch", "glow": 1.2, "sound": "swing2"},
	"g_dash": {"clip": "Gada_Rush", "from": 0.0, "hit": 0.3, "out": 0.48, "to": 0.98, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "line", "range": 3.0, "width": 1.2, "dmg": 20.0, "power": 2.2, "poise": 10.0, "lunge": 4.5, "glow": 1.0, "sound": "swing1"},
	# learned (slice/styles): the whirl goes on, the charge out of a dodge, a shooter's kick
	"v_whirl": {"clip": "Gada_Whirl", "from": 0.2, "hit": 0.42, "out": 0.74, "to": 1.15, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "ring", "range": 2.9, "dmg": 14.0, "power": 0.6, "poise": 7.0, "lunge": 0.0, "glow": 1.2, "sound": "swing2", "spin": [0.2, 0.62, 1.0], "even": true, "walk": 0.75},
	"v_rush": {"clip": "Gada_Rush", "from": 0.0, "hit": 0.3, "out": 0.5, "to": 1.0, "wind": 0.65, "snap": 0.65, "rest": 1.0, "shape": "line", "range": 2.6, "width": 1.8, "dmg": 18.0, "power": 2.4, "poise": 12.0, "lunge": 7.0, "effect": "down", "glow": 1.4, "sound": "swing2"},
	"d_kick": {"clip": "Kick_Roundhouse", "from": 0.2, "hit": 0.44, "out": 0.56, "to": 0.9, "wind": 1.6, "snap": 1.5, "rest": 1.3, "shape": "arc", "range": 2.5, "arc": 200.0, "dmg": 10.0, "power": 3.4, "poise": 12.0, "lunge": 0.6, "effect": "down", "sound": "swing1", "limb": true},
	# the spear: long, narrow and quick; keeps them away
	"s1": {"clip": "Spear_1", "from": 0.02, "hit": 0.22, "out": 0.36, "to": 0.78, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "line", "range": 3.7, "width": 0.75, "dmg": 14.0, "power": 0.7, "poise": 5.0, "lunge": 1.6, "sound": "swing0"},
	"s2": {"clip": "Spear_2", "from": 0.0, "hit": 0.27, "out": 0.44, "to": 0.85, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 3.2, "arc": 120.0, "dmg": 15.0, "power": 1.0, "poise": 5.0, "lunge": 1.4, "sound": "swing1"},
	"s3": {"clip": "Spear_3", "from": 0.0, "hit": 0.32, "out": 0.56, "to": 1.0, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "line", "range": 4.2, "width": 0.9, "dmg": 27.0, "power": 2.6, "poise": 12.0, "lunge": 3.2, "effect": "down", "sound": "swing2"},
	"s_sweep": {"clip": "Spear_Whirl", "from": 0.0, "hit": 0.4, "out": 0.76, "to": 1.2, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "ring", "range": 3.7, "dmg": 15.0, "power": 1.5, "poise": 8.0, "lunge": 0.8, "sound": "swing2", "spin": [0.24, 0.68, 1.0]},
	"s_throw": {"clip": "Spear_Cast", "from": 0.0, "hold": 0.3, "hit": 0.5, "out": 0.66, "to": 1.05, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "shot", "shot": "spear", "range": 16.0, "dmg": 26.0, "power": 1.0, "poise": 14.0, "lunge": 0.0, "effect": "pin", "sound": "swing1", "charge": 0.8},
	"s_dash": {"clip": "Spear_Rush", "from": 0.0, "hit": 0.26, "out": 0.44, "to": 0.9, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "line", "range": 4.0, "width": 1.1, "dmg": 21.0, "power": 1.8, "poise": 9.0, "lunge": 5.0, "sound": "swing1"},
	# the sling: from a distance, from the trees
	"k1": {"clip": "Sling_1", "from": 0.02, "hit": 0.3, "out": 0.4, "to": 0.8, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "shot", "shot": "stone", "range": 17.0, "dmg": 11.0, "power": 0.6, "poise": 3.0, "lunge": 0.0, "sound": "swing1"},
	"k2": {"clip": "Sling_1", "from": 0.0, "hold": 0.14, "hit": 0.3, "out": 0.44, "to": 0.85, "wind": 0.6, "snap": 1.0, "rest": 0.9, "shape": "shot", "shot": "big", "range": 22.0, "dmg": 24.0, "power": 2.0, "poise": 12.0, "lunge": 0.0, "effect": "down", "sound": "swing2", "charge": 1.6},
	# the mango-wood club: light and very fast, every hit a small prayer
	"c1": {"clip": "Gada_1", "from": 0.05, "hit": 0.24, "out": 0.36, "to": 0.75, "wind": 1.35, "snap": 1.35, "rest": 1.35, "shape": "arc", "range": 2.4, "arc": 130.0, "dmg": 9.5, "power": 0.5, "poise": 4.0, "lunge": 2.4, "sound": "swing0", "bhakti": 1.5},
	"c2": {"clip": "Gada_2", "from": 0.02, "hit": 0.24, "out": 0.37, "to": 0.78, "wind": 1.35, "snap": 1.35, "rest": 1.35, "shape": "arc", "range": 2.4, "arc": 130.0, "dmg": 9.5, "power": 0.5, "poise": 4.0, "lunge": 1.8, "sound": "swing1", "bhakti": 1.5},
	"c3": {"clip": "Gada_Kick", "from": 0.05, "hit": 0.28, "out": 0.5, "to": 0.85, "wind": 1.3, "snap": 1.3, "rest": 1.3, "shape": "arc", "range": 2.1, "arc": 90.0, "dmg": 9.0, "power": 0.9, "poise": 5.0, "lunge": 1.8, "sound": "swing0", "limb": true, "bhakti": 1.5},
	"c4": {"clip": "Gada_1", "from": 0.05, "hit": 0.24, "out": 0.36, "to": 0.75, "wind": 1.35, "snap": 1.35, "rest": 1.35, "shape": "arc", "range": 2.4, "arc": 130.0, "dmg": 10.0, "power": 0.5, "poise": 4.0, "lunge": 1.8, "sound": "swing1", "bhakti": 1.5},
	"c5": {"clip": "Gada_Slam", "from": 0.02, "hit": 0.4, "out": 0.6, "to": 1.1, "wind": 1.2, "snap": 1.2, "rest": 1.2, "shape": "arc", "range": 2.8, "arc": 120.0, "dmg": 20.0, "power": 1.8, "poise": 12.0, "lunge": 2.2, "effect": "down", "sound": "swing2", "bhakti": 3.0},
	"c_rush": {"clip": "Gada_Rush", "from": 0.0, "hold": 0.13, "hit": 0.3, "out": 0.46, "to": 0.95, "wind": 1.1, "snap": 1.1, "rest": 1.1, "shape": "line", "range": 3.4, "width": 1.5, "dmg": 22.0, "power": 1.6, "poise": 12.0, "lunge": 5.5, "effect": "down", "sound": "swing2", "charge": 1.0, "bhakti": 2.0},
	"c_whirl": {"clip": "Gada_Whirl", "from": 0.0, "hit": 0.42, "out": 0.72, "to": 1.1, "wind": 1.2, "snap": 1.2, "rest": 1.2, "shape": "ring", "range": 2.7, "dmg": 15.0, "power": 1.6, "poise": 8.0, "lunge": 1.0, "sound": "swing2", "spin": [0.10, 0.74, 2.0], "again": 0.56, "bhakti": 1.5},
	# the stone hammer: slow, and the ground feels every blow
	"h1": {"clip": "Heavy_Sweep", "from": 0.0, "hit": 0.52, "out": 0.82, "to": 1.3, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 3.1, "arc": 170.0, "dmg": 30.0, "power": 3.0, "poise": 20.0, "lunge": 2.0, "effect": "down", "sound": "swing2"},
	"h3": {"clip": "Heavy_Back", "from": 0.0, "hit": 0.46, "out": 0.76, "to": 1.25, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 3.1, "arc": 170.0, "dmg": 32.0, "power": 3.0, "poise": 20.0, "lunge": 1.8, "effect": "down", "sound": "swing2"},
	"h2": {"clip": "Gada_Slam", "from": 0.0, "hit": 0.4, "out": 0.66, "to": 1.2, "wind": 0.8, "snap": 0.8, "rest": 0.8, "shape": "slam", "range": 3.6, "dmg": 40.0, "power": 2.2, "poise": 28.0, "lunge": 2.2, "effect": "down", "sound": "swing2"},
	"h_quake": {"clip": "Gada_Over", "from": 0.0, "hold": 0.34, "hit": 0.66, "out": 0.96, "to": 1.5, "wind": 0.9, "snap": 0.9, "rest": 0.9, "shape": "slam", "range": 4.4, "dmg": 46.0, "power": 2.6, "poise": 36.0, "lunge": 2.0, "effect": "down", "sound": "swing2", "charge": 1.5},
	"h_launch": {"clip": "Gada_Rise", "from": 0.0, "hit": 0.34, "out": 0.58, "to": 1.05, "wind": 0.8, "snap": 0.8, "rest": 0.8, "shape": "arc", "range": 3.2, "arc": 130.0, "dmg": 34.0, "power": 0.8, "poise": 28.0, "lunge": 2.0, "effect": "launch", "sound": "swing2"},
	# the bamboo bow: fast and far; a full draw goes through a row of them
	"b1": {"clip": "Bow_Draw", "from": 0.3, "hit": 1.06, "out": 1.18, "to": 1.6, "wind": 2.5, "snap": 1.6, "rest": 1.9, "shape": "shot", "shot": "arrow", "range": 24.0, "dmg": 14.0, "power": 0.5, "poise": 4.0, "lunge": 0.0, "sound": "swing0"},
	"b2": {"clip": "Bow_Draw", "from": 0.2, "hold": 0.95, "hit": 1.06, "out": 1.25, "to": 1.7, "wind": 2.1, "snap": 1.4, "rest": 1.6, "shape": "shot", "shot": "arrow", "range": 30.0, "dmg": 22.0, "power": 1.4, "poise": 10.0, "lunge": 0.0, "effect": "down", "sound": "swing1", "charge": 1.3, "pierce": true},
	# a young palm torn out of the ground: slow and enormous
	"t1": {"clip": "Heavy_Sweep", "from": 0.0, "hit": 0.52, "out": 0.86, "to": 1.35, "wind": 0.85, "snap": 0.85, "rest": 0.85, "shape": "arc", "range": 4.4, "arc": 200.0, "dmg": 34.0, "power": 4.0, "poise": 26.0, "lunge": 1.2, "effect": "down", "sound": "swing2", "wear": 1},
	"t2": {"clip": "Gada_Whirl", "from": 0.0, "hit": 0.42, "out": 0.78, "to": 1.2, "wind": 0.85, "snap": 0.85, "rest": 0.85, "shape": "ring", "range": 4.4, "dmg": 38.0, "power": 4.5, "poise": 26.0, "lunge": 1.0, "effect": "down", "sound": "swing2", "spin": [0.24, 0.7, 1.0], "wear": 1},
	"t_over": {"clip": "Gada_Over", "from": 0.0, "hold": 0.34, "hit": 0.66, "out": 0.98, "to": 1.5, "wind": 0.85, "snap": 0.85, "rest": 0.85, "shape": "line", "range": 5.4, "width": 1.6, "dmg": 60.0, "power": 2.5, "poise": 40.0, "lunge": 1.0, "effect": "down", "sound": "swing2", "wear": 2, "charge": 0.8, "crash": 3.0},
	# bare hands and feet: only when he lays his weapons down (hero.bare_hands)
	"p1": {"clip": "Fist_1", "from": 0.0, "hit": 0.16, "out": 0.26, "to": 0.55, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 2.2, "arc": 120.0, "dmg": 13.0, "power": 0.6, "poise": 5.0, "lunge": 2.2, "sound": "swing0"},
	"p2": {"clip": "Fist_2", "from": 0.0, "hit": 0.2, "out": 0.32, "to": 0.65, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 2.2, "arc": 120.0, "dmg": 16.0, "power": 0.9, "poise": 7.0, "lunge": 1.8, "sound": "swing1"},
	"p3": {"clip": "Gada_Kick", "from": 0.03, "hit": 0.28, "out": 0.5, "to": 0.9, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "arc", "range": 2.4, "arc": 110.0, "dmg": 18.0, "power": 1.4, "poise": 9.0, "lunge": 1.8, "sound": "swing1", "limb": true},
	"p4": {"clip": "Kick_Spin", "from": 0.12, "hit": 0.47, "out": 0.62, "to": 1.0, "wind": 1.5, "snap": 1.5, "rest": 1.4, "shape": "arc", "range": 2.6, "arc": 170.0, "dmg": 30.0, "power": 2.2, "poise": 16.0, "lunge": 2.0, "effect": "down", "sound": "swing2", "limb": true},
	"p_over": {"clip": "Gada_Over", "from": 0.0, "hold": 0.34, "hit": 0.66, "out": 0.88, "to": 1.4, "wind": 1.0, "snap": 1.0, "rest": 1.0, "shape": "slam", "range": 2.8, "dmg": 36.0, "power": 1.8, "poise": 24.0, "lunge": 2.4, "effect": "down", "sound": "swing2"},
	"p_round": {"clip": "Kick_Roundhouse", "from": 0.14, "hit": 0.44, "out": 0.56, "to": 0.95, "wind": 1.4, "snap": 1.4, "rest": 1.2, "shape": "arc", "range": 2.6, "arc": 170.0, "dmg": 26.0, "power": 2.4, "poise": 16.0, "lunge": 2.0, "effect": "down", "sound": "swing2", "limb": true},
	# to finish a stunned enemy: two moves run on, the last one kills
	"f_kick": {"clip": "Gada_Kick", "from": 0.03, "hit": 0.28, "out": 0.5, "to": 0.6, "wind": 1.1, "snap": 1.1, "rest": 1.1, "sound": "swing0", "limb": true},
	"f_round": {"clip": "Kick_Roundhouse", "from": 0.14, "hit": 0.44, "out": 0.56, "to": 0.7, "wind": 1.5, "snap": 1.4, "rest": 1.0, "sound": "swing1", "limb": true},
	"f_over": {"clip": "Gada_Over", "from": 0.0, "hit": 0.66, "out": 0.98, "to": 1.3, "wind": 1.0, "snap": 1.0, "rest": 1.0, "glow": 1.6, "sound": "swing2", "slam": true},
	"f_golf": {"clip": "Gada_Rise", "from": 0.0, "hit": 0.34, "out": 0.62, "to": 1.05, "wind": 1.0, "snap": 1.0, "rest": 1.0, "glow": 1.3, "sound": "swing2"},
	"f_stab": {"clip": "Spear_3", "from": 0.0, "hit": 0.32, "out": 0.54, "to": 0.62, "wind": 1.0, "snap": 1.0, "rest": 1.0, "sound": "swing1"},
	"f_spin": {"clip": "Kick_Spin", "from": 0.12, "hit": 0.47, "out": 0.8, "to": 1.3, "wind": 1.4, "snap": 1.4, "rest": 1.0, "sound": "swing2", "limb": true},
}

## What follows what. after: a heavy blow pressed after the 1st, 2nd, 3rd light one.
const KIT := {
	"gada": {"name": "Gada", "light": ["g1", "g2", "g3", "g4"], "heavy": "g_over", "after": ["g_spin", "g_launch", "g_over"], "dash": "g_dash",
		"finish": [["f_kick", "f_over"], ["f_round", "f_golf"]], "speed": 1.0},
	"spear": {"name": "Spear", "light": ["s1", "s2", "s3"], "heavy": "s_throw", "after": ["s_sweep", "s_sweep", "s_throw"], "dash": "s_dash",
		"finish": [["f_stab", "f_kick"]], "speed": 1.0},
	"sling": {"name": "Sling", "light": ["k1"], "heavy": "k2", "after": ["k2"], "dash": "k1",
		"finish": [["f_round", "f_spin"]], "speed": 1.0},
	"club": {"name": "Mango-wood club", "light": ["c1", "c2", "c3", "c4", "c5"], "heavy": "c_rush", "after": ["c_whirl", "c_whirl", "g_launch", "c_rush"], "dash": "c_rush",
		"finish": [["f_kick", "f_round", "f_over"]], "speed": 1.08},
	"hammer": {"name": "Stone hammer", "light": ["h1", "h3", "h2"], "heavy": "h_quake", "after": ["h_launch", "h_launch", "h_quake"], "dash": "h2",
		"finish": [["f_kick", "f_over"], ["f_golf"]], "speed": 0.9},
	"bow": {"name": "Bamboo bow", "light": ["b1"], "heavy": "b2", "after": ["b2"], "dash": "b1",
		"finish": [["f_round", "f_spin"]], "speed": 1.0},
	"fists": {"name": "Bare hands", "light": ["p1", "p2", "p3", "p4"], "heavy": "p_over", "after": ["p_round", "p_round", "p_over"], "dash": "p3",
		"finish": [["f_kick", "f_round"]], "speed": 1.05},
	"tree": {"name": "Uprooted palm", "light": ["t1", "t2"], "heavy": "t_over", "after": ["t_over", "t_over"], "dash": "t1",
		"finish": [["f_over"]], "speed": 0.8},
}
static var ORDER: Array = ["gada", "spear", "sling"] ## what he owns; the bag adds what he makes
const SHOOTS := ["sling", "bow"] ## strike from afar, also out of a tree
const QUIVER := 12
const PALM_LIFE := 7 ## blows before the palm breaks
const SPEARS := 3

static var _table := {}


## How well a weapon works against a kind of enemy, and how strong each kind is:
## all of it in slice/damage.json, to be tuned without touching the code.
static func table() -> Dictionary:
	if _table.is_empty():
		_table = JSON.parse_string(FileAccess.get_file_as_string("res://slice/damage.json"))
	return _table


static func suits(weapon: String, kind: String) -> float:
	return float((table().weapons.get(weapon, {}) as Dictionary).get(kind, 1.0))


static func strength(kind: String, what: String) -> float:
	return float((table().enemies.get(kind, {}) as Dictionary).get(what, 1.0))
