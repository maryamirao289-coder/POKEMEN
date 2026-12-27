extends RefCounted
const Selection=preload("res://systems/league_selection.gd")
const Rules=preload("res://systems/league_rules.gd")
const Review=preload("res://systems/league_replay.gd")
const Match=preload("res://systems/league_match.gd")
const Link=preload("res://systems/league_link.gd")
const Book=preload("res://systems/league_book.gd")
const Menu=preload("res://systems/league_menu.gd")
const COLORS=["蓝方","红方"]
const MODES=["自由练习","同机双人","局域网建房","局域网加入","巡回杯赛"]
const LEVELS=["入门","标准","战术"]
const TYPES=["全属性","草","火","水","雷","岩","风","冰","毒","钢","光","影","星"]
const ROLES=["全定位","攻","灵","盾","速","控","神兽","珍稀"]
const FORMS=["全形态","初始","进化"]
const MODE_SOLO=0
const MODE_LOCAL=1
const MODE_HOST=2
const MODE_JOIN=3
const MODE_CUP=4
const EMPTY=-2
var db
var rules
var book
var fight
var tape=[]
var review
var before_review
var record_slot=0
var link=Link.new()
var page="home"
var focus=""
var note=""
var note_time=0.0
var kind=0
var ai_level=1
var opponent=1
var cup=0
var stage=0
var side=0
var selection
var rosters=[[],[]]
var edit_id=0
var move_slot=0
var filter_type=0
var filter_role=0
var filter_form=0
var query=""
var options=[]
var tab=0
var address=""
var ips=[]
var hello=false
var remote_ready=false
var locked=false
var seq=0
var ack=0
var orders=[EMPTY,EMPTY]
var leads=[0,0]
var score=[0,0]
var rounds=0
var total_turns=0
var result=-1
var curtain_page=""
var modal=""
var modal_value=-1
var action=0
var frame=0
var elapsed=0.0
var win_cup=false
var first_player=0
var ticket=0
var ticket_slot=0
var last_page=""
var last_focus=""
var saving=false
var typing=false
var scouting=[]
var match_type=0

func open(g):
	db=g.db
	rules=Rules.new(db)
	book=Book.new(rules,"user://windbell_league.json" if g.ui.production else g.path+".league")
	g.mode="league"
	g.ui.confirm=false
	g.ui.cancel()
	g.guide.stop()
	g.moving=false
	g.delay=0
	g.frames=[]
	home()
	if book.notice:status(book.notice)

func status(line):
	note=line
	note_time=3.0

func online():return kind in [MODE_HOST,MODE_JOIN]
func me():return 1 if kind==MODE_JOIN else 0
func rival():return 1-me()
func solo():return kind in [MODE_SOLO,MODE_CUP]
func draft():return rules.seed_pool!=0
func caption():
	if kind==MODE_CUP:return db.d.cups[cup].name+"  "+str(stage+1)+"/"+str(rules.cfg.stages)
	return MODES[kind]
func music():
	if not fight or page in ["home","config","build","records","help","join","room","error","end","break"]:return rules.cfg.menu_track
	return rules.cfg.final_track if rules.stadium==rules.cfg.stages-1 else rules.cfg.duel_track

func change(target,selected=""):
	options=[]
	page=target
	tab=0
	note=""
	note_time=0
	focus=selected
	modal=""
	typing=false

func home():
	link.close()
	tape=[]
	review=null
	selection=null
	before_review=null
	fight=null
	rosters=[[],[]]
	side=0
	locked=false
	remote_ready=false
	hello=false
	kind=MODE_SOLO
	seq=0
	ack=0
	change("home","solo")

func leave(g):
	home()
	g.ui.title(g)
	g.choice=4

func setup(mode):
	kind=mode
	if mode==MODE_JOIN:change("join","connect");return
	if mode==MODE_CUP:
		rules.preview=false
		rules.series=1
		rules.shuffle_pool(0)
		rules.format=0
		if rules.size==1:rules.size=rules.cfg.pick_size
	change("config","start")

func cup_opponent():
	var row=db.d.cups[cup]
	opponent=[row.first,row.second,row.third,row.final][stage]
	rules.stadium=stage
	rules.weather=db.skies[db.d.lineups[opponent].element].id+1
	ai_level=mini(2,cup+int(stage>0))

func cycle(key,step):
	var next=step if step!=0 else 1
	match key:
		"size":
			var modes=rules.sizes.size()
			var current=modes if rules.preview else rules.sizes.find(rules.size)
			var choice=wrapi(current+next,0,modes+int(kind!=MODE_CUP))
			rules.preview=choice==modes
			rules.size=rules.cfg.pick_size if rules.preview else rules.sizes[choice]
		"series":rules.series=rules.cfg.best_of if rules.series==1 else 1
		"format":rules.format=wrapi(rules.format+next,0,Rules.CLASSES.size())
		"stadium":rules.stadium=wrapi(rules.stadium+next,0,db.d.grounds.size())
		"sky":rules.weather=wrapi(rules.weather+next,0,db.d.climates.size()+1)
		"draft":rules.shuffle_pool(0 if draft() else rules.new_seed())
		"level":ai_level=wrapi(ai_level+next,0,LEVELS.size())
		"rival":opponent=wrapi(opponent+next,0,db.d.lineups.size())
		"cup":cup=wrapi(cup+next,0,db.d.cups.size())
		"type","role","form":
			if key=="type":filter_type=wrapi(filter_type+next,0,TYPES.size())
			if key=="role":filter_role=wrapi(filter_role+next,0,ROLES.size())
			if key=="form":filter_form=wrapi(filter_form+next,0,FORMS.size())
			items()
		"prev","next":
			tab=wrapi(tab+(-1 if key=="prev" else 1),0,pages())
			if page=="slots":ticket_slot=tab*page_size()
			if focus.begins_with("cell"):focus="cell0"
		_:return false
	return true

func start_session():
	if kind==MODE_JOIN and not Link.local_address(address):
		status("请填写房主的局域网 IPv4 地址")
		return
	stage=0
	first_player=0
	win_cup=false
	if kind==MODE_CUP:cup_opponent()
	rules.shuffle_pool(rules.new_seed() if draft() else 0)
	if online():
		ips=Link.addresses() if kind==MODE_HOST else []
		hello=false
		remote_ready=false
		seq=0
		ack=0
		if link.start("" if kind==MODE_HOST else address,rules.cfg.port,rules.cfg.timeout):
			change("room","back")
		else:status(link.error)
		return
	open_builder()

func open_builder():
	selection=null
	fight=null
	rosters=[[],[]]
	side=me()
	orders=[EMPTY,EMPTY]
	leads=[0,0]
	locked=false
	remote_ready=false
	rosters[side]=rules.create_team(-1 if draft() else 0)
	result=-1
	begin_build()

func begin_build():
	edit_id=0
	query=""
	filter_form=0
	filter_type=0
	filter_role=0
	change("build","species")

func analyze():
	scouting=rules.scouting(rosters[side],TYPES.slice(1))
	match_type=0
	for i in scouting.size():
		var row=scouting[i]
		var worst=scouting[match_type]
		if row.weak-row.resist>worst.weak-worst.resist:match_type=i
	change("analysis","element"+str(match_type))

func entry():
	return rosters[side][edit_id]

func summary_unit():
	return rules.fighter(entry(),edit_id+1)

func picker(screen):
	ticket_slot=0
	change(screen,"cell0")
	items()
	var list_id=-1
	if screen=="species":list_id=entry().form
	if screen=="gear":list_id=entry().gear
	if screen=="moves":list_id=entry().moves[move_slot]
	var slot=options.find(list_id)
	if slot>=0:
		tab=slot/page_size()
		focus="cell"+str(slot%page_size())

func items():
	tab=0
	options=[]
	match page:
		"species":
			for f in db.dex:
				if not rules.allowed(f.id):continue
				var mon=db.d.spirits[f.family]
				if filter_type and TYPES[filter_type] not in [mon.primary,mon.secondary]:continue
				if filter_role and mon.role!=ROLES[filter_role]:continue
				if filter_form and (filter_form==2)!=f.advanced:continue
				if query and query not in f.name and query not in ("%03d"%f.id):continue
				options.append(f.id)
		"moves":options=rules.moves(db.dex[entry().form-1].family).duplicate()
		"gear":options=[-1]+db.gear.keys()
		"presets":options=rules.enabled().map(func(row):return row.id)
		"slots":options=range(rules.cfg.slots)
		# Switch and lead screens use the same roster order.
		"switch","captain":options=range(rules.size)
		"history":options=fight.history.duplicate();options.reverse()
		"records":options=book.recent
		"team":options=range(2*rules.size)
	if not options:focus="back"

func page_size():
	return {"species":12,"moves":10,"gear":12,"presets":6,"slots":6,"switch":6,"captain":6,"history":8,"records":5,"team":12}.get(page,1)

func pages():
	return maxi(1,ceili(float(options.size())/page_size()))

func item_index(key):
	if not key.begins_with("cell"):return -1
	var pos=tab*page_size()+int(key.substr(4))
	return pos if pos<options.size() else -1

func change_entry(id):
	var team=rosters[side]
	match page:
		"species":
			if entry().form==id:change("build","species");return
			for i in team.size():
				if i!=edit_id and db.dex[team[i].form-1].family==db.dex[id-1].family:
					status("该家族已在队伍的第 %d 位"%(i+1))
					return
			team[edit_id]=rules.recommend(id)
			change("build","species")
		"moves":
			var u=summary_unit()
			u.books=rules.moves(u.id)
			if not db.equip(u,move_slot,id):status("请保留至少一招零能量攻击");return
			entry().moves=u.moves
			change("build","move"+str(move_slot))
		"gear":
			entry().gear=id
			change("build","gear")
		"presets":
			rosters[side]=rules.create_team(id)
			edit_id=0
			change("build","presets")
			status("已套用 · "+db.d.lineups[id].name)
		"slots":
			if saving:
				if book.rows[id]:confirm("overwrite",id)
				else:save_slot(id)
			elif not book.rows[id]:status("这个位置还没有队伍")
			elif not rules.valid_team(book.rows[id]):status("人数、形态或候选池不符合本场规则")
			else:
				rosters[side]=book.rows[id].duplicate(true)
				edit_id=0
				change("build","load")
				status("已载入阵容 %02d"%(id+1))
		"switch":choose(Match.SWITCH+id)
		"captain":select_lead(id)

func save_slot(index):
	if book.edit(index,rosters[side]):
		change("build","save")
		status("阵容 %02d 已保存"%(index+1))
	else:status(book.notice if book.locked and book.notice else "无法保存，已保留原阵容")

func ready():
	if not rules.valid_team(rosters[side]):status("阵容不符合本场赛制");return
	if online():
		locked=true
		link.send([Link.TEAM]+rules.pack_team(rosters[side]))
		if remote_ready:lineups_ready()
		else:change("waiting","leave")
	elif kind==MODE_LOCAL and side==0:
		side=1
		rosters[side]=rules.create_team(-1 if draft() else 1)
		cover("build")
	else:
		if solo():rosters[1]=rules.create_team(-1 if draft() else opponent)
		lineups_ready()

func lineups_ready():
	if not rules.preview:
		begin_series()
		return
	selection=Selection.new(rules,rosters)
	locked=false
	remote_ready=false
	open_selection()

func open_selection():
	side=me()
	if kind==MODE_LOCAL:cover("select")
	else:change("select","pick0")

func select_party():
	if locked or not selection.valid(selection.picks[side]):
		status("请按出场顺序选择 %d 位伙伴"%rules.size)
		return
	if kind==MODE_LOCAL and side==0:
		side=1
		cover("select")
		return
	if solo():selection.picks[1]=selection.plan(1,ai_level)
	if online():
		if not link.send([Link.SELECT,seq]+selection.picks[me()]):return
		locked=true
		if not remote_ready:
			change("waiting","leave")
			return
	start_selected()

func start_selected():
	rosters=selection.lineup()
	if not rosters:fail("选出的阵容不符合规则");return
	leads=[0,0]
	locked=false
	remote_ready=false
	if fight and result<0:next_round()
	else:begin_series()

func begin_series():
	var signed=selection.teams if selection else rosters
	tape=[[rules.config_id,me()],rules.config(),rules.pack_team(signed[0]),rules.pack_team(signed[1]),[]]
	score=[0,0]
	rounds=0
	total_turns=0
	result=-1
	locked=false
	remote_ready=false
	next_round()

func next_round():
	fight=Match.new(rules)
	if not fight.start(rosters,leads):fail("双方阵容与赛制不符");return
	var positions=leads.duplicate()
	if selection:
		positions=selection.picks[0]+selection.picks[1]
		selection.picks=[[],[]]
	tape[4].append([positions,[]])
	next_turn()

func cover(after):
	curtain_page=after
	change("cover","uncover")

func uncover():
	if curtain_page=="build":begin_build()
	elif curtain_page=="captain":show_leads()
	elif curtain_page=="select":change("select","pick0")
	else:show_actions()

func next_turn():
	orders=[EMPTY,EMPTY]
	for i in 2:
		if not fight.required(i):orders[i]=Match.WAIT
	side=me()
	if kind==MODE_LOCAL:
		side=first_player if fight.required(first_player) else 1-first_player
		first_player=1-first_player
		cover("act")
	elif not fight.required(side):
		change("waiting","leave")
		resolve_if_ready()
	else:show_actions()

func show_actions():
	if fight.replace():
		picker("switch")
		for slot in rules.size:
			if fight.legal(side,Match.SWITCH+slot):focus="cell"+str(slot);break
	else:
		change("act","move0")
		for i in 4:
			if fight.legal(side,i):focus="move"+str(i);break

func choose(order):
	if not fight.legal(side,order):
		if order>=Match.SWITCH:status("请选择一位尚有体力的后备伙伴")
		else:status("能量不足，零耗招式可以回能")
		return
	action=order
	confirm("order",order)

func lock_order():
	if orders[side]!=EMPTY or not fight.legal(side,action):return
	orders[side]=action
	if online() and me()==1:link.send([Link.PICK,seq,action])
	if kind==MODE_LOCAL and orders[1-side]==EMPTY:
		side=1-side
		cover("act")
		return
	change("waiting","leave")
	resolve_if_ready()

func resolve_if_ready():
	if solo() and orders[1]==EMPTY:orders[1]=fight.computer(1,ai_level)
	if EMPTY in orders or kind==MODE_JOIN:return
	var roll=rules.new_seed()
	if kind==MODE_HOST:link.send([Link.RESULT,seq,orders[0],orders[1],roll])
	resolve(orders,roll)

func resolve(pair,roll):
	if not fight.resolve(pair,roll):fail("回合指令失效，比赛中止");return
	tape[4].back()[1].append([pair[0],pair[1],roll])
	seq+=1
	total_turns+=int(pair[0]!=Match.WAIT and pair[1]!=Match.WAIT)
	frame=0
	elapsed=0
	side=me()
	change("replay","skip")
	if online():
		var values=[fight.turn,fight.winner]+fight.active
		for team in fight.teams:
			for u in team:
				values.append_array([u.species,u.hp,u.energy,u.state,u.left,u.awake,u.buff,u.duration,u.fresh,u.barrier,u.mark,u.pass_guard])
		ticket=posmod(str(values).hash(),Rules.MAX_SEED)
		link.send([Link.CHECK,seq,ticket])

# Commit the verified result before either player can leave the room.
# Both clients can skip animations at their own pace. Keep the on-screen
# score unchanged until the final attack has finished playing.
func seal_result():
	if result>=0 or fight.winner<0:return
	var final_score=score.duplicate()
	if fight.winner<2:final_score[fight.winner]+=1
	if final_score.max()<=rules.series/2 and rounds+1<rules.series:return
	result=0 if final_score[0]>final_score[1] else 1 if final_score[1]>final_score[0] else 2
	win_cup=kind==MODE_CUP and stage==rules.cfg.stages-1 and result==0
	var relative=result if me()==0 or result==2 else 1-result
	var category=3 if kind==MODE_CUP else 2 if online() else kind
	book.record(category,relative,[final_score[me()],final_score[rival()]],cup if win_cup else -1,tape)

func after_replay():
	if online() and ack!=seq:change("sync","leave");return
	if fight.winner<0:next_turn();return
	seal_result()
	rounds+=1
	if fight.winner<2:score[fight.winner]+=1
	locked=false
	remote_ready=false
	change("break" if result<0 else "end","again")
	if book.notice:status(book.notice)
	elif online() and not link.online:status("对方已离线，本场战绩已记录")

# Between games the full roster stays locked. Only reveal the lead
# when both players have made a choice, including on a shared screen.
func prepare_lead():
	if online() and not link.online:home();return
	if locked:return
	if selection:
		open_selection()
		return
	if rules.size==1 or kind==MODE_CUP and (result!=0 or win_cup):
		again()
		return
	side=me()
	if kind==MODE_LOCAL:cover("captain")
	else:show_leads()

func show_leads():
	change("captain","cell"+str(leads[side]))
	items()

func select_lead(index):
	leads[side]=index
	if kind==MODE_LOCAL and side==0:
		side=1
		cover("captain")
		return
	if kind==MODE_SOLO:leads[1]=rules.seed_rng.randi_range(0,rules.size-1)
	side=me()
	change("break" if result<0 else "end","again")
	again()

func again():
	if online():
		if locked:return
		link.send([Link.AGAIN,seq,leads[me()]])
		locked=true
		if not remote_ready:status("等待对手确认");return
	locked=false
	remote_ready=false
	if page=="break":
		next_round()
		return
	if kind==MODE_CUP:
		if result==0 and stage<rules.cfg.stages-1:
			stage+=1
			cup_opponent()
			rosters[1]=rules.create_team(opponent)
		else:stage=0;cup_opponent();open_builder();return
	begin_series()

func fail(reason):
	link.close()
	change("error","back")
	status(reason)
	note_time=INF

func accept(packet):
	if not packet:return false
	var code=packet[0]
	match code:
		Link.HELLO:
			if kind!=MODE_HOST or page!="room" or hello or packet.size()!=3:return false
			if packet[1]!=rules.cfg.protocol or packet[2]!=rules.config_id:
				link.send([Link.LATER])
				fail("游戏版本或数据不同，请双方更新后重试")
				return true
			hello=true
			link.send([Link.RULES]+rules.config())
			open_builder()
		Link.LATER:
			if page!="room" or kind!=MODE_JOIN:return false
			fail("游戏版本或数据不同，请双方更新后重试")
		Link.RULES:
			if page!="room" or kind!=MODE_JOIN or not hello or not rules.configure(packet.slice(1)):return false
			open_builder()
		Link.TEAM:
			if fight or not hello or remote_ready or page=="room":return false
			var remote=rules.unpack_team(packet.slice(1))
			if not remote:return false
			rosters[rival()]=remote
			remote_ready=true
			if locked:lineups_ready()
		Link.SELECT:
			if not selection or page not in ["select","waiting","break","end"] or remote_ready:return false
			if page=="waiting" and not locked:return false
			if packet.size()!=rules.size+2 or packet[1]!=seq:return false
			var positions=packet.slice(2)
			if not selection.valid(positions):return false
			selection.picks[rival()]=positions
			remote_ready=true
			if locked:start_selected()
		Link.PICK:
			if not fight or ack!=seq or kind!=MODE_HOST or packet.size()!=3 or packet[1]!=seq or orders[1]!=EMPTY:return false
			if not fight.legal(1,packet[2]):return false
			orders[1]=packet[2]
			resolve_if_ready()
		Link.RESULT:
			if not fight or kind!=MODE_JOIN or page!="waiting" or packet.size()!=5 or packet[1]!=seq:return false
			if orders[1]==EMPTY or packet[3]!=orders[1]:return false
			resolve(packet.slice(2,4),packet[4])
		Link.CHECK:
			if not fight or packet.size()!=3 or ack==seq or packet[1]!=seq or packet[2]!=ticket:return false
			ack=seq
			seal_result()
			if page=="sync":after_replay()
		Link.AGAIN:
			if selection or not fight or packet.size()!=3 or packet[1]!=seq or packet[2] not in range(rules.size):return false
			if page not in ["break","end","captain"] or remote_ready:return false
			leads[rival()]=packet[2]
			remote_ready=true
			if locked:
				locked=false
				remote_ready=false
				if page=="break":next_round()
				else:begin_series()
		_:return false
	return true

func network(dt):
	if not link.listening and not link.error:return
	link.poll(dt)
	if link.error:
		var message=link.error
		link.error=""
		if page=="replay" and result>=0:return
		if page=="end" or (page=="history" and last_page=="end") or (page in ["captain","select","waiting"] and result>=0):
			if page!="history":change("end","back")
			locked=false
			remote_ready=false
			status("对方已离线，本场战绩已记录")
			return
		fail(message)
		return
	if link.online and not hello and kind==MODE_JOIN:
		hello=true
		link.send([Link.HELLO,rules.cfg.protocol,rules.config_id])
	while link.packets:
		# A fast peer can already be choosing a replacement or requesting a
		# rematch while the other side watches the last attack animation.
		if page in ["replay","sync"] and link.packets[0][0]!=Link.CHECK:break
		if page=="history" and last_page in ["break","end"] and link.packets[0][0] in [Link.AGAIN,Link.SELECT]:break
		var packet=link.packets.pop_front()
		if not accept(packet):
			fail("对方数据与本场规则或回合不符")
			return

func watch(index):
	if index<0 or index>=book.tapes.size() or not book.tapes[index]:
		status("这场比赛只保留了比分")
		return
	var film=Review.new(db)
	if not film.decode(book,book.tapes[index],book.recent[index]):
		status("这场回放无法重现，已保留比分")
		return
	record_slot=index
	before_review=rules
	review=film
	rules=film.rules
	fight=film
	side=film.side
	change("film","play")
	seek(0,true)

func seek(index,play=false):
	review.seek(index,play)
	frame=review.now.frame
	elapsed=0 if play else rules.cfg.frame_ms/1000.0*0.62
	score=review.now.score

func stop_film():
	rules=before_review
	before_review=null
	fight=null
	review=null
	side=0
	change("records")
	items()
	tab=record_slot/page_size()
	focus="cell"+str(record_slot%page_size())

func playback(key):
	match key:
		"play":
			if not review.playing and review.last():seek(0,true)
			else:review.playing=not review.playing
		"faster":review.speed=(review.speed+1)%review.speeds.size()
		"stepback":seek(review.index-1)
		"stepnext":seek(review.index+1)
		"jump":seek(review.next_round(1))
		"flip":side=1-side

func tick(g,dt):
	if note_time>0:
		note_time-=dt
		if note_time<=0:note=""
	if online():network(dt)
	if (page=="replay" or page=="film" and review.playing) and not modal:
		var length=rules.cfg.frame_ms/1000.0
		if not elapsed:
			var f=fight.frames[frame]
			g.audio.cue(g,"click" if f[1] in ["换","停"] else g.audio.by_element.get(f[1],"normal"))
		elapsed+=dt*(review.percent()/100.0 if review else g.ui.battle_speed)
		if elapsed>=length:
			if review:
				if review.last():seek(review.index)
				else:seek(review.index+1,true)
				return
			frame+=1
			elapsed=0
			if frame>=fight.frames.size():
				frame=fight.frames.size()-1
				after_replay()

func confirm(what,value=-1):
	modal=what
	modal_value=value
	last_focus=focus
	focus="yes" if what=="order" else "no"

func unconfirm():
	modal=""
	focus=last_focus

func confirm_yes(g):
	var what=modal
	unconfirm()
	match what:
		"order":lock_order()
		"overwrite":save_slot(modal_value)
		"delete":
			if book.edit(modal_value,[]):status("阵容已清空")
			else:status(book.notice if book.locked and book.notice else "未能清空阵容")
		"leave":home()
		"random":
			rosters[side]=rules.create_team()
			edit_id=0
			status("已重新抽取全队")

func back(g):
	if modal:unconfirm();return
	if typing:
		typing=false
		return
	match page:
		"home":leave(g)
		"film":stop_film()
		"config","join","error","room","records","help","end":home()
		"species","gear","moves","presets","slots","analysis":
			var previous="move"+str(move_slot) if page=="moves" else ("save" if saving else "load") if page=="slots" else page
			change("build",previous)
		"team","history":change(last_page,"log" if page=="history" else "team")
		"captain":change("break" if result<0 else "end","again")
		"select":
			if fight:change("break" if result<0 else "end","again")
			else:confirm("leave")
		"switch":
			if fight.replace():confirm("leave")
			else:change("act","switch")
		"replay":after_replay()
		_:confirm("leave")

func dispatch(g,key,step=1):
	if key=="back":back(g);return
	if page=="film":playback(key);return
	if modal:
		if key=="yes":confirm_yes(g)
		elif key=="no":unconfirm()
		return
	if cycle(key,step):return
	var i=item_index(key)
	if i>=0:
		if page=="records":watch(i)
		elif page=="slots" and saving and book.rows[options[i]]:confirm("overwrite",options[i])
		else:change_entry(options[i])
		return
	if key.begins_with("move"):
		var slot=int(key.substr(4))
		if page=="build":
			move_slot=slot
			picker("moves")
		elif page=="act":choose(slot)
		return
	if key.begins_with("element"):
		match_type=int(key.substr(7))
		return
	if page=="select" and key.begins_with("pick"):
		var pos=int(key.substr(4))
		if not selection.toggle(side,pos):status("出战位已满，点亮着的队员可取消")
		return
	if key.begins_with("squad"):
		edit_id=int(key.substr(5))
		if page=="analysis":change("build","squad"+str(edit_id))
		return
	match key:
		"analysis":analyze()
		"solo":setup(MODE_SOLO)
		"local":setup(MODE_LOCAL)
		"host":setup(MODE_HOST)
		"join":setup(MODE_JOIN)
		"tour":setup(MODE_CUP)
		"records":change("records","cell0");items()
		"help":change("help","back")
		"start","connect":start_session()
		"ip":typing=true
		"paste":write_text(DisplayServer.clipboard_get().strip_edges(),true)
		"clear":address=""
		"search":typing=true
		"reset":
			query=""
			filter_type=0
			filter_form=0
			filter_role=0
			items()
		"species","gear","presets","switch":picker(key)
		"log","team":
			last_page=page
			change("history" if key=="log" else "team","back")
			items()
		"share":
			if saving:
				DisplayServer.clipboard_set(rules.team_code(rosters[side]))
				status("队码已复制，在载入阵容页可粘贴")
			else:
				var pasted=rules.from_code(DisplayServer.clipboard_get().strip_edges())
				if not pasted:status("队码无效，或阵容不符合本场规则");return
				rosters[side]=pasted
				edit_id=0
				change("build","load")
				status("已载入队码，保存后可长期使用")
		"save","load":
			saving=key=="save"
			picker("slots")
		"delete":
			if book.rows[ticket_slot]:confirm("delete",ticket_slot)
			else:status("这个位置还没有队伍")
		"suggest":
			rules.suggest(entry())
			status("已按定位推荐四招")
		"lead":
			var tmp=rosters[side][0]
			rosters[side][0]=entry()
			rosters[side][edit_id]=tmp
			edit_id=0
			status("已设为首发")
		"random":confirm("random")
		"ready":ready()
		"clear_party":selection.picks[side]=[]
		"deploy":select_party()
		"uncover":uncover()
		"skip":after_replay()
		"leave":confirm("leave")
		"again":prepare_lead()

func write_text(chars,replace=false):
	if page=="join":
		var next="" if replace else address
		for ch in chars.left(15):
			if ch in "0123456789.":next+=ch
		address=next.left(15)
	elif page=="species":
		var next="" if replace else query
		for ch in chars.left(10):
			if ch in "0123456789" or ch.unicode_at(0)>=0x3400 and ch.unicode_at(0)<=0x9fff:next+=ch
		query=next.left(10)
		items()
		focus="search"
		typing=true

func activate(g,key,step=1):
	if not key:return
	g.audio.cue(g,"back" if key in ["no","back","leave"] else "click")
	dispatch(g,key,step)

func input(g,e):
	var buttons=Menu.list(self)
	if e is InputEventMouse:
		var hit=Menu.hit(buttons,e.position)
		if e is InputEventMouseMotion:
			if hit:focus=hit
			return
		if not e is InputEventMouseButton or not e.pressed:return
		if e.button_index==MOUSE_BUTTON_RIGHT:back(g);return
		if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			var down=e.button_index==MOUSE_BUTTON_WHEEL_DOWN
			if page=="film":playback("stepnext" if down else "stepback");return
			if not modal:
				if pages()>1:cycle("next" if down else "prev",1)
				elif page=="config":cycle(hit,1 if down else -1)
			return
		if e.button_index!=MOUSE_BUTTON_LEFT or not hit:return
		typing=false
		focus=hit
		activate(g,hit)
		return
	if not e is InputEventKey or not e.pressed or e.echo:return
	var k=e.keycode
	if k==KEY_ESCAPE:back(g);return
	if k in range(KEY_KP_0,KEY_KP_9+1):k=KEY_0+(k-KEY_KP_0)
	if k==KEY_TAB and page!="film" and (page!="build" or modal or e.ctrl_pressed):
		var i=buttons.find_custom(func(b):return b[1]==focus)
		focus=buttons[wrapi(i+(-1 if e.shift_pressed else 1),0,buttons.size())][1]
		typing=false
		return
	if page=="film":
		var keys={KEY_LEFT:"stepback",KEY_RIGHT:"stepnext",KEY_SPACE:"play",KEY_TAB:"flip",KEY_PAGEDOWN:"jump",KEY_F:"faster"}
		if k==KEY_HOME:seek(0);return
		if k==KEY_END:seek(review.events.size()-1);return
		if k==KEY_PAGEUP:seek(review.next_round(-1));return
		if k in keys:activate(g,keys[k]);return
	var ok=k in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]
	if not modal:
		if page in ["join","species"]:
			if k==KEY_V and e.ctrl_pressed:activate(g,"paste");return
			if k==KEY_BACKSPACE:
				if page=="species":query=query.left(-1);items();focus="search"
				else:address=address.left(-1)
				return
			if k==KEY_KP_PERIOD:write_text(".");return
			if k in range(KEY_0,KEY_9+1) or k==KEY_PERIOD:
				write_text(String.chr(k));return
			if e.unicode>=0x3400 and e.unicode<=0x9fff:write_text(String.chr(e.unicode));return
			if ok and typing:
				typing=false
				if page=="species":focus="cell0" if options else "reset";return
				focus="connect"
		if k in [KEY_PAGEUP,KEY_PAGEDOWN] and pages()>1:cycle("next" if k==KEY_PAGEDOWN else "prev",1);return
		if k==KEY_DELETE and page=="slots":
			var pos=item_index(focus)
			if pos>=0 and book.rows[pos]:confirm("delete",pos)
			return
		if k in range(KEY_1,KEY_9+1):
			var number=k-KEY_1
			if page=="act" and number<4:activate(g,"move"+str(number));return
			if page=="select" and number<rules.registered():activate(g,"pick"+str(number));return
			if page in ["build","analysis"] and number<rules.registered():activate(g,"squad"+str(number));return
			if page in ["switch","captain"] and number<rules.size:activate(g,"cell"+str(number));return
		if k==KEY_Q and page=="act":activate(g,"switch");return
		if k==KEY_R and page=="select":activate(g,"deploy");return
		if k==KEY_R and page=="build":activate(g,"ready");return
		if k==KEY_T and page in ["build","analysis"]:activate(g,"analysis" if page=="build" else "back");return
		if k==KEY_TAB and page=="build":edit_id=wrapi(edit_id+(-1 if e.shift_pressed else 1),0,rules.registered());return
		if k==KEY_L and page in ["act","end","break"]:activate(g,"log");return
		if k==KEY_F and page=="species":focus="search";typing=true;return
	if ok:
		if Menu.has(buttons,focus):activate(g,focus)
		else:focus=buttons[0][1]
		return
	var dir=Vector2(int(k in [KEY_RIGHT,KEY_D])-int(k in [KEY_LEFT,KEY_A]),int(k in [KEY_DOWN,KEY_S])-int(k in [KEY_UP,KEY_W]))
	if dir!=Vector2.ZERO:
		if not modal and page=="config" and dir.x and cycle(focus,int(dir.x)):return
		typing=false
		focus=Menu.neighbor(buttons,focus,dir)
		g.audio.cue(g,"click")
