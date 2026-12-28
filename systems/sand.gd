extends "res://systems/sand_state.gd"
const STOPS="XNQTWHBOKUVYDIabc"
const LEFT=Rect2(86,173,148,26)
const RIGHT=Rect2(246,173,148,26)
const DISMISS=Rect2(180,213,120,22)
const REVEAL=Rect2(170,215,140,24)

func crossing(g,z,code):
	for link in g.guide.data.links:
		if int(link[1])<g.db.sand.origin or int(link[1])>=g.db.tour.origin:continue
		if z==int(link[0]) and code==link[2]:return [int(link[1]),link[3]]
		if z==int(link[1]) and code==link[3]:return [int(link[0]),link[2]]
	return []

func focus(g):
	var cfg=g.db.sand
	if g.zone==cfg.entry:
		var entry=Vector2i(cfg.entry_x,cfg.entry_y)
		if g.pos.distance_to(entry)>1.1 or g.ui.targeted and g.ui.target!=entry:return []
		return ["驼队 · 杏灯驿  Lv.%d"%g.db.d.regions[cfg.origin].rank,"sand","E"]
	var i=g.zone-cfg.origin
	var code=g.post.find(g,false,STOPS)
	var title=""
	match code:
		"X","Y","U","V","D":
			var link=crossing(g,g.zone,code)
			if link:title="驼道 · "+g.db.d.zones[link[0]].name+"  Lv.%d"%g.db.d.regions[link[0]].rank
		"I":title="进入"+g.port.NAMES[g.zone]
		"N":title="交谈 · "+g.db.d.regions[g.zone].npc
		"Q":title="复原 · "+g.db.d.relics[i].npc
		"T":return [("对战" if g.zone not in g.realm.defeated else "切磋" if g.story.finished else "交谈")+" · "+g.realm.TRAINERS[g.zone].npc+"  Lv.%d"%g.realm.level_for(g,g.zone),"trainer"]
		"W":title=("重温探方" if solved(i) else "深层探方" if open(i) else "探方")+" · "+g.db.d.ruins[i].landmark
		"H":title="营地休整"
		"K":title="倾听 · "+g.db.d.echoes[i].name
		"O":title="调查 · "+g.db.d.relics[i].landmark
		"B":title="空宝箱" if g.zone in g.story.chests else "开启宝箱"
		"a","b","c":
			var item=g.db.d.items[g.db.d.ruins[i].material]
			var left=g.work.remaining(g,item.value-1,code)
			title=item.name+(" · 再走 %d 步"%left if left else " · 采集")
	return [title,"sand",code] if title else []

func travel(g,link):
	if not link:return
	var z=link[0]
	var why=g.post.gate(g,z)
	if why:
		g.guide.stop()
		g.msg(why+"    ·    V 第六页追踪沙海")
		return
	var cell=g.post.arrive(g,z,link[1])
	if cell.x<0:
		g.guide.stop()
		g.msg("驼道暂时无法通行")
		return
	var first=z not in g.records.visited
	g.zone=z
	g.realm.room=0
	g.pos=cell
	g.face=cell-g.guide.point(g,z,link[1])
	g.steps=0
	g.audio.cue(g,"hop")
	g.leave("抵达 "+g.db.d.zones[z].name+"     ·     G 地图     V 追踪")
	if first and z==g.db.sand.origin:
		g.story.talk(g,"逐星沙海  ·  写给慢行者的信",["驼队在北坡停了下来。一只幼驼追上队尾，递来一封沾满白盐的信。","信封上的蓝墨水花了。驿长杏姑正举着一面灯，向你招手。","V 第六页可追踪旧海的故事。按 L 查阅发掘手册，或按 G 查看驼道。"])

func activate(g,code):
	if code=="I":g.post.travel(g,-g.zone,"X");return
	if code in ["X","Y","U","D","V","E"]:
		travel(g,crossing(g,g.zone,code))
		return
	var i=g.zone-g.db.sand.origin
	var row=g.db.d.ruins[i]
	match code:
		"N":keeper(g,row)
		"Q":helper(g,i)
		"W":
			if not met&(1<<i):
				g.msg("先去找"+g.db.d.regions[g.zone].npc+"，听听这里的故事。")
			elif row.duel and g.zone not in g.realm.defeated:
				g.msg("发掘前，先通过"+g.realm.TRAINERS[g.zone].npc+"的考验。")
			elif open(i):prompt(g,"strata")
			else:excavation.start(g,i)
		"H","B":g.story.interact(g,code)
		"a","b","c":g.work.harvest(g,g.db.d.items[row.material].value-1,code)
		"O":observe(g,i)
		"K":
			var echo=g.db.d.echoes[i]
			var lines=[echo.intro]
			if jobs[i]==3:lines.append(echo.reunion)
			if ending:lines.append(echo.bell if ending==1 else echo.letter)
			if ending or jobs[i]==3:g.audio.cue(g,"chime")
			g.story.talk(g,echo.name+"  ·  "+g.db.d.zones[g.zone].name,lines)

func keeper(g,row):
	var i=row.id
	var speaker=g.db.d.regions[g.zone].npc
	if i==0 and count(opened)==jobs.size() and not ending:
		prompt(g,"ending")
		return
	var lines=[]
	if not open(i):
		if not met&(1<<i):lines.append(row.intro)
		met|=1<<i
		if row.duel and row.zone not in g.realm.defeated:
			var trainer=g.realm.TRAINERS[row.zone]
			lines.append("找%s对战。对方有 %d 位伙伴，领队等级 Lv.%d。"%[trainer.npc,trainer.roster.size(),trainer.level])
		else:lines.append("调查小刷子旁的探方，按行列数字把图案拓出来。能连成一段的格子挨着填，两段之间至少空一格。按 F 可以提示。")
		g.save_game()
	else:
		lines.append(conclusion() if i==0 and ending else row.ending)
		if jobs[i]<3:lines.append("还有个孩子在等你。"+hint(g,g.db.sand.task+1+i))
	g.story.talk(g,speaker,lines)

func complete(g,id):
	var puzzle=g.db.d.strata[id]
	var i=id%jobs.size()
	var first=not open(i)
	var second=not first and id>=jobs.size() and not solved(i)
	var lines=[puzzle.text]
	if first:
		opened|=1<<i
		lines.append(g.db.d.ruins[i].ending)
		var gift=g.Progress.deliver(g,g.db.d.regions[g.zone])
		lines.append("获得 "+gift+"。调查员"+g.db.d.relics[i].npc+"正在寻找古代伙伴的线索。")
		if count(opened)==jobs.size():lines.append("旧海的井全通了。最后，请回杏灯驿把信交给杏姑。")
	elif second:
		deep|=1<<i
		var gift=g.Progress.deliver(g,{"coins":0,"item":g.db.d.ruins[i].material,"amount":puzzle.samples,"xp":puzzle.xp})
		lines.append("深层拓本已入册，获得"+gift+"。集齐八种后在 J 领取报酬。")
	g.audio.cue(g,"chime")
	g.save_game()
	g.story.talk(g,("深层" if id>=jobs.size() else "浅层")+"探方 · "+puzzle.name,lines)

func helper(g,i):
	var side=g.db.d.relics[i]
	var step=g.db.d.itinerary[g.db.sand.task+1+i]
	var lines=[]
	if not open(i):
		lines=[step.intro,"先完成当地的浅层探方，再来找我。"]
	elif not jobs[i]:
		jobs[i]=1
		g.save_game()
		lines=[step.intro,step.text+"  调查时，如果时机没到，我们可以一起等。"]
	else:lines=[hint(g,g.db.sand.task+1+i)]
	g.story.talk(g,side.npc+"  ·  "+step.name,lines)

func observe(g,i):
	var side=g.db.d.relics[i]
	var name=side.landmark+"  ·  "+side.condition
	if not jobs[i]:
		g.story.talk(g,name,["沙地里露出一小截石片。"+("先完成这里的浅层探方。" if not open(i) else "去问问"+side.npc+"吧。")])
		return
	if jobs[i]==1 and not g.realm.matches(g.zone,side.condition,g.realm.day,g.realm.minutes):
		deadline=g.realm.next_window(g.zone,side.condition)
		if deadline:prompt(g,"wait")
		else:g.msg("没有合适的时段。")
		return
	var lines=[side.text]
	if jobs[i]==1:
		jobs[i]=2
		lines.append("取得"+side.subject+"。"+hint(g,g.db.sand.task+1+i))
		g.audio.cue(g,"chime")
		g.save_game()
	g.story.talk(g,name,lines)

func revive(g):
	var i=g.zone-g.db.sand.origin
	var side=g.db.d.relics[i]
	var id=g.db.sand.task+1+i
	if jobs[i]!=2:
		g.story.talk(g,"复原台  ·  "+side.subject,[hint(g,id)])
		return
	jobs[i]=3
	var gift=g.guide.payout(g,id)
	var u=g.db.create(side.species,side.level,g.next_uid)
	u.moves=g.db.suggested(u)
	g.units.append(u)
	g.next_uid+=1
	g.records.observe(g,u,true)
	g.save_game()
	revived=i
	reveal_at=g.t
	g.mode="revive"
	g.moving=false
	g.note=gift
	g.audio.cue(g,"chime")

var ask=""
func prompt(g,what):
	ask=what
	option=0 if what!="strata" else 1
	g.mode="sand_prompt"
	g.moving=false
	g.note=""

func confirm(g):
	var i=g.zone-g.db.sand.origin
	match ask:
		"wait":
			if option:g.leave("");return
			g.realm.day=deadline[0]
			g.realm.minutes=deadline[1]
			observe(g,i)
		"ending":
			if ending:g.leave("");return
			ending=option+1
			var gift=g.guide.payout(g,g.db.sand.task)
			g.save_game()
			g.story.talk(g,"终章  ·  等你一起走",["杏姑把信摊在井沿上。那串小脚印的末尾，多出来一只你的鞋印。",conclusion(),g.db.d.itinerary[g.db.sand.task].ending,"获得 "+gift+"。"])
		"strata":excavation.start(g,i+option*jobs.size())

func input(g,e):
	if g.mode=="dig":excavation.input(g,e);return
	var k=0
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
		elif e.button_index==MOUSE_BUTTON_LEFT:
			if g.mode=="revive":
				if REVEAL.has_point(e.position):k=KEY_ENTER
				else:return
			elif LEFT.has_point(e.position):option=0;k=KEY_ENTER
			elif RIGHT.has_point(e.position):option=1;k=KEY_ENTER
			elif DISMISS.has_point(e.position):k=KEY_ESCAPE
	if g.mode=="revive":
		if k in [KEY_ENTER,KEY_E,KEY_Z,KEY_SPACE,KEY_ESCAPE]:
			var page_id=g.db.sand.task+1+revived
			g.story.talk(g,g.db.d.itinerary[page_id].name,[g.db.d.itinerary[page_id].ending,"获得 "+g.note+"。"])
		return
	if k==KEY_ESCAPE:g.leave("");return
	if k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:option=1-option
	if k in [KEY_1,KEY_2]:option=k-KEY_1;confirm(g);return
	if k==KEY_T and ask=="wait":option=0;confirm(g);return
	if k in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_Z]:confirm(g)
