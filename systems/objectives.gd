extends RefCounted
# The same objective and reward are read by the HUD, route planner,
# logbook and reward receipt. 0–8 retain their historical save IDs.
var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/waypoints.json"))
var stages=[]
var tracked=0
const PAGE=9
const MAIN=0
const LIGHTS=1
const MAIL=2
const MINE=9
const TIDE=10
const CAVE=11
const GEARS=12
const FISH=13
const GARDEN=14
const SANDBAR=15
const VAULT=16
const LEAGUE=17

func count(g):return g.db.d.itinerary.size()
func node(g):return -g.realm.room if g.realm.room else g.zone
func place(g,z):return g.db.d.zones[z].name if z>=0 else g.port.NAMES[-z]
func title(g,i):return g.db.d.itinerary[i].name
func prize(g,i):
	var j=g.db.d.itinerary[i]
	match j.kind:
		"织雨":return g.db.monsoon
		"山友":return g.db.d.rain_jobs[j.ref]
		"钟塔":return g.db.d.quests[j.ref]
		"巡演":return g.db.tour
		"乐友":return g.db.d.credits[j.ref]
		"沙海":return g.db.sand
		"复原":return g.db.d.relics[j.ref]
		"洄游":return g.db.river
		"河岸":return g.db.d.river_jobs[j.ref]
		"云岭":return g.db.rail
		"查线":return g.db.d.railstops[j.ref]
		"邮路":return g.db.mail
		"沿途":return g.db.d.isles[j.ref]
		"旅行":return g.db.d.trails[j.ref]
		"秘境":return g.db.d.discoveries[j.ref]
		"对战":return g.db.d.quests[j.ref]
		"主线","航海":
			var a=g.db.d.voyage[j.ref]
			return {"coins":a.coin,"item":a.item,"amount":a.amount,"xp":a.xp}
	if i==LIGHTS:return g.db.d.atlas[0]
	return g.db.d.errands[j.ref]

func loot(g,i):
	var a=prize(g,i)
	var fields=[]
	if a.coins:fields.append("%d 金币"%a.coins)
	fields.append("%s ×%d"%[g.db.d.items[a.item].name,a.amount])
	if a.xp:fields.append("经验 +%d"%a.xp)
	return "   ".join(fields)

func known(g,id):
	return g.db.form_start[id] in g.records.bonded or (g.db.d.spirits[id].evolve and g.db.form_start[id]+1 in g.records.bonded)

func relic(g,z):
	if z not in g.story.bells and z not in g.story.scores:return [z,"N",g.story.PEOPLE[z-2]+" · 听曲"]
	return [z,"L",g.story.fields[z-2].land]

func tower_floor(g,i):
	var job=prize(g,i)
	if job.condition=="登塔":return g.tower.best
	for floor_id in g.db.d.clockfloors.size():
		if not g.tower.tuned(floor_id):return floor_id
	return g.db.d.clockfloors.size()

func next(g,i):
	if i>=g.db.monsoon.task:return g.monsoon.objective(g,i)
	if g.db.d.itinerary[i].kind=="钟塔":
		var floor_id=tower_floor(g,i)
		if floor_id==g.db.d.clockfloors.size():return []
		return [node(g),"tower","钟塔 %dF · "%(floor_id+1)+g.db.d.clockfloors[floor_id].name,floor_id]
	if i>=g.db.tour.task:return g.tour.objective(g,i)
	if i>=g.db.sand.task:return g.sand.objective(g,i)
	if i>=g.db.river.task:return g.river.objective(g,i)
	if i>=g.db.rail.task:return g.rail.objective(g,i)
	if i>=g.db.mail.task:return g.post.next(g,i)
	var j=g.db.d.itinerary[i]
	match j.kind:
		"旅行":
			var job=g.db.d.trails[j.ref]
			var stage=stages[j.ref]
			if stage>=3:return []
			var z=[job.first,job.second,job.third][stage]
			return [z,"N",g.story.PEOPLE[z-2]]
		"秘境":
			if g.port.has(32<<j.ref):return []
			if i==VAULT and g.port.count_lights()<3:return next(g,LIGHTS)
			return [-6-j.ref,"H","调查微光"]
	match i:
		MAIN:
			if g.story.finished:
				if not g.sea.flags&1:return [-12,"L","点亮北灯"]
				if not g.sea.flags&2:return [-13,"L","点亮北灯"]
				if not g.sea.flags&16:return [-3,"S","向领航员报信"]
				return []
			if not g.badges:
				if g.units.size()<g.db.d.guidance[0].party:return [0,data.start,"草丛收服伙伴"]
				return [0,data.guard[0],g.db.d.guardians[0].name]
			for z in g.story.KEY_ZONES:
				if z==11 and g.badges<2:return [1,data.guard[1],g.db.d.guardians[1].name]
				if z not in g.story.bells:return relic(g,z)
			if 13 not in g.story.bells:return relic(g,13)
			return [13,"L","守夜星龙"]
		LIGHTS:
			for a in [[1,-4,"1"],[2,-4,"2"],[4,-5,"3"],[8,-5,"K"],[16,-3,"L"]]:
				if not g.port.has(a[0]):return [a[1],a[2],g.port.HINTS[a[2]]]
		MAIL:
			if not g.sea.flags&4:return [-12,"Q","取信"]
			if not g.sea.flags&8:return [-13,"Q","取信"]
			if not g.sea.flags&32:return [-3,"S","交付家书"]
		MINE,TIDE,CAVE:
			var bit=1<<(2*j.ref)
			if g.port.survey&(bit*2):return []
			var desk=[[-9,"J","修灯匠"],[-10,"N","测绘员"],[-10,"I","洞穴调查"]][j.ref]
			if not g.port.survey&bit or g.port.progress(g,j.ref)>=2:return desk
			if i==MINE:return [-4,"O","采集晶砂"] if not g.port.survey&64 else [-5,"P","采集蓝晶"]
			if i==TIDE:return [-6,"U","拓印测标"] if not g.port.survey&256 else [-7,"W","拓印测标"]
			for row in g.db.d.caves:
				if not known(g,row.species):return [-row.room,"wild","寻找"+g.db.d.spirits[row.species].name]
		GEARS:
			if g.realm.delivered==1:return [7,"N","送齿轮"]
			if g.realm.delivered<3:return [0,"local0","阿棠"]
		FISH:
			if not g.sea.flags&64:
				for row in g.db.d.ocean:
					if not known(g,row.species):return [-row.room,"F","钓取"+g.db.d.spirits[row.species].name]
				return [-3,"S","交付名册"]
		LEAGUE:
			var candidate=[]
			for zone in g.realm.TRAINERS:
				if zone>=g.db.mail.origin or zone in g.realm.defeated:continue
				var entry=g.realm.TRAINERS[zone]
				if not candidate or entry.level<g.realm.TRAINERS[candidate[0]].level:candidate=[zone,"trainer",entry.npc]
			return candidate
	return []

func summary(g,i):
	var a=next(g,i)
	if a and a[1] is String and a[1]=="tower":return a[2]
	return "已完成" if a.is_empty() else place(g,a[0])+" · "+a[2]

func gate(g,i,a):
	if a.is_empty():return ""
	if a[1] is String and a[1]=="tower":return g.tower.gate(g,a[3])
	if a[0]>=0 and g.db.d.zones[a[0]].badges>g.badges:return "需 %d 枚徽章"%g.db.d.zones[a[0]].badges
	if a[0]>=g.db.mail.origin:
		var issue=g.post.gate(g,a[0])
		if issue:return issue
	if a[0]==-7 and not g.realm.night() and node(g)!=-7:return "等待退潮"
	if i==GEARS and g.realm.delivered==0 and g.realm.night():return "等待天亮"
	return ""

func progress(g,i):
	if i>=g.db.monsoon.task:return g.monsoon.progress(g,i)
	if g.db.d.itinerary[i].kind=="钟塔":
		var job=prize(g,i)
		return [g.Progress.goal(g,job),job.goal]
	if i>=g.db.tour.task:return g.tour.progress(g,i)
	if i>=g.db.sand.task:return g.sand.progress(g,i)
	if i>=g.db.river.task:return g.river.progress(g,i)
	if i>=g.db.rail.task:return g.rail.progress(g,i)
	if i>=g.db.mail.task:return g.post.progress(g,i)
	var j=g.db.d.itinerary[i]
	if j.kind=="旅行":return [stages[j.ref],3]
	if i in [MINE,TIDE,CAVE]:
		var bits=1<<(2*j.ref)
		return [int(bool(g.port.survey&bits))+g.port.progress(g,j.ref)+int(bool(g.port.survey&(bits*2))),4]
	match i:
		MAIN:
			var n=g.badges+int(g.story.finished)+int(bool(g.sea.flags&1))+int(bool(g.sea.flags&2))+int(bool(g.sea.flags&16))
			for z in g.story.KEY_ZONES:n+=int(z in g.story.bells)
			return [n,g.story.KEY_ZONES.size()+6]
		LIGHTS:return [g.port.count_lights()+int(g.port.has(8))+int(g.port.has(16)),5]
		MAIL:return [int(bool(g.sea.flags&4))+int(bool(g.sea.flags&8))+int(bool(g.sea.flags&32)),3]
		GEARS:return [g.realm.delivered,3]
		LEAGUE:return [g.Progress.goal(g,g.db.d.quests[j.ref]),g.db.d.quests[j.ref].goal]
		FISH:
			var found={}
			for row in g.db.d.ocean:
				if known(g,row.species):found[row.species]=1
			return [found.size()+int(bool(g.sea.flags&64)),g.db.d.voyage[j.ref].goal+1]
	return [int(next(g,i).is_empty()),1]

func detail(g,i):
	if i>=g.db.monsoon.task:return g.monsoon.hint(g,i)
	if g.db.d.itinerary[i].kind=="钟塔":
		var job=prize(g,i)
		if g.Progress.goal(g,job)>=job.goal:return job.ending if job.id in g.claimed else "所有楼层已达标。按 E 转到调查委托领取奖励。"
		return g.db.d.itinerary[i].text
	if i>=g.db.tour.task:return g.tour.hint(g,i)
	if i>=g.db.sand.task:return g.sand.hint(g,i)
	if i>=g.db.river.task:return g.river.hint(g,i)
	if i>=g.db.rail.task:return g.rail.hint(g,i)
	if i>=g.db.mail.task:return g.post.task_hint(g,i)
	var j=g.db.d.itinerary[i]
	var p=progress(g,i)
	if j.kind=="旅行":
		var job=g.db.d.trails[j.ref]
		if p[0]==0:return "去"+place(g,job.first)+"找"+g.story.PEOPLE[job.first-2]+"，听听当地需要什么帮助。"
		return [job.intro,job.text,job.ending][p[0]-1]
	if p[0]==p[1]:return j.ending
	if i==MAIN and g.story.finished:return "海峡两边的幼崽还在等信号。点亮帆羽岛和雷礁岛的北灯，回潮灯港报平安。"
	return j.text if p[0] else j.intro
