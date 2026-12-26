extends "res://tests/harness.gd"
# The forecast must never miss an earlier valid window, including around
# day boundaries and time steps spanning multiple in-game days.
func trip():
	for i in 600:
		if g.mode!="map" or not g.ui.busy:return
		g.delay=0
		g._process(0.16)
	assert(false,"stuck")
func go():
	seed(9833)
	boot()
	key(KEY_SPACE)
	clear_text()
	var db=g.db
	var w=g.realm
	var checked=0
	for o in db.d.omens:
		for day in range(1,8):
			for t in [0,1,238,239,240,359,360,479,480,603,719,720,959,960,1139,1140,1199,1200,1439]:
				w.minutes=t
				w.day=day
				var a=w.next_window(o.zone,o.condition)
				assert(a.size()==2 and w.matches(o.zone,o.condition,a[0],a[1]))
				var now=day*1440+t
				var end=int(a[0]*1440+a[1])
				assert(end>=now and end-now<2880)
				for clock in range(now,end,59):
					assert(not w.matches(o.zone,o.condition,clock/1440,clock%1440))
				if end>now:assert(not w.matches(o.zone,o.condition,(end-1)/1440,(end-1)%1440))
				checked+=1
	w.minutes=380
	w.day=2
	w.tick(g,1440*3.0/db.field.minutes_per_second)
	assert(w.day==5 and w.minutes==380)
	g.story.quiet=true
	g.story.finished=true
	g.badges=2
	g.story.bells=range(2,14)
	var o=db.d.omens[16]
	g.travel(o.zone)
	w.day=9
	w.minutes=db.field.dawn-1
	key(KEY_Y)
	g.choice=o.id
	key(KEY_R)
	assert(g.omen==o.id)
	g.free()
	boot()
	assert(g.omen==o.id)
	key(KEY_Y)
	assert(g.choice==o.id)
	key(KEY_ENTER)
	trip()
	assert(g.mode=="dialog" and g.summon<0 and g.gate(o)=="等待夜晚")
	clear_text()
	g._process(0.3)
	key(KEY_Y)
	click(243,200)
	assert(g.condition(o) and g.realm.day==9 and g.realm.minutes==db.field.dusk)
	click(336,205)
	trip()
	assert(g.mode=="dialog" and g.summon==o.id)
	key(KEY_ESCAPE)
	g._process(0.25)
	assert(g.mode=="map" and g.summon<0)
	g.ui.camera=Vector2(240,145)-Vector2(g.pos*16)-Vector2(8,15)
	var pointer=Vector2(o.x*16+8,o.y*16+6)+g.ui.camera
	click(pointer.x,pointer.y)
	trip()
	assert(g.summon==o.id)
	clear_text()
	assert(g.enemy.id==o.species and g.mode=="battle")
	key(KEY_X)
	key(KEY_X)
	g._process(0.4)
	assert(g.mode=="map")
	key(KEY_Y)
	for tab in g.myths.FILTERS.size():
		for id in g.myths.order:
			var a=db.d.omens[id]
			match g.myths.FILTERS[g.myths.tab]:
				"本地":assert(a.zone==g.zone)
				"神兽":assert(db.legendary(a.species))
				"珍稀":assert(db.rare(a.species))
				"能赴约":assert(g.gate(a)=="可以赴约")
		key(KEY_TAB)
	key(KEY_ESCAPE)
	g.free()
	await create_timer(0.4).timeout
	print("PASS CALENDAR ",checked," forecasts, expired travel, wait, filters, marker, reload and retry")
	quit()
