extends RefCounted
const FILTERS=["全部","能赴约","未结缘","本地","神兽","珍稀","已结缘"]
const ROWS=9
var tab=0
var order=[]

func open(g):
	tab=0
	g.choice=maxi(0,g.omen)
	rebuild(g)

func rebuild(g):
	order=[]
	var kind=FILTERS[tab]
	for o in g.db.d.omens:
		var ok=false
		match kind:
			"能赴约":ok=g.gate(o)=="可以赴约"
			"未结缘":ok=g.gate(o)!="已结缘"
			"已结缘":ok=g.gate(o)=="已结缘"
			"本地":ok=o.zone==g.zone
			"神兽":ok=g.db.legendary(o.species)
			"珍稀":ok=g.db.rare(o.species)
			_:ok=true
		if ok:order.append(o.id)
	if order.size() and g.choice not in order:g.choice=order[0]

func start_row(g):return clampi(order.find(g.choice)-4,0,maxi(0,order.size()-ROWS))

func forecast(g,o):
	var w=g.realm
	var a=w.next_window(o.zone,o.condition)
	if not a:return "暂无合适时段"
	if a[0]==w.day and a[1]==w.minutes:return "现在"
	return ("今天" if a[0]==w.day else "明天" if a[0]==w.day+1 else "第 %d 天"%a[0])+" "+w.format_time(a[1])

func destination(g,o):
	if o.zone not in g.story.bells:return g.guide.relic(g,o.zone)
	return [o.zone,"site"+str(o.id),o.name]

func needs_story(g,o):
	return (g.db.legendary(o.species) and not g.story.finished) or g.db.d.zones[o.zone].badges>g.badges or (o.zone==13 and not g.story.ready() and o.zone not in g.story.bells)

func wait_until(g,o):
	if needs_story(g,o) or o.zone not in g.story.bells or g.gate(o)=="已结缘":
		g.note="先完成前置目标，再等候见证人。"
		return
	var w=g.realm
	var target=w.next_window(o.zone,o.condition)
	if target.is_empty():g.note="暂时没有合适时段";return
	if g.condition(o):g.note="此时已满足条件，按 E 前往会面地点";return
	w.day=target[0]
	w.minutes=target[1]
	g.heal()
	g.note="已休整至第 %d 天 %s，按 E 出发"%[w.day,w.clock_text()]
	g.save_game()
	rebuild(g)

func depart(g,o):
	if g.gate(o)=="已结缘":
		g.menu("dex")
		g.panels.move_to(g,g.db.form_start[o.species]-1)
		return
	if needs_story(g,o):
		g.guide.track(g,g.guide.MAIN)
		return
	g.omen=o.id
	g.save_game()
	g.guide.start(g,destination(g,o),g.guide.OMEN)

func visit(g,o):
	var status=g.gate(o)
	if status=="已结缘":
		g.story.talk(g,o.name+" · 旧事",[o.ending])
		return
	if status!="可以赴约":
		g.omen=o.id
		g.save_game()
		var hint="需"+o.condition+"，下次会面在"+forecast(g,o)+"。按 Y 查看异闻，按 T 可等候。"
		if not status.begins_with("等待"):hint=status+"。按 Y 查看下一步。"
		g.story.talk(g,o.name,["石台上的纹路还没有亮起。"+hint])
		return
	g.omen=o.id
	g.summon=o.id
	var kind="赢下试炼即可结缘，无法使用收服球。" if g.db.legendary(o.species) else "降低体力后用收服球结缘。"
	var info="%s  Lv.%d  ·  %s。%s"%[g.db.d.spirits[o.species].name,g.Progress.trial_level(g,o),g.db.types(o.species),kind]
	var story=[o.intro]
	if o.species in g.db.trials:
		var row=g.db.trials[o.species]
		story.append("试炼 · "+row.name+"。"+g.Combat.Trial.description(row)+"体力降至 %d%% 或以下时会觉醒。"%g.db.d.campaign[0].rage)
		story.append("体力至 %d%% 蓄势，%s。全队共用 %d 次补给。"%[row.charge_hp,g.Combat.Trial.response(row),row.supplies])
	if g.Progress.trial_level(g,o)>o.level:story.append("试炼与主力同步至 Lv.%d，结缘后回到 Lv.%d。"%[g.Progress.trial_level(g,o),o.level])
	if o.level>g.db.command_limit:story.append("对手原级 %d。结缘后按徽章上限 Lv.%d 出战，%s。"%[o.level,g.db.command_limit,g.db.command_hint])
	story.append(info)
	g.story.talk(g,g.witness(o)+"   /   "+o.name,story)

func input(g,e):
	var k=0
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	elif e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
			MOUSE_BUTTON_WHEEL_UP:k=KEY_UP
			MOUSE_BUTTON_WHEEL_DOWN:k=KEY_DOWN
			MOUSE_BUTTON_LEFT:
				var p=e.position
				var layout=g.Layout
				if layout.TASK_CLOSE.has_point(p):k=KEY_ESCAPE
				elif layout.MYTH_FILTER.has_point(p):k=KEY_TAB
				elif layout.MYTH_PREV.has_point(p):k=KEY_PAGEUP
				elif layout.MYTH_NEXT.has_point(p):k=KEY_PAGEDOWN
				elif layout.MYTH_WAIT.has_point(p):k=KEY_T
				elif layout.MYTH_PIN.has_point(p):k=KEY_R
				elif layout.MYTH_GO.has_point(p):k=KEY_ENTER
				else:
					var base=start_row(g)
					for j in mini(ROWS,order.size()-base):
						if layout.myth(j).has_point(p):
							g.choice=order[base+j]
							g.note=""
							return
	if not k:return
	if k in [KEY_ESCAPE,KEY_Y]:
		g.timer=0
		g.mode="map"
		return
	if k==KEY_TAB:
		tab=(tab+1)%FILTERS.size()
		g.note=""
		rebuild(g)
		return
	if order.is_empty():return
	var o=g.db.d.omens[g.choice]
	if k==KEY_R:
		if g.gate(o)=="已结缘":
			if g.db.legendary(o.species):
				g.summon=o.id
				g.story.talk(g,"试炼切磋 · "+g.db.d.spirits[o.species].name,["六只同行者参加。战斗中消耗的道具不会返还，不重复获得经验、金币或伙伴。","对手 Lv.%d · F 备战　E 开始　Esc 取消"%g.Progress.trial_level(g,o)])
			return
		g.omen=-1 if g.omen==o.id else o.id
		g.note="已标记异闻，可点击地图左上目标" if g.omen>=0 else "已取消标记，恢复旅行任务"
		g.save_game()
		return
	if k==KEY_T:wait_until(g,o);return
	if k in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_Z]:depart(g,o);return
	var x=int(k in [KEY_RIGHT,KEY_D,KEY_PAGEDOWN])-int(k in [KEY_LEFT,KEY_A,KEY_PAGEUP])
	var y=int(k in [KEY_DOWN,KEY_S])-int(k in [KEY_UP,KEY_W])
	g.choice=order[posmod(order.find(g.choice)+y+ROWS*x,order.size())]
	if k==KEY_HOME:g.choice=order[0]
	if k==KEY_END:g.choice=order[-1]
	g.note=""
