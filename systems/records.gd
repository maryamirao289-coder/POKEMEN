extends RefCounted
# Family IDs are the stable battle/learn-table keys. The atlas uses a separate,
# 1-based form number so the pre-evolution stays recorded after an evolution.
var seen={}
var bonded={}
var visited={}
var seconds=0.0
var battles=0
var wins=0
var catches=0
var steps=0
var fishing=0
var nest=-1
var nest_start=0
var tracker=-1
var pin=-1
var formations=[]

func observe(g,u,own=false):
	if u.get("boss",false) and u.id in g.db.guardians:return
	var num=g.db.number(u)
	seen[num]=true
	if own:bonded[num]=true

func sync(g):
	visited[g.guide.node(g)]=true
	for u in g.units:
		u.species=g.db.number(u)
		observe(g,u,true)

func serialize(g):
	sync(g)
	return {
		"seen":seen.keys(),"bonded":bonded.keys(),"visited":visited.keys(),
		"seconds":int(seconds),"battles":battles,"wins":wins,"catches":catches,
		"steps":steps,"fishing":fishing,"nest":nest,"nest_start":nest_start,"tracker":tracker,"pin":pin,"formations":formations.duplicate(true)
	}

func restore(g,data):
	for n in data.get("seen",[]):seen[n]=true
	for n in data.get("bonded",[]):bonded[n]=true;seen[n]=true
	for z in data.get("visited",[]):visited[z]=true
	for k in ["seconds","battles","wins","catches","steps","fishing","nest","nest_start","tracker","pin"]:
		if data.has(k):set(k,data[k])
	formations=data.get("formations",[]).duplicate(true)
	sync(g)

func clock_text():return "%02d:%02d"%[int(seconds)/3600,int(seconds/60.0)%60]

func family_count(db):
	var families={}
	for form in bonded:families[db.dex[form-1].family]=true
	return families.size()

func status(form):
	if form in bonded:return "已收录"
	return "已遇见" if form in seen else "未发现"
