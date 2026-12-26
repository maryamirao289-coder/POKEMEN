extends SceneTree
# Pass a Windows release as --main-pack to test against the exported game,
# even when the development checkout contains more resources.
func _initialize():
	go.call_deferred()
func go():
	var out=OS.get_cmdline_user_args()
	if out.size()!=1 or not out[0].is_absolute_path():
		printerr("Specify a local directory for the temporary save after --")
		quit(1)
		return
	var file=out[0].path_join("package-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())+".json")
	var game=load("res://Main.tscn").instantiate()
	game.path=file
	root.add_child(game)
	game.set_process_input(false)
	game.ui.effects=false
	var db=game.db
	assert(ProjectSettings.get_setting("application/config/version")=="1.7.0")
	assert(db.dex.size()==514 and db.d.spirits.size()==273 and db.d.skills.size()==216)
	assert(db.d.items.size()==100 and db.d.recipes.size()==40)
	assert(game.audio.scores.size()==28 and db.d.sounds.size()==43)
	for entry in game.audio.scores+db.d.sounds:
		var stream=game.audio.fetch(entry.source,false)
		assert(stream and stream.get_length()>0.03,entry.source)
	for sheet in range(9,17):
		for icon in 16:
			var path="res://assets/scenery/tile-%02d-%02d.png"%[sheet,icon]
			var image=load(path)
			assert(image and image.get_width()>=8,path)
	for index in 28:
		var path="res://assets/panoramas/scene-%02d.png"%index
		var image=load(path)
		assert(image and image.get_width()>=480,path)
	for filename in ["art-source/isles/README.md","tools/compose.py","README.md","local-archive/v16-qa/build.log","Play/Windbell-v15.exe"]:
		assert(not FileAccess.file_exists("res://"+filename),filename)
	assert(not FileAccess.file_exists("res://tests/harness.gd"))
	assert(not FileAccess.file_exists("res://tests/manuals.gd"))
	assert(FileAccess.file_exists("res://data/rail.json"))
	assert(db.d.railstops.size()==8 and db.books.size()==48)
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
	restored.encounter(db.d.spirits.back().id,43)
	assert(restored.mode=="battle")
	restored.free()
	for tail in ["",".tmp",".bak",".bak.tmp"]:
		if FileAccess.file_exists(file+tail):DirAccess.remove_absolute(file+tail)
	await create_timer(0.4).timeout
	print("PASS PACKAGED: 514 sprites, 128 tiles, 28 scenes, 71 audio files, 216 skills, starter, isolated save, reload, 8 rail maps, check-in, final family battle")
	quit()
