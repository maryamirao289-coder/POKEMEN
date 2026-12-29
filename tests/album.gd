extends "res://tests/harness.gd"
func tap(rect):
	var p=rect.get_center()
	click(p.x,p.y)

func wheel(step):
	var e=InputEventMouseButton.new()
	e.position=Vector2(150,147)
	e.button_index=MOUSE_BUTTON_WHEEL_DOWN if step>0 else MOUSE_BUTTON_WHEEL_UP
	e.pressed=true
	g._input(e)

func go():
	boot()
	key(KEY_ENTER)
	clear_text()
	var db=g.db
	var m=g.panels
	var a=m.album
	var before=g.records.serialize(g).duplicate(true)
	key(KEY_I)
	tap(a.OPEN)
	assert(g.mode=="dex" and m.pending=="album" and a.entries.size()==db.d.spirits.size())
	assert(a.selected()==0 and not a.advanced)
	var visited={}
	var links=0
	# Every family, both forms, and the route actually shown in the list.
	for i in a.entries.size():
		assert(a.selected()==i)
		var offset=a.route
		for j in a.links.size():
			assert(a.habitat()==a.links[(offset+j)%a.links.size()])
			links+=1
			key(KEY_N)
		var start=db.form_start[i]-1
		var v=db.d.spirits[i]
		tap(a.portrait(0))
		assert(a.index(db)==start)
		visited[start]=true
		key(KEY_T)
		assert(a.index(db)==start+int(v.evolve>0))
		visited[a.index(db)]=true
		key(KEY_RIGHT)
	assert(visited.size()==db.dex.size())
	key(KEY_HOME)
	wheel(1)
	assert(a.cursor==a.PAGE)
	wheel(-1)
	assert(a.cursor==0)
	key(KEY_END)
	assert(a.index(db)==db.dex.size()-2)
	tap(a.NEXT)
	assert(not a.first())
	tap(a.PREV)
	assert(a.first()==(a.pages()-1)*a.PAGE)
	tap(a.category(a.REGIONS.find("南麓")))
	assert(a.entries.size()==64)
	tap(a.affinity(a.types.find("星")))
	for id in a.entries:
		assert("星" in db.types(id) and id in db.south_families)
	assert(a.selected()==db.d.spirits.back().id)
	tap(a.group(4))
	assert(not a.entries)
	for k in [KEY_LEFT,KEY_N,KEY_G,KEY_R,KEY_T,KEY_ENTER,KEY_PAGEUP]:key(k)
	assert(m.pending=="album" and not a.entries)
	tap(a.RESET)
	key(KEY_TAB)
	assert(a.entries and a.entries.all(func(id):return db.habitats[id].any(func(h):return h.node==g.zone and not h.has("tower"))))
	key(KEY_F)
	key(KEY_C)
	assert(a.status==1 and a.element==1)
	tap(a.CLOSE)
	assert(g.choice==0 and not m.pending and not m.tab)
	# Status filters must partition the families, including single forms.
	g.records.bonded={1:true,4:true,5:true,6:true}
	var solo=db.d.omens[0].species
	g.records.bonded[db.form_start[solo]]=true
	key(KEY_X)
	tap(a.RESET)
	assert(a.families==4 and a.complete==2)
	for j in range(1,6):
		tap(a.group(j))
		match j:
			1:assert(a.entries.size()==db.d.spirits.size()-4)
			2:assert(a.entries==[1] and not a.advanced)
			3:assert(a.entries==[0] and a.advanced)
			4:assert(a.entries==[2,solo])
			5:assert(a.entries.size()==db.d.spirits.size()-2)
	g.records.bonded.clear()
	for n in before.bonded:g.records.bonded[n]=true
	key(KEY_X)
	key(KEY_I)
	key(KEY_I)
	key(KEY_X)
	assert(not a.area and not a.status and not a.element)
	var kinds={}
	for j in a.REGIONS.size():
		tap(a.category(j))
		assert(a.entries)
		kinds[a.REGIONS[j]]=a.entries.size()
		for id in a.entries:
			a.choose(g,a.entries.find(id))
			for h in a.links:assert(a.belongs(g,h,a.REGIONS[j]))
	assert(kinds["钟塔"]==100 and kinds["异闻"]==32 and kinds["南麓"]==64)
	tap(a.category(a.REGIONS.find("钟塔")))
	var shared=a.entries.filter(func(id):return db.habitats[id].size()>1)
	assert(shared)
	var family=shared.front()
	a.choose(g,a.entries.find(family))
	var goal=a.habitat()
	assert(goal.has("tower"))
	tap(a.portrait(1))
	tap(a.DETAIL)
	assert(g.mode=="dex" and not m.pending and m.habitat(g)==goal and db.dex[g.choice].advanced)
	tap(a.OPEN)
	assert(a.selected()==family and a.advanced)
	tap(a.NOTES)
	assert(m.pending=="folio" and m.habitat(g)==goal)
	key(KEY_ESCAPE)
	key(KEY_X)
	tap(a.GO)
	assert(g.mode=="tower" and g.tower.floor_id==goal.tower)
	key(KEY_ESCAPE)
	assert(g.mode=="dex" and m.habitat(g)==goal and db.dex[g.choice].advanced)
	key(KEY_X)
	tap(a.category(a.REGIONS.find("异闻")))
	tap(a.tile(1))
	assert(a.cursor==1)
	key(KEY_T)
	assert(not a.advanced)
	var selected=a.habitat().omen
	tap(a.GO)
	assert(g.mode=="omens" and g.choice==selected)
	assert(g.records.seen.keys()==before.seen and g.records.bonded.keys()==before.bonded)
	key(KEY_ESCAPE)
	key(KEY_I)
	key(KEY_X)
	tap(a.category(a.REGIONS.find("本地")))
	tap(a.GO)
	assert(g.mode=="map" and not m.pending and (g.ui.busy or g.guide.waiting))
	g.free()
	print("PASS ALBUM ",visited.size()," forms, ",links," habitats, ",kinds,", progress, mouse, wheel, tower routes, empty filters")
	quit()
