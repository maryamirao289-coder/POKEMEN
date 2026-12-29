extends RefCounted
# Sequential lights and independent resident requests use separate progress.
var lamps=preload("res://systems/lamps.gd").new()
var stamps=0
var delivered=false
var met=false
var jobs=[]
var marks=[]
var lenses=[]
var letters=[]
var orders=0
var ordered=[]
var start_ms=0.0
var hits=0
var catch_time=0.0
var modal=""
var chimes=""
const STOPS="NQHLTXYDBOIabcuvw"
const INDOORS="JWUZXGD"
const BELL_NAMES={"u":"木铃","v":"铜铃","w":"石铃"}
const CLOSED=Rect2(359,50,57,25)
const CONFIRM=Rect2(81,175,151,26)
const ACTION=Rect2(246,175,151,26)
func setup(db):
	chimes=db.d.signals[0].tune
	stamps=0
	orders=0
	letters=[]
	ordered.resize(db.d.isles.size())
	ordered.fill(0)
	modal=""
	delivered=false
	met=false
	jobs.resize(db.d.isles.size())
	marks.resize(db.d.isles.size())
	jobs.fill(0)
	marks.fill(0)
	lenses=db.d.lenses.map(func(row):return row.roster)

func gate(g,zone,fast=false):
	if zone<0 or zone>=g.db.d.zones.size():return "没有这条航线"
	var z=g.db.d.zones[zone]
	if z.badges>g.badges:return "需 %d 枚徽章，完成守护者试炼后再来"%z.badges
	if zone<g.db.mail.origin:return ""
	if zone>=g.db.monsoon.origin:return g.monsoon.gate(g,zone,fast)
	if zone>=g.db.tour.origin:return g.tour.gate(g,zone,fast)
	if zone>=g.db.sand.origin:return g.sand.gate(g,zone,fast)
	if zone>=g.db.river.origin:return g.river.gate(g,zone,fast)
	if zone>=g.db.rail.origin:return g.rail.gate(g,zone,fast)
	var index=zone-g.db.mail.origin
	if index>stamps:return "先点亮"+g.db.d.isles[stamps].name
	if g.db.d.isles[index].home and not (g.sea.flags&g.db.d.survey[0].flag):return "先完成风铃归湾主线"
	if fast and zone not in g.records.visited:return "首次到访须乘渡船，按 G 导航"
	return ""

func serialize():
	return {"stamps":stamps,"delivered":delivered,"met":met,"jobs":jobs,"marks":marks,
		"lenses":lenses,"letters":letters,"orders":orders,"ordered":ordered}

func restore(data):
	stamps=data.stamps
	delivered=data.delivered
	met=data.met
	jobs=data.jobs.duplicate()
	marks=data.marks.duplicate()
	lenses=data.lenses.duplicate()
	letters=data.letters.duplicate()
	orders=data.orders
	ordered=data.ordered.duplicate()
	modal=""

func route(g):
	if delivered:return []
	var db=g.db
	if stamps==db.d.isles.size():return [-3,"R","把回信交给阿弥"]
	var a=db.d.isles[stamps]
	if gate(g,a.zone):
		var required=g.guide.next(g,g.guide.MAIN)
		if required.size():return required
	if not met:return [a.zone,"N",db.d.regions[a.zone].npc]
	if a.duel and a.zone not in g.realm.defeated:return [a.zone,"trainer",g.realm.TRAINERS[a.zone].npc]
	return [a.zone,"L","校准"+a.name]

func count_bits(mask):
	var n=0
	for i in 3:n+=int(bool(mask&(1<<i)))
	return n

func task_amount(g,index):
	var a=g.db.d.isles[index]
	match a.condition:
		"寻鸭":return count_bits(marks[index])
		"送物":return mini(g.bag[a.ref],a.goal)
		"结缘":return int(g.guide.known(g,a.ref))
	return marks[index]

func progress(g,i):
	if i==g.db.mail.task:return [stamps+int(delivered),g.db.d.isles.size()+1]
	var index=g.db.d.itinerary[i].ref
	var total=g.db.d.isles[index].goal+2
	if jobs[index]==0:return [0,total]
	if jobs[index]==2:return [total,total]
	return [1+task_amount(g,index),total]

func next(g,i):
	if i==g.db.mail.task:return route(g)
	var index=g.db.d.itinerary[i].ref
	if jobs[index]==2:return []
	var a=g.db.d.isles[index]
	var z=a.zone
	if gate(g,z):return route(g)
	if jobs[index]==0 or task_amount(g,index)>=a.goal:return [z,"Q",a.npc]
	match a.condition:
		"寻鸭":
			for j in 3:
				if not marks[index]&(1<<j):return [z,"uvw"[j],"找回小鸭"]
		"雨":return [z,"u","雨中听声"]
		"校铃":
			var code=chimes[marks[index]]
			return [z,code,"敲响"+BELL_NAMES[code]]
		"送物":
			return [-z,"W","制作"+g.db.d.items[a.ref].name]
		"结缘":
			var center=g.guide.point(g,z,"Q")
			var best=INF
			var nearest=Vector2i.ZERO
			for y in g.realm.SIZE.y:
				for x in g.realm.SIZE.x:
					var p=Vector2i(x,y)
					if g.realm.ground(z,p)!="g":continue
					if p.distance_squared_to(center)<best:
						best=p.distance_squared_to(center)
						nearest=p
			return [z,[nearest.x,nearest.y],"寻找"+g.db.d.spirits[a.ref].name]
		"回信":return [a.ref,"N","送出红叶"]
		"潜捞":return [z,"u","打捞铃舌"]
		"夜晚":
			if stamps<=index:return route(g)
			return [z,"u","夜间观星"]
	return []

func task_hint(g,i):
	var text=g.db.d.itinerary[i]
	if i==g.db.mail.task:
		if delivered:return text.ending
		if stamps==g.db.d.isles.size():return "八座信灯都已复明。前往潮灯港西渡口，带回岬角的回信。"
		var a=g.db.d.isles[stamps]
		if gate(g,a.zone):return gate(g,a.zone)+"。跟随下方指引完成主线的下一步。"
		if met:return a.text
		return text.text if not stamps else "从"+g.guide.place(g,a.zone-1)+"东岸乘船，前往"+g.guide.place(g,a.zone)+"。"
	var side=g.db.d.isles[text.ref]
	if jobs[text.ref]==2:return text.ending
	if gate(g,side.zone):return "先沿候风邮路前往"+g.guide.place(g,side.zone)+"。下方指引会带你去尚未完成的路段。"
	if not jobs[text.ref]:return text.intro
	if task_amount(g,text.ref)>=side.goal:return "准备好了，回去找"+side.npc+"交付。"
	return text.text

func today(g,index):
	var station=g.db.d.stations[index]
	var id=station.first if (g.realm.day+index)%2 else station.second
	return g.db.d.recipes[id]

func arrive(g,z,code):
	var p=g.guide.point(g,z,code)
	var order=[Vector2i.DOWN,Vector2i.UP,Vector2i.RIGHT,Vector2i.LEFT]
	if code=="X" and z>=0:order=[Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT]
	if code=="Y":order=[Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT]
	for d in order:
		var cell=p+d
		var tile=g.port.tile(-z,cell) if z<0 else g.realm.ground(z,cell)
		if tile in ["p",".","=",":"]:return cell
	if code=="H":
		for d in order:
			if g.realm.ground(z,p+d)=="g":return p+d
	return Vector2i(-1,-1)
