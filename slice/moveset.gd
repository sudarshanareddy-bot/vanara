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
##   hold     the moment at which a held button keeps him charging

const M := {
	# the gada: heavy, round blows that build to a slam
	"g1": {"clip": "Sword_Regular_A", "from": 0.02, "hit": 0.24, "out": 0.3, "to": 0.43, "wind": 1.25, "snap": 1.5, "rest": 0.7, "shape": "arc", "range": 2.5, "arc": 150.0, "dmg": 14.0, "power": 1.0, "poise": 6.0, "lunge": 2.2, "sound": "swing0"},
	"g2": {"clip": "Sword_Regular_B", "from": 0.06, "hit": 0.27, "out": 0.33, "to": 0.53, "wind": 1.25, "snap": 1.5, "rest": 0.75, "shape": "arc", "range": 2.5, "arc": 150.0, "dmg": 16.0, "power": 1.0, "poise": 6.0, "lunge": 1.8, "sound": "swing1"},
	"g3": {"clip": "Kick_Spin", "from": 0.12, "hit": 0.47, "out": 0.62, "to": 0.95, "wind": 1.6, "snap": 1.5, "rest": 1.5, "shape": "arc", "range": 2.2, "arc": 170.0, "dmg": 15.0, "power": 2.0, "poise": 8.0, "lunge": 1.8, "sound": "swing1", "limb": true},
	"g4": {"clip": "Sword_Regular_C", "from": 0.08, "hit": 0.82, "out": 0.98, "to": 1.5, "wind": 1.7, "snap": 2.0, "rest": 1.5, "shape": "slam", "range": 3.3, "dmg": 30.0, "power": 1.8, "poise": 16.0, "lunge": 2.0, "effect": "down", "sound": "swing2"},
	"g_over": {"clip": "Overhead_Slam", "from": 0.1, "hold": 0.5, "hit": 0.76, "out": 0.95, "to": 1.4, "wind": 1.15, "snap": 1.9, "rest": 1.2, "shape": "slam", "range": 3.0, "dmg": 34.0, "power": 1.8, "poise": 24.0, "lunge": 2.6, "effect": "down", "sound": "swing2", "charge": 1.4},
	"g_spin": {"clip": "Two_Hand_Swing", "from": 0.22, "hit": 0.5, "out": 0.72, "to": 1.1, "wind": 1.3, "snap": 0.75, "rest": 1.3, "shape": "ring", "range": 2.9, "dmg": 22.0, "power": 2.4, "poise": 14.0, "lunge": 1.2, "sound": "swing2", "spin": [0.36, 0.72, 1.0], "again": 0.62},
	"g_launch": {"clip": "Golf_Drive", "from": 1.02, "hit": 1.5, "out": 1.66, "to": 2.0, "wind": 1.5, "snap": 1.7, "rest": 1.1, "shape": "arc", "range": 2.8, "arc": 130.0, "dmg": 20.0, "power": 0.5, "poise": 18.0, "lunge": 2.0, "effect": "launch", "sound": "swing2"},
	"g_dash": {"clip": "Sword_Dash", "from": 0.12, "hit": 0.34, "out": 0.5, "to": 1.0, "wind": 1.5, "snap": 1.3, "rest": 1.4, "shape": "line", "range": 3.0, "width": 1.2, "dmg": 20.0, "power": 2.2, "poise": 10.0, "lunge": 4.5, "sound": "swing1"},
	# the spear: long, narrow and quick; keeps them away
	"s1": {"clip": "Spear_Thrust", "from": 0.18, "hit": 0.4, "out": 0.5, "to": 0.95, "wind": 1.5, "snap": 1.5, "rest": 1.5, "shape": "line", "range": 3.7, "width": 0.75, "dmg": 13.0, "power": 0.7, "poise": 5.0, "lunge": 1.6, "sound": "swing0"},
	"s2": {"clip": "Staff_Combo", "from": 0.22, "hit": 0.5, "out": 0.62, "to": 0.85, "wind": 1.6, "snap": 1.4, "rest": 1.0, "shape": "arc", "range": 3.2, "arc": 120.0, "dmg": 13.0, "power": 1.0, "poise": 5.0, "lunge": 1.4, "sound": "swing1"},
	"s3": {"clip": "Staff_Combo", "from": 0.85, "hit": 1.16, "out": 1.3, "to": 1.75, "wind": 1.6, "snap": 1.8, "rest": 1.4, "shape": "line", "range": 4.2, "width": 0.9, "dmg": 24.0, "power": 2.6, "poise": 12.0, "lunge": 3.2, "effect": "down", "sound": "swing2"},
	"s_sweep": {"clip": "Two_Hand_Swing", "from": 0.24, "hit": 0.5, "out": 0.74, "to": 1.1, "wind": 1.5, "snap": 0.75, "rest": 1.3, "shape": "ring", "range": 3.7, "dmg": 15.0, "power": 1.5, "poise": 8.0, "lunge": 0.8, "sound": "swing2", "spin": [0.36, 0.74, 1.0]},
	"s_throw": {"clip": "Spear_Throw", "from": 0.1, "hold": 0.44, "hit": 0.62, "out": 0.8, "to": 1.15, "wind": 1.5, "snap": 1.3, "rest": 1.3, "shape": "shot", "shot": "spear", "range": 16.0, "dmg": 26.0, "power": 1.0, "poise": 14.0, "lunge": 0.0, "effect": "pin", "sound": "swing1", "charge": 0.8},
	"s_dash": {"clip": "Spear_Thrust", "from": 0.26, "hit": 0.4, "out": 0.6, "to": 0.95, "wind": 0.9, "snap": 1.2, "rest": 1.3, "shape": "line", "range": 4.0, "width": 1.1, "dmg": 21.0, "power": 1.8, "poise": 9.0, "lunge": 5.0, "sound": "swing1"},
	# the sling: from a distance, from the trees
	"k1": {"clip": "Knife_Throw", "from": 0.08, "hit": 0.36, "out": 0.44, "to": 0.62, "wind": 1.35, "snap": 1.4, "rest": 1.0, "shape": "shot", "shot": "stone", "range": 17.0, "dmg": 11.0, "power": 0.6, "poise": 3.0, "lunge": 0.0, "sound": "swing1"},
	"k2": {"clip": "Spear_Throw", "from": 0.12, "hold": 0.4, "hit": 0.6, "out": 0.76, "to": 1.05, "wind": 1.0, "snap": 1.3, "rest": 1.3, "shape": "shot", "shot": "big", "range": 22.0, "dmg": 24.0, "power": 2.0, "poise": 12.0, "lunge": 0.0, "effect": "down", "sound": "swing2", "charge": 1.6},
	# a young palm torn out of the ground: slow and enormous
	"t1": {"clip": "Two_Hand_Swing", "from": 0.2, "hit": 0.52, "out": 0.86, "to": 1.3, "wind": 0.85, "snap": 0.9, "rest": 1.1, "shape": "arc", "range": 4.4, "arc": 200.0, "dmg": 34.0, "power": 4.0, "poise": 26.0, "lunge": 1.2, "effect": "down", "sound": "swing2", "wear": 1},
	"t2": {"clip": "Two_Hand_Swing", "from": 0.26, "hit": 0.5, "out": 0.86, "to": 1.3, "wind": 0.8, "snap": 0.6, "rest": 1.1, "shape": "ring", "range": 4.4, "dmg": 38.0, "power": 4.5, "poise": 26.0, "lunge": 1.0, "effect": "down", "sound": "swing2", "spin": [0.36, 0.84, 1.0], "wear": 1},
	"t_over": {"clip": "Overhead_Slam", "from": 0.1, "hold": 0.5, "hit": 0.77, "out": 1.1, "to": 1.6, "wind": 0.85, "snap": 1.5, "rest": 1.1, "shape": "line", "range": 5.4, "width": 1.6, "dmg": 60.0, "power": 2.5, "poise": 40.0, "lunge": 1.0, "effect": "down", "sound": "swing2", "wear": 2, "charge": 0.8, "crash": 3.0},
	# to finish a stunned enemy: two moves run on, the last one kills
	"f_kick": {"clip": "Kick_Front", "from": 0.16, "hit": 0.38, "out": 0.5, "to": 0.62, "wind": 1.5, "snap": 1.4, "rest": 1.0, "sound": "swing0", "limb": true},
	"f_round": {"clip": "Kick_Roundhouse", "from": 0.14, "hit": 0.44, "out": 0.56, "to": 0.7, "wind": 1.5, "snap": 1.4, "rest": 1.0, "sound": "swing1", "limb": true},
	"f_over": {"clip": "Overhead_Slam", "from": 0.3, "hit": 0.76, "out": 1.1, "to": 1.4, "wind": 1.1, "snap": 1.8, "rest": 0.9, "sound": "swing2", "slam": true},
	"f_golf": {"clip": "Golf_Drive", "from": 1.02, "hit": 1.5, "out": 1.8, "to": 2.3, "wind": 1.3, "snap": 1.6, "rest": 0.9, "sound": "swing2"},
	"f_stab": {"clip": "Spear_Thrust", "from": 0.18, "hit": 0.4, "out": 0.62, "to": 0.7, "wind": 1.2, "snap": 1.5, "rest": 0.6, "sound": "swing1"},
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
	"tree": {"name": "Uprooted palm", "light": ["t1", "t2"], "heavy": "t_over", "after": ["t_over", "t_over"], "dash": "t1",
		"finish": [["f_over"]], "speed": 0.8},
}
const ORDER := ["gada", "spear", "sling"]
const PALM_LIFE := 7 ## blows before the palm breaks
const SPEARS := 3
