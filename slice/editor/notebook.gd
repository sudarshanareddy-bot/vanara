class_name SliceNotebook
extends RefCounted
## The notebook of a level in the level builder: a few titled pages with a short question each, after Reddy's level
## template, and pages of one's own. Kept in the level's file as "notebook": {<question>: words, "pages": [{title, text}]}.

const PAGES := [
	["The idea", [["idea", "The level in one sentence"], ["feeling", "What should the player feel at the start, in the middle and at the end?"], ["gift", "Which god's power, and why can't the level be passed without it?"],
		["moment", "The big moment: what will people tell a friend about?"], ["not", "What must it not be?"]]],
	["The basics", [["when", "Where does it come in the story?"], ["kind", "What kind of level? Journey, puzzle, battle, stealth, survival, chase, beast"], ["place", "The place, the time of day and the weather"], ["minutes", "How many minutes should it last?"],
		["source", "From Valmiki's Ramayana, from later tradition, or our own side story?"]]],
	["The story", [["wants", "What does Angada want here, and why now?"], ["with", "Who is with him, and what do they do?"], ["against", "Who or what stands in his way?"], ["changed", "What has changed when the level ends?"], ["lines", "Lines that must be said, and by whom"]]],
	["The god's gift", [["god", "Which god, and why does he help now?"], ["learn", "How does the player learn it safely?"], ["harder", "Where does it get harder or stronger?"], ["farewell", "What ends it, and what does the farewell look like?"]]],
	["Place by place", [["place1", "The start: what you see, what you do, what is new, what can go wrong"], ["place2", "The second place"], ["place3", "The third place"], ["place4", "The place of the big moment"], ["place5", "The end"]]],
	["Fights", [["enemies", "Which enemies, about how many, and how hard from 1 to 10?"], ["different", "What makes this fight different from the others?"], ["trick", "The boss: his one special trick"], ["beaten", "How does the player see the trick coming, and how is it beaten?"]]],
	["Extras", [["secrets", "Side paths, secrets, shrines or animals"], ["quiet", "A quiet moment to breathe"], ["like", "A scene from another game that feels right, and what you like about it"]]],
]

static var open_at := 0 ## the page read last


static func show(p: SliceEditorPanel) -> void:
	var n: Dictionary = p.ed.d.notebook
	var own: Array = n.get("pages", [])
	open_at = clampi(open_at, 0, PAGES.size() + own.size() - 1)
	var list := p._page("notebook", "Notebook", 1040.0)
	p._words(list, "Write what you know, in any words. Leave the rest empty, or write \"you decide\". Claude reads all of it.", SliceUi.GOLD)
	var tabs := HFlowContainer.new()
	list.add_child(tabs)
	for i in PAGES.size() + own.size():
		var b := p._button(PAGES[i][0] if i < PAGES.size() else _title(own[i - PAGES.size()]), func():
			open_at = i
			show(p))
		b.toggle_mode = true
		b.set_pressed_no_signal(i == open_at)
		tabs.add_child(b)
	tabs.add_child(p._button("+ A page of my own", func():
		if not n.has("pages"):
			n.pages = []
		n.pages.append({"title": "", "text": ""})
		p.ed.touched(false)
		open_at = PAGES.size() + n.pages.size() - 1
		show(p)))
	if open_at < PAGES.size():
		for q in PAGES[open_at][1]:
			p._words(list, q[1])
			list.add_child(_paper(p, n, q[0], 62.0))
		return
	var page: Dictionary = own[open_at - PAGES.size()]
	p._words(list, "What is this page about?")
	var e := LineEdit.new()
	e.text = page.title
	e.text_changed.connect(func(v):
		page.title = v
		p.ed.touched(false))
	list.add_child(e)
	list.add_child(_paper(p, page, "text", 300.0))
	list.add_child(p._button("Take this page out", func():
		own.erase(page)
		p.ed.touched(false)
		show(p)))


static func _title(page: Dictionary) -> String:
	return page.title.left(24) if page.title != "" else "My page"


## A sheet that grows with what is written on it.
static func _paper(p: SliceEditorPanel, of: Dictionary, at: String, high: float) -> TextEdit:
	var e := TextEdit.new()
	e.custom_minimum_size.y = high
	e.scroll_fit_content_height = true
	e.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	e.text = str(of.get(at, ""))
	e.text_changed.connect(func():
		if e.text == "":
			of.erase(at) if of.has(at) and at != "text" else of.set(at, "")
		else:
			of[at] = e.text
		p.ed.touched(false))
	return e


## All of it as a text to read. What was not answered is named, so that nobody has to guess.
static func as_text(d: Dictionary) -> String:
	var n: Dictionary = d.notebook
	var out := "# Notebook: %s\n" % d.name
	var empty := []
	for page in PAGES:
		var some := ""
		for q in page[1]:
			if str(n.get(q[0], "")).strip_edges() != "":
				some += "\n**%s**\n\n%s\n" % [q[1], n[q[0]].strip_edges()]
			else:
				empty.append("- %s: %s" % [page[0], q[1]])
		if some != "":
			out += "\n## %s\n%s" % [page[0], some]
	for page in n.get("pages", []):
		out += "\n## %s (a page of their own)\n\n%s\n" % [_title(page), page.text]
	if not empty.is_empty():
		out += "\n## Not answered\n\n%s\n" % "\n".join(empty)
	return out
