# Characters ready for the 1 January build (30 December 2026)

All 72 character files in this folder were remade. "for the game" is untouched.

What changed
- Everybody who wears jewellery, belts, arm rings or bracelets: new clean pieces, each solid and following one bone. Parts start with `Adorn`. No swing is needed for them to look right.
- Shoulder cloths: folded, lying close, on everyone who had a frayed one.
- Rama and Lakshmana: new bodies, faces and hands (see joints).
- Elbows: some clips roll the forearm almost half round at the elbow (Sword_Attack 165 degrees, Gada_Rise and Heavy_Sweep 180), and the skin shrank to a point. Every arm now has a firm core hidden inside the elbow, in two halves that each follow one bone. Joints and clips are unchanged.
- `bear`: head in the style of the new Jambavan, one broad chest strap.
- `bow` and `bow_royal`: new shapes, grip at 0,0, string tied at 0.773 up and down, 0.175 behind the grip.

Joints, compared with "for the game"
- Same names, parents and places: 65 files.
- Finger joints moved, same names and number: `rama`, `lakshmana`.
- Different on purpose since earlier: `laghu`.
- Not in "for the game" yet, so not compared: `bharata`, `child_human`, `r_mother`, `trijata`.

How the bows are held (`held` in the json)
- Rama, left hand: 0.010, -0.074, 0.055; right hand mirrored. Lakshmana: the same times 0.94. Both with the bow turned -40 degrees.

Checked
- The game's own check.gd says "This will work" for all 72.
- Triangles: at most 56,812 (Ravana). Crowd characters stay under 25,000, except r_asura (25,178). Named chiefs that never stand in crowds (nila, nala, gandhamadana, mainda, dvivida, sushena, r_seizer) now go up to 29,500, because thinning them more made belts and fur ragged. Bosses and main characters are higher.
- Elbows looked at in the strike: Angada, Hanuman, Vali, Rama, Ravana, Sita, bear, Jambavan, r_brute, Laghu, soldier. Angada also before and after in walking and running: no visible change.
- Rama and Lakshmana drawing the bow with an arrow (Bow_Draw at 0.6 s): arms, elbows and hand look right.
- Looked at in game light, before the elbow repair: about 60 standing, 10 striking, 10 running, about 18 from behind.

Not checked or not finished
- The elbow repair in the other strong rolls (Gada_Rise, Heavy_Sweep, Boss_Hew, Gada_Whirl) was not looked at.
- During a strong roll a faint seam can be seen at the elbow from close by.
- The other characters' hands are still the old ones.
- Necklaces do not swing yet.
- The `_lod` files still show the old Angada.
