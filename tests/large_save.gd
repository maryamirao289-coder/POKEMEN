extends "res://tests/harness.gd"
const Plans=preload("res://systems/formations.gd")
# Stress snapshot, damaged autosave and manual slot integrity using the
# isolated harness path. One individual for every separate dex entry.
func populate():
	g.units.clear()
	for f in g.db.dex:
		var u=g.db.create(f.family,50 if f.advanced else 1,g.next_uid)
		g.next_uid+=1
		u.favorite=u.uid%7==0
		if u.uid%15==0:u.gear=4
		g.units.append(u)
	g.badges=2
	own_south()
	g.story.quiet=true
	g.rail.stops=7
	g.rail.stage=2
	g.zone=g.db.d.railstops.back().zone
	for a in g.db.d.railstops:
		if a.id<7:g.realm.defeated.append(a.zone)
	g.pos=g.post.arrive(g,g.zone,"X")
	g.Progress.sync_command(g)
	for u in g.units:g.db.recruit(u)
	g.guide.tracked=g.db.rail.task
	g.records.pin=1209
	for i in 5:
		g.active=i
		assert(Plans.store(g,i))
	assert(g.records.bonded.size()==1210)
func go():
	seed(419)
	boot()
	key(KEY_ENTER)
	clear_text()
	populate()
	var original=g.units.map(func(u):return [u.uid,u.id,u.lv,u.get("favorite",false),u.gear,u.moves])
	var times=[]
	for i in 3:
		g.coins=777+i
		var start=Time.get_ticks_usec()
		assert(g.save_game())
		times.append(roundi((Time.get_ticks_usec()-start)/1000.0))
		key(KEY_F6)
		g.choice=i
		key(KEY_F5)
		key(KEY_ENTER)
		assert(g.slots.rows[i].valid)
		key(KEY_ESCAPE)
	g.free()
	boot()
	assert(g.records.pin==1209 and g.units.size()==1210 and g.rail.stops==7 and g.rail.stage==2)
	assert(g.guide.tracked==g.db.rail.task and g.records.formations.size()==5)
	assert(g.coins==779)
	for i in [1,0,2,1]:
		var start=Time.get_ticks_usec()
		key(KEY_F6)
		g.choice=i
		key(KEY_F9)
		key(KEY_ENTER)
		assert(g.mode=="map" and g.coins==777+i and g.zone==29)
		assert(g.units.map(func(u):return [u.uid,u.id,u.lv,u.get("favorite",false),u.gear,u.moves])==original)
		print("Reload slot ",i," including menu, checkpoint, save ",(Time.get_ticks_usec()-start)/1000.0," ms")
	for path in g.Saves.checkpoints(g):
		assert(g.Saves.read(g,path).units.size()==1210)
	assert(Plans.recall(g,2) and g.active==2)
	var saved=g.lead().uid
	assert(g.save_game())
	g.coins=9334
	assert(g.save_game())
	g.free()
	var f=FileAccess.open(file,FileAccess.WRITE)
	assert(f!=null)
	f.store_string('{"version":8,"units":[')
	f.close()
	boot()
	assert(g.coins==778 and g.lead().uid==saved and g.records.bonded.size()==1210)
	assert(g.units.map(func(u):return [u.uid,u.id,u.lv,u.get("favorite",false),u.gear,u.moves])==original)
	assert(g.recovery.contains("备份") and g.rail.stops==7 and g.rail.stage==2)
	assert(g.save_game())
	g.free()
	await create_timer(0.25).timeout
	print("PASS LARGE-SAVE 1210 units, 1210 bonded, 5 plans, #1210 pin, rail 8, all slots, 3 checkpoints, damage rollback, write times ms ",times)
	quit()
