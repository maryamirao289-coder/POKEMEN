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
	file=directory+"/windbell21.json"
	boot()
	key(KEY_SPACE)
	clear_text()
	var old=g.Saves.parse(file)
	# Include intact manual, history and recovery copies, especially 2.0
	# which has almost the same data shape as 2.1.
	for n in range(4,11):
		var past=directory+"/windbell%d.json"%(10+n)
		old.version=n
		old.coins=n*100
		for suffix in ["",".slot3",".checkpoint1",".bak",".tmp"]:
			save_copy(past+suffix,old)
			assert(g.Saves.read(g,past+suffix)==null)
	g.free()
	for ext in ["",".bak"]:
		if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	boot()
	assert(g.mode=="pick" and not g.units and not g.recovery and not FileAccess.file_exists(file))
	g.ui.title(g)
	g.slots.open(g)
	assert(g.slots.sources.size()==1 and g.slots.rows.all(func(row):return not row.exists))
	key(KEY_ESCAPE)
	assert(g.Saves.start_new(g,g.starters[0]))
	clear_text()
	var low_limit=g.db.command_limit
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
	g.coins=602
	g.Progress.sync_command(g,true)
	g.db.recruit(g.lead())
	var hp=g.lead().hp
	var moves=g.lead().moves.duplicate()
	var current=g.Saves.snapshot(g).duplicate(true)
	current.bag[87]=16543
	var slot=file+".slot3"
	assert(g.Saves.write(g,slot,current))
	assert(g.Saves.parse(slot).version==11)
	# Active low-badge save must not truncate a different slot's HP or moves.
	assert(g.Saves.start_new(g,g.starters[1]))
	clear_text()
	assert(g.db.command_limit==low_limit)
	var checked=g.Saves.read(g,slot)
	assert(checked and checked.units[1].moves==moves and checked.units[1].hp==hp)
	assert(not checked.units[1].has("limit_override") and checked.units[1].enrolled)
	assert(g.Saves.card(g,slot)[0].lead.hp==hp)
	key(KEY_F6)
	assert(g.slots.rows[2].valid)
	key(KEY_UP)
	key(KEY_F9)
	key(KEY_ENTER)
	assert(g.mode=="map" and g.lead().id==208 and g.lead().favorite and g.records.pin==385)
	assert(g.lead().hp==hp and g.lead().moves==moves and g.db.command_limit>low_limit)
	assert(g.bag.size()==g.db.d.items.size() and g.Inventory.totals(g)[87]==16543)
	assert(g.realm.room==21 and g.zone==21 and g.post.delivered and g.post.stamps==8)
	assert(g.work.made==[2,30,39] and g.post.letters==[0,6,7] and g.post.orders==1)
	assert(g.Saves.parse(file).version==11 and g.coins==602)
	# Temporary combat flags and user-supplied overrides are never trusted.
	var modified=g.Saves.parse(file)
	modified.units[1].limit_override=1
	modified.units[1].enrolled=false
	modified.units[1].league_stats=[999,999,999,999,999,999]
	var clean=g.Saves.validate(g,modified)
	assert(clean and clean.units[1].enrolled and clean.units[1].hp==hp)
	assert(not clean.units[1].has("limit_override") and not clean.units[1].has("league_stats"))
	for entry in sources:assert(FileAccess.get_file_as_string(entry)==sources[entry])
	g.free()
	await create_timer(0.1).timeout
	print("PASS TRANSFER v4-v10 isolated, v11 manual slot, command limits, workshop, mail and overflow")
	quit()
