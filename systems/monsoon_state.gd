extends RefCounted
# Each branch stays independent until the next confluence. Drafts are
# separate from quest flags, even if the final step has been drawn.
const Weave=preload("res://systems/weave.gd")
const Flags=preload("res://systems/tour_state.gd")
var met=0
var woven=0
var master=0
var ending=0
var order=[]
var jobs=[]
var drafts=[]
var page=0

func setup(db):
	met=0
	woven=0
	master=0
	ending=0
	page=0
	order=[]
	jobs=[]
	for row in db.d.slopes:jobs.append(0)
	drafts=db.d.weaves.map(func(row):return Weave.initial(row))

func serialize():
	return {"met":met,"woven":woven,"master":master,"ending":ending,"order":order.duplicate(),"jobs":jobs.duplicate(),"drafts":drafts.duplicate(true)}

func restore(db,state):
	setup(db)
	if state:
		for key in serialize():
			var value=state[key]
			set(key,value.duplicate(true) if value is Array else value)

static func count(mask):return Flags.count(mask)
func open(i):return bool(woven&(1<<i))
func expert(i):return bool(master&(1<<i))
func bonded(g,i):return g.guide.known(g,g.db.d.slopes[i].family+7)

static func valid(db,a):
	var state=a.get("monsoon")
	var n=db.d.slopes.size()
	if not state is Dictionary or not a.get("chests") is Array:return false
	for key in ["met","woven","master"]:
		if not state.get(key) is int or state[key]<0 or state[key]>=(1<<n):return false
	if state.woven&~state.met or state.master&~state.woven:return false
	if not state.get("ending") is int or state.ending not in [0,1,2] or (state.ending and count(state.woven)!=n):return false
	if not state.get("order") is Array or state.order.size()!=count(state.woven):return false
	var unlocked=0
	for index in state.order:
		if not index is int or index<0 or index>=n or unlocked&(1<<index):return false
		var need=db.d.slopes[index].needs
		if (need&unlocked)!=need:return false
		unlocked|=1<<index
	if unlocked!=state.woven:return false
	if not state.get("jobs") is Array or state.jobs.size()!=n or not state.get("drafts") is Array or state.drafts.size()!=2*n:return false
	var seen=a.records.get("visited",[])
	var defeated=a.realm.defeated
	var owned=a.records.get("bonded",[])
	var south=0
	var watched=0
	for id in db.south_families:
		var first=db.form_start[id]
		if first in owned or db.d.spirits[id].evolve and first+1 in owned:
			south+=1
			if id in db.watchers:
				watched+=1
				if state.jobs[db.watchers[id]]!=3:return false
	for v in db.d.slopes:
		var i=v.id
		var bit=1<<i
		var step=state.jobs[i]
		if not step is int or step not in [0,1,2,3] or (step and not (state.woven&bit)):return false
		var access=(state.woven&v.needs)==v.needs and a.badges>=db.d.zones[v.zone].badges
		if not access and (a.zone==v.zone or v.zone in seen or -v.zone in seen or state.met&bit or v.zone in defeated or v.zone in a.chests):return false
		if (state.woven&bit) and v.duel and v.zone not in defeated:return false
		if step>=2:
			var job=db.d.rain_jobs[i]
			match job.condition:
				"馆印":
					if not a.get("exhibits") is Array or a.exhibits.size()!=db.d.exhibits.size() or a.exhibits[v.zone-db.rail.origin]!=preload("res://systems/museum.gd").SEALED:return false
				"精绣":
					if not state.master&bit:return false
				"手艺":
					if db.by_product[job.product].id not in a.work.made:return false
		for id in [i,i+n]:
			var draft=state.drafts[id]
			var piece=db.d.weaves[id]
			if Weave.issue(piece,draft):return false
			if draft!=Weave.initial(piece):
				var complete=(state.woven if id<n else state.master)&bit
				if complete or not state.met&bit or (id>=n and not state.woven&bit) or (v.duel and v.zone not in defeated):return false
	for id in a.claimed:
		var task=db.d.quests[id]
		var done=task.goal
		match task.condition:
			"织路":done=count(state.woven)
			"精绣":done=count(state.master)
			"山友":done=state.jobs.count(3)
			"南麓":done=south
			"候友":done=watched
			"南印":done=defeated.filter(func(z):return z>=db.monsoon.origin).size()
			"登塔":done=a.get("tower",{}).get("best",0)
			"调律":done=a.get("tower",{}).get("choices",[]).filter(func(p):return p>0).size()
		if done<task.goal:return false
	return true

func missing(g,index):
	for v in g.db.d.slopes:
		if g.db.d.slopes[index].needs&(1<<v.id) and not open(v.id):return missing(g,v.id)
	return index

func gate(g,z,fast):
	var i=z-g.db.monsoon.origin
	var need=missing(g,i)
	if i!=need:return "先接通"+g.db.d.slopes[need].name+"的兽径"
	if fast and z not in g.records.visited:return "首次需从竹溪林登筏，按 G 导航"
	return ""

func target(g,i):
	var r=g.db.d.slopes[missing(g,i)]
	if not met&(1<<r.id):return [r.zone,"N",g.db.d.regions[r.zone].npc]
	if r.duel and r.zone not in g.realm.defeated:return [r.zone,"T",g.realm.TRAINERS[r.zone].npc]
	return [r.zone,"W","织径 · "+r.landmark]

func route(g):
	if ending:return []
	var start=g.db.monsoon.origin
	if g.zone>=start and not open(g.zone-start):return target(g,g.zone-start)
	for v in g.db.d.slopes:
		if not open(v.id):return target(g,v.id)
	return [g.db.d.slopes.back().zone,"N","找云娘决定放雨时机"]

func pickup(g,material,amount):
	if g.bag[material]>=amount:return []
	var n=g.db.d.items[material].value-1
	for code in g.work.BEDS:
		if not g.work.remaining(g,n,code):return [g.db.sources[n].zone,code,"采集"+g.db.d.items[material].name]
	return []

func objective(g,id):
	if id==g.db.monsoon.task:return route(g)
	var i=g.db.d.itinerary[id].ref
	var v=g.db.d.slopes[i]
	var job=g.db.d.rain_jobs[i]
	if jobs[i]==3:return []
	if not open(i):return target(g,i)
	# When proof is already in hand, accepting and handing in happen at
	# the same spot. Distinguish the stages for navigation’s loop guard.
	if not jobs[i]:return [v.zone,"Q","接取 · "+job.npc]
	var back=[v.zone,"Q","交付 · "+job.npc]
	if jobs[i]==2:return back
	match job.condition:
		"送物":
			var source=pickup(g,job.product,job.goal)
			return source if source else back
		"手艺":
			var recipe=g.db.by_product[job.product]
			if recipe.id not in g.work.made or g.bag[job.product]<job.goal:
				for pair in [[recipe.first,recipe.cost_a],[recipe.second,recipe.cost_b]]:
					var source=pickup(g,pair[0],pair[1])
					if source:return source
				return [v.zone,"Q","找"+job.npc+"打开配方"]
			return back
		"精绣":
			if not expert(i):return [-v.zone,"D","馆内进阶织样"]
			return back
		"馆印":
			var m=v.zone-g.db.rail.origin
			if not g.museum.done(m):return [-v.zone,g.museum.target(m),"馆内取证"]
			return back
	return [v.zone,"O",job.landmark]

func progress(g,id):
	if id==g.db.monsoon.task:return [count(woven)+int(ending>0),jobs.size()+1]
	var i=g.db.d.itinerary[id].ref
	return [int(open(i))+jobs[i],4]

func hint(g,id):
	var row=g.db.d.itinerary[id]
	if id==g.db.monsoon.task:
		if ending:return conclusion(g)
		var action=route(g)
		if g.db.d.zones[action[0]].badges>g.badges:return "先追踪第一页的风铃归湾，取得下一枚徽章。"
		if not met:return "从竹溪林古铃南侧的竹筏前往青篁渡。和阿箬谈谈，再去岸边的浮竹标。"
		if count(woven)==jobs.size():return "幼兽全都到齐了。回到归羽峰，找云娘决定何时放雨。"
		var v=g.db.d.slopes[action[0]-g.db.monsoon.origin]
		if action[1]=="N":return v.intro
		if action[1]=="T":return "先通过"+action[2]+"的对战考核。"
		return "调查"+v.landmark+"，按给定的步数接好同色线头。Tab 换线，F 指出下一步。"
	var i=row.ref
	var v=g.db.d.slopes[i]
	var job=g.db.d.rain_jobs[i]
	if not open(i):return "先接通"+v.name+"的兽径，再找"+job.npc+"。"
	if not jobs[i]:return row.intro
	if jobs[i]==3:return row.ending+" "+watch_hint(g,i)
	if jobs[i]==2:return "把线索带回去，交给"+job.npc+"。"
	if job.condition in ["手艺","送物","精绣","馆印"]:return row.text+" "+job.hint
	return row.text+" 在当地可直接等到合适的时机。"

func watch_hint(g,i):
	var v=g.db.d.slopes[i]
	var name=g.db.d.spirits[v.family+7].name
	if bonded(g,i):return "已和"+name+"一家结缘。"
	return v.condition+"时，在"+v.name+"的望镜寻找"+name+"。"

func conclusion(g):
	var r=g.db.d.slopes.back()
	return r.day_letter if ending==1 else r.night_letter
