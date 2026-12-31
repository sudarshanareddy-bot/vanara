# Trial of 0.56.1 (15c7064), looked at in the exported game, 31 December

PC of Reddy, RTX 2060, 3440x1369, picture quality High. Every run had a separate save place. No script errors in any log.
(a) is the real exe with a real key press. (b) to (e) are the exe's own packed files, run by Godot 4.8 with a robot that walks with the game's buttons.

**a. Play on a fresh save: mended.** The loading page ("Loading", "Fire in the Sacred Grove", picture) is whole in the first picture after the press (0.1 s). It stays the same until 14.5 s. The first picture of the level comes at 14.6 s, almost black, and is fully bright about 1 s later. No half-faded page, no menu showing through, no black pause apart from that fade-in.
Limit: the game gave no pictures from 0.1 to 12.1 s because it was busy loading; the pictures before and after are identical.

**b. Four Months of Rain, tree: better, one doubt.** Not a flat strip any more: the trunk is dark at once, with a glowing pattern along the bark. But at 2 to 9 s the glow is still broad and bright orange, more than thin cracks; at 13 s it is thin and dull red; at 17 s the trunk is dark (glow reaches 0 between 13.2 and 15.2 s). The bolt falls as soon as he takes his first step, and the top of the tree is outside the picture then.

**b. "The blade of grass", garden: NOT mended.** White glowing dots stand in the garden through the whole scene (sheet 3). They are not rain. The game's own effects were switched off one kind at a time: only the ashoka flowers matter (`slice/theatre/ashoka_grove.gd`, 27 pieces, `slice/ashoka_bloom.gdshader`). Without them near-white points fall from 501 to 0 (sheet 6). Why the flowers give white points is not proven. A guess to test first: broken surface directions (normals) or flowers shrunk to nothing in that shader, spread by the glow effect.
The rain does fall again on the land after the scene.

**c. A Stranger in the Palace: way and Angada good, guest not.** It is night, the stone path and Angada are easy to see. The lawn between the fires is still very dark. The cook, 8 m away right under the yellow sign, is a small dark shape that is hard to find (sheet 6). The singer and the potter were not reached.

**d. Ravana's Court: mended.** Fire baskets on both sides of the road all the way from the start to the wall; road and Angada easy to see.

**e. The River of Sails: still slow.** As first level of a fresh run: 69.1 s (70.3 s last night as fifth level). Building the level takes 66.2 s, preparing the looks 2.9 s. The log has no line that names what takes long.
Others, build + looks: Four Months 26.7 s (23.6 + 3.1), Stranger 19.9 s (17.6 + 2.3), Court 29.4 s (25.9 + 3.5).
