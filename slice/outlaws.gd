class_name SliceOutlaws
extends RefCounted
## In Kishkindha (chapters 1 to 4) nobody meets bands of rakshasas: the men who hunt, snare and burn for pay stand
## in their places. A level file goes on saying "warrior", "scout", "archer" ...; here it is decided who comes.
## They fight as their kind does (ranks.gd, senses.gd, parry), only what suits no human being is gone:
## a sorcerer becomes a hunter with a bow, a ghoul a trapper; nobody bleeds, glows or turns to ash. Who is beaten
## lies knocked out, and the last ones lay down their weapons (devotion.gd) or run.
## A level may say "foes": "rakshasas" or "foes": "men" for all of its enemies.
## Their bodies: tools/outlaws/build.py. A boss who is a man has "man": true in tools/levels/bosses.py.

const LAST_CHAPTER := 4
const KIND := {"spy": "archer", "ghoul": "scout"}
## What differs from SliceRakshasa.KINDS. ways: whose movements fit his body.
const LOOKS := {
	"grunt": {"poly": "o_axeman", "ways": "r_warrior", "right": "axe", "tall": 1.86},
	"scout": {"poly": "o_trapper", "ways": "r_scout", "right": "pike", "tall": 1.76},
	"archer": {"poly": "o_hunter", "ways": "r_archer", "tall": 1.84},
	"bruiser": {"poly": "o_brute", "ways": "r_brute", "right": "cudgel", "tall": 2.25, "reach": 2.6, "radius": 0.72},
	"shield": {"poly": "o_shield", "ways": "r_shield", "right": "axe", "left": "targe", "tall": 1.88},
	"captain": {"poly": "o_leader", "ways": "r_general", "right": "broadaxe", "tall": 2.02, "reach": 2.15, "radius": 0.55},
	"stalker": {"poly": "o_knife", "ways": "r_stalker", "right": "knife", "tall": 1.74},
}
const NAMES := {"grunt": "Axe man", "scout": "Trapper", "archer": "Hunter", "bruiser": "Outlaw", "shield": "Outlaw", "captain": "Leader", "stalker": "Outlaw"}


static func here(lv: Variant) -> bool:
	if lv == null or SliceRakshasa.old:
		return false
	if not lv.has_meta("outlaws"):
		var on := false
		if not lv.playground:
			var said: String = lv.plan.d.get("foes", "")
			var ch := SliceChapters.of(lv.plan.root())
			on = said == "men" or said == "" and ch > 0 and ch <= LAST_CHAPTER
		lv.set_meta("outlaws", on)
	return lv.get_meta("outlaws")


## Which kind really comes in this level.
static func kind(lv: Variant, k: String) -> String:
	return KIND.get(k, k) if here(lv) else k


## His line in KINDS, as he looks in this level.
static func look(lv: Variant, k: String) -> Dictionary:
	var l: Dictionary = SliceRakshasa.KINDS[k]
	return l.merged(LOOKS[k], true) if here(lv) and LOOKS.has(k) else l


static func name_of(d: Variant) -> String:
	return NAMES.get(d.kind, "Outlaw") if d.outlaw else "Rakshasa"


## What flies up where he is struck: dust from a man's clothes, dark drops from a rakshasa.
static func struck(d: Variant) -> String:
	return "dust" if d.outlaw or d.look.has("friend") else "ichor"
