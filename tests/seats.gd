extends SceneTree
# Both production slots share the same disposable user:// directory. Exercise
# the real filenames, including backups, without ever opening a live profile.
var games=[]
var host
var url
var work
var profiles=[]
var entries=[]

func _initialize():run.call_deferred()


func open():
	for i in 2:
		var g=load("res://Main.tscn").instantiate()
		root.add_child(g)
		g.set_process(false)
		g.set_process_input(false)
		assert(g.ui.production)
		g.ui.title(g)
		g.league.open(g)
		g.league.setup(g.league.MODE_WEB)
		games.append(g)
	for i in 2:
		var s=games[i].league
		s.dispatch(games[i],"local_guest" if i else "local_test")
		var prefix="user://windbell_local2_" if i else "user://windbell_"
		assert(s.net.identity.path==prefix+"online.json")
		assert(s.book.path==prefix+"league20.json" and not s.book.locked and not s.net.identity.locked)
		if not profiles:s.net.identity.avatar=1+i*2
		s.net.address=url
		s.net.login(s)
	wait_for("web_hall")

func wait_for(page):
	var end=Time.get_ticks_msec()+7000
	while Time.get_ticks_msec()<end:
		host.poll()
		for g in games:
			g.league.tick(g,0.01)
			assert(not g.league.net.problem,g.league.net.problem)
		if games.all(func(g):return g.league.page==page and not g.league.net.sent):return
		OS.delay_msec(4)
	assert(false,"both users did not reach "+page)

func release():
	for g in games:
		g.league.home()
		g.free()
	games.clear()
	for i in 100:
		host.poll()
		if host.clients.is_empty():break
		OS.delay_msec(3)
	assert(host.clients.is_empty() and host.hub.online.is_empty())

func run():
	var args=OS.get_cmdline_user_args()
	var run_id=OS.get_environment("WINDBELL_RUN_ID")
	if args.size()!=1 or run_id.length()!=32 or not run_id.is_valid_hex_number(false):
		printerr("FAIL missing test workspace")
		quit(1)
		return
	work=args[0].replace("\\","/").simplify_path()
	var dir=ProjectSettings.globalize_path("user://").replace("\\","/").simplify_path()
	var base=work.get_base_dir()
	if not (work.is_absolute_path() and work.get_file().begins_with("seats-") and
		dir.begins_with(work+"/") and base.get_file()=="wb-"+run_id and
		FileAccess.file_exists(base+"/.windbell-run")):
		printerr("FAIL not isolated")
		quit(1)
		return
	assert(not FileAccess.file_exists("user://windbell_online.json") and not FileAccess.file_exists("user://windbell20.json"))
	host=load("res://systems/online/server.gd").new()
	var db=load("res://systems/catalog.gd").new()
	var ledger=work.path_join("season-test.jsonl")
	assert(host.start(db,0,ledger))
	var first_port=host.port
	url="ws://127.0.0.1:%d/arena"%first_port
	open()
	for i in 2:
		var g=games[i]
		var s=g.league
		s.dispatch(g,"ranked")
		var team=s.rules.create_team(i*2)
		team[0].style=i+1
		entries.append(s.rules.pack_team(team))
		s.rosters[s.side]=team
		assert(s.book.edit(0,team))
		s.ready()
	wait_for("web_ban")
	games[0].league.net.cancel(games[0].league)
	wait_for("web_end")
	for i in 2:games[i].league.back(games[i])
	wait_for("web_hall")
	for i in 2:
		var s=games[i].league
		assert(s.net.player[1]==1+2*i and s.net.player[4-i]==1)
		assert(s.net.recent.size()==1)
		profiles.append(s.net.player)
	assert(profiles[0][0]!=profiles[1][0] and profiles[0][2]<profiles[1][2])
	release()
	host.stop()
	host=load("res://systems/online/server.gd").new()
	assert(host.start(db,first_port,ledger))
	open()
	for i in 2:
		var s=games[i].league
		assert(s.net.player==profiles[i])
		assert(s.rules.pack_team(s.book.rows[0])==entries[i])
		assert(s.book.stats[5][1-i]==1 and s.book.recent.size()==1 and s.book.match_ids.size()==1)
		assert(s.book.match_ids[0]==s.net.recent[0][0])
		assert(FileAccess.file_exists(s.net.identity.path+".bak"))
	release()
	host.stop()
	assert(not FileAccess.file_exists("user://windbell20.json"))
	print("PASS two persistent production accounts sharing one isolated app-data folder, custom rosters, distinct ratings, new host and clients, no adventure saves")
	quit()
