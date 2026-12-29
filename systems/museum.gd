extends RefCounted
# Two independent pieces of evidence. Stage 4 is the permanent stamp.
const OBJECT=1
const NOTES=2
const READY=3
const SEALED=4
var stages=[]
var page=0
var answer=0
var wrong=-1
var feedback=""
var from_log=false
var last_tab=0
var options=[]
var sealed_at=-1.0

func restore(db,state=[]):
	stages=state.duplicate()
	if not stages:
		stages.resize(db.d.exhibits.size())
		stages.fill(0)
	page=0
	answer=0
	wrong=-1
	feedback=""
	from_log=false
	sealed_at=-1.0

static func valid(db,a):
	var state=a.get("exhibits")
	if not state is Array or state.size()!=db.d.exhibits.size():return false
	for row in db.d.exhibits:
		var mark=state[row.id]
		if not mark is int or mark<0 or mark>SEALED:return false
		if not mark:continue
		if db.d.zones[row.zone].badges>a.badges:return false
		if row.zone<db.river.origin:
			if row.id>a.get("rail",{}).get("stops",0):return false
		elif row.zone>=db.monsoon.origin:
			var needs=db.d.slopes[row.zone-db.monsoon.origin].needs
			if (needs&a.monsoon.woven)!=needs:return false
		elif row.zone>=db.tour.origin:
			var needs=db.d.venues[row.zone-db.tour.origin].needs
			if (needs&a.tour.played)!=needs:return false
		elif row.zone>=db.sand.origin:
			var needs=db.d.ruins[row.zone-db.sand.origin].needs
			if (needs&a.sand.opened)!=needs:return false
		else:
			var needs=db.d.fishways[row.zone-db.river.origin].needs
			if (needs&a.river.opened)!=needs:return false
	for id in a.claimed:
		var q=db.d.quests[id]
		match q.condition:
			"集印":
				if state.count(SEALED)<q.goal:return false
			"岭馆":
				if state.slice(0,db.d.railstops.size()).count(SEALED)<q.goal:return false
			"河馆":
				if state.slice(db.d.railstops.size(),db.sand.origin-db.rail.origin).count(SEALED)<q.goal:return false
			"沙馆":
				if state.slice(db.sand.origin-db.rail.origin,db.tour.origin-db.rail.origin).count(SEALED)<q.goal:return false
			"雪馆":
				if state.slice(db.tour.origin-db.rail.origin,db.monsoon.origin-db.rail.origin).count(SEALED)<q.goal:return false
			"山馆":
				if state.slice(db.monsoon.origin-db.rail.origin).count(SEALED)<q.goal:return false
	return true

func row_at(g):return g.db.d.exhibits[g.zone-g.db.rail.origin]
func done(i):return stages[i]==SEALED
func evidence(i,bit):return done(i) or bool(stages[i]&bit)
func count():return stages.count(SEALED)
func target(i):
	if not evidence(i,OBJECT):return "W"
	if not evidence(i,NOTES):return "J"
	return "G"

func focus(g):
	var code=g.post.find(g,true)
	var row=row_at(g)
	var title=""
	match code:
		"X":title="回到"+g.db.d.zones[g.zone].name
		"W":title="观察 · "+row.landmark
		"J":title="翻阅观察笔记"
		"G":title=("交谈 · " if done(row.id) else "辨认 · ")+row.npc
		"U":title="查看风物集印册"
		"D":title="织台 · 进阶织样" if g.zone>=g.db.monsoon.origin else "谱台 · 自由编曲" if g.zone>=g.db.tour.origin else "复原台 · "+g.db.d.relics[g.zone-g.db.sand.origin].subject
	return [title,"museum",code] if title else []

func hint(g):
	var row=row_at(g)
	if done(row.id):return "已集印   ·   O 选择下一间风物馆   ·   南门离开"
	match stages[row.id]:
		0:return "查看展品和笔记，辨认来访的星灵   ·   O 集印册"
		OBJECT:return "还差一条线索，看看摊开的笔记。"
		NOTES:return "还差一条线索，观察"+row.landmark+"。"
	return "线索齐了，去找"+row.npc+"辨认。"

func visit(g,code):
	var row=row_at(g)
	var i=row.id
	match code:
		"X":g.post.travel(g,g.zone,"I")
		"U":album(g)
		"D":
			if g.zone>=g.db.monsoon.origin:g.monsoon.begin(g,g.zone-g.db.monsoon.origin,true)
			elif g.zone>=g.db.tour.origin:g.tour.desk.begin_custom(g,g.zone-g.db.tour.origin)
			else:g.sand.revive(g)
		"W","J":
			var bit=OBJECT if code=="W" else NOTES
			if not evidence(i,bit):
				stages[i]|=bit
				g.audio.cue(g,"chime")
				g.save_game()
			var title=row.landmark if bit==OBJECT else "观察笔记"
			var clue=row.text if bit==OBJECT else row.hint
			var next="" if done(i) else "  "+hint(g)
			g.story.talk(g,title+"   ·   "+row.name,[clue+next])
		"G":
			if done(i):
				g.story.talk(g,row.npc,[row.ending,"印记收在 O 集印册里。还能从那里翻到这位小客人的图鉴。"])
			elif stages[i]!=READY:
				g.story.talk(g,row.npc+"   ·   "+row.name,["能帮我认出是谁留下的痕迹吗？"+hint(g),"不用收服它。认出家族，我就给你盖一枚风物印。"])
			else:
				g.mode="identify"
				g.moving=false
				page=i
				answer=0
				feedback=""
				wrong=-1
				options=Array(row.roster.split("|")).map(func(id):return int(id))

func decide(g):
	var row=row_at(g)
	if g.realm.room!=row.zone or row.id!=page or stages[page]!=READY:return
	var id=options[answer]
	if id!=row.species:
		wrong=answer
		feedback=g.db.d.spirits[id].name+"和线索对不上。再看看另外两位。"
		g.audio.cue(g,"back")
		return
	stages[page]=SEALED
	var reward=g.Progress.deliver(g,row)
	sealed_at=g.t
	g.save_game()
	var s=g.db.d.spirits[id]
	g.story.talk(g,row.npc+"   ·   "+row.name,["是"+s.name+"！"+row.ending,"盖下「"+row.name+"」风物印。"+reward+"。  集印 %d / %d   ·   O 查看集印册，J 领取委托报酬。"%[count(),stages.size()]])
	g.story.stamp_awarded=true

func album(g):
	from_log=g.mode=="journal"
	last_tab=g.choice
	g.moving=false
	g.ui.cancel()
	g.guide.stop()
	g.mode="album"
	feedback=""
	if g.zone>=g.db.rail.origin:page=g.zone-g.db.rail.origin
	elif not count() and g.badges<2:page=g.db.river.origin-g.db.rail.origin
	elif done(page):
		for i in stages.size():
			if not done(i):page=i;break

func route(g):
	var row=g.db.d.exhibits[page]
	var z=row.zone
	if g.badges<g.db.d.zones[z].badges:
		feedback="需要 %d 枚徽章。按 V 追踪风铃归湾。"%g.db.d.zones[z].badges
		return
	var locked=g.post.gate(g,z)
	if locked and z<g.db.river.origin:
		feedback=locked+"。按 V 追踪云岭线。"
		return
	if locked:
		g.guide.water_trip(g,[-z,target(page),g.port.NAMES[z]])
		return
	g.guide.start(g,[-z,target(page),g.port.NAMES[z]])

func mouse(g,p):
	var l=g.Layout
	if l.SEAL_CLOSE.has_point(p):return KEY_ESCAPE
	if g.mode=="identify":
		for i in options.size():
			if l.candidate(i).has_point(p):answer=i;return KEY_E
		return 0
	if l.SEAL_GO.has_point(p):return KEY_E
	if l.SEAL_ROUTE.has_point(p):return KEY_V
	if l.SEAL_DEX.has_point(p):return KEY_I
	if l.SEAL_REWARDS.has_point(p):return KEY_J
	for i in stages.size():
		if l.stamp(i).has_point(p):
			feedback=""
			page=i
			return 0
	return 0

func input(g,e):
	var k=0
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	if e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
			MOUSE_BUTTON_LEFT:k=mouse(g,e.position)
			MOUSE_BUTTON_WHEEL_UP:k=KEY_LEFT
			MOUSE_BUTTON_WHEEL_DOWN:k=KEY_RIGHT
	if not k:return
	var book=g.mode=="album"
	if k==KEY_ESCAPE or (book and k==KEY_O):
		if book and from_log:
			g.menu("journal")
			g.choice=last_tab
		else:
			g.mode="map"
			g.timer=0
			g.delay=0.12
		g.audio.cue(g,"back")
		return
	var ok=k in [KEY_E,KEY_ENTER,KEY_Z,KEY_SPACE]
	var x=int(k in [KEY_D,KEY_RIGHT])-int(k in [KEY_A,KEY_LEFT])
	var y=int(k in [KEY_S,KEY_DOWN])-int(k in [KEY_W,KEY_UP])
	if not book:
		if k in [KEY_1,KEY_2,KEY_3]:
			answer=k-KEY_1
			ok=true
		elif x or y:answer=wrapi(answer+x+y,0,options.size())
		if ok:decide(g)
		return
	feedback=""
	if ok:route(g)
	elif x or y:page=wrapi(page+x+y*5,0,stages.size())
	elif k==KEY_TAB:
		var zone=g.db.d.exhibits[page].zone
		page=0
		for stop in [g.db.river.origin,g.db.sand.origin,g.db.tour.origin,g.db.monsoon.origin]:
			if zone<stop:
				page=stop-g.db.rail.origin
				break
	elif k==KEY_I:
		if not done(page):feedback="集印后可以从这里打开对应的家族图鉴。";return
		g.menu("dex")
		g.panels.move_to(g,g.db.form_start[g.db.d.exhibits[page].species]-1)
	elif k==KEY_V:
		g.menu("tracking")
		g.choice=0 if g.badges<g.db.d.zones[g.db.d.exhibits[page].zone].badges else g.db.rail.task if page<g.db.d.railstops.size() else g.db.monsoon.task if page>=g.db.monsoon.origin-g.db.rail.origin else g.db.tour.task if page>=g.db.tour.origin-g.db.rail.origin else g.db.sand.task if page>=g.db.sand.origin-g.db.rail.origin else g.db.river.task
	elif k==KEY_J:
		g.menu("quests")
		var first=-1
		var selected=-1
		for row in g.db.d.quests:
			if row.condition not in ["岭馆","河馆","沙馆","雪馆","山馆","集印"]:continue
			if first<0:first=row.id
			if row.id in g.claimed:continue
			if selected<0:selected=row.id
			if g.Progress.goal(g,row)>=row.goal:
				selected=row.id
				break
		g.panels.move_to(g,selected if selected>=0 else first)
