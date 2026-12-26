extends RefCounted
const Fishway=preload("res://systems/fishway.gd")
var met=0
var opened=0
var stones=0
var returned=false
var levels=[]
var turns=[]
var best=[]
var jobs=[]
var marks=[]
var fishing=[]
var pool=Fishway.new()
var flow_at=-1.0
var flow_zone=-1
var page=0

func setup(db):
	page=0
	met=0
	opened=0
	stones=0
	returned=false
	flow_zone=-1
	flow_at=-1.0
	levels=db.d.fishways.map(func(s):return s.initial)
	for key in ["turns","best","jobs","marks","fishing"]:
		var list=[]
		list.resize(levels.size())
		list.fill(0)
		set(key,list)

func serialize():
	return {"met":met,"opened":opened,"stones":stones,"returned":returned,
		"levels":levels,"turns":turns,"best":best,"jobs":jobs,"marks":marks,"fishing":fishing}

func restore(g,data):
	var previous=opened
	setup(g.db)
	if data:
		for key in serialize():
			var value=data[key]
			set(key,value.duplicate() if value is Array else value)
	for i in levels.size():
		if (previous^opened)&(1<<i):rebuild(g,g.db.river.origin+i)

func rebuild(g,z):
	g.realm.ground_map[z]=g.World.build_grid(g,z)
	g.ui.navigator.invalidate(z)
	g.canvas.overworld.areas.erase(z)
	g.canvas.overworld.textures.erase(z)
	g.canvas.hud.regions.erase(z)
	g.canvas.charts.atlas.erase(z)

func open(i):return bool(opened&(1<<i))
func count(mask):
	var n=0
	for i in levels.size():n+=int(bool(mask&(1<<i)))
	return n

func fishing_count():
	var n=0
	for mask in fishing:n+=int(bool(mask&1))+int(bool(mask&2))
	return n

func perfect(g):
	var n=0
	for r in g.db.d.fishways:
		if best[r.id]==Fishway.distance(r.initial,r.ladder):n+=1
	return n

# Check the recorded level, not the level of the slot currently on screen.
# A replay never floods a restored side channel or pays its reward twice.
static func valid(db,a):
	var s=a.get("river")
	var count=db.d.fishways.size()
	if not s is Dictionary or not s.get("returned") is bool:return false
	for key in ["met","opened","stones"]:
		if not s.get(key) is int or s[key]<0 or s[key]>=(1<<count):return false
	if s.opened&~s.met or s.stones&~s.opened or (s.returned and s.opened!=(1<<count)-1):return false
	for key in ["levels","turns","best","jobs","marks","fishing"]:
		if not s.get(key) is Array or s[key].size()!=count:return false
	for r in db.d.fishways:
		var i=r.id
		var bit=1<<i
		var h=s.levels[i]
		if not Fishway.valid_level(h,db.river.height) or h.length()!=r.initial.length() or Fishway.volume(h)!=Fishway.volume(r.initial):return false
		for key in ["turns","best","jobs","marks","fishing"]:
			if not s[key][i] is int or s[key][i]<0 or s[key][i]>2147483647:return false
		var stage=s.jobs[i]
		var tick=s.marks[i]
		var side=db.d.river_jobs[i]
		var complete=bool(s.opened&bit)
		var used=bool(s.met&bit) or stage or a.zone==r.zone or r.zone in a.realm.defeated
		if used and ((s.opened&r.needs)!=r.needs or a.badges<db.d.zones[r.zone].badges):return false
		var moves=Fishway.distance(r.initial,h)
		if s.turns[i]<moves or (s.turns[i]-moves)%2 or bool(s.best[i])!=complete or (h==r.ladder)!=complete:return false
		if not s.met&bit and s.turns[i]:return false
		if s.turns[i] and r.duel and r.zone not in a.realm.defeated:return false
		if complete and (s.best[i]<moves or s.best[i]>s.turns[i] or (s.best[i]-moves)%2):return false
		if stage>2 or tick>side.goal or (tick and not stage) or s.fishing[i]>3 or (s.fishing[i] and not complete):return false
		if side.condition in ["送物","轮值"]:
			if tick or (stage==2 and side.condition=="轮值" and s.fishing[i]!=3):return false
		elif stage==2 and tick!=side.goal:return false
		if tick and side.condition in ["风","夜晚","拓碑"] and not s.stones&bit:return false
	return true
