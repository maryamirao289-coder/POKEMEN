extends SceneTree
# Independent server + two game processes, optionally using a TLS proxy.
# Replaces the entire client mid-duel to exercise on-disk identity recovery.
var folder=""
var role=""
var service
var game
var s
var url=""
var trust
var deadline=0
var recovered=false
var exit_for_restart=false
var trace=[]
var actions=0
var match_no=0
var joined=false
var request_at=0
var done=false
var fixture=""

func _initialize():
	run.call_deferred()

func put(name,text):
	var f=FileAccess.open(folder.path_join("network-"+name),FileAccess.WRITE)
	if not f:return false
	f.store_string(text)
	f.close()
	return true

func read(name):
	var path=folder.path_join("network-"+name)
	if FileAccess.file_exists(path):return FileAccess.get_file_as_string(path)
	return ""

func finish(reason=""):
	if done:return
	done=true
	if game:
		game.league.net.close()
		game.free()
	if service:service.stop()
	if reason:printerr("FAIL NETWORK ",role," ",reason)
	elif service:print("PASS NETWORK server, simultaneous connection loss, two restored seats and one rated result")
	elif exit_for_restart:print("PASS NETWORK guest exiting mid-duel for process restart")
	else:print("PASS NETWORK ",role," games=",trace.size()," orders=",actions," reconnect=",recovered," tls=",url.begins_with("wss:"))
	quit(1 if reason else 0)

func boot():
	if game:
		game.league.net.close()
		game.free()
	game=load("res://Main.tscn").instantiate()
	game.path=fixture
	root.add_child(game)
	game.set_process_input(false)
	game.set_process(false)
	game.ui.effects=false
	game.ui.title(game)
	game.league.open(game)
	s=game.league
	s.setup(s.MODE_WEB)
	if s.book.path!=fixture+".league" or s.net.identity.path!=fixture+".online":return false
	s.net.address=url
	s.net.identity.avatar=1 if role=="host" else 3
	var key=s.net.identity.for_server(url)
	if not key:return false
	s.change("web_sign","back")
	return s.net.client.begin(url,key,s.rules.config_id,s.net.identity.avatar,trust)

func reclaim_seat(mid,rev,mine):
	var cutoff=Time.get_ticks_msec()+15000
	while not s.net.snapshot and not s.net.problem and Time.get_ticks_msec()<cutoff:
		s.tick(game,0.01)
		OS.delay_msec(6)
	if not s.net.snapshot or s.net.model.id!=mid or s.net.model.rev<rev or s.net.player[0]!=mine:
		finish("lost seat on restart")
		return false
	recovered=true
	return true

func run():
	var args=OS.get_cmdline_user_args()
	var run_id=OS.get_environment("WINDBELL_RUN_ID")
	if args.size() not in [2,4] or args[1] not in ["server","host","guest","restart","resume"]:
		finish("invalid runner arguments")
		return
	folder=args[0]
	exit_for_restart=args[1]=="restart"
	var restoring=args[1]=="resume"
	role="guest" if exit_for_restart or restoring else args[1]
	if not folder.is_absolute_path() or run_id.length()!=32 or folder.get_file()!="wb-"+run_id or not FileAccess.file_exists(folder.path_join(".windbell-run")):
		finish("no owned workspace")
		return
	deadline=Time.get_ticks_msec()+120000
	if role=="server":
		var db=load("res://systems/catalog.gd").new()
		service=load("res://systems/online/server.gd").new()
		if not service.start(db,0,folder.path_join("network-results.jsonl")) or not put("port.txt",str(service.port)):
			finish("no loopback listener")
			return
		var dropped=""
		while Time.get_ticks_msec()<deadline:
			service.poll()
			# During the quick game, take both connections down at once.
			# Leave both processes running and require automatic recovery.
			for session in service.hub.games.values():
				if session.kind!=1 or session.phase!="turn":continue
				if dropped:
					if session.id==dropped and not session.away.has(true):recovered=true
				elif session.turns>=1 and service.owners.size()==2:
					dropped=session.id
					for seat in service.owners.values():service.remove(seat,Time.get_ticks_msec())
			if read("stop.txt"):
				if not recovered:finish("both seats must come back to the quick match")
				elif service.hub.ladder.results.size()!=1 or service.hub.ladder.players.size()!=2:finish("expected only the ranked game to award points")
				else:finish()
				return
			OS.delay_msec(4)
		finish("server timed out")
		return
	var port=int(read("port.txt"))
	while not port and Time.get_ticks_msec()<deadline:
		OS.delay_msec(20)
		port=int(read("port.txt"))
	if not port:finish("missing test port");return
	url="ws://127.0.0.1:%d/arena"%port
	if args.size()==4:
		url=args[2]
		var cert=X509Certificate.new()
		if cert.load(args[3])!=OK:finish("test CA");return
		trust=TLSOptions.client(cert)
	var suffix=[OS.get_process_id(),Time.get_ticks_usec()]
	var state
	if restoring:
		state=JSON.parse_string(read("resume.json"))
		if not state is Array or state.size()!=6 or not state[0] is float or not state[1] is float:
			finish("no guest checkpoint")
			return
		suffix=[int(state[0]),int(state[1])]
		actions=int(state[5])
		joined=true
	fixture=folder.path_join("saves/network-%d-%d.json"%suffix)
	if restoring and not FileAccess.file_exists(fixture+".online"):finish("guest identity missing");return
	if not boot():finish("could not load isolated PvP client");return
	if restoring and not reclaim_seat(state[2],int(state[3]),state[4]):return
	while Time.get_ticks_msec()<deadline:
		s.tick(game,0.01)
		if s.net.problem:finish(s.net.problem);return
		if s.net.reconnecting or s.net.sent or Time.get_ticks_msec()<request_at:OS.delay_msec(7);continue
		match s.page:
			"web_gate":finish("unexpected gate");return
			"web_hall":
				if match_no==3:
					if not recovered or s.book.tapes.size()!=3 or s.book.stats[5].reduce(func(a,b):return a+b)!=1:finish("missing records");return
					if not put(role+".json",JSON.stringify(trace)):finish("trace write");return
					finish()
					return
				if match_no==0:
					if role=="host":
						s.dispatch(game,"friend")
						s.cycle("series",1)
						s.cycle("draft",1)
						s.dispatch(game,"start")
					elif read("code.txt"):
						s.dispatch(game,"join_code")
						s.net.code=read("code.txt")
						s.dispatch(game,"enter_code")
				else:s.dispatch(game,"casual" if match_no==1 else "ranked")
			"web_code":
				if not joined:
					if not put("code.txt",s.net.model.code):finish("code write");return
					joined=true
			"build":
				s.rules.seed_rng.seed=721+match_no*7+int(role=="host")
				s.rosters[s.side]=s.rules.create_team()
				s.rosters[s.side][0].style=3
				# Carry a previewed legal set through matchmaking and replay.
				# The room receives no special flags for recommended moves.
				for slot in s.rules.registered():
					s.edit_id=slot
					s.dispatch(game,"suggest")
					s.dispatch(game,"plan1" if role=="host" else "plan2")
					var plan=s.proposals[s.proposal]
					if not plan.moves or plan.moves==s.entry().moves:
						s.back(game)
						continue
					s.dispatch(game,"apply_plan")
					if s.page!="build" or s.entry().moves!=plan.moves or not s.rules.legal(s.entry()):
						finish("failed to apply roster plan")
						return
				s.edit_id=0
				s.ready()
			"web_ban":
				s.dispatch(game,"ban"+str(s.side))
				s.dispatch(game,"voted")
			"select":
				s.dispatch(game,"clear_party")
				for pos in 6:
					if pos!=s.net.model.blocked[s.side]:s.dispatch(game,"pick"+str(pos))
					if s.selection.picks[s.side].size()==3:break
				s.select_party()
			"act","switch":
				if not recovered and s.fight.turn>=1+int(role=="guest"):
					var mid=s.net.model.id
					var rev=s.net.model.rev
					var mine=s.net.player[0]
					if exit_for_restart:
						# No credentials or teams in the hand-off. The new process must
						# find the identity on disk and recover its state from the server.
						if match_no or not put("resume.json",JSON.stringify(suffix+[mid,rev,mine,actions])):
							finish("guest checkpoint")
							return
						finish()
						return
					if not boot():finish("second boot failed");return
					if not reclaim_seat(mid,rev,mine):return
					continue
				var pick=s.fight.computer(s.side,2)
				s.choose(pick)
				if s.modal!="order":finish("could not choose action");return
				s.confirm_yes(game)
				actions+=1
			"replay":s.dispatch(game,"skip")
			"web_end":
				var m=s.net.model
				if m.reason or m.kind!=match_no or m.rated!=(match_no==2) or not s.book.tapes[0]:
					finish("unexpected result "+str([m.reason,m.kind,m.rated,match_no]))
					return
				trace.append([m.id,m.kind,m.score,m.winner,m.turns,m.tape.slice(1)])
				match_no+=1
				s.back(game)
			"web_sign","web_wait","web_queue":OS.delay_msec(6);continue
			_:finish("unexpected page "+s.page);return
		request_at=Time.get_ticks_msec()+(20 if s.page in ["replay","web_hall"] else 180)
		OS.delay_msec(5)
	finish("peer timed out on "+s.page)
