class_name SliceProps
extends RefCounted
## Small things the steps of a level use: to gather, to carry, to break, to
## light. Each is a short list of plain shapes, so that a new one is a line or
## two, and an artist can swap any of them for a real model.
##
## A part: [shape, size, place, colour, turn]. Shapes: box, ball, rod
## [radius below, radius above, height], ring [radius, thickness].

const WOOD := Color(0.36, 0.22, 0.11)
const STRAW := Color(0.46, 0.36, 0.18)
const DARK := Color(0.2, 0.12, 0.07)
const BRASS := Color(0.86, 0.6, 0.2)
const STONE := Color(0.62, 0.58, 0.52)
const IRON := Color(0.18, 0.17, 0.17)
const CLAY := Color(0.6, 0.31, 0.17)
const CLOTH := Color(0.75, 0.6, 0.36)
const RED := Color(0.65, 0.09, 0.05)
const GREEN := Color(0.17, 0.33, 0.09)

static var _mats := {}


static func parts(kind: String) -> Array:
	match kind:
		"sandalwood":
			return [["rod", [0.09, 0.08, 1.5], [0, 0.1, -0.12], Color(0.62, 0.38, 0.22), [0, 0, 90]], ["rod", [0.09, 0.08, 1.4], [0, 0.1, 0.1], Color(0.56, 0.33, 0.18), [0, 0, 90]], ["rod", [0.08, 0.08, 1.45], [0, 0.25, 0], Color(0.66, 0.42, 0.25), [0, 0, 90]], ["ring", [0.2, 0.03], [0.4, 0.16, 0], RED, [0, 0, 90]], ["ring", [0.2, 0.03], [-0.4, 0.16, 0], RED, [0, 0, 90]]]
		"flower":
			var out := [["rod", [0.3, 0.36, 0.2], [0, 0.1, 0], CLOTH, []]]
			for i in 14:
				var a := i * 2.4
				var r := 0.3 * sqrt((i + 0.5) / 14.0)
				out.append(["ball", [0.095], [cos(a) * r, 0.24 + 0.06 * (1.0 - r / 0.3), sin(a) * r], [Color(1.0, 0.55, 0.05), Color(0.95, 0.9, 0.75), Color(0.85, 0.15, 0.2)][i % 3], []])
			return out
		"sack":
			return [["ball", [0.34, 0.5], [0, 0.25, 0], CLOTH, []], ["ball", [0.12, 0.2], [0, 0.52, 0], CLOTH.darkened(0.15), []], ["ring", [0.1, 0.03], [0, 0.47, 0], RED, []]]
		"jar", "water":
			return [["ball", [0.28, 0.46], [0, 0.24, 0], CLAY if kind == "jar" else BRASS, []], ["rod", [0.12, 0.17, 0.16], [0, 0.5, 0], CLAY if kind == "jar" else BRASS, []], ["ring", [0.16, 0.03], [0, 0.58, 0], (CLAY if kind == "jar" else BRASS).lightened(0.15), []]]
		"honey":
			return [["ball", [0.28, 0.46], [0, 0.24, 0], CLAY, []], ["rod", [0.15, 0.19, 0.12], [0, 0.48, 0], CLAY, []], ["ring", [0.21, 0.03], [0, 0.545, 0], CLAY.lightened(0.15), []], ["ball", [0.175, 0.07], [0, 0.545, 0], Color(0.80, 0.44, 0.05), []], ["rod", [0.012, 0.022, 0.2], [0.21, 0.47, 0.03], Color(0.80, 0.44, 0.05), [0, 0, 14]]]
		"honeycomb": # hangs from a bough, dark and golden, bees' work of a summer; under it a pot to fill
			var bark := Color(0.20, 0.135, 0.085)
			var wax := Color(0.42, 0.25, 0.035)
			var out := [["rod", [0.045, 0.10, 2.7], [1.05, 2.28, 0.85], bark, [0, -45, -86]], # a bough of the tree the level puts behind it, up the picture
				["ball", [0.21, 0.34], [0.72, 0.17, 0], CLAY, []], ["ring", [0.14, 0.028], [0.72, 0.335, 0], CLAY.lightened(0.15), []], ["ball", [0.115, 0.05], [0.72, 0.325, 0], Color(0.62, 0.30, 0.03), []]]
			for i in 5: # three broad combs side by side, drawn down to a drop
				out.append(["ball", [[0.13, 0.17, 0.19, 0.16, 0.11][i], [0.42, 0.66, 0.78, 0.60, 0.36][i]], [0.12 + i * 0.105, [2.02, 1.90, 1.84, 1.92, 2.02][i], [0.02, -0.03, 0.03, -0.02, 0.01][i]], [wax, Color(0.55, 0.35, 0.05), Color(0.70, 0.47, 0.08)][i % 3], []])
			out.append(["rod", [0.008, 0.012, 1.1], [0.36, 0.95, 0.03], Color(0.95, 0.58, 0.08), [0, 0, 5]])
			return out
		"spring": # sweet water in the old rim, risen to the brim
			var out := [["well", [1.14], [0, 0.10, 0], Color.WHITE, []]]
			for i in 10:
				var a := TAU * i / 10.0 + 0.2 * sin(i * 3.0)
				out.append(["rock", [0.27 + 0.08 * sin(i * 2.3), i % 5], [cos(a) * 1.25, 0.05, sin(a) * 1.25], STONE, [0, i * 50.0, 0]])
			return out
		"chest":
			return [["box", [0.8, 0.42, 0.5], [0, 0.21, 0], WOOD, []], ["rod", [0.25, 0.25, 0.8], [0, 0.42, 0], WOOD.lightened(0.08), [0, 0, 90]], ["box", [0.06, 0.62, 0.54], [-0.26, 0.33, 0], BRASS, []], ["box", [0.06, 0.62, 0.54], [0.26, 0.33, 0], BRASS, []], ["ball", [0.07], [0, 0.4, 0.27], BRASS, []]]
		"block":
			return [["box", [1.15, 0.62, 0.95], [0, 0.31, 0], STONE, []], ["box", [0.5, 0.03, 0.05], [0, 0.63, 0.1], Color(0.95, 0.45, 0.08), []], ["box", [0.05, 0.03, 0.4], [-0.1, 0.63, 0], Color(0.95, 0.45, 0.08), []], ["box", [0.05, 0.03, 0.3], [0.16, 0.63, -0.02], Color(0.95, 0.45, 0.08), []]]
		"weight": # Maya's golden weight: a stepped block, a band, a lotus knob
			var gold := Color(0.92, 0.66, 0.2)
			return [["box", [1.1, 0.16, 1.1], [0, 0.08, 0], gold.darkened(0.25), []], ["box", [0.92, 0.42, 0.92], [0, 0.36, 0], gold, []], ["box", [0.98, 0.08, 0.98], [0, 0.36, 0], RED, []], ["box", [0.74, 0.1, 0.74], [0, 0.61, 0], gold.darkened(0.12), []],
				["ball", [0.2, 0.24], [0, 0.74, 0], gold.lightened(0.1), []], ["ring", [0.24, 0.04], [0, 0.67, 0], gold.darkened(0.3), []]]
		"timber":
			return [["rod", [0.17, 0.15, 2.4], [0, 0.17, 0], WOOD, [0, 0, 90]], ["ring", [0.17, 0.03], [0.7, 0.17, 0], CLOTH, [0, 0, 90]], ["ring", [0.17, 0.03], [-0.7, 0.17, 0], CLOTH, [0, 0, 90]]]
		"flame":
			return [["rod", [0.05, 0.07, 0.8], [0, 0.4, 0], DARK, []], ["rod", [0.09, 0.15, 0.2], [0, 0.85, 0], BRASS, []], ["fire", [0.32], [0, 0.95, 0], RED, []]]
		"turtle": # a sea turtle: domed shell with its plates, a rim, long front flippers
			var skin := Color(0.36, 0.38, 0.24)
			var shell := Color(0.16, 0.14, 0.07)
			var out := [["ball", [0.5, 0.42], [0, 0.2, -0.04], shell, []], ["rod", [0.5, 0.42, 0.1], [0, 0.17, -0.04], Color(0.42, 0.36, 0.2), []],
				["ball", [0.13, 0.2], [0, 0.22, 0.6], skin, []], ["ball", [0.09, 0.14], [0, 0.2, 0.71], skin.darkened(0.2), []], ["rod", [0.1, 0.12, 0.24], [0, 0.18, 0.46], skin, [80, 0, 0]],
				["ball", [0.022], [0.09, 0.27, 0.66], Color(0.02, 0.02, 0.02), []], ["ball", [0.022], [-0.09, 0.27, 0.66], Color(0.02, 0.02, 0.02), []],
				["box", [0.2, 0.05, 0.62], [0.58, 0.1, 0.3], skin, [0, 58, -14]], ["box", [0.2, 0.05, 0.62], [-0.58, 0.1, 0.3], skin, [0, -58, 14]],
				["box", [0.16, 0.05, 0.34], [0.4, 0.08, -0.46], skin, [0, -40, -8]], ["box", [0.16, 0.05, 0.34], [-0.4, 0.08, -0.46], skin, [0, 40, 8]]]
			for q in [[0, 0.0], [0, 0.2], [0, -0.21], [0.2, 0.1], [-0.2, 0.1], [0.2, -0.12], [-0.2, -0.12]]: # plates
				out.append(["rod", [0.105, 0.085, 0.05], [q[0], 0.4 - (q[0] * q[0] + q[1] * q[1]) * 1.05, q[1] - 0.04], shell.lightened(0.16), [q[1] * 95.0, 0, -q[0] * 95.0]])
			return out
		"squirrel":
			return [["ball", [0.11, 0.2], [0, 0.12, 0], Color(0.5, 0.36, 0.2), []], ["ball", [0.075, 0.13], [0, 0.24, 0.09], Color(0.55, 0.4, 0.24), []], ["ball", [0.09, 0.4], [0, 0.24, -0.16], Color(0.62, 0.48, 0.3), [-25, 0, 0]], ["box", [0.015, 0.02, 0.2], [0, 0.22, -0.01], Color(0.95, 0.9, 0.75), []]]
		"nest":
			return [["ring", [0.55, 0.16], [0, 0.14, 0], DARK, []], ["ring", [0.42, 0.13], [0, 0.08, 0], WOOD, []], ["ball", [0.15, 0.36], [0.1, 0.24, 0.05], Color(0.93, 0.88, 0.76), []], ["ball", [0.15, 0.36], [-0.16, 0.23, -0.05], Color(0.93, 0.86, 0.72), []]]
		"eyrie": # a great bird's empty nest, for its young to be laid in
			var out := [["ring", [0.84, 0.13], [0, 0.13, 0], DARK, []], ["ring", [0.8, 0.11], [0, 0.29, 0], DARK.lightened(0.05), []], ["rod", [0.66, 0.74, 0.1], [0, 0.07, 0], CLOTH.darkened(0.35), []]]
			for i in 64: # sticks laid one over the other, all the way round
				var a := i * 2.4
				var up := 0.06 + 0.31 * (i / 63.0)
				var r := 0.82 - 0.07 * sin(i * 1.7) + 0.06 * (1.0 - up)
				out.append(["rod", [0.03, 0.016, 0.78 + 0.2 * sin(i * 2.3)], [cos(a) * r, up, sin(a) * r], [WOOD, DARK, WOOD.lightened(0.14), CLOTH.darkened(0.45)][i % 4], [84.0 + 9.0 * sin(i * 5.1), rad_to_deg(-a) + 17.0 * sin(i * 3.3), 0]])
			return out
		"chick": # an eagle's child: down, small wings laid close, a hooked beak
			var down_ := Color(0.86, 0.83, 0.76)
			return [["ball", [0.17, 0.3], [0, 0.16, -0.02], down_, []], ["ball", [0.105, 0.2], [0, 0.35, 0.05], down_.lightened(0.1), []], ["rod", [0.036, 0.008, 0.09], [0, 0.335, 0.17], Color(0.88, 0.62, 0.16), [108, 0, 0]],
				["ball", [0.017], [0.068, 0.37, 0.115], Color(0.03, 0.02, 0.02), []], ["ball", [0.017], [-0.068, 0.37, 0.115], Color(0.03, 0.02, 0.02), []],
				["ball", [0.06, 0.25], [0.155, 0.17, -0.04], Color(0.62, 0.55, 0.45), [14, 0, 14]], ["ball", [0.06, 0.25], [-0.155, 0.17, -0.04], Color(0.62, 0.55, 0.45), [14, 0, -14]],
				["ball", [0.05, 0.05], [0.07, 0.02, 0.08], Color(0.88, 0.62, 0.16), []], ["ball", [0.05, 0.05], [-0.07, 0.02, 0.08], Color(0.88, 0.62, 0.16), []]]
		"child": # a small vanara wrapped up to the chin, asleep against the cold
			var wool := Color(0.62, 0.2, 0.12)
			var fur := Color(0.36, 0.22, 0.13)
			return [["ball", [0.21, 0.5], [0, 0.24, 0], wool, []], ["ball", [0.22, 0.2], [0, 0.1, 0.02], wool.darkened(0.12), []], ["ring", [0.17, 0.035], [0, 0.42, 0.01], Color(0.9, 0.66, 0.25), [8, 0, 0]],
				["ball", [0.13, 0.27], [0, 0.55, 0], fur, []], ["ball", [0.098, 0.2], [0, 0.545, 0.05], Color(0.66, 0.46, 0.33), []], ["ball", [0.045, 0.06], [0, 0.505, 0.135], Color(0.7, 0.5, 0.37), []],
				["box", [0.042, 0.007, 0.012], [0.042, 0.565, 0.139], Color(0.12, 0.06, 0.04), [0, 16, -8]], ["box", [0.042, 0.007, 0.012], [-0.042, 0.565, 0.139], Color(0.12, 0.06, 0.04), [0, -16, 8]],
				["ball", [0.04, 0.07], [0.125, 0.57, 0.0], Color(0.6, 0.41, 0.3), []], ["ball", [0.04, 0.07], [-0.125, 0.57, 0.0], Color(0.6, 0.41, 0.3), []],
				["box", [0.05, 0.36, 0.02], [0.05, 0.27, 0.2], wool.lightened(0.12), [-6, 0, 28]]]
		"bier": # a slab of the field, squared for one who is mourned, flowers at its foot
			var out := [["box", [2.2, 0.3, 0.98], [0, 0.15, 0], Color(0.5, 0.47, 0.43), []], ["box", [2.5, 0.12, 1.3], [0, 0.05, 0], Color(0.42, 0.39, 0.36), []]]
			out.append(["ball", [0.24, 0.17], [0.72, 0.31, 0], Color(0.6, 0.16, 0.1), []]) # a cushion under the head
			for i in 44: # one long string of marigolds along the stone
				var x := -1.08 + i * 0.05
				out.append(["ball", [0.034, 0.055], [x, 0.24 - 0.09 * absf(sin(x * 3.6)), -0.515], [Color(0.95, 0.5, 0.06), Color(0.88, 0.36, 0.05)][i % 2], []])
			return out
		"cage", "pen": # for birds, for deer; who sits in it is a real animal (marks.gd: inside), seen from above through the open bars
			var r := 0.62 if kind == "cage" else 1.05
			var out := [["rod", [r - 0.05, r - 0.05, 0.05], [0, 0.03, 0], STRAW, []]]
			for y in [0.06, 0.75, 1.42]:
				out.append(["ring", [r - 0.02, 0.05], [0, y, 0], DARK, []])
			var bars := 10 if kind == "cage" else 14
			for i in bars:
				out.append(["rod", [0.025, 0.025, 1.4], [cos(TAU * i / bars) * (r - 0.04), 0.72, sin(TAU * i / bars) * (r - 0.04)], WOOD, []])
			for i in 3:
				out.append(["rod", [0.025, 0.025, r * 2.0], [0, 1.43, 0], WOOD, [90, 60.0 * i, 0]])
			return out
		"cage_open", "pen_open": # broken: straw, stumps in the lowest hoop, the other hoops and the bars lying about
			var r := 0.62 if kind == "cage_open" else 1.05
			var out := [["rod", [r - 0.05, r - 0.05, 0.05], [0, 0.03, 0], STRAW, []], ["ring", [r - 0.02, 0.05], [0, 0.06, 0], DARK, []], ["ring", [r - 0.02, 0.05], [-r * 1.3, 0.3, 0.3], DARK, [0, 0, 28]]]
			for i in 7:
				var a := TAU * i / 7.0
				out.append(["rod", [0.025, 0.012, 0.3 + 0.12 * (i % 3)], [cos(a) * (r - 0.04), 0.2, sin(a) * (r - 0.04)], WOOD, []])
			for i in 6:
				out.append(["rod", [0.025, 0.025, 1.1], [r * 0.7 + 0.13 * i, 0.09, -0.5 + 0.2 * i], WOOD, [90, 31.0 * i, 0]])
			return out
		"thorns":
			var out := []
			for i in 13:
				var a := i * 2.4
				out.append(["rod", [0.07, 0.015, 1.9 + 0.5 * sin(i * 3.0)], [cos(a) * 0.5, 0.75, sin(a) * 0.5], DARK.lerp(RED, 0.2 * (i % 3)), [40.0 * cos(a), 30.0 * i, 40.0 * sin(a)]])
			return out
		"chain":
			var out := [["rod", [0.3, 0.24, 1.3], [0, 0.6, 0], STONE.darkened(0.3), []]]
			for i in 7:
				out.append(["ring", [0.17, 0.05], [0.2 + i * 0.22, 0.95 - i * 0.12, 0], IRON, [90.0 * (i % 2), 0, 20]])
			return out
		"serpent", "coils", "bonds", "slither", "feather", "banner", "black_banner": # made by SliceSerpent and SliceBanner
			return []
		"mortar": # the healer's stone: a block, a bowl hewn into it, leaves, jars; the pestle comes last
			return [["box", [0.8, 0.42, 0.62], [0, 0.21, 0], Color(0.47, 0.45, 0.42), []], ["rod", [0.24, 0.17, 0.2], [0, 0.5, 0], Color(0.36, 0.34, 0.32), []], ["rod", [0.19, 0.19, 0.02], [0, 0.601, 0], Color(0.24, 0.4, 0.13), []],
				["ball", [0.11, 0.2], [0.3, 0.52, 0.18], Color(0.62, 0.3, 0.16), []], ["ball", [0.09, 0.17], [0.32, 0.5, -0.05], Color(0.7, 0.38, 0.2), []], ["ball", [0.16, 0.05], [-0.28, 0.44, 0.14], Color(0.26, 0.46, 0.14), []],
				["rod", [0.05, 0.035, 0.36], [0.05, 0.72, 0], Color(0.4, 0.38, 0.35), [0, 0, -12]]]
		"campfire": # crossed logs in a ring of stones; whoever lights it adds the fire
			var out := [["rod", [0.62, 0.5, 0.05], [0, 0.03, 0], Color(0.07, 0.06, 0.055), []]]
			for i in 11:
				var a := TAU * i / 11.0
				out.append(["rock", [0.15 + 0.03 * sin(i * 2.7), i % 3], [cos(a) * 0.68, 0.05, sin(a) * 0.68], STONE, [0, i * 67, 0]])
			for i in 7:
				var a := TAU * i / 7.0
				out.append(["rod", [0.075, 0.055, 0.95], [cos(a) * 0.27, 0.36, sin(a) * 0.27], [WOOD, DARK, WOOD.darkened(0.2)][i % 3], [33, rad_to_deg(atan2(-cos(a), -sin(a))), 0]])
			return out
		"embers": # what is left of a siege engine: charred beams across each other on scorched ground
			var beams := [["rod", [0.85, 0.6, 0.04], [0, 0.02, 0], Color(0.06, 0.05, 0.045), []]]
			for q in [[0.0, 0.1, 0.05, 12, 1.7], [0.1, 0.22, -0.1, 71, 1.5], [-0.15, 0.3, 0.1, 128, 1.3], [0.5, 0.1, 0.35, 40, 0.8], [-0.55, 0.08, -0.3, 95, 0.7]]:
				beams.append(["box", [q[4], 0.13, 0.15], [q[0], q[1], q[2]], Color(0.09, 0.065, 0.05), [0, q[3], 5]])
			return beams
		"brazier":
			return [["rod", [0.3, 0.12, 0.3], [0, 0.15, 0], IRON, []], ["rod", [0.06, 0.06, 0.7], [0, 0.5, 0], IRON, []], ["rod", [0.16, 0.42, 0.3], [0, 0.95, 0], IRON.darkened(0.45), []]]
		"fire_basket": # on three iron feet at the corners of Lanka's streets
			var out := [["rod", [0.42, 0.26, 0.34], [0, 1.28, 0], IRON, []], ["ring", [0.43, 0.035], [0, 1.45, 0], BRASS.darkened(0.2), []], ["ring", [0.24, 0.025], [0, 0.55, 0], IRON, []], ["fire", [0.42], [0, 1.44, 0], RED, []]]
			for i in 3:
				var a := TAU * i / 3.0
				out.append(["rod", [0.035, 0.045, 1.3], [cos(a) * 0.28, 0.6, sin(a) * 0.28], IRON, [-rad_to_deg(sin(a)) * 0.17, 0, rad_to_deg(cos(a)) * 0.17]])
			return out
		"black_altar": # of a rite against the gods: black stone, iron horns at the corners, a trough of coals, blood-red powder down its sides
			var black := Color(0.035, 0.032, 0.036)
			var out := [["box", [1.6, 0.26, 1.6], [0, 0.13, 0], black, []], ["box", [1.26, 0.22, 1.26], [0, 0.37, 0], black.lightened(0.05), [0, 6, 0]], ["box", [0.86, 0.62, 0.86], [0, 0.78, 0], black, []], ["box", [1.12, 0.14, 1.12], [0, 1.14, 0], black.lightened(0.04), []],
				["rod", [0.40, 0.30, 0.12], [0, 1.25, 0], IRON, []], ["ring", [0.40, 0.045], [0, 1.31, 0], IRON, []], ["fire", [0.30], [0, 1.30, 0], RED, []]]
			for i in 4:
				var a := TAU * i / 4.0 + PI / 4
				out.append(["rod", [0.012, 0.075, 0.52], [cos(a) * 0.74, 1.42, sin(a) * 0.74], IRON, [rad_to_deg(sin(a)) * 0.35, 0, -rad_to_deg(cos(a)) * 0.35]])
				out.append(["box", [0.30, 0.44, 0.02], [cos(a + PI / 4) * 0.435, 0.82, sin(a + PI / 4) * 0.435], Color(0.36, 0.02, 0.02), [0, 90 - rad_to_deg(a + PI / 4), 0]])
			return out
		"altar":
			return [["box", [1.5, 0.3, 1.5], [0, 0.15, 0], STONE, []], ["box", [1.15, 0.3, 1.15], [0, 0.43, 0], STONE.lightened(0.05), []], ["box", [0.8, 0.5, 0.8], [0, 0.8, 0], STONE, []], ["rod", [0.46, 0.3, 0.16], [0, 1.12, 0], BRASS.darkened(0.25), []], ["ring", [0.43, 0.035], [0, 1.2, 0], BRASS, []], ["rod", [0.41, 0.41, 0.02], [0, 1.195, 0], Color(0.06, 0.05, 0.045), []]] # a bowl with old ash in it, not a mirror for every fire near it
		"herb":
			return [["ball", [0.2, 0.26], [0, 0.18, 0], Color(0.35, 0.75, 0.35), []], ["ball", [0.09], [0.1, 0.33, 0.05], Color(0.8, 1.0, 0.7), []], ["ball", [0.08], [-0.1, 0.3, 0.02], Color(0.75, 1.0, 0.8), []]]
		"bronze_key": # the great key of a gate, as long as an arm: it fell and stands with its bit in the earth
			return [["rod", [0.045, 0.045, 0.85], [0, 0.42, 0], BRASS, []], ["ring", [0.19, 0.045], [0, 1.02, 0], BRASS.lightened(0.1), [90, 0, 0]], ["ball", [0.075], [0, 0.82, 0], BRASS.lightened(0.15), []], ["ball", [0.06], [0, 1.02, 0], RED, []],
				["box", [0.24, 0.07, 0.05], [0.12, 0.2, 0], BRASS, []], ["box", [0.18, 0.07, 0.05], [0.1, 0.07, 0], BRASS, []]]
		"jewel":
			return [["ring", [0.24, 0.05], [0, 0.3, 0], BRASS, [90, 0, 0]], ["ball", [0.09], [0, 0.08, 0.02], Color(0.8, 0.05, 0.12), []], ["ball", [0.06], [0.18, 0.15, 0.02], Color(0.1, 0.55, 0.3), []], ["ball", [0.06], [-0.18, 0.15, 0.02], Color(0.1, 0.3, 0.75), []]]
		"chudamani": # the jewel of Sita's hair: a pearl born of the water in a lotus of gold
			var out := [["ball", [0.12], [0, 0.0, 0.03], Color(0.86, 0.93, 1.0), []], ["ball", [0.06], [0, -0.33, 0], Color(0.8, 0.05, 0.12), []]]
			for i in 8:
				var a := TAU * i / 8.0
				out.append(["ball", [0.085, 0.16], [sin(a) * 0.17, cos(a) * 0.17, 0], BRASS, [0, 0, -rad_to_deg(a)]])
				out.append(["ball", [0.032], [sin(a + 0.39) * 0.24, cos(a + 0.39) * 0.24, 0], Color(0.95, 0.93, 0.88), []])
			return out
		"rope": # a coil of ship's rope
			var out := []
			for i in 4:
				out.append(["ring", [0.33 + 0.03 * (i % 2), 0.035], [0.01 * (i % 3), 0.035 + i * 0.055, 0.012 * (i % 2)], Color(0.60, 0.47, 0.28).darkened(0.06 * (i % 2)), [2.0 * (i % 3), i * 50, 0]])
			return out
		"snare":
			return [["ring", [0.5, 0.04], [0, 0.05, 0], CLOTH, []], ["rod", [0.05, 0.04, 1.4], [0.55, 0.6, 0], WOOD, [0, 0, 25]]]
		"diya":
			return [["ball", [0.2, 0.14], [0, 0.08, 0], CLAY, []], ["fire", [0.14], [0, 0.14, 0.08], RED, []]]
		"drum":
			return [["rod", [0.4, 0.4, 0.75], [0, 0.55, 0], RED, []], ["rod", [0.42, 0.42, 0.06], [0, 0.94, 0], Color(0.85, 0.76, 0.58), []], ["ring", [0.41, 0.04], [0, 0.85, 0], BRASS, []]]
		"chariot": # thrown on its side, one wheel still up
			var out := [["box", [1.3, 0.9, 0.1], [0, 0.55, 0.5], RED.darkened(0.45), [28, 0, 14]], ["box", [1.4, 0.1, 1.2], [0.05, 0.3, 0], WOOD, [10, 0, 24]], ["rod", [0.05, 0.05, 2.4], [0.5, 0.28, -1.1], DARK, [82, 24, 0]],
				["ring", [0.62, 0.05], [-0.72, 0.66, 0.1], WOOD, [0, 0, 66]], ["ball", [0.1], [-0.72, 0.66, 0.1], BRASS, []], ["ring", [0.62, 0.05], [1.5, 0.08, 0.8], DARK, [4, 0, 5]]]
			for i in 3:
				out.append(["rod", [0.025, 0.025, 1.16], [-0.72, 0.66, 0.1], WOOD, [60.0 * i, 0, -24]])
			return out
		"arrows": # a volley that hit nobody
			var out := []
			for i in 7:
				var a := i * 2.4
				var at := [cos(a) * 0.32 * sqrt(i), 0.0, sin(a) * 0.32 * sqrt(i)]
				out.append(["rod", [0.012, 0.012, 0.75], [at[0], 0.33, at[2]], WOOD, [14.0 + i, 0, -10.0 - i * 2]])
				out.append(["box", [0.07, 0.16, 0.012], [at[0] + 0.07 + i * 0.012, 0.64, at[2] + 0.09], RED.darkened(0.2), [14.0 + i, 0, -10.0 - i * 2]])
			return out
		"boat": # a long black raiding boat: high stem and stern, benches, oars shipped
			return [["hull", [4.6, 1.3, 0.75], [0, 0.0, 0], DARK.lerp(WOOD, 0.45), [0, 0, 4]], ["box", [1.05, 0.06, 0.26], [0, 0.5, -0.8], WOOD, []], ["box", [1.15, 0.06, 0.26], [0, 0.48, 0.1], WOOD, []], ["box", [1.0, 0.06, 0.26], [0, 0.5, 1.0], WOOD, []],
				["rod", [0.03, 0.03, 2.9], [0.28, 0.6, 0.1], WOOD.lightened(0.1), [90, 6, 0]], ["rod", [0.03, 0.03, 2.9], [-0.3, 0.6, 0.0], WOOD.lightened(0.1), [90, -5, 0]]]
		"wreck":
# a supply cart, burnt and broken down over its lost wheel
			var out := [["box", [0.06, 0.34, 1.9], [0.62, 0.62, 0], DARK, [0, 0, 14]], ["box", [0.06, 0.34, 1.2], [-0.66, 0.34, -0.34], WOOD.darkened(0.35), [0, 6, 14]], ["rod", [0.05, 0.04, 1.9], [0.42, 0.42, -1.75], WOOD.darkened(0.2), [80, 6, 0]], ["rod", [0.05, 0.02, 0.9], [-0.42, 0.22, -1.3], DARK, [84, -14, 0]],
				["ring", [0.56, 0.055], [0.84, 0.58, 0.25], WOOD.darkened(0.25), [0, 0, 96]], ["ring", [0.56, 0.055], [-1.55, 0.07, 0.7], DARK, [5, 0, 3]]]
			for i in 5: # planks of the bed, one gone, one sprung
				if i != 3:
					out.append(["box", [0.23, 0.05, 1.86 - 0.5 * (i % 2)], [-0.5 + i * 0.26, 0.32 + i * 0.065, 0.1 * (i % 3)], [WOOD, DARK, WOOD.darkened(0.3)][i % 3], [0, 3.0 * (i - 2), 14]])
			for i in 3:
				out.append(["rod", [0.025, 0.025, 1.04], [0.84, 0.58, 0.25], WOOD.darkened(0.25), [60.0 * i, 0, 6]])
				out.append(["rod", [0.025, 0.025, 1.04], [-1.55, 0.08, 0.7], DARK, [90, 60.0 * i + 10, 0]])
			return out
		"siege_ladder", "siege_ladder_broken": # bamboo and bark rope, leaning on the wall behind it
			var whole := kind == "siege_ladder"
			var tall := 9.6 if whole else 5.2
			var out := []
			for side in [-1, 1]:
				var l: float = tall if side < 0 or whole else tall - 1.3
				out.append(["rod", [0.055, 0.075, l], [side * 0.36, l * 0.5 * cos(0.27), -1.35 + l * 0.5 * sin(0.27)], WOOD.lightened(0.12), [rad_to_deg(0.27), 0, 0]])
			for i in int(tall / 0.62):
				if whole or not i in [3, 6]:
					var at := 0.45 + i * 0.62
					out.append(["rod", [0.032, 0.032, 0.86], [0, at * cos(0.27), -1.35 + at * sin(0.27)], WOOD, [0, 0, 90 + (i * 37 % 7 - 3)]])
			return out
		"pool", "pool_burnt", "dry_spring": # black water in a rim of stones; the same burnt out; one with cracked mud in it
			var bare := kind != "pool"
			var out := [["rod", [1.3, 1.3, 0.16], [0, 0.02, 0], Color(0.06, 0.05, 0.045) if kind == "pool_burnt" else Color(0.36, 0.27, 0.18) if bare else Color(0.012, 0.02, 0.03), []]]
			for i in 11:
				var a := TAU * i / 11.0 + 0.2 * sin(i * 3.0)
				out.append(["rock", [0.24 + 0.09 * sin(i * 2.3), i % 5], [cos(a) * 1.38, 0.04, sin(a) * 1.38], STONE.darkened(0.1 if kind == "dry_spring" else 0.45), [0, i * 50.0, 0]])
				if bare and i % 2 == 0: # embers, or plates of dried mud
					out.append(["box", [0.5, 0.05, 0.34], [cos(a) * 0.75, 0.13, sin(a) * 0.75], Color(0.62, 0.20, 0.05) if kind == "pool_burnt" and i % 4 == 0 else Color(0.13, 0.11, 0.10) if kind == "pool_burnt" else Color(0.45, 0.34, 0.23), [6.0 * sin(i), i * 37.0, 5.0 * cos(i)]])
			return out
		"pit", "pit_full": # where a great tree was torn out: earth thrown up, torn roots; dry, or full to the brim
			var full := kind == "pit_full"
			var out := [["rod", [1.9, 1.9, 0.12], [0, 0.04, 0], Color(0.10, 0.22, 0.24) if full else Color(0.05, 0.034, 0.022), []]]
			for i in 13:
				var a := TAU * i / 13.0
				out.append(["rock", [0.40 + 0.12 * sin(i * 2.7), i % 5], [cos(a) * 1.95, 0.05, sin(a) * 1.95], Color(0.24, 0.16, 0.10), [0, i * 47.0, 0]])
				if i % 3 == 0:
					out.append(["rod", [0.03, 0.08, 1.1], [cos(a) * 1.6, 0.4, sin(a) * 1.6], WOOD, [38.0 * sin(a), 0, -38.0 * cos(a)]])
			return out
		"thread": # a stake of black wood, cords of shadow drawn tight from it to the ground
			var out := [["rod", [0.1, 0.05, 1.7], [0, 0.85, 0], Color(0.03, 0.025, 0.035), [0, 0, 4]], ["ball", [0.12], [-0.05, 1.62, 0], Color(0.22, 0.05, 0.28), []]]
			for i in 5:
				var a := TAU * i / 5.0
				out.append(["rod", [0.022, 0.022, 2.0], [cos(a) * 0.62, 0.78, sin(a) * 0.62], Color(0.05, 0.02, 0.08), [0, -rad_to_deg(a), 39]])
			return out
		"seal": # a pillar of Maya's gold with a sun upon it
			var gold := Color(0.92, 0.66, 0.2)
			var out := [["box", [0.62, 0.16, 0.62], [0, 0.08, 0], STONE, []], ["rod", [0.2, 0.16, 0.8], [0, 0.55, 0], STONE.lightened(0.08), []], ["rod", [0.46, 0.46, 0.1], [0, 1.3, 0], gold, [90, 0, 0]], ["rod", [0.2, 0.2, 0.16], [0, 1.3, 0], RED, [90, 0, 0]], ["ring", [0.4, 0.03], [0, 1.3, 0.05], gold.darkened(0.35), [90, 0, 0]]]
			for i in 8:
				var a := TAU * i / 8.0
				out.append(["box", [0.12, 0.12, 0.07], [cos(a) * 0.5, 1.3 + sin(a) * 0.5, 0], gold.lightened(0.1), [0, 0, rad_to_deg(a) + 45.0]])
			return out
		"gold_leaf": # three leaves of beaten gold on one stalk
			var gold := Color(0.98, 0.74, 0.22)
			var out := [["rod", [0.03, 0.02, 0.7], [0, 0.35, 0], gold.darkened(0.3), []]]
			for i in 3:
				var a := 120.0 * i
				var to := Vector3(0, 0, 1).rotated(Vector3.UP, deg_to_rad(a))
				out.append(["ball", [0.34, 0.07], [to.x * 0.34, 0.78, to.z * 0.34], gold, [-26, a, 0]])
			return out
		"wedge": # a wooden wedge standing on its point, an iron band round its head
			return [["rod", [0.12, 0.3, 1.25], [0, 0.6, 0], WOOD.lightened(0.12), []], ["ring", [0.33, 0.04], [0, 1.08, 0], IRON, []], ["rod", [0.29, 0.29, 0.04], [0, 1.24, 0], WOOD.lightened(0.3), []]]
		"post": # a mooring post with a rope round it
			return [["rod", [0.2, 0.22, 1.5], [0, 0.75, 0], WOOD, []], ["ring", [0.29, 0.045], [0, 1.0, 0], CLOTH, [6, 0, 0]], ["ring", [0.29, 0.045], [0, 1.09, 0], CLOTH.darkened(0.12), [-5, 0, 4]], ["ring", [0.29, 0.045], [0, 1.18, 0], CLOTH, []], ["rod", [0.21, 0.21, 0.03], [0, 1.51, 0], WOOD.lightened(0.25), []]]
		"lances": # planted in the ground, points towards him who comes
			var out := []
			for i in 7:
				var x := (i - 3) * 0.32
				var lean := 14.0 * sin(i * 2.1)
				out.append(["rod", [0.03, 0.025, 2.5], [x, 1.2, 0.1 * sin(i * 3.0)], WOOD, [16.0 + 5.0 * cos(i * 1.7), 0, lean]])
				var tip := Vector3(0, 1.38, 0).rotated(Vector3.BACK, deg_to_rad(lean)).rotated(Vector3.RIGHT, deg_to_rad(16.0 + 5.0 * cos(i * 1.7)))
				out.append(["rod", [0.07, 0.0, 0.34], [x + tip.x, 1.2 + tip.y, 0.1 * sin(i * 3.0) + tip.z], Color(0.55, 0.56, 0.6), [16.0 + 5.0 * cos(i * 1.7), 0, lean]])
			out.append(["rod", [0.06, 0.06, 2.3], [0, 0.55, 0], DARK, [0, 0, 90]])
			return out
		"sledge": # two long runners turned up in front, planks across, a rope to pull it
			var out := []
			for z in [-0.5, 0.5]:
				out.append(["box", [4.0, 0.16, 0.13], [0, 0.1, z], DARK.lightened(0.08), []])
				out.append(["box", [0.7, 0.14, 0.12], [2.24, 0.24, z], DARK.lightened(0.08), [0, 0, 32]])
			for i in 7:
				out.append(["box", [0.44, 0.09, 1.25], [-1.62 + i * 0.54, 0.24, 0.03 * sin(i * 4.0)], WOOD.lightened(0.05 * (i % 3)), [0, 2.0 * sin(i * 2.7), 0]])
			out.append(["rod", [0.03, 0.03, 1.15], [2.5, 0.42, 0], CLOTH, [90, 0, 0]])
			out.append(["rod", [0.03, 0.03, 1.5], [3.2, 0.24, 0.25], CLOTH, [0, -20, 76]])
			return out
		"meal": # bread in a cloth, and a jar of water
			return [["ball", [0.24, 0.4], [-0.2, 0.22, 0], CLAY, []], ["ring", [0.13, 0.03], [-0.2, 0.43, 0], CLAY.darkened(0.2), []], ["rod", [0.26, 0.3, 0.1], [0.28, 0.06, 0], CLOTH, []], ["ball", [0.15, 0.13], [0.22, 0.16, 0.06], Color(0.72, 0.48, 0.24), []], ["ball", [0.15, 0.13], [0.38, 0.15, -0.06], Color(0.66, 0.42, 0.2), []], ["ball", [0.14, 0.12], [0.3, 0.25, 0], Color(0.76, 0.52, 0.28), []]]
		"plate":
			return [["rod", [1.05, 1.0, 0.14], [0, 0.05, 0], BRASS.darkened(0.25), []], ["ring", [0.75, 0.05], [0, 0.13, 0], BRASS, []]]
		"stone":
			return [["rock", [0.62, 1], [0, 0.12, 0], STONE, [0, 30, 0]], ["rock", [0.36, 4], [0.5, 0.05, 0.15], STONE, []]]
		"rock": # a thing to stand round and keep
			return [["rock", [1.15, 2], [0, 0.3, 0], STONE, [0, 70, 0]], ["rock", [0.6, 5], [0.95, 0.1, 0.3], STONE, []]]
	return [["ball", [0.3], [0, 0.3, 0], STONE, []]]


static func make(kind: String, glow := false) -> Node3D:
	if kind == "child" and PolyGame.on:
		return SliceKid.new()
	var root := Node3D.new()
	if kind == "skin":
		_water_skin(root)
		return root
	if kind in ["banner", "black_banner"]:
		root.add_child(SliceBanner.make("rama" if kind == "banner" else "lanka"))
	if kind == "serpent":
		root.add_child(SliceSerpent.reared())
	if kind == "bonds":
		root.add_child(SliceSerpent.bonds())
	if kind == "slither": # one that flees through the grass
		root.add_child(SliceSerpent.flying(1.9, 0.05, 0.13))
	if kind == "feather":
		root.add_child(SliceSerpent.feather())
	if kind == "coils":
		root.add_child(SliceSerpent.coil())
	if kind in ["shroud", "shroud_fallen"]: # over one who lies on the bier; and when nobody lies under it any more
		var c := MeshInstance3D.new()
		c.mesh = _shroud(1.0 if kind == "shroud" else 0.0)
		var linen := StandardMaterial3D.new()
		linen.albedo_color = Color(0.60, 0.565, 0.49)
		linen.roughness = 0.95
		linen.cull_mode = BaseMaterial3D.CULL_DISABLED
		c.material_override = linen
		root.add_child(c)
	for p in parts("bier" if kind in ["shroud", "shroud_fallen"] else kind):
		if p[0] == "fire":
			var f := SliceFx.fire(p[1][0], true)
			f.position = Vector3(p[2][0], p[2][1], p[2][2])
			if kind in ["flame", "diya", "lamp", "torch"]: # it is carried: no tongues of fire hang in the air behind it
				for q in f.get_children():
					if q is GPUParticles3D:
						q.local_coords = true
			root.add_child(f)
			continue
		var m := MeshInstance3D.new()
		var s: Array = p[1]
		match p[0]:
			"rock":
				m.mesh = SliceBoulders.models()[s[1]]
				m.scale = Vector3.ONE * float(s[0])
			"box":
				var b := BoxMesh.new()
				b.size = Vector3(s[0], s[1], s[2])
				m.mesh = b
			"ball":
				var b := SphereMesh.new()
				b.radius = s[0]
				b.height = s[1] if s.size() > 1 else s[0] * 2.0
				b.radial_segments = 14
				b.rings = 7
				m.mesh = b
			"hull": # long, wide, deep
				m.mesh = _hull(s[0], s[1], s[2])
			"well": # water that rises from the ground
				var w := PlaneMesh.new()
				w.size = Vector2.ONE * float(s[0]) * 2.0
				m.mesh = w
			"rod":
				var c := CylinderMesh.new()
				c.bottom_radius = s[0]
				c.top_radius = s[1]
				c.height = s[2]
				c.radial_segments = 14
				m.mesh = c
			"ring":
				var t := TorusMesh.new()
				t.outer_radius = s[0]
				t.inner_radius = s[0] - s[1] * 2.0 if s[0] > s[1] * 2.0 else 0.01
				t.rings = 18
				t.ring_segments = 6
				m.mesh = t
		m.material_override = _mat(p[3]) if p[0] != "well" else _well()
		m.position = Vector3(p[2][0], p[2][1], p[2][2])
		if p[0] == "rock":
			m.rotation_degrees = Vector3(0, p[4][1] if not p[4].is_empty() else 0.0, 0)
		elif not p[4].is_empty():
			m.rotation_degrees = Vector3(p[4][0], p[4][1], p[4][2])
		root.add_child(m)
	if glow:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.75, 0.35)
		l.light_energy = 0.9
		l.omni_range = 3.0
		l.position.y = 1.1
		root.add_child(l)
	return root


## A white cloth over the bier (its top lies at 0.3): from the feet at -x up to the
## breast. full 1: somebody lies under it; 0: it has sunk on to the stone.
static func _shroud(full: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	const N := 16
	const K := 14
	var at := func(i: int, k: int) -> Vector3:
		var x := lerpf(-1.08, 0.06, float(i) / N)
		var z := lerpf(-0.72, 0.72, float(k) / K)
		var body := 0.0
		for b in [[-0.86, 0.60, 0.20, 0.36], [-0.50, 0.49, 0.28, 0.32], [-0.08, 0.40, 0.30, 0.30]]: # the hem over her feet, knees, hips: where, how high, how long, how wide
			body = maxf(body, b[1] * exp(-pow((x - b[0]) / b[2], 2.0) * 0.5) * exp(-pow(absf(z) / b[3], 3.0)))
		var fold := (sin(x * 23.0 + z * 9.0) * 0.5 + sin(x * 11.0 - z * 17.0)) * 0.009
		var over := maxf(0.0, absf(z) - 0.5) # what hangs down beside the stone
		return Vector3(x, 0.312 + body * full + absf(fold) * (1.0 if full > 0.0 else 2.6) - over * 1.15, signf(z) * minf(absf(z), 0.505 + over * 0.12 + fold * 1.5))
	for i in N:
		for k in K:
			var a: Vector3 = at.call(i, k)
			var b: Vector3 = at.call(i + 1, k)
			var c: Vector3 = at.call(i + 1, k + 1)
			var e: Vector3 = at.call(i, k + 1)
			for v in [a, b, c, a, c, e]:
				st.add_vertex(v)
	st.generate_normals()
	return st.commit()


static func _hull(long: float, wide: float, deep: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 14
	const K := 8
	for shell in 2: # outside and inside
		for i in N + 1:
			var t := lerpf(-1.0, 1.0, float(i) / N)
			var w := wide * 0.5 * pow(maxf(0.0, 1.0 - absf(t * t * t)), 0.8) - 0.05 * shell
			var rise := pow(absf(t), 3.5) * deep * 1.1
			for k in K + 1:
				var a := lerpf(-1.0, 1.0, float(k) / K)
				var y := deep * pow(absf(a), 2.2) * (1.0 - 0.45 * absf(t)) + rise + 0.06 * shell
				st.add_vertex(Vector3(maxf(w, 0.02) * signf(a) * pow(absf(a), 0.55), y, t * long * 0.5))
		for i in N:
			for k in K:
				var v: int = shell * (N + 1) * (K + 1) + i * (K + 1) + k
				var q := [v, v + 1, v + K + 1, v + 1, v + K + 2, v + K + 1]
				if shell == 1:
					q.reverse()
				for x in q:
					st.add_index(x)
	st.generate_normals()
	return st.commit()


static var _water: ShaderMaterial


## Clear water in a small round: it wells up a little beside the middle and runs out in rings.
static func _well() -> ShaderMaterial:
	if _water == null:
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_tex : repeat_enable;
float swell(vec2 p) {
	float r = length(p - vec2(0.12, -0.07));
	return sin(r * 26.0 - TIME * 4.2 + texture(noise_tex, p * 0.5).r * 5.0) * exp(-r * 3.4);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r > 0.99) discard;
	float n = texture(noise_tex, p * 0.35 + vec2(TIME * 0.03, -TIME * 0.02)).r;
	float h = swell(p);
	vec2 slope = vec2(swell(p + vec2(0.02, 0.0)) - h, swell(p + vec2(0.0, 0.02)) - h);
	float bed = smoothstep(1.0, 0.45, r + (n - 0.5) * 0.3);
	ALBEDO = mix(vec3(0.20, 0.17, 0.10), vec3(0.018, 0.085, 0.085), bed) + vec3(0.16, 0.22, 0.23) * smoothstep(0.02, 0.16, slope.x + slope.y) + vec3(0.10, 0.14, 0.15) * smoothstep(0.52, 0.72, n);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(-slope.x, 0.0, -slope.y, 0.0)).xyz * 2.5);
	ROUGHNESS = 0.08;
	SPECULAR = 0.5;
}
"""
		_water = ShaderMaterial.new()
		_water.shader = sh
		_water.set_shader_parameter("noise_tex", SliceRakshasa.noise())
	return _water


static func _mat(c: Color) -> StandardMaterial3D:
	if not _mats.has(c):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.85
		if c.r > 0.8 and c.g > 0.5 and c.b < 0.3: # brass and gold
			m.metallic = 0.55
			m.roughness = 0.38
		elif c.s < 0.25 and c.v > 0.2 and c.v < 0.8: # stone: the same photograph as the hills
			m.albedo_color = c.lightened(0.25)
			m.albedo_texture = load("res://slice/assets/env/granite/rock_boulder_dry_diff_1k.jpg")
			m.uv1_triplanar = true
			m.uv1_world_triplanar = false
			m.uv1_scale = Vector3.ONE * 0.6
		_mats[c] = m
	return _mats[c]


## A pale ring on the ground: put it here.
static func slot(r := 0.8, c := Color(1.0, 0.8, 0.35)) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.outer_radius = r
	t.inner_radius = r - 0.09
	t.rings = 32
	t.ring_segments = 5
	m.mesh = t
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(c, 0.75)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m


## A goatskin for water, nearly empty: it hangs slack from its neck, a cord round it.
static func _water_skin(root: Node3D) -> void:
	var g := SliceGoods
	var hide := StandardMaterial3D.new()
	hide.albedo_texture = load(SliceLevel.ENV + "mud_cracked_dry_03/mud_cracked_dry_03_diff_1k.jpg")
	hide.albedo_color = Color(0.62, 0.36, 0.20)
	hide.uv1_scale = Vector3(0.6, 0.6, 1)
	hide.roughness = 0.7
	var bag := g._turn(root, [[0.0, -0.19], [0.055, -0.185], [0.095, -0.15], [0.105, -0.10], [0.085, -0.04], [0.045, 0.01], [0.022, 0.03], [0.020, 0.055], [0.030, 0.062], [0.0, 0.060]], hide, 14)
	bag.scale = Vector3(1.0, 1.0, 0.55)
	var cord := StandardMaterial3D.new()
	cord.albedo_color = Color(0.45, 0.08, 0.04)
	cord.roughness = 0.9
	g._turn(root, [[0.022, 0.026], [0.029, 0.030], [0.029, 0.040], [0.022, 0.044]], cord, 12)
