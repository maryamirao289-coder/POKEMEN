extends "res://tests/harness.gd"
var directory=""
var sources={}
func save_copy(path,data):
	var f=FileAccess.open(path,FileAccess.WRITE)
	assert(f!=null)
	sources[path]=JSON.stringify(data)
	f.store_string(sources[path])
	f.close()
func _finalize():
	super()
	for entry in sources:
		if FileAccess.file_exists(entry):DirAccess.remove_absolute(ProjectSettings.globalize_path(entry))
	if directory:DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
func go():
	seed(1607)
	directory=file.get_basename()
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))==OK)
	file=directory+"/windbell20.json"
	boot()
	key(KEY_SPACE)
	clear_text()
	var old=g.Saves.parse(file)
	for n in [4,5]:
		var tiny=old.duplicate(true)
		tiny.coins=100*n
		tiny.version=n
		tiny.bag.resize(26 if n==4 else 34)
		tiny.erase("post")
		tiny.erase("work")
		save_copy(directory+"/windbell1%d.json"%n,tiny)
	g.units.append(g.db.create(208,50,g.next_uid))
	g.next_uid+=1
	g.active=1
	g.lead().favorite=true
	g.badges=2
	g.realm.room=21
	g.zone=21
	g.pos=Vector2i(14,9)
	assert(not g.port.wall(21,g.pos))
	g.sea.flags|=g.db.d.survey[0].flag
	g.post.stamps=8
	g.post.delivered=true
	g.post.orders=1
	g.post.ordered[1]=1
	g.post.letters=[0,6,7]
	g.work.made=[2,30,39]
	g.work.harvested=79
	g.work.ready[0]=25
	g.records.steps=6010
	g.records.pin=385
	var v6=g.Saves.snapshot(g)
	v6.version=6
	v6.bag.resize(88)
	v6.work.ready.resize(24)
	v6.erase("river")
	v6.bag[87]=16543
	v6.coins=601
	for name in ["rail","formations","roster"]:v6.erase(name)
	var past=directory+"/windbell16.json"
	save_copy(past,v6)
	v6.coins=602
	save_copy(past+".slot3",v6)
	g.free()
	for ext in ["",".bak"]:
		if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	boot()
	assert(g.coins==601 and g.lead().id==208 and g.lead().favorite and g.records.pin==385)
	assert(g.bag.size()==g.db.d.items.size() and g.Inventory.totals(g)[87]==16543)
	assert(g.realm.room==21 and g.zone==21 and g.post.delivered and g.post.stamps==8)
	assert(g.work.made==[2,30,39] and g.post.letters==[0,6,7] and g.post.orders==1)
	assert(not FileAccess.file_exists(file))
	key(KEY_F6)
	assert(g.slots.source_title().begins_with("1.6") and g.slots.rows[2].valid)
	key(KEY_UP)
	key(KEY_DELETE)
	assert(not g.slots.pending)
	key(KEY_F9)
	key(KEY_ENTER)
	assert(g.mode=="map" and g.coins==602 and g.Saves.parse(file).version==10)
	key(KEY_F6)
	key(KEY_TAB)
	key(KEY_TAB)
	assert(g.slots.source_kind()=="auto" and g.slots.rows.size()==3)
	assert(g.slots.rows[1].source=="1.6 自动" and g.slots.rows[2].source=="1.5 自动")
	key(KEY_TAB)
	assert(g.slots.source_kind()=="auto" and g.slots.rows.size()==1)
	assert(g.slots.rows[0].source=="1.4 自动")
	await shot("legacy")
	key(KEY_F9)
	key(KEY_ENTER)
	assert(g.mode=="map" and g.coins==400 and not g.post.delivered and not g.work.made)
	# A pre-waterway save at the final railway station has 100 inventory
	# entries, 24 harvest clocks and no fishway record. Preserve all three.
	g.badges=2
	g.zone=29
	g.pos=g.post.arrive(g,29,"X")
	g.rail.stops=8
	g.rail.returned=true
	for r in g.db.d.railstops:
		if r.duel:g.realm.defeated.append(r.zone)
	g.units.append(g.db.create(272,49,g.next_uid))
	g.next_uid+=1
	g.records.pin=513
	g.guide.tracked=35
	var v7=g.Saves.snapshot(g).duplicate(true)
	v7.version=7
	v7.bag.resize(100)
	v7.bag[99]=5
	v7.work.ready.resize(24)
	v7.work.ready[23]=g.records.steps+10
	v7.work.harvested=1
	v7.erase("river")
	v7.erase("exhibits")
	v7.work.erase("plan")
	v7.work.erase("batches")
	var recent=directory+"/windbell17.json"
	save_copy(recent,v7)
	var migrated=g.Saves.read(g,recent)
	assert(migrated and migrated.version==10 and migrated.zone==29 and migrated.rail.returned)
	assert(migrated.units[-1].id==272 and migrated.records.pin==513 and migrated.realm.track==35)
	assert(migrated.work.plan==-1 and not migrated.work.batches and migrated.exhibits.count(0)==30)
	assert(migrated.bag.size()==184 and migrated.bag[99]==5 and migrated.bag.slice(100).count(0)==84)
	assert(migrated.work.ready.size()==90 and migrated.work.ready[23]==g.records.steps+10)
	assert(migrated.work.ready.slice(24).count(0)==66 and migrated.river.opened==0)
	g.Saves.restore(g,migrated)
	assert(g.save_game() and g.Saves.read(g,file).rail.returned)
	for entry in sources:assert(FileAccess.get_file_as_string(entry)==sources[entry])
	g.free()
	await create_timer(0.1).timeout
	print("PASS TRANSFER read-only v4/v5/v6/v7 pages, #514, railway, station 8, workshop, mail, #386, overflow and v10 save")
	quit()
