class_name SliceSenses
extends RefCounted
## What each kind of rakshasa notices, one line each: tune stealth here.
## far: how far he sees someone standing in the open. low: and someone crouching.
## arc: how wide he looks (degrees). feel: how near he notices anyone, whichever
## way he faces. quick: how fast he makes up his mind (1 = normal).
## Rain, mist and night shorten far and low, and rain drowns noises: "sight" and
## "hear" in weather/skies.json. Firelight takes the night away again.
const KINDS := {
	"grunt": {"far": 13.0, "low": 6.0, "arc": 100.0, "feel": 2.4, "quick": 1.0},
	"scout": {"far": 16.0, "low": 7.5, "arc": 130.0, "feel": 2.8, "quick": 1.3},
	"bruiser": {"far": 10.0, "low": 4.5, "arc": 80.0, "feel": 2.2, "quick": 0.7},
	"archer": {"far": 18.0, "low": 8.0, "arc": 80.0, "feel": 2.2, "quick": 1.1},
	"spy": {"far": 16.0, "low": 8.0, "arc": 70.0, "feel": 2.8, "quick": 1.3},
	"shield": {"far": 13.0, "low": 6.0, "arc": 100.0, "feel": 2.4, "quick": 1.0},
	"captain": {"far": 16.0, "low": 7.5, "arc": 120.0, "feel": 3.0, "quick": 1.3},
	"stalker": {"far": 16.0, "low": 7.5, "arc": 130.0, "feel": 3.0, "quick": 1.3},
	"ghoul": {"far": 11.0, "low": 6.0, "arc": 200.0, "feel": 3.5, "quick": 0.8},
	"sparrer": {"far": 20.0, "low": 20.0, "arc": 360.0, "feel": 9.0, "quick": 3.0},
	"brute": {"far": 40.0, "low": 40.0, "arc": 360.0, "feel": 40.0, "quick": 9.0},
}

## Noises: how far they carry, and how much they alarm somebody close by (1 = fully).
const STEP := [6.0, 0.17] ## running
const LANDING := [7.0, 0.5]
const FIGHT := [9.0, 0.6]
const SLAM := [14.0, 1.0]
const UPROOT := [11.0, 0.6]
const STONE := [9.0, 0.55]
const SPLASH := [8.0, 0.4]
const CALL := [13.0, 0.5]

const SUSPECT := 0.4 ## from here on he comes to look
const LOST := 1.4 ## seconds out of sight before they no longer know where he is
const SEARCH := 17.0 ## seconds they look for him
const WARY := 25.0 ## and how long they stay watchful afterwards
const PROBE := 1.5 ## how near a searcher must come to find him in the leaves
const EYE := 1.6


## Seconds until someone seen at this distance is recognised.
static func time_to_know(dist: float, far: float) -> float:
	return lerpf(0.55, 2.5, clampf((dist - 2.0) / maxf(far - 2.0, 0.1), 0, 1))


## What this one notices: as his kind does, unless the level gave him senses of his own.
static func of(who: Variant) -> Dictionary:
	return who.senses if not who.senses.is_empty() else KINDS[who.kind]


## The senses of a kind that sees this far.
static func seeing(kind: String, far: float) -> Dictionary:
	var k: Dictionary = KINDS[kind]
	return k.merged({"far": far, "low": k.low * far / k.far, "feel": minf(k.feel, far)}, true)
