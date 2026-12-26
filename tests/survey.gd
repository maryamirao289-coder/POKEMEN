extends "res://tests/harness.gd"

func go():
	boot()
	key(KEY_SPACE)
	clear_text()
	seed(9917)
	var db=g.db
	var original=db.areas.duplicate(true)
	var checked=0
	var observed=0
	var count=0
	g.records.pin=db.form_start[82]-1
	assert(db.distribution(g,0)==original[0])
	g.badges=2
	g.story.finished=true
	g.sea.flags=3
	g.port.go(g,3,17,12)
	key(KEY_E)
	assert(g.mode=="dialog" and g.story.lines[-1].contains("寻踪笛"))
	clear_text()
	g.travel(0)
	for z in db.areas:
		var before=g.World.rate(g,z)
		for a in db.areas[z]:
			g.records.pin=db.form_start[a.species]-1
			var pool=db.distribution(g,z)
			assert(db.share(g,z,a.species)==db.d.survey[0].share)
			assert(g.World.rate(g,z)==before)
			var tally=0
			for i in pool.size():
				var row=pool[i]
				assert(row.species==original[z][i].species and row.low==original[z][i].low and row.high==original[z][i].high)
				assert(row.weight>0)
				assert(row.species not in db.omens)
				tally+=row.weight
			assert(tally==100)
			for n in 500:
				observed+=int(db.weighted(pool).species==a.species)
				count+=1
			checked+=1
	assert(absf(100.0*observed/count-db.d.survey[0].share)<0.8)
	for id in range(108,145):
		g.records.pin=db.form_start[id]-1
		for z in db.areas:assert(db.distribution(g,z)==original[z])
	assert(original==db.areas)
	g.records.pin=-1
	key(KEY_I)
	g.panels.move_to(g,db.form_start[82]-1)
	key(KEY_T)
	assert(g.note.contains("寻踪笛"))
	key(KEY_ESCAPE)
	g.free()
	boot()
	assert(g.db.tracking(g,0)==82)
	key(KEY_U)
	assert(g.mode=="dex" and g.choice==g.records.pin)
	key(KEY_T)
	assert(g.db.distribution(g,0)==original[0])
	g.free()
	await create_timer(0.4).timeout
	print("PASS SURVEY %d pools, %d samples, %.2f%% focused, no change to step rates or restricted species"%[checked,count,100.0*observed/count])
	quit()
