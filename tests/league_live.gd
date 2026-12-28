extends RefCounted
# Drive both local TCP endpoints through real keyboard and mouse events. The
# host watches effects, while the guest skips them and can pick again early.
var scene
var players=[]
var clicks=0
var keys=0
var drew={}
var changes=0

func press(g,k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._input(e)
	keys+=1

func tap(g,id):
	var s=g.league
	var rows=s.Menu.list(s)
	for b in rows:
		if b[1]==id:
			var pos=b[0].get_center()
			var motion=InputEventMouseMotion.new()
			motion.position=pos
			g._input(motion)
			var event=InputEventMouseButton.new()
			event.button_index=MOUSE_BUTTON_LEFT
			event.pressed=true
			event.position=pos
			g._input(event)
			clicks+=1
			return
	assert(false,id+" missing on "+s.page)

func render(g):
	drew[g.league.page]=true
	for obj in players:obj.canvas.visible=g==obj
	g.canvas.queue_redraw()
	await scene.process_frame
	await RenderingServer.frame_post_draw

func exercise(tree):
	scene=tree
	var folder=tree.file.get_base_dir()
	assert(folder.begins_with("res://tests/.runs"))
	var paths=[]
	for i in 2:
		var g=load("res://Main.tscn").instantiate()
		g.path=folder.path_join("peers-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()])
		paths.append(g.path)
		scene.root.add_child(g)
		players.append(g)
		g.set_process(false)
		g.set_process_input(false)
		g.ui.title(g)
		press(g,KEY_P)
		assert(g.league.page=="home")
		g.league.rules.seed_rng.seed=225+i
	var h=players[0]
	var j=players[1]
	h.league.rules.cfg.port=0
	tap(h,"host")
	tap(h,"size")
	tap(h,"size")
	tap(h,"sky")
	tap(h,"stadium")
	tap(h,"series")
	assert(h.league.rules.preview and h.league.rules.series==3)
	tap(h,"start")
	assert(h.league.page=="room")
	await render(h)
	j.league.rules.cfg.port=h.league.link.server.get_local_port()
	tap(j,"join")
	tap(j,"ip")
	for c in "127.0.0.1":press(j,KEY_KP_PERIOD if c=="." else KEY_KP_0+int(c))
	assert(j.league.address=="127.0.0.1")
	await render(j)
	press(j,KEY_ENTER)
	assert(j.league.page=="room")
	var held={}
	var tickets=[[],[]]
	var finished=false
	for idx in 3000:
		for id in 2:
			var g=players[id]
			var s=g.league
			s.tick(g,0.12)
			if s.page not in drew:await render(g)
			match s.page:
				"build":
					assert(s.rules.preview)
					tap(g,"species")
					press(g,KEY_F)
					for n in ("786" if not id else "774"):press(g,KEY_0+int(n))
					press(g,KEY_ENTER)
					press(g,KEY_ENTER)
					assert(s.page=="build")
					tap(g,"gear")
					press(g,KEY_PAGEDOWN)
					tap(g,"cell2")
					press(g,KEY_T)
					tap(g,"element8")
					tap(g,"squad3")
					assert(s.edit_id==3)
					tap(g,"save")
					tap(g,"cell0")
					assert(s.page=="build" and s.book.rows[0]==s.rosters[id])
					tap(g,"ready")
				"select":
					if not id and idx%4:continue
					tap(g,"pick0")
					tap(g,"pick5")
					tap(g,"pick2")
					if s.rounds:
						tap(g,"pick0")
						tap(g,"pick1")
					tap(g,"deploy")
				"act","switch":
					if s.page=="act":
						tap(g,"team")
						if "team" not in drew:await render(g)
						press(g,KEY_ESCAPE)
						press(g,KEY_L)
						if "history" not in drew:await render(g)
						tap(g,"back")
					var pick=s.fight.computer(s.side,2)
					if s.Match.signal_id(pick):
						tap(g,"ring")
						tap(g,"signal"+str(s.Match.signal_id(pick)))
						pick=s.Match.base(pick)
					if pick>=4:
						changes+=1
						if s.page=="act":press(g,KEY_Q)
						tap(g,"cell"+str(pick-4))
					else:press(g,KEY_1+pick)
					assert(s.modal=="order")
					if id:tap(g,"yes")
					else:press(g,KEY_ENTER)
				"replay":
					if id or idx%12==0:tap(g,"skip")
				"break":
					if not id and s.seq not in held:
						held[s.seq]=idx+10
						tap(g,"log")
						continue
					tap(g,"again")
				"history":
					if idx>=held[s.seq]:tap(g,"back")
				"end","room","waiting","sync":pass
				_:assert(false,s.page+" "+s.note)
			if s.seq>tickets[id].size():tickets[id].append(s.ticket)
		if h.league.page=="end" and j.league.page=="end":
			finished=true
			break
		if idx%5==0:await scene.process_frame
		else:OS.delay_usec(350)
	assert(finished and changes>0)
	assert(tickets[0]==tickets[1] and h.league.fight.history==j.league.fight.history)
	var total=h.league.rounds
	for g in players:
		tap(g,"back")
		tap(g,"records")
		assert(g.league.book.recent[0][6]==1)
		tap(g,"cell0")
		press(g,KEY_PAGEDOWN)
		assert(g.league.review.now.round_id==2)
		await render(g)
		for i in 3:press(g,KEY_ESCAPE)
		assert(g.mode=="title" and not FileAccess.file_exists(g.path))
		press(g,KEY_P)
		assert(g.league.book.recent.size()==1 and g.league.book.rows[0].size()==6)
	for g in players:
		g.audio.shutdown()
		g.free()
	# The harness can also be run directly without the Python wrapper.
	for path in paths:
		for ext in [".league",".league.bak",".league.tmp"]:
			if FileAccess.file_exists(path+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+ext))
	print("PASS PLAYER INPUT ",clicks," clicks ",keys," key presses ",tickets[0].size()," matching states ",total," rounds ",changes," switches ",drew.size()," UI screens")
