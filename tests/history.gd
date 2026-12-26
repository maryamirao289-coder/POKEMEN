extends "res://tests/harness.gd"
var directory=""
var legacy={}
func put(path,body):
	var f=FileAccess.open(path,FileAccess.WRITE)
	assert(f)
	f.store_string(body)
	f.close()
func _finalize():
	super()
	for entry in legacy:
		if FileAccess.file_exists(entry):DirAccess.remove_absolute(ProjectSettings.globalize_path(entry))
	if directory:DirAccess.remove_absolute(ProjectSettings.globalize_path(directory))
func press(x,y):
	click(x,y)
func start_over(i):
	g.ui.title(g)
	key(KEY_DOWN)
	key(KEY_ENTER)
	assert(g.ui.confirm)
	key(KEY_ENTER)
	assert(g.mode=="pick")
	g.choice=i
	key(KEY_ENTER)
	clear_text()
	assert(g.mode=="map" and g.lead().id==g.starters[i] and not g.save_error)
func go():
	seed(61115)
	directory=file.get_basename()
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))==OK)
	file=directory+"/windbell17.json"
	boot()
	key(KEY_SPACE)
	clear_text()
	var blank=g.Saves.parse(file)
	blank.erase("work")
	blank.erase("post")
	for version in [4,5]:
		var path=directory+"/windbell1%d.json"%version
		blank.bag.resize(26 if version==4 else 34)
		for i in blank.bag.size():
			if blank.bag[i]==null:blank.bag[i]=0
		blank.coins=version*100
		blank.version=version
		if version==5:
			blank.records.pin=257
			blank.records.bonded=[1,258]
			blank.units[0].favorite=true
			blank.bag[33]=8
		legacy[path]=JSON.stringify(blank)
		blank.coins+=1
		legacy[path+".slot2"]=JSON.stringify(blank)
	g.free()
	for version in legacy:put(version,legacy[version])
	for ext in ["",".bak"]:
		if FileAccess.file_exists(file+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))
	boot()
	assert(g.coins==500 and g.lead().favorite and 258 in g.records.bonded and g.records.pin==257)
	assert(g.bag.size()==g.db.d.items.size() and g.bag[33]==8 and not g.bag[34])
	assert(not g.post.stamps and not g.work.made and not FileAccess.file_exists(file))
	key(KEY_F6)
	assert(g.slots.show_legacy and "1.5" in g.slots.source_title())
	key(KEY_DOWN)
	key(KEY_DELETE)
	assert(not g.slots.pending and g.slots.rows[1].valid)
	key(KEY_V)
	assert("1.4" in g.slots.source_title())
	key(KEY_DOWN)
	key(KEY_F5)
	assert(not g.slots.pending)
	key(KEY_F9)
	key(KEY_ENTER)
	assert(g.mode=="map" and g.coins==401 and FileAccess.file_exists(file))
	g.coins=612
	g.lead().favorite=true
	g.guide.tracked=11
	g.save_game()
	g.ui.title(g)
	press(334,124)
	press(334,124)
	assert(g.mode=="pick")
	press(431,16)
	assert(g.mode=="title" and g.coins==612)
	start_over(1)
	assert(g.records.pin==-1 and g.guide.tracked==0 and not g.lead().get("favorite",false))
	g.coins=820
	start_over(2)
	g.coins=835
	start_over(0)
	# Quicksave cycles the single .bak, never the three replacements.
	for i in 4:
		g.coins=900+i
		key(KEY_F5)
	assert(g.coins==903)
	key(KEY_F6)
	press(362,44)
	assert(g.slots.source_kind()=="checkpoint" and not g.slots.can_save(g))
	var amounts=[]
	for i in 3:amounts.append(g.Saves.read(g,g.slots.path(g,i)).coins)
	assert(amounts==[835,820,612],str(amounts))
	await shot("history")
	key(KEY_RIGHT)
	assert(g.slots.source_kind()=="auto" and g.slots.show_legacy)
	assert(g.Saves.read(g,g.slots.path(g,0)).coins==902)
	assert(g.Saves.read(g,g.slots.path(g,1)).coins==500)
	assert(g.Saves.read(g,g.slots.path(g,2)).coins==400)
	await shot("prev")
	key(KEY_LEFT)
	press(160,157)
	press(234,228)
	assert(g.slots.pending=="读取")
	press(351,228)
	assert(g.mode=="slots" and g.coins==903)
	press(234,228)
	press(242,224)
	assert(g.mode=="map" and g.coins==612 and g.lead().favorite and g.guide.tracked==11)
	# Loading the oldest entry must protect the displaced adventure.
	key(KEY_F6)
	key(KEY_V)
	assert(g.Saves.read(g,g.slots.path(g,0)).coins==903)
	var newest=g.slots.path(g,0)
	key(KEY_DELETE)
	key(KEY_ENTER)
	assert(not g.Saves.available(newest) and g.coins==612)
	key(KEY_ESCAPE)
	g.coins=750
	key(KEY_F5)
	# A future-format primary is never overwritten, nor is the live party lost.
	put(file,'{"version":99}')
	key(KEY_F5)
	assert(g.save_error and "失败" in g.note)
	g.ui.title(g)
	key(KEY_DOWN)
	key(KEY_ENTER)
	key(KEY_ENTER)
	assert(g.mode=="pick")
	key(KEY_ENTER)
	assert(g.mode=="title" and g.coins==750 and g.lead().favorite)
	assert(FileAccess.get_file_as_string(file)=='{"version":99}')
	for entry in legacy:assert(FileAccess.get_file_as_string(entry)==legacy[entry])
	g.free()
	await create_timer(0.2).timeout
	print("PASS HISTORY 4/5/6 coexistence, 3 checkpoints, cancellation, quicksave, future-format rollback")
	quit()
