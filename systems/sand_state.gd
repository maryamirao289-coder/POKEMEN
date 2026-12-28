extends RefCounted
const Nonogram=preload("res://systems/nonogram.gd")
const Dig=preload("res://systems/dig.gd")
var met=0
var opened=0
var deep=0
var ending=0
var jobs=[]
var boards=[]
var excavation=Dig.new()
var page=0
var option=0
var deadline=[]
var reveal_at=0.0
var revived=-1

func setup(db):
	met=0
	opened=0
	deep=0
	ending=0
	jobs=[]
	jobs.resize(db.d.ruins.size())
	jobs.fill(0)
	boards=db.d.strata.map(func(row):return ".".repeat(row.width*row.width))
	page=0
	option=0
	revived=-1
	deadline=[]
	excavation=Dig.new()

func serialize():
	return {"met":met,"opened":opened,"deep":deep,"ending":ending,"jobs":jobs.duplicate(),"boards":boards.duplicate()}

func restore(db,data):
	setup(db)
	if data:
		for key in serialize():
			var v=data[key]
			set(key,v.duplicate() if v is Array else v)

func open(i):return bool(opened&(1<<i))
func solved(i):return bool(deep&(1<<i))
func count(mask):
	var amount=0
	for i in jobs.size():amount+=int(bool(mask&(1<<i)))
	return amount

static func valid(db,a):
	var state=a.get("sand")
	var count=db.d.ruins.size()
	if not a.get("chests",[]) is Array:return false
	if not state is Dictionary:return false
	for k in ["met","opened","deep"]:
		if not state.get(k) is int or state[k]<0 or state[k]>=(1<<count):return false
	if state.opened&~state.met or state.deep&~state.opened:return false
	if not state.get("ending") is int or state.ending not in [0,1,2] or (state.ending and state.opened!=(1<<count)-1):return false
	if not state.get("jobs") is Array or state.jobs.size()!=count:return false
	if not state.get("boards") is Array or state.boards.size()!=db.d.strata.size():return false
	for row in db.d.ruins:
		var i=row.id
		var bit=1<<i
		var step=state.jobs[i]
		if not step is int or step<0 or step>3 or (step and not state.opened&bit):return false
		var access=(state.opened&row.needs)==row.needs and a.badges>=db.d.zones[row.zone].badges
		var defeated=row.zone in a.realm.defeated
		if (row.zone==a.zone or defeated or state.met&bit or row.zone in a.get("chests",[]) or row.zone in a.get("records",{}).get("visited",[])) and not access:return false
		for level in [i,i+count]:
			var puzzle=db.d.strata[level]
			var marks=state.boards[level]
			if not marks is String or marks.length()!=puzzle.pattern.length():return false
			for ch in marks:
				if ch not in ".#x":return false
			var won=bool((state.deep if level>=count else state.opened)&bit)
			if won!=Nonogram.solved(puzzle,marks):return false
			if marks.count(".")!=marks.length():
				if not state.met&bit or (row.duel and not defeated):return false
				if level>=count and not state.opened&bit:return false
		if step==3 and db.form_start[db.d.relics[i].species] not in a.get("records",{}).get("bonded",[]):return false
	for claimed in a.claimed:
		var quest=db.d.quests[claimed]
		match quest.condition:
			"复原":
				if quest.goal>state.jobs.count(3):return false
			"探方","砂藏":
				var n=0
				var mask=state.opened if quest.condition=="探方" else state.deep
				for i in count:n+=int(bool(mask&(1<<i)))
				if quest.goal>n:return false
			"沙印":
				if quest.goal>a.realm.defeated.filter(func(z):return z>=db.sand.origin and z<db.tour.origin).size():return false
	return true

func missing(g,index):
	var row=g.db.d.ruins[index]
	for other in g.db.d.ruins:
		if row.needs&(1<<other.id) and not open(other.id):return missing(g,other.id)
	return index

func gate(g,z,fast):
	var i=z-g.db.sand.origin
	var need=missing(g,i)
	if i!=need:return "先复原"+g.db.d.ruins[need].landmark
	if fast and z not in g.records.visited:return "首次须从驼道进入，按 G 导航"
	return ""

func target(g,index):
	var r=g.db.d.ruins[missing(g,index)]
	if not met&(1<<r.id):return [r.zone,"N",g.db.d.regions[r.zone].npc]
	if r.duel and r.zone not in g.realm.defeated:return [r.zone,"T",g.realm.TRAINERS[r.zone].npc]
	return [r.zone,"W","发掘"+r.landmark]

func route(g):
	if ending:return []
	var cfg=g.db.sand
	if g.zone>=cfg.origin and g.zone<g.db.tour.origin and not open(g.zone-cfg.origin):return target(g,g.zone-cfg.origin)
	for row in g.db.d.ruins:
		if not open(row.id):return target(g,row.id)
	return [cfg.origin,"N","把信交还杏姑"]

func objective(g,id):
	if id==g.db.sand.task:return route(g)
	var i=g.db.d.itinerary[id].ref
	var side=g.db.d.relics[i]
	var z=g.db.sand.origin+i
	if not open(i):return target(g,i)
	match jobs[i]:
		0:return [z,"Q",side.npc]
		1:return [z,"O",side.landmark+" · "+side.condition]
		2:return [-z,"D","复原"+side.subject]
	return []

func progress(g,id):
	if id==g.db.sand.task:return [count(opened)+int(ending>0),jobs.size()+1]
	var i=g.db.d.itinerary[id].ref
	return [jobs[i]+int(open(i)),4]

func hint(g,id):
	var step=g.db.d.itinerary[id]
	if id==g.db.sand.task:
		if ending:return conclusion()
		if count(opened)==jobs.size():return "水井重新通了。回杏灯驿交信，替驼队和孩子们留个约定。"
		if not g.badges:return "拿到首枚徽章后，从赤砂坡北面找驼队。"
		var dest=route(g)
		if g.db.d.zones[dest[0]].badges>g.badges:return "完成月影湖的第二次守护者试炼，再去铜铃集。"
		var row=g.db.d.ruins[dest[0]-g.db.sand.origin]
		match dest[1]:
			"N":return "从赤砂坡北口跟驼队到"+row.name+"。" if not met else row.intro
			"T":return "发掘前，请先通过"+dest[2]+"的对战考验。"
		return "在"+row.name+"的探方按行列数字标出"+row.landmark+"。按 F 可逐格提示。"
	var i=step.ref
	var side=g.db.d.relics[i]
	if not open(i):return "先发掘"+g.db.d.ruins[i].landmark+"，再向"+side.npc+"了解附近的遗存。"
	return [step.intro,step.text+"调查时可选择等待。","进入"+g.port.NAMES[g.db.sand.origin+i]+"，在青色复原台上放入"+side.subject+"。",step.ending][jobs[i]]

func conclusion():
	return "驼铃挂在井边。下一位赶路的孩子会知道，身后还有人在等他。" if ending==1 else "信装进了驼队的行囊。往后的每一支队伍，都有人留在最后照看小脚印。"
