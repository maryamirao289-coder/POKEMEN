extends SceneTree
# Pass a Windows release as --main-pack to test against the exported game,
# even when the development checkout contains more resources.
func _initialize():
	go.call_deferred()
func go():
	var out=OS.get_cmdline_user_args()
	if out.size() not in [1,3] or not out[0].is_absolute_path():
		printerr("Specify a temporary save directory and optional version and database digest after --")
		quit(1)
		return
	var version=ProjectSettings.get_setting("application/config/version")
	if out.size()==3 and (version!=out[1] or FileAccess.get_sha256("res://data/balance.json")!=out[2]):
		printerr("The packaged version or database differs from this checkout.")
		quit(1)
		return
	var file=out[0].path_join("package-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())+".json")
	var game=load("res://Main.tscn").instantiate()
	game.path=file
	root.add_child(game)
	game.set_process_input(false)
	game.ui.effects=false
	var db=game.db
	assert(not str(version).is_empty())
	assert(db.dex.size()==642 and db.d.spirits.size()==337 and db.d.skills.size()==240)
	assert(db.d.items.size()==128 and db.d.recipes.size()==60)
	assert(game.audio.scores.size()==33 and db.d.sounds.size()==43)
	for entry in game.audio.scores+db.d.sounds:
		var stream=game.audio.fetch(entry.source,false)
		assert(stream and stream.get_length()>0.03,entry.source)
	for sheet in range(9,17)+[49,50,51,52,53]:
		for icon in 16:
			var path="res://assets/scenery/tile-%02d-%02d.png"%[sheet,icon]
			var image=load(path)
			assert(image and image.get_width()>=8,path)
	var opening=load("res://assets/panoramas/title-river.png")
	assert(opening and opening.get_size()==Vector2(480,270))
	for index in 44:
		var path="res://assets/panoramas/scene-%02d.png"%index
		var image=load(path)
		assert(image and image.get_width()>=480,path)
	for filename in ["art-source/isles/README.md","tools/compose.py","README.md","local-archive/v16-qa/build.log","Play/Windbell-v15.exe"]:
		assert(not FileAccess.file_exists("res://"+filename),filename)
	assert(not FileAccess.file_exists("res://tests/harness.gd"))
	assert(not FileAccess.file_exists("res://tests/manuals.gd"))
	assert(FileAccess.file_exists("res://data/rail.json"))
	assert(db.d.railstops.size()==8 and db.books.size()==60)
	assert(FileAccess.file_exists("res://data/river.json"))
	assert(db.river.origin==30 and db.d.fishways.size()==8 and db.d.zones.size()==38)
	assert(db.d.itinerary.size()==45 and db.d.quests.size()==54)
	assert(db.d.exhibits.size()==16 and db.d.harbor.size()==38)
	for hall in db.d.exhibits:
		assert(game.post.arrive(game,hall.zone,"I").x>=0)
		assert(game.post.arrive(game,-hall.zone,"X").x>=0)
		for code in ["W","J","U","G"]:assert(game.guide.point(game,-hall.zone,code).x>=0)
	for row in db.d.fishways:
		assert(game.guide.point(game,row.zone,"W").x>=0)
		assert(game.guide.point(game,row.zone,"F").x>=0)
		assert(game.post.arrive(game,row.zone,"X").x>=0)
	for stop in db.d.railstops:
		assert(game.guide.point(game,stop.zone,"O").x>=0)
		assert(game.guide.point(game,stop.zone,"N").x>=0)
		assert(game.post.arrive(game,stop.zone,"X").x>=0)
	assert(not FileAccess.file_exists("res://design/build.gd"))
	assert(not FileAccess.file_exists("res://Arena/project.godot"))
	for f in db.dex:
		var texture=game.canvas.sprite(f.family,f.advanced)
		assert(texture!=null and texture.get_size()==Vector2(80,72 if f.family in db.omens else 80),f.name)
	var input=InputEventKey.new()
	input.pressed=true
	input.keycode=KEY_ENTER
	game._input(input)
	assert(game.mode=="dialog")
	for i in 9:
		if game.mode!="dialog":break
		game._input(input)
	assert(game.mode=="map" and game.lead().lv==db.training.starter)
	game.ui.settings(game)
	input.keycode=KEY_R
	game._input(input)
	assert(game.ui.listening.showing)
	input.keycode=KEY_ESCAPE
	game._input(input)
	game._input(input)
	assert(game.mode=="map")
	game.zone=db.mail.origin
	game.pos=game.post.arrive(game,game.zone,"X")
	game.badges=1
	assert(game.pos.x>0 and not game.blocked(game.pos))
	assert(game.save_game())
	assert(game.Saves.read(game,file)!=null)
	var uid=game.lead().uid
	game.free()
	var restored=load("res://Main.tscn").instantiate()
	restored.path=file
	root.add_child(restored)
	restored.set_process_input(false)
	assert(restored.lead().uid==uid and restored.zone==restored.db.mail.origin)
	restored.ui.effects=false
	restored.badges=2
	restored.rail.ride(restored,db.rail.origin,"X")
	assert(restored.zone==db.rail.origin)
	restored.rail.activate(restored,"N")
	var saved=restored.Saves.read(restored,file)
	assert(saved.rail.stage==1 and saved.zone==db.rail.origin)
	restored.river.sail(restored,[db.river.origin,"X"])
	restored.river.activate(restored,"N")
	restored.river.activate(restored,"W")
	assert(restored.mode=="fishway")
	for step in 3:
		var pool=restored.river.pool
		pool.hint()
		pool.transfer(restored,pool.direction)
	assert(restored.river.open(0) and restored.Saves.read(restored,file).river.best[0]==3)
	restored.river.activate(restored,"I")
	assert(restored.realm.room==db.river.origin)
	for code in ["W","J","G"]:restored.museum.visit(restored,code)
	assert(restored.mode=="identify")
	var hall=restored.museum.row_at(restored)
	restored.museum.answer=restored.museum.options.find(hall.species)
	restored.museum.decide(restored)
	assert(restored.museum.done(hall.id) and restored.Saves.read(restored,file).exhibits[hall.id]==4)
	restored.museum.visit(restored,"X")
	assert(not restored.realm.room)
	restored.menu("shop")
	restored.panels.move_to(restored,109)
	input.keycode=KEY_F
	restored._input(input)
	assert(restored.panels.pending=="finder" and restored.panels.finder.selected()==109)
	input.keycode=KEY_C
	restored._input(input)
	assert(restored.mode=="workshop" and db.d.recipes[restored.choice].item==109)
	input.keycode=KEY_T
	restored._input(input)
	assert(restored.Saves.read(restored,file).work.plan==restored.choice)
	restored.encounter(db.d.spirits.back().id,43)
	assert(restored.mode=="battle")
	restored.free()
	for tail in ["",".tmp",".bak",".bak.tmp"]:
		if FileAccess.file_exists(file+tail):DirAccess.remove_absolute(file+tail)
	await create_timer(0.4).timeout
	print("PASS PACKAGED: 642 sprites, 208 tiles, 44 scenes + title, 76 audio files, 240 skills, starter, isolated save, reload, 8 rail and 8 river maps, 16 museums, fishway, stamp, finder, recipe pin, final family battle")
	quit()
