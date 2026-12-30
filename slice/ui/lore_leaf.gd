class_name SliceLoreLeaf
extends RefCounted
## Writes a leaf of lore on a menu's sheet: the painting, the title, where it
## is told (Valmiki, Later tradition or Side story) and the words.

const TAG := {"Valmiki's Ramayana": Color("a3271a"), "Later tradition": Color("1f6a5a"), "Side story": Color("8a5a12")}
const ABOUT := {"Valmiki's Ramayana": "told in Valmiki's Ramayana", "Later tradition": "from later tellings and customs", "Side story": "made up for this game"}


static func write(box: VBoxContainer, id: String, tall := 300.0) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	var d := SliceStory.card(id)
	var tex: Texture2D = load(SliceFilm.file(d.picture))
	var pic := Control.new()
	pic.custom_minimum_size.y = tall
	pic.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	pic.draw.connect(func():
		var r := Rect2(Vector2(2, 2), pic.size - Vector2(4, 4))
		pic.draw_texture_rect_region(tex, r, SliceFilm.view(tex, d.view, d.view, 0.0, r.size))
		pic.draw_rect(r, SliceUi.INK, false, 2.0)
		pic.draw_rect(r.grow(-5.0), Color(SliceUi.LEAF_LIT, 0.55), false, 1.2))
	box.add_child(pic)
	var head := Control.new()
	head.custom_minimum_size.y = 58
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.draw.connect(func():
		var f := SliceUi.body_font()
		var w := f.get_string_size(d.tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 26.0
		var big := 36 # a long title grows smaller, so that it ends before the seal
		while big > 20 and SliceUi.title_font().get_string_size(d.title, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > head.size.x - w - 24.0:
			big -= 1
		SliceUi.draw_line(head, Vector2(4, 34), d.title, SliceUi.title_font(), big, SliceUi.RED)
		var r := Rect2(head.size.x - w - 4, 18, w, 32) # the seal: how far it can be trusted
		head.draw_style_box(SliceUi.box(TAG[d.tag], 5), r)
		SliceUi.draw_line(head, r.position + Vector2(13, 17), d.tag, f, 20, SliceUi.LEAF_LIT))
	box.add_child(head)
	var words := SliceUi.label(box, d.text, SliceUi.body_font(), 23, SliceUi.INK)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("paragraph_spacing", -10)
	var p: Dictionary = SliceStory.read("pictures")[d.picture]
	var small := SliceUi.label(box, "%s, %s.   Painting: %s" % [d.where, ABOUT[d.tag], p.line], SliceUi.body_font(), 18, SliceUi.INK_SOFT)
	small.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	small.size_flags_horizontal = Control.SIZE_EXPAND_FILL
