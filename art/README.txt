DROP-IN ART
===========

Put a PNG file in this folder to replace a built-in drawing. The bottom
centre of your picture is placed on the thing's feet. Draw at about twice
the size you want on screen (the game shows it at half size).

Names:
  char_<id>.png     a character. <id> is the file name in data/characters,
                    for example char_angada.png, char_jambavan.png,
                    char_vikata.png, char_boar.png
  tree_<kind>.png   tree_mango.png, tree_banyan.png, tree_palm.png ...
  prop_<kind>.png   prop_temple.png, prop_rock.png, prop_boulder.png,
                    prop_shrine.png, prop_hut.png, prop_palace.png,
                    prop_barrier.png, prop_exit.png, prop_stepstone.png ...
  item_<kind>.png   item_mango.png, item_scroll.png, item_blessing.png ...

Cutscene panels can use a full picture too: put the PNG here and write its
name (without .png) as the panel's "image" in data/cutscenes.json.

When playing Vanara.exe you can also put pictures in an "art" folder next
to the .exe; the game picks them up when it starts.
