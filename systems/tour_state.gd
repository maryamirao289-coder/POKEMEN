extends RefCounted
# Each stop has its own score, an encore, a field recording and a friend.
# Only a submitted performance opens the next route. A suspended puzzle
# (even one with every column correct) is still an unfinished performance.
const Arrangement=preload("res://systems/arrangement.gd")
var met=0
var played=0
var encores=0
var heard=0
var ending=0
var jobs=[]
var parts=[]
var songs=[]
var page=0

func setup(db):
	met=0
	played=0
	encores=0
	heard=0
	ending=0
	page=0
	jobs=[]
	songs=[]
	for v in db.d.venues:
		jobs.append(0)
		songs.append(".".repeat(db.tour.bars*3))
	parts=db.d.charts.map(func(row):return Arrangement.initial(row))

func serialize():
	return {"met":met,"played":played,"encores":encores,"heard":heard,"ending":ending,
		"jobs":jobs.duplicate(),"parts":parts.duplicate(true),"songs":songs.duplicate()}

func restore(db,state):
	setup(db)
	if state:
		for key in serialize():
			var value=state[key]
			set(key,value.duplicate(true) if value is Array else value)

static func count(mask):
	var total=0
	while mask>0:
		total+=mask&1
		mask>>=1
	return total

func open(i):return bool(played&(1<<i))
func solved(i):return bool(encores&(1<<i))
func recorded(i):return bool(heard&(1<<i))

static func valid(db,a):
	var state=a.get("tour")
	var n=db.d.venues.size()
	if not state is Dictionary or not a.get("chests",[]) is Array:return false
	for k in ["met","played","encores","heard"]:
		if not state.get(k) is int or state[k]<0 or state[k]>=(1<<n):return false
	if state.played&~state.met or (state.encores|state.heard)&~state.played:return false
	if not state.get("ending") is int or state.ending not in [0,1,2] or state.ending and count(state.played)!=n:return false
	for k in ["jobs","songs","parts"]:
		if not state.get(k) is Array or state[k].size()!=(2*n if k=="parts" else n):return false
	var seen=a.get("records",{}).get("visited",[])
	var defeated=a.realm.defeated
	for v in db.d.venues:
		var i=v.id
		var bit=1<<i
		var step=state.jobs[i]
		if not step is int or step<0 or step>3 or step and not (state.played&bit):return false
		var melody=state.songs[i]
		if not melody is String or melody.length()!=db.tour.bars*3:return false
		for ch in melody:
			if ch not in ".123":return false
		var access=(state.played&v.needs)==v.needs and a.badges>=db.d.zones[v.zone].badges
		if not access and (a.zone==v.zone or v.zone in seen or -v.zone in seen or state.met&bit or v.zone in defeated or v.zone in a.get("chests",[]) or melody.count(".")!=melody.length()):return false
		if (state.played&bit) and v.duel and v.zone not in defeated:return false
		if step>=2:
			var friend=db.d.credits[i]
			match friend.condition:
				"馆印":
					if not a.get("exhibits") is Array or a.exhibits.size()!=db.d.exhibits.size() or a.exhibits[v.zone-db.rail.origin]!=preload("res://systems/museum.gd").SEALED:return false
				"返场":
					if not state.encores&bit:return false
				"采音":
					if count(state.heard)<friend.goal:return false
		for k in [i,i+n]:
			var row=db.d.charts[k]
			var phase=state.parts[k]
			if not Arrangement.valid_phase(row,phase):return false
			var submitted=(state.played if k<n else state.encores)&bit
			if submitted:
				if phase!=[0,0,0]:return false
			elif phase!=Arrangement.initial(row):
				if not state.met&bit or (k>=n and not state.played&bit) or (v.duel and v.zone not in defeated):return false
	for id in a.claimed:
		var task=db.d.quests[id]
		var done=task.goal
		match task.condition:
			"首演":done=count(state.played)
			"乐友":done=state.jobs.count(3)
			"返场":done=count(state.encores)
			"采音":done=count(state.heard)
			"乐印":done=defeated.filter(func(z):return z>=db.tour.origin and z<db.monsoon.origin).size()
		if done<task.goal:return false
	return true

func missing(g,index):
	for v in g.db.d.venues:
		if (g.db.d.venues[index].needs&(1<<v.id)) and not open(v.id):return missing(g,v.id)
	return index

func gate(g,z,fast):
	var i=z-g.db.tour.origin
	var need=missing(g,i)
	if i!=need:return "先完成"+g.db.d.venues[need].name+"的首演"
	if fast and z not in g.records.visited:return "首次需从浅潮湾乘船，按 G 导航"
	return ""

func target(g,index):
	var r=g.db.d.venues[missing(g,index)]
	if not met&(1<<r.id):return [r.zone,"N",g.db.d.regions[r.zone].npc]
	if r.duel and r.zone not in g.realm.defeated:return [r.zone,"T",g.realm.TRAINERS[r.zone].npc]
	return [r.zone,"W","首演 · "+r.landmark]

func route(g):
	if ending:return []
	var cfg=g.db.tour
	if g.zone>=cfg.origin and g.zone<g.db.monsoon.origin and not open(g.zone-cfg.origin):return target(g,g.zone-cfg.origin)
	for v in g.db.d.venues:
		if not open(v.id):return target(g,v.id)
	return [g.db.d.venues.back().zone,"N","请指挥雪弦谢幕"]

func pickup(g,i):
	var v=g.db.d.venues[i]
	var ask=g.db.d.credits[i]
	var n=g.db.d.items[v.material].value-1
	if g.bag[v.material]<ask.goal:
		for code in g.work.BEDS:
			if not g.work.remaining(g,n,code):return [v.zone,code,"采集"+g.db.d.items[v.material].name]
	return []

func objective(g,id):
	if id==g.db.tour.task:return route(g)
	var i=g.db.d.itinerary[id].ref
	var v=g.db.d.venues[i]
	var ask=g.db.d.credits[i]
	if jobs[i]==3:return []
	if not open(i):return target(g,i)
	if jobs[i]!=1:return [v.zone,"Q",ask.npc]
	match ask.condition:
		"送物":
			var source=pickup(g,i)
			if source:return source
		"返场":
			if not solved(i):return [v.zone,"W","返场 · "+g.db.d.charts[i+jobs.size()].name]
		"馆印":
			var m=v.zone-g.db.rail.origin
			if not g.museum.done(m):return [-v.zone,g.museum.target(m),"风物取证"]
		"采音":
			if count(heard)<ask.goal:
				for row in g.db.d.venues:
					if not recorded(row.id):return [row.zone,"K","留声机采音"]
	return [v.zone,"O",ask.landmark]

func progress(g,id):
	if id==g.db.tour.task:return [count(played)+int(ending>0),jobs.size()+1]
	var i=g.db.d.itinerary[id].ref
	return [int(open(i))+jobs[i],4]

func hint(g,id):
	var page_row=g.db.d.itinerary[id]
	if id==g.db.tour.task:
		if ending:return conclusion()
		var action=route(g)
		if g.db.d.zones[action[0]].badges>g.badges:return "先追踪第一页的风铃归湾，取得下一枚徽章再出发。"
		if not met:return "从浅潮湾北岸的红帆渡口前往鸣汐埠。依次完成林地和晶洞的排练，乘车北上。"
		if count(played)==jobs.size():return "六件乐器都准备好了。回到极光剧场，决定把最后一拍交给谁。"
		var v=g.db.d.venues[action[0]-g.db.tour.origin]
		return v.intro if action[1]=="N" else "这次需要先通过训练师的合奏考核。" if action[1]=="T" else "走到"+v.landmark+"旁，移动各声部，让每拍数字之和与上方谱面相同。F 会帮忙调整一步。"
	var i=page_row.ref
	var v=g.db.d.venues[i]
	var ask=g.db.d.credits[i]
	if not open(i):return "先完成"+v.name+"的首演，再找"+ask.npc+"。"
	if not jobs[i]:return page_row.intro
	if jobs[i]==3:return page_row.ending
	if jobs[i]==2:return "带着"+ask.subject+"回去找"+ask.npc+"。"
	match ask.condition:
		"送物":
			if g.bag[v.material]<ask.goal and not pickup(g,i):return "材料还没长好。多走几步让采集点恢复，或稍后再来。"
		"采音":return "访问沿线留声机采音 %d/%d。集齐后去露天乐池。"%[count(heard),ask.goal]
		"夜晚","风":return page_row.text+" 时机未到可在当地选择等待。"
	return page_row.text

func conclusion():
	return "你把指挥棒放在台边。全体乐手停了一拍，台下传来笑声和一片轻轻的鳍响。" if ending==1 else "你让剧场把最后一拍录进六张唱片。邮船连夜启航，天亮前家家户户都听见了远方的声音。"
