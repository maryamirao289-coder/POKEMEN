extends SceneTree
# This script also runs externally against a packaged executable. It uses
# only a runner-owned handshake directory and an ephemeral loopback port.
var game
var arena
var folder=""
var host=false
var selection=false
var stop_at=0
var rounds_seen=[]
var trace=[]
var turns=0

func _initialize():
	run.call_deferred()

func finish(error=""):
	if game:
		game.league.link.close()
		game.free()
	if error:printerr("FAIL PEER ",error)
	else:print("PASS PEER ", "host" if host else "guest", " / two best-of-three series / ",rounds_seen.size()," rounds / ",turns," actions")
	quit(1 if error else 0)

func save(name,content):
	var stream=FileAccess.open(folder.path_join(name),FileAccess.WRITE)
	if not stream:return false
	stream.store_string(content)
	stream.close()
	return true

func run():
	var args=OS.get_cmdline_user_args()
	if args.size()!=3 or not args[0].is_absolute_path() or args[1] not in ["host","guest"] or args[2] not in ["full","selection"]:
		finish("Missing runner arguments")
		return
	folder=args[0]
	var tag=OS.get_environment("WINDBELL_RUN_ID")
	if tag.length()!=32 or folder.get_file()!="wb-"+tag or not FileAccess.file_exists(folder.path_join(".windbell-run")):
		finish("Not a release workspace")
		return
	host=args[1]=="host"
	selection=args[2]=="selection"
	stop_at=Time.get_ticks_msec()+30000
	game=load("res://Main.tscn").instantiate()
	game.path=folder.path_join("saves/peers-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()])
	root.add_child(game)
	game.set_process_input(false)
	game.set_process(false)
	game.ui.effects=false
	game.ui.title(game)
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=KEY_P
	game._input(event)
	arena=game.league
	if game.mode!="league" or arena.book.path!=game.path+".league":
		finish("Wrong mode or save path")
		return
	arena.rules.seed_rng.seed=4721 if host else 2931
	arena.dispatch(game,args[1] if host else "join")
	if host:
		arena.rules.cfg.port=0
		arena.rules.size=3 if selection else 6
		arena.rules.preview=selection
		arena.rules.series=3
		arena.rules.weather=4
		arena.rules.seed_pool=1
		arena.dispatch(game,"start")
		if not arena.link.server or not save("peer-port.txt",str(arena.link.server.get_local_port())):
			finish("No loopback listener")
			return
	else:
		var port_path=folder.path_join("peer-port.txt")
		var port=0
		while port<1 and Time.get_ticks_msec()<stop_at:
			if FileAccess.file_exists(port_path):port=int(FileAccess.get_file_as_string(port_path))
			if not port:OS.delay_msec(8)
		if port<1:
			finish("No host")
			return
		arena.rules.cfg.port=port
		arena.write_text("127.0.0.1")
		arena.dispatch(game,"connect")
	var step=0
	var completed=false
	var inspected=-1
	var hold=0
	while Time.get_ticks_msec()<stop_at:
		OS.delay_msec(1)
		step+=1
		arena.network(0.001)
		match arena.page:
			"room","waiting","sync":pass
			"build":
				if arena.rules.pool.size()!=18 or arena.rules.preview!=selection or arena.rules.registered()!=6 or arena.rules.series!=3 or arena.rules.weather!=4:
					finish("Different match settings")
					return
				if not host or step%7==0:arena.dispatch(game,"ready")
			"select":
				if not selection:
					finish("Unexpected selection")
					return
				if (host and step%3==0) or (not host and step%5==0):continue
				for i in arena.rules.size:
					arena.dispatch(game,"pick"+str((arena.seq+i+arena.side)%arena.rules.registered()))
				arena.dispatch(game,"deploy")
			"act","switch":
				if (host and step%3==0) or (not host and step%4==0):continue
				var pick=arena.fight.computer(arena.side,2)
				if arena.Match.signal_id(pick):
					arena.dispatch(game,"ring")
					arena.dispatch(game,"signal"+str(arena.Match.signal_id(pick)))
					pick=arena.Match.base(pick)
				if pick>=4 and arena.page=="act":arena.dispatch(game,"switch")
				arena.dispatch(game,("cell"+str(pick-4)) if pick>=4 else ("move"+str(pick)))
				if arena.modal!="order":
					finish("No order confirmation")
					return
				arena.dispatch(game,"yes")
			"captain":
				arena.dispatch(game,"cell"+str((arena.seq+arena.me())%arena.rules.size))
			"replay":
				if (step%2==0 and host) or (not host and step%5==0):continue
				trace.append(arena.ticket)
				turns+=1
				arena.dispatch(game,"skip")
			"history":
				hold-=1
				if hold<=0:arena.back(game)
			"break","end":
				if arena.locked:continue
				if inspected!=arena.seq:
					inspected=arena.seq
					rounds_seen.append([arena.fight.turn,arena.fight.winner,arena.score.duplicate(),arena.fight.history.duplicate(true)])
					hold=8 if (host==(arena.rounds%2==0)) else 1
					arena.dispatch(game,"log")
					continue
				if arena.book.recent.size()<2:
					arena.dispatch(game,"again")
					continue
				if not completed:
					if arena.page!="end" or not FileAccess.file_exists(game.path+".league") or FileAccess.file_exists(game.path):
						finish("Incorrect session records")
						return
					for i in 2:
						var film=load("res://systems/league_replay.gd").new(game.db)
						if not film.decode(arena.book,arena.book.tapes[i],arena.book.recent[i]) or film.rules.preview!=selection:
							finish("Cannot replay saved game")
							return
					completed=save("peer-"+args[1]+".json",JSON.stringify([trace,rounds_seen]))
					if not completed:
						finish("Cannot write trace")
						return
				if FileAccess.file_exists(folder.path_join("peer-"+("guest" if host else "host")+".json")):
					finish()
					return
			_:
				finish(arena.page+" / "+arena.note)
				return
	finish("Timeout in "+arena.page+" step "+str(arena.seq))
