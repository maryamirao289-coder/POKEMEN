extends RefCounted
var d
var pools={}
var chart={}
var areas={}
var caves={4:[],5:[]}
var rules
func _init():
	d=JSON.parse_string(FileAccess.get_file_as_string("res://data/balance.json"))
	for table in d.values():
		for row in table:
			for k in row:
				if typeof(row[k])==TYPE_FLOAT:row[k]=int(row[k])
	rules=d.rules[0]
	for a in d.matrix:chart[a.source+a.target]=a.percent
	for a in d.learn:
		if not pools.has(a.species):pools[a.species]=[]
		pools[a.species].append(a)
	for pool in pools.values():pool.sort_custom(func(a,b):return a.level<b.level or (a.level==b.level and a.id<b.id))
	for e in d.encounters:
		if not areas.has(e.zone):areas[e.zone]=[]
		areas[e.zone].append(e)
	for e in d.caves:caves[e.room].append(e)
func roll(zone):return weighted(areas[zone])
func weighted(pool):
	var sum=0
	for row in pool:sum+=row.weight
	var target=randi_range(1,sum)
	for row in pool:
		target-=row.weight
		if target<=0:return row
func create(id,lv,uid):
	var u={"id":id,"uid":uid,"lv":lv,"xp":0,"iv":[],"gear":-1,"moves":[],"hp":0}
	for i in 6:u.iv.append(randi_range(0,3))
	reset(u)
	u.moves=known(u).slice(0,4)
	u.hp=stat(u,0)
	return u
func reset(u):
	u.energy=rules.start
	u.state=""
	u.left=0
	u.awake=0
	u.barrier=false
	u.boss=false
func known(u):
	var list=[]
	for row in pools[u.id]:
		if row.level<=u.lv:list.append(row.move)
	return list
func evolved(u):
	return u.lv>=d.spirits[u.id].evolve
func title(u):
	if u.boss and u.id==102:return "流火星龙"
	if u.boss:return "月辉鸮" if u.id==99 else "暮星鸮"
	var s=d.spirits[u.id]
	return s.evolved if evolved(u) else s.name
func types(id):
	var a=d.spirits[id]
	return a.primary+("/"+a.secondary if a.secondary!="-" else "")
func needed(u):
	return roundi(d.growth[u.lv-1].xp*d.spirits[u.id].growth/100.0)
func stat(u,i):
	var s=d.spirits[u.id]
	var lv=d.growth[u.lv-1]
	var n=s[["hp","atk","defense","magic","resist","speed"][i]]
	var bonus=0
	if u.gear>=0 and i in {4:[1],5:[3],6:[2,4],7:[5]}.get(u.gear,[]):bonus=d.items[u.gear].value
	if not i:return 16+roundi(n*0.48)+lv.hp+u.iv[i]+int(evolved(u))*8+int(u.boss)*24
	return 10+roundi(n*0.52)+lv.stat+u.iv[i]+int(evolved(u))*5+bonus
func factor(element,v):
	var s=d.spirits[v.id]
	return clampf(chart.get(element+s.primary,100)*chart.get(element+s.secondary,100)/10000.0,0.6,1.8)
func equip(u,slot,id):
	if id not in known(u) or slot<0 or slot>=4:return false
	var list=u.moves.duplicate()
	var other=list.find(id)
	if other>=0:list[other]=list[slot]
	list[slot]=id
	for mid in list:
		if d.skills[mid].cost==0 and d.skills[mid].power>0:
			u.moves=list
			return true
	return false
func description(m):
	var text={"无":"","眠":"睡眠","灼":"灼伤","毒":"中毒","缓":"减速","麻":"麻痹","破":"破防","弱":"虚弱","盾":"护盾","吸":"吸血","强":"强攻","愈":"回血","净":"净化","速":"加速"}
	return "%s%s %d威 %d%%命中  %d能 %s%s"%[m.element,m.kind,m.power,m.accuracy,m.cost,text[m.effect],str(m.chance)+"%" if m.chance in range(1,100) else ""]
