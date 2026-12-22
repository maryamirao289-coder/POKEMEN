extends SceneTree
const SCHEMA={
  "atlas":"id,zoom_step,zoom_max,pan_step,receipt_ms,coins,item,amount",
  "trails":"id,name,first,second,third,coins,item,amount,intro,text,ending",
  "guidance":"id,grass_cost,road_cost,party,hub_x,hub_y,field_x,field_y",
  "exploration":"id,rain,fog,step_ms,coins,fade_ms",
  "rarity":"id,name,weight",
  "spirits": "id,name,evolved,primary,secondary,shape,role,hp,atk,defense,magic,resist,speed,growth,evolve",
  "skills": "id,name,element,kind,power,accuracy,priority,cost,effect,chance",
  "learn": "id,species,move,level",
  "matrix": "id,source,target,percent",
  "zones": "id,name,element,rate,badges",
  "encounters": "id,zone,species,weight,low,high",
  "ocean":"id,room,species,low,high,wait_ms,bite_ms",
  "navigation":"id,slots,bait,stew",
  "voyage":"id,coin,item,amount,goal",
  "caves": "id,room,species,weight,low,high",
  "growth": "id,xp,hp,stat",
  "items": "id,name,price,sell,effect,value",
  "quests": "id,npc,condition,goal,coins,item,amount,text,intro,ending",
  "rules": "id,energy_max,start,critical,crit_power,stab,max_party,wild_coins,boss_coins"
}
const TEXT=["name","evolved","primary","secondary","shape","role","element","kind","effect","source","target","npc","condition","text","intro","ending"]
var db={}
func build():
	for key in SCHEMA:
		var f=FileAccess.open("res://design/"+key+".csv",FileAccess.READ)
		if not f:return key+" missing"
		var head=f.get_csv_line()
		head[0]=head[0].trim_prefix("\ufeff")
		if ",".join(head)!=SCHEMA[key]:return key+" 表头错误"
		var rows=[]
		var names=[]
		while not f.eof_reached():
			var line=f.get_csv_line()
			if line.size()==1 and line[0]=="":continue
			var loc=key+" line "+str(rows.size()+2)
			if line.size()!=head.size():return loc+" 列数不符"
			var row={}
			for i in head.size():
				var v=line[i].strip_edges()
				if v.is_empty():return loc+" 空字段"
				if head[i] in TEXT:row[head[i]]=v
				elif v.is_valid_int() and int(v)>=0 and int(v)<=9999:row[head[i]]=int(v)
				else:return loc+" "+head[i]+" 数值不合法"
			if row.has("name"):
				if row.name in names:return loc+" 重名"
				names.append(row.name)
			rows.append(row)
		rows.sort_custom(func(a,b):return a.id<b.id)
		for i in rows.size():
			if rows[i].id!=i+int(key=="growth"):return key+" ID 不连续或重复"
		db[key]=rows
	for k in {"spirits":113,"skills":132,"zones":14,"growth":15,"rules":1,"matrix":144,"items":10,"quests":7}:
		if db[k].size()!={"spirits":113,"skills":132,"zones":14,"growth":15,"rules":1,"matrix":144,"items":10,"quests":7}[k]:return k+" 记录数不符"
	var types="草火水雷岩风冰毒钢光影星"
	var r=db.rules[0]
	if r.energy_max<1 or r.start>r.energy_max or r.max_party<1 or r.max_party>6 or r.critical>100:return "rules"
	var pairs={}
	for a in db.matrix:
		if a.source not in types or a.target not in types or pairs.has(a.source+a.target) or a.percent<40 or a.percent>200:return "matrix "+str(a.id)
		pairs[a.source+a.target]=1
	for m in db.skills:
		if (m.element not in types and m.element!="无") or m.kind not in ["物","特"] or m.accuracy not in range(1,101) or m.cost>r.energy_max or m.chance>100 or m.effect not in "无眠灼缓麻毒吸盾破弱强速愈净":return "skills "+str(m.id)
	var pools={}
	var count={}
	for a in db.learn:
		if a.species>=db.spirits.size() or a.move>=db.skills.size() or a.level<1 or a.level>15:return "learn "+str(a.id)
		if not pools.has(a.species):pools[a.species]={}
		var s=db.spirits[a.species]
		if pools[a.species].has(a.move) or db.skills[a.move].element not in ["无",s.primary,s.secondary]:return "重复或不匹配 "+str(a.id)
		pools[a.species][a.move]=a.level
		count[a.move]=count.get(a.move,0)+1
	for m in db.skills:
		if count.get(m.id,0)<2 or count[m.id]>=db.spirits.size():return "技能分配 "+m.name
	for s in db.spirits:
		if s.primary not in types or (s.secondary!="-" and s.secondary not in types) or s.evolve<2 or s.evolve>15 or s.growth<1 or not pools.has(s.id):return s.name
		var free=false
		var initial=0
		for id in pools[s.id]:
			if pools[s.id][id]==1:
				initial+=1
				if not db.skills[id].cost and db.skills[id].power:free=true
		if not free or initial!=4 or pools[s.id].size()<5:return "初始技能 "+s.name
	var seen={}
	var zones={}
	for a in db.encounters:
		if a.species>=db.spirits.size() or a.zone>=db.zones.size() or not a.weight or a.low<1 or a.high>15 or a.low>a.high:return "encounters "+str(a.id)
		seen[a.species]=1
		zones[a.zone]=1
	var totals={4:0,5:0}
	for a in db.caves:
		if a.room not in totals or a.species>=db.spirits.size() or a.species not in [108,109,110] or not a.weight or a.low<1 or a.high>15 or a.low>a.high:return "caves "+str(a.id)
		totals[a.room]+=a.weight
		seen[a.species]=1
	for a in db.encounters:
		if a.species>=108:return "洞穴精灵不能出现在地表"
	if totals[4]!=100 or totals[5]!=100:return "洞穴权重"
	if db.ocean.size()!=3 or db.voyage.size()!=3:return "航海表缺失"
	for a in db.ocean:
		if a.room!=11+a.id or a.species not in [111,112] or a.low<1 or a.high>15 or a.low>a.high or not a.wait_ms or not a.bite_ms:return "钓点"
		seen[a.species]=1
	if db.navigation.size()!=1:return "导航表"
	var nav=db.navigation[0]
	if nav.slots not in range(1,4) or nav.bait>=db.items.size() or nav.stew>=db.items.size():return "存档或道具配置"
	for a in db.voyage:
		if a.item>=db.items.size() or not a.amount or a.goal not in [1,2]:return "航海参数"
	if seen.size()!=db.spirits.size() or zones.size()!=db.zones.size():return "分布缺失"
	if db.exploration.size()!=1 or not db.exploration[0].fade_ms or not db.exploration[0].step_ms or db.rarity.size()!=4:return "探索配置"
	var last=0
	for tier in db.rarity:
		if tier.weight<=last:return "稀有度必须递增"
		last=tier.weight
	if last!=100:return "稀有度上限"
	for z in db.zones:
		var total=0
		for row in db.encounters:
			if row.zone==z.id:total+=row.weight
		if total!=100:return z.name+"权重和必须为100"
		if not z.rate or z.rate>100 or z.badges>2:return z.name
	for a in db.items:
		if a.sell>=a.price or a.value<=0:return a.name
	if db.guidance.size()!=1 or db.trails.is_empty() or db.atlas.size()!=1:return "导航表"
	var chart=db.atlas[0]
	if not chart.zoom_step or chart.zoom_max<=100 or not chart.pan_step or not chart.receipt_ms or chart.item>=db.items.size() or not chart.amount:return "世界地图"
	var guide=db.guidance[0]
	if guide.road_cost<1 or guide.grass_cost<guide.road_cost or guide.party<1 or guide.party>r.max_party or maxi(guide.hub_x,guide.field_x)>=30 or maxi(guide.hub_y,guide.field_y)>=17:return "导航参数"
	for job in db.trails:
		if job.item>=db.items.size() or not job.amount:return job.name
		for z in [job.first,job.second,job.third]:
			if z<2 or z>=db.zones.size():return job.name+" 地区"
	for a in db.quests:
		if a.item>=db.items.size() or a.condition not in ["徽章","进化","物种"]:return a.npc
	for a in db.growth:
		if (a.xp==0)!=(a.id==15):return "growth"
	return ""
func _initialize():
	var err=build()
	if err:
		printerr(err)
		quit(1)
		return
	var out=ProjectSettings.globalize_path("res://data/balance.json")
	var data=JSON.stringify(db)
	if "--check" in OS.get_cmdline_user_args():
		if FileAccess.get_file_as_string(out)!=data:
			quit(1)
			return
	else:
		var f=FileAccess.open(out+".tmp",FileAccess.WRITE)
		if not f:
			quit(1)
			return
		f.store_string(data)
		f.flush()
		var ok=f.get_error()==OK
		f.close()
		if not ok or DirAccess.rename_absolute(out+".tmp",out)!=OK:
			quit(1)
			return
	print("PASS ",db.spirits.size()," species / ",db.skills.size()," skills / ",db.learn.size()," links")
	quit(0)
