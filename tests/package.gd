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
	assert(not DirAccess.dir_exists_absolute("res://反馈"))
	assert(game.Saves.CURRENT_NAME=="windbell21.json" and game.Saves.VERSION==11)
	assert(db.d.clockfloors.size()==20 and db.d.clockchapters.size()==4 and db.d.clockwild.size()==100 and not game.tower.best)
	assert(db.command_limit==9 and db.d.command.back().limit_lv==50)
	assert(db.adventure_pools.size()==32 and db.outfit.size()==33)
	assert(db.dex.size()==1210 and db.d.spirits.size()==621 and db.d.skills.size()==312)
	assert(db.d.items.size()==212 and db.d.recipes.size()==122 and db.balls.size()==24)
	assert(game.audio.scores.size()==53 and db.d.sounds.size()==43)
	for entry in game.audio.scores+db.d.sounds:
		var stream=game.audio.fetch(entry.source,false)
		assert(stream and stream.get_length()>0.03,entry.source)
	for sheet in range(9,17)+range(49,54)+range(70,76)+range(87,92)+range(129,135):
		for icon in 16:
			var path="res://assets/scenery/tile-%02d-%02d.png"%[sheet,icon]
			var image=load(path)
			assert(image and image.get_width()>=8,path)
	for theme in ["river","sand","aurora","monsoon"]:
		var opening=load("res://assets/panoramas/title-"+theme+".png")
		assert(opening and opening.get_size()==Vector2(480,270))
	for index in 72:
		var path="res://assets/panoramas/scene-%02d.png"%index
		var image=load(path)
		assert(image and image.get_width()>=480,path)
	for filename in ["server/Dockerfile","server/start.sh","art-source/monsoon/monsoon-01.png","art-source/aurora/aurora-01.png","art-source/isles/README.md","art-source/sand/sand-01.png","tools/compose.py","tests/sand.gd","tests/league.gd","README.md","local-archive/v16-qa/build.log","Play/Windbell-v15.exe"]:
		assert(not FileAccess.file_exists("res://"+filename),filename)
	assert(not FileAccess.file_exists("res://tests/harness.gd"))
	assert(not FileAccess.file_exists("res://tests/manuals.gd"))
	assert(FileAccess.file_exists("res://data/rail.json"))
	assert(db.d.railstops.size()==8 and db.books.size()==96)
	assert(FileAccess.file_exists("res://data/river.json"))
	assert(db.river.origin==30 and db.d.fishways.size()==8 and db.d.zones.size()==60)
	assert(db.d.itinerary.size()==72 and db.d.quests.size()==89)
	assert(db.d.exhibits.size()==38 and db.d.harbor.size()==60)
	assert(FileAccess.file_exists("res://data/sand.json"))
	assert(db.sand.origin==38 and db.d.ruins.size()==8 and db.d.strata.size()==16)
	assert(db.d.echoes.size()==8 and db.d.relics.size()==8 and db.d.learn.size()==13405)
	assert(db.d.lineups.size()==16 and db.d.cups.size()==4)
	assert(db.tour.origin==46 and db.d.venues.size()==6 and db.d.charts.size()==12)
	assert(FileAccess.file_exists("res://data/tour.json"))
	assert(FileAccess.file_exists("res://data/monsoon.json"))
	assert(db.monsoon.origin==52 and db.d.slopes.size()==8 and db.d.weaves.size()==16)
	assert(db.bindings.size()==4 and db.watchers.size()==8 and db.d.migration.size()==16)
	for row in db.d.venues+db.d.slopes:
		for code in "XWQONKIHTBabc":assert(game.guide.point(game,row.zone,code).x>=0)
		assert(game.guide.point(game,-row.zone,"D").x>=0)
	for row in db.d.ruins:
		for code in "XWQONKIHTBabc":assert(game.guide.point(game,row.zone,code).x>=0)
		assert(game.guide.point(game,-row.zone,"D").x>=0)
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
	for k in [KEY_I,KEY_X,KEY_END,KEY_T]:
		input.keycode=k
		game._input(input)
	assert(game.mode=="dex" and game.panels.pending=="album" and game.panels.album.index(db)==db.dex.size()-1)
	for k in [KEY_ESCAPE,KEY_ESCAPE,KEY_Y,KEY_F,KEY_K,KEY_T]:
		input.keycode=k
		game._input(input)
	assert(game.mode=="omens" and game.prep.visible and game.prep.refit.plan.moves.size()==4)
	for k in [KEY_ESCAPE,KEY_ESCAPE,KEY_ESCAPE,KEY_ESCAPE]:
		input.keycode=k
		game._input(input)
	assert(game.mode=="map" and not game.prep.visible)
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
	restored.sand.travel(restored,[db.sand.origin,"X"])
	assert(restored.zone==db.sand.origin and not restored.blocked(restored.pos))
	restored.sand.activate(restored,"N")
	restored.sand.activate(restored,"W")
	assert(restored.mode=="dig")
	var excavation=restored.sand.excavation
	for i in excavation.board.length():
		if restored.mode!="dig":break
		excavation.hint(restored)
		excavation.hint(restored)
	assert(restored.sand.open(0) and restored.Saves.read(restored,file).sand.opened==1)
	restored.tour.travel(restored,[db.tour.origin,"X"])
	restored.tour.activate(restored,"N")
	restored.tour.activate(restored,"W")
	assert(restored.mode=="score_desk")
	var desk=restored.tour.desk
	desk.help(restored)
	assert(desk.matches())
	desk.submit(restored)
	assert(restored.tour.open(0) and restored.Saves.read(restored,file).tour.played==1)
	restored.tour.activate(restored,"I")
	restored.museum.visit(restored,"D")
	assert(restored.mode=="score_desk" and desk.custom)
	desk.press(restored,KEY_3)
	desk.press(restored,KEY_ENTER)
	assert(restored.Saves.read(restored,file).tour.songs[0].begins_with("3"))
	restored.museum.visit(restored,"X")
	restored.monsoon.travel(restored,[db.monsoon.origin,"X"])
	assert(restored.zone==52 and not restored.blocked(restored.pos))
	restored.monsoon.activate(restored,"N")
	restored.monsoon.activate(restored,"W")
	var loom=restored.monsoon.loom
	assert(restored.mode=="loom" and loom.piece==0)
	for k in [KEY_RIGHT,KEY_RIGHT,KEY_RIGHT,KEY_TAB,KEY_LEFT,KEY_LEFT,KEY_LEFT,KEY_ENTER]:loom.press(restored,k)
	assert(restored.monsoon.open(0) and restored.Saves.read(restored,file).monsoon.woven==1)
	var untouched=FileAccess.get_sha256(file)
	restored.ui.title(restored)
	input.keycode=KEY_P
	restored._input(input)
	var arena=restored.league
	assert(restored.mode=="league" and arena.page=="home")
	assert(arena.lessons.size()==3)
	var settings=arena.rules.config()
	arena.rules.size=db.rules.max_party
	for row in arena.lessons:
		assert(arena.rules.valid_team(row.team) and arena.rules.from_code(row.code)==row.team)
	assert(arena.rules.configure(settings))
	arena.dispatch(restored,"local")
	arena.start_session()
	assert(arena.page=="build" and arena.rules.valid_team(arena.rosters[0]))
	arena.ready()
	assert(arena.page=="cover" and arena.side==1)
	arena.uncover()
	arena.ready()
	assert(arena.fight and arena.page=="cover")
	for turn in 2:
		arena.uncover()
		arena.choose(arena.fight.computer(arena.side,2))
		arena.confirm_yes(restored)
	assert(arena.page=="replay" and untouched==FileAccess.get_sha256(file))
	arena.leave(restored)
	restored.mode="map"
	restored.encounter(db.d.spirits.back().id,43)
	assert(restored.mode=="battle")
	restored.free()
	for tail in ["",".tmp",".bak",".bak.tmp",".league",".league.tmp",".league.bak"]:
		if FileAccess.file_exists(file+tail):DirAccess.remove_absolute(file+tail)
	await create_timer(0.4).timeout
	print("PASS PACKAGED: 1210 sprites, 480 tiles, 72 scenes + 4 titles, 96 audio files, 312 skills, starter, album, counterplan, save/reload, 38 museums, stamp, loom, fishway, recipe pin, excavation, concert, composer, hotseat PvP turn, final family battle")
	quit()
