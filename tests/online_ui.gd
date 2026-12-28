extends "res://tests/harness.gd"
# A real host with two independently controlled game windows, all on loopback.
const Host=preload("res://systems/online/server.gd")
const Wire=preload("res://systems/online/wire.gd")
var games=[]
var host
var driver=preload("res://tests/league_live.gd").new()
var faces=[]
var got={}
var recent=[]
var transitions=0

func tap(i,key_id):
	var s=games[i].league
	var buttons=s.Menu.list(s)
	var index=buttons.find_custom(func(b):return b[1]==key_id)
	assert(index>=0,"missing "+key_id+" on "+s.page+" "+s.note)
	assert(s.Menu.hit(buttons,buttons[index][0].get_center())==key_id)
	driver.tap(games[i],key_id)

func press(i,k):
	driver.press(games[i],k)

func wheel(i,up):
	var event=InputEventMouseButton.new()
	event.button_index=MOUSE_BUTTON_WHEEL_UP if up else MOUSE_BUTTON_WHEEL_DOWN
	event.pressed=true
	faces[i].input(games[i],event)

func update():
	host.poll()
	for game in games:
		game.league.tick(game,0.04)
		assert(not game.league.net.problem,game.league.net.problem)
	OS.delay_msec(2)

func wait_for(i,page):
	for step in 350:
		update()
		var s=games[i].league
		if s.page==page and not s.net.sent:return
	var s=games[i].league
	assert(false,"waiting "+page+" at "+s.page+" "+s.note+" net "+s.net.problem)

func picture(i,label):
	if label in got:return
	got[label]=true
	var game=games[i]
	var s=game.league
	var list=s.Menu.list(s)
	assert(list.size() and s.Menu.has(list,s.focus),"no focus on "+s.page+" "+s.focus)
	for btn in list:
		assert(s.Menu.hit(list,btn[0].get_center())==btn[1])
		assert(Rect2(0,0,480,270).encloses(btn[0]))
	if DisplayServer.get_name()=="headless":return
	g=game
	for obj in games:obj.canvas.visible=obj==game
	game.canvas.queue_redraw()
	var args=OS.get_cmdline_user_args()
	if args and (args.size()==1 or label in args[1].split(",")):await shot(label)
	else:
		await process_frame
		await RenderingServer.frame_post_draw

# In-memory accounts only. A populated season checks dense ranks, the
# position of the current player, missing replays, and both pagers.
func stage_season(key):
	var ladder=host.hub.ladder
	var users=[key]
	for i in 9:users.append(("standings"+str(i)).sha256_text())
	for i in users.size():
		for j in range(i+1,users.size()):
			var portraits=[4 if not i else i*83,j*83]
			var winner=(i*3+j)%2
			var result=2 if (i+j)%8==0 else winner
			var note=0 if result==2 or j%3 else j%4
			assert(ladder.settle(Wire.token(12),[users[i],users[j]],portraits,result,1070000000+i*12+j,note,4+j))
	assert(ladder.board().size()==users.size())

func go():
	seed(7100)
	for i in 2:
		var game=load("res://Main.tscn").instantiate()
		game.path=file if not i else file.get_base_dir().path_join("online_ui-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()])
		root.add_child(game)
		game.set_process_input(false)
		game.set_process(false)
		game.ui.effects=false
		game.ui.title(game)
		games.append(game)
		press(i,KEY_P)
		faces.append(game.league)
	host=Host.new()
	assert(host.start(games[0].db,0))
	# This automated player can click faster than a human.
	host.net=host.net.duplicate()
	host.net.rate=500
	var address="ws://127.0.0.1:%d/arena"%host.port
	var h=faces[0]
	var j=faces[1]
	await picture(0,"lobby20")
	tap(0,"practice")
	assert(h.drill and not h.web() and h.rules.preview)
	await picture(0,"practice")
	assert(h.can_lessons() and h.lessons.size()==3)
	tap(0,"spar")
	tap(0,"lessons")
	press(0,KEY_2)
	await picture(0,"lesson_rival")
	tap(0,"apply_lesson")
	assert(h.page=="config" and h.spar_team==h.lessons[1].team)
	assert(not is_same(h.spar_team[0].moves,h.lessons[1].team[0].moves))
	tap(0,"start")
	var old_team=h.rosters[0].duplicate(true)
	tap(0,"presets")
	await picture(0,"lesson_entry")
	press(0,KEY_PAGEDOWN)
	tap(0,"lessons")
	await picture(0,"lessons")
	tap(0,"lesson2")
	assert(h.lesson_index==2)
	tap(0,"inspect2")
	await picture(0,"lesson_member")
	assert(h.lesson_member==2)
	tap(0,"tips")
	assert(h.lesson_member==-1 and h.focus=="lesson2")
	press(0,KEY_ESCAPE)
	assert(h.page=="presets" and h.tab==1 and h.focus=="lessons" and h.rosters[0]==old_team)
	tap(0,"lessons")
	press(0,KEY_3)
	press(0,KEY_1)
	press(0,KEY_R)
	assert(h.page=="build" and h.rosters[0]==h.lessons[0].team and not h.book.rows[0])
	assert(not is_same(h.entry().moves,h.lessons[0].team[0].moves))
	tap(0,"ready")
	assert(h.selection.teams[1]==h.lessons[1].team and h.selection.teams[0]==h.lessons[0].team)
	tap(0,"ban3")
	await picture(0,"drillban")
	press(0,KEY_R)
	assert(h.page=="select" and h.selection.blocked[1]==3)
	tap(0,"pick"+str(h.selection.blocked[0]))
	assert(not h.selection.picks[0] and h.note)
	tap(0,"back")
	tap(0,"yes")
	assert(h.page=="home" and not h.drill)
	tap(0,"lab")
	tap(0,"spar")
	tap(0,"cell0")
	assert(h.page=="spar" and h.note)
	tap(0,"mirror")
	await picture(0,"mirror")
	tap(0,"start")
	tap(0,"styles")
	tap(0,"cell3")
	assert(h.entry().style==3)
	tap(0,"styles")
	await picture(0,"training")
	tap(0,"back")
	# Preview, cancel and apply using real mouse/keyboard input. Leave
	# the fixture's intended starter intact for the later mirror match.
	var before_preview=h.rosters[0].duplicate(true)
	var saved=h.entry()
	var family=-1
	for species in h.db.d.spirits:
		var sample=h.rules.recommend(h.rules.form_for(species.id))
		sample.style=saved.style
		var choices=h.Advice.plans(h.rules,sample)
		if choices[1].moves and choices[1].moves!=sample.moves and choices[3].moves and choices[3].moves!=sample.moves:
			family=species.id
			h.rosters[0][0]=sample
			break
	assert(family>=0)
	var original_set=h.entry().duplicate(true)
	tap(0,"suggest")
	assert(h.page=="advice" and h.proposal==1)
	press(0,KEY_1)
	assert(not h.Menu.has(h.Menu.list(h),"apply_plan"))
	press(0,KEY_2)
	await picture(0,"advice")
	tap(0,"plan2")
	tap(0,"detail2")
	assert(h.proposal==2 and h.focus=="detail2")
	press(0,KEY_ESCAPE)
	assert(h.page=="build" and h.entry()==original_set and h.focus=="suggest")
	tap(0,"suggest")
	press(0,KEY_4)
	var picked=h.proposals[3].moves.duplicate()
	await picture(0,"combo")
	press(0,KEY_R)
	assert(h.page=="build" and h.entry().moves==picked and h.entry().style==original_set.style)
	assert(h.entry().form==original_set.form and h.entry().gear==original_set.gear)
	tap(0,"suggest")
	tap(0,"plan0")
	tap(0,"apply_plan")
	assert(h.entry()==original_set and h.page=="build")
	# A family without a turn-one priority attack keeps its four
	# moves even if the player presses the keyboard shortcut.
	var tried_missing=false
	for species in h.db.d.spirits:
		var candidate=h.rules.recommend(h.rules.form_for(species.id))
		if h.Advice.plans(h.rules,candidate)[1].moves:continue
		h.rosters[0][0]=candidate
		var held=candidate.moves.duplicate()
		tap(0,"suggest")
		press(0,KEY_2)
		assert(not h.Menu.has(h.Menu.list(h),"apply_plan"))
		press(0,KEY_R)
		assert(h.page=="advice" and h.entry().moves==held)
		await picture(0,"no_priority")
		tap(0,"back")
		tried_missing=true
		break
	assert(tried_missing)
	h.rosters[0][0]=saved
	assert(h.rosters[0]==before_preview)
	tap(0,"move1")
	tap(0,"sort")
	assert(h.move_sort==1)
	tap(0,"back")
	tap(0,"save")
	tap(0,"cell0")
	h.note=""
	await picture(0,"lineup20")
	tap(0,"ready")
	assert(h.page=="act" and h.fight.front(0).style==3)
	assert(h.fight.front(1).style==3 and h.rosters[1]==h.rosters[0])
	assert(not is_same(h.rosters[0][0].moves,h.rosters[1][0].moves))
	tap(0,"leave")
	tap(0,"yes")
	assert(h.page=="build" and h.entry().style==3)
	tap(0,"leave")
	tap(0,"yes")
	tap(0,"practice")
	tap(0,"spar")
	await picture(0,"spar")
	press(0,KEY_PAGEDOWN)
	assert(h.tab==1 and not h.Menu.has(h.Menu.list(h),"delete"))
	press(0,KEY_PAGEUP)
	tap(0,"cell0")
	assert(h.spar_team==h.book.rows[0] and not is_same(h.book.rows[0][0],h.spar_team[0]))
	await picture(0,"sparready")
	tap(0,"rival")
	assert(not h.spar_label)
	tap(0,"spar")
	assert(not h.spar_with(h.rules.from_code("SL20:8,1"),"试验"))
	var share=h.rules.team_code(h.book.rows[0])
	assert(h.spar_with(h.rules.from_code(share),"队码陪练"))
	tap(0,"start")
	tap(0,"ready")
	assert(h.page=="web_ban" and h.rosters[1]==h.book.rows[0])
	tap(0,"leave")
	tap(0,"yes")
	assert(h.page=="home" and not h.spar_team)
	tap(0,"solo")
	tap(0,"spar")
	tap(0,"cell0")
	tap(0,"size")
	assert(not h.spar_label and not h.spar_team)
	tap(0,"draft")
	assert(not h.Menu.has(h.Menu.list(h),"spar"))
	tap(0,"back")
	press(0,KEY_N)
	tap(0,"saved")
	await picture(0,"sitesempty")
	press(0,KEY_ESCAPE)
	assert(h.page=="web_gate" and h.focus=="saved")
	# Reserved examples populate the address book locally. Only the final
	# loopback address is confirmed. No probe or login runs while browsing.
	for name in ["boreal.example","harbor.example:8443","mist.example","summer.example","wave.example","winter.example","a-very-long-domain-for-testing-the-display.circuit.example"]:
		assert(h.net.identity.for_server(Wire.endpoint(name)))
	assert(h.net.identity.for_server(address))
	h.net.paste(h,Wire.invite(Wire.endpoint("mist.example"),"ABCD23"))
	tap(0,"saved")
	await picture(0,"hosts20")
	assert(h.net.sites.size()==8 and h.net.sites[0]==address)
	press(0,KEY_PAGEDOWN)
	assert(h.tab==1 and h.focus=="address5")
	wheel(0,true)
	assert(h.tab==0 and h.focus=="address0")
	tap(0,"sites_prev")
	tap(0,"sites_next")
	tap(0,"address1")
	assert(not h.net.invited and not h.net.code and h.net.address.begins_with("wss://a-very-long"))
	assert(not h.net.client.enabled and not host.clients)
	tap(0,"saved")
	press(0,KEY_1)
	assert(h.net.address==address and not h.net.client.enabled and h.focus=="signin")
	tap(0,"avatar")
	await picture(0,"avatar")
	tap(0,"cell3")
	assert(h.net.identity.avatar==4)
	tap(0,"local_test")
	h.net.address=address
	await picture(0,"gate20")
	tap(0,"signin")
	wait_for(0,"web_hall")
	await picture(0,"online")
	tap(0,"web_help")
	await picture(0,"netrules")
	tap(0,"back")
	tap(0,"board")
	await picture(0,"board")
	stage_season(host.hub.online.keys()[0])
	tap(0,"refresh")
	for t in 90:
		update()
		if h.net.board:break
	assert(h.net.board.size()==10 and h.net.standing[0]>0)
	await picture(0,"boardfull")
	tap(0,"board_next")
	assert(h.tab==1)
	tap(0,"board_prev")
	wheel(0,true)
	assert(h.tab==1)
	press(0,KEY_PAGEDOWN)
	assert(h.tab==0)
	tap(0,"career")
	press(0,KEY_PAGEDOWN)
	assert(h.tab==1)
	wheel(0,true)
	assert(h.tab==0)
	tap(0,"recent_next")
	assert(h.tab==1 and h.net.tape_for(h,5)==-1)
	tap(0,"season5")
	assert(h.note and h.page=="web_history")
	tap(0,"back")
	tap(0,"back")
	tap(0,"friend")
	tap(0,"series")
	await picture(0,"roomsetup")
	tap(0,"start")
	wait_for(0,"web_code")
	await picture(0,"invite")
	var code=h.net.model.code
	tap(1,"web")
	var original=j.book
	var owner=j.net.identity
	tap(1,"local_guest")
	var other=j.book
	assert(j.net.secondary and j.net.identity!=owner and j.book!=original)
	tap(1,"saved")
	assert(not j.net.sites)
	tap(1,"back")
	j.net.paste(j,"wss://server.example/arena")
	assert(not j.net.secondary and j.book==original and j.net.identity==owner)
	tap(1,"local_guest")
	assert(j.book==other and j.net.secondary)
	j.net.paste(j,Wire.invite(address,code))
	assert(j.net.invited and j.net.code==code)
	tap(1,"signin")
	wait_for(0,"build")
	wait_for(1,"build")
	tap(0,"load")
	tap(0,"cell0")
	assert(h.entry().style==3 and h.net.model.cfg==j.net.model.cfg)
	tap(1,"presets")
	tap(1,"lessons")
	tap(1,"lesson2")
	tap(1,"inspect5")
	await picture(1,"lesson_online")
	tap(1,"apply_lesson")
	assert(j.page=="build" and j.rosters[1]==j.lessons[2].team)
	tap(0,"suggest")
	press(0,KEY_3)
	tap(1,"ready")
	wait_for(1,"web_wait")
	await picture(1,"pending")
	assert(h.page=="advice" and h.proposal==2)
	await picture(0,"advice_online")
	press(0,KEY_ESCAPE)
	assert(h.page=="build" and h.entry().style==3)
	tap(0,"ready")
	assert(h.net.sent)
	assert(h.net.receive(h,h.net.model.duplicate(true)))
	assert(h.net.sent and h.page=="build")
	press(0,KEY_ESCAPE)
	assert(not h.modal)
	wait_for(0,"web_ban")
	tap(0,"ban1")
	await picture(0,"ban")
	press(0,KEY_R)
	wait_for(0,"web_wait")
	wait_for(1,"web_ban")
	assert(j.net.model.blocked==[-1,-1])
	tap(1,"ban0")
	tap(1,"voted")
	wait_for(0,"select")
	wait_for(1,"select")
	tap(0,"pick0")
	assert(h.selection.picks[0].is_empty())
	press(0,KEY_2)
	h.note=""
	await picture(0,"selection20")
	# Drop an active client midway through an uncommitted selection.
	j.net.client.drop()
	j.net.client.next_retry=Time.get_ticks_msec()+3000
	for t in 80:
		update()
		if h.net.model.away[1]:break
	assert(h.net.model.away[1])
	await picture(1,"reconnect")
	j.net.client.next_retry=0
	for t in 100:
		update()
		if j.net.client.online and not h.net.model.away[1]:break
	assert(j.net.client.online and h.selection.picks[0]==[1])
	await play_to_end()
	assert(h.rounds>=2 and h.net.model.score==j.net.model.score and not h.net.model.rated)
	await picture(0,"webresult")
	tap(0,"rematch")
	var early=h.net.model.duplicate(true)
	early.ready[1]=true
	assert(h.net.receive(h,early))
	assert(h.net.sent and h.remote_ready and not h.locked)
	tap(1,"rematch")
	wait_for(0,"build")
	wait_for(1,"build")
	tap(1,"leave")
	tap(1,"yes")
	wait_for(0,"web_end")
	tap(0,"back")
	wait_for(0,"web_hall")
	wait_for(1,"web_hall")
	for i in 2:
		tap(i,"ranked")
		tap(i,"ready")
		if i==0:
			wait_for(0,"web_queue")
			await picture(0,"queue")
	wait_for(0,"web_ban")
	await play_to_end()
	assert(h.net.model.rated and h.net.model.delta+j.net.model.delta==0)
	await picture(0,"ranked")
	for i in 2:
		tap(i,"back")
		var before=faces[i].net
		assert(before.sent and before.receive(faces[i],before.model.duplicate(true)))
		assert(before.sent and faces[i].page=="web_end")
		wait_for(i,"web_hall")
		assert(faces[i].net.recent.size()==(1 if i else 10) and faces[i].net.tape_for(faces[i],0)==0)
	# Same pair queues again. Only the rematch is delayed. Losing a socket
	# cancels its ticket without losing the previously selected six.
	for i in 2:
		tap(i,"ranked")
		tap(i,"ready")
		wait_for(i,"web_queue")
	assert(j.net.cooldown>0)
	await picture(1,"cooldown")
	j.net.client.drop()
	j.net.client.next_retry=Time.get_ticks_msec()+3000
	for tick in 20:update()
	assert(j.net.reconnecting)
	j.net.client.next_retry=0
	wait_for(1,"web_hall")
	assert("重新匹配" in j.note)
	tap(1,"ranked")
	assert(j.rosters[0]==j.net.favorites[j.rules.registered()])
	tap(1,"leave")
	tap(1,"yes")
	wait_for(1,"web_hall")
	tap(0,"back")
	wait_for(0,"web_hall")
	for i in 2:
		tap(i,"career")
		assert(faces[i].page=="web_history")
		await picture(i,"career" if not i else "careerStart")
		tap(i,"season0")
		assert(faces[i].page=="film")
		tap(i,"back")
		assert(faces[i].page=="web_history" and faces[i].focus=="season0")
		tap(i,"back")
		assert(faces[i].page=="web_board")
		tap(i,"back")
		tap(i,"back")
		tap(i,"back")
		tap(i,"records")
		assert(faces[i].book.recent.size()==2 and faces[i].book.tapes[0])
		if not i:await picture(i,"records20")
		tap(i,"cell0")
		assert(faces[i].page=="film")
		tap(i,"back")
		tap(i,"back")
		tap(i,"back")
		assert(games[i].mode=="title" and not FileAccess.file_exists(games[i].path))
	host.stop()
	for game in games:
		game.audio.shutdown()
		game.free()
	faces.clear()
	games.clear()
	await drain_audio()
	print("PASS ONLINE UI ",driver.clicks," clicks / ",driver.keys," keys / ",got.size()," scenes / ",transitions," locks / friend, rematch, ranked, disconnect, replays")
	quit()

func play_to_end():
	for k in 4800:
		update()
		if faces[0].page=="web_end" and faces[1].page=="web_end":return
		for i in 2:
			var s=faces[i]
			if s.net.sent:continue
			match s.page:
				"web_wait","web_end":pass
				"web_ban":
					tap(i,"ban"+str(i))
					tap(i,"voted")
				"select":
					tap(i,"clear_party")
					for pos in 6:
						if s.net.model.blocked[s.side]==pos:continue
						tap(i,"pick"+str(pos))
						if s.selection.picks[s.side].size()==3:break
					tap(i,"deploy")
				"act","switch":
					if s.page=="act" and "onlinebattle" not in got:
						await picture(i,"onlinebattle")
						press(i,KEY_K)
						await picture(i,"ring")
						press(i,KEY_ESCAPE)
					var pick=s.fight.computer(s.side,2)
					if s.Match.signal_id(pick):
						tap(i,"ring")
						tap(i,"signal"+str(s.Match.signal_id(pick)))
						pick=s.Match.base(pick)
					if pick>=4:
						if s.page=="act":press(i,KEY_Q)
						tap(i,"cell"+str(pick-4))
					else:press(i,KEY_1+pick)
					assert(s.modal=="order",str(pick)+" "+s.page+" "+s.note)
					press(i,KEY_ENTER)
					transitions+=1
				"replay":tap(i,"skip")
				_:assert(false,"unexpected "+s.page)
		if not k%5:OS.delay_msec(12)
	assert(false,"timed out in online match")
