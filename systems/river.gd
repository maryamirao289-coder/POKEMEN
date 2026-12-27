extends "res://systems/river_jobs.gd"
const STOPS="XNQTWHBOFUVYDIabcuvw"

func crossing(g,z,code):
	for link in g.guide.data.links:
		if int(link[1])<g.db.river.origin or int(link[1])>=g.db.sand.origin:continue
		if z==int(link[0]) and code==link[2]:return [int(link[1]),link[3]]
		if z==int(link[1]) and code==link[3]:return [int(link[0]),link[2]]
	return []

func focus(g):
	var cfg=g.db.river
	if g.zone==cfg.entry:
		var pier=Vector2i(cfg.entry_x,cfg.entry_y)
		if g.pos.distance_to(pier)>1.1 or (g.ui.targeted and g.ui.target!=pier):return []
		return ["乌篷船 · 洄音埠","river","F"]
	var i=g.zone-cfg.origin
	var code=g.post.find(g,false,STOPS)
	var title=""
	match code:
		"X","Y","U","V","D":
			var link=crossing(g,g.zone,code)
			if link:title="乘船 · "+g.db.d.zones[link[0]].name
		"I":title="进入"+g.port.NAMES[g.zone]
		"N":title="守闸 · "+g.db.d.regions[g.zone].npc
		"Q":title="委托 · "+g.db.d.river_jobs[i].npc
		"T":return [("对战" if g.zone not in g.realm.defeated else "切磋" if g.story.finished else "交谈")+" · "+g.realm.TRAINERS[g.zone].npc,"trainer"]
		"W":title=("试演 · " if open(i) else "调水 · ")+g.db.d.fishways[i].name
		"H":title="营地休整"
		"O":title="调查 · "+g.db.d.river_jobs[i].landmark
		"F":title="河钓 · "+g.sea.catch_name(g,g.sea.fish_id(g),g.sea.fishery(g))
		"B":title="空宝箱" if g.zone in g.story.chests else "开启宝箱"
		"a","b","c":
			var item=g.db.d.items[g.db.d.fishways[i].material]
			var left=g.work.remaining(g,item.value-1,code)
			title=item.name+(" · 再走 %d 步"%left if left else " · 采集")
		"u","v","w":title="敲响"+TONES[code]+"石琴"
	return [title,"river",code] if title else []

func sail(g,link):
	if not link:return
	var z=link[0]
	var why=g.post.gate(g,z)
	if why:
		g.msg(why+"    ·    V 旅途第五页")
		return
	var cell=g.post.arrive(g,z,link[1])
	if cell.x<0:
		g.guide.stop()
		g.msg("渡口暂无停船处")
		return
	var first=z not in g.records.visited
	g.zone=z
	g.realm.room=0
	g.pos=cell
	g.face=cell-g.guide.point(g,z,link[1])
	g.steps=0
	g.audio.cue(g,"hop")
	g.leave("抵达 "+g.db.d.zones[z].name+"     ·     G 航图     V 追踪")
	if first and z==g.db.river.origin:
		g.story.talk(g,"洄声水道  ·  逆流的月牙",["船靠到一架静止的水轮边。水里挤满银白色的小鱼，游出去几步，又被急流冲回了原处。","蓝瓦屋外的岑婆正举着一块木楔向你招手。按 V 翻到第五页，可以追踪河岸的故事。"])

func keeper(g,i):
	var row=g.db.d.fishways[i]
	var title=g.db.d.regions[row.zone].npc
	var lines=[]
	for side in g.db.d.river_jobs:
		if side.condition=="捎信" and side.ref==row.zone and jobs[side.id]==1 and not marks[side.id]:
			marks[side.id]=1
			lines.append("雁儿的信？三年前，守泉人把它夹在一根漂木里。你告诉她，婆婆收到了。等鱼群游回来，我去接她。")
	if not i and count(opened)==levels.size() and not returned:
		returned=true
		var gift=g.guide.payout(g,g.db.river.task)
		lines.append_array(["水轮下面，一尾弯月苗从鱼梯最末一级跃回河里，顺着岑婆的木鞋打了个转。","我也盖过手印，同意先关闸护住村子。后来大家都忙着补屋顶，谁也没想起鱼群的归期。明年，我来记。",g.db.d.itinerary[g.db.river.task].ending,"洄游完成，获得 "+gift])
	elif not open(i):
		if not met&(1<<i):
			met|=1<<i
			lines.append(row.intro)
		var goal=target(g,i)
		if goal[1]=="T":
			var t=g.realm.TRAINERS[g.zone]
			lines.append("先通过%s的考验，队伍等级 Lv.%d。带齐伙伴，再到闸边调水。"%[t.npc,t.level])
		else:lines.append("去"+row.name+"边，把水面调到金线。每次只能让相邻的两个水池移动一格水，按 F 可以查看提示。")
	elif not lines:
		lines.append(row.ending if i or not returned else "今天的水车转得好轻快。下一次满月，记得来看刚出生的弯月苗。")
		if not stones&(1<<i):lines.append("河床露出来了。去看看"+g.db.d.river_jobs[i].landmark+"吧，钓台也能用了。")
	g.save_game()
	g.story.talk(g,title,lines)

func finish(g,i,steps):
	var row=g.db.d.fishways[i]
	var ideal=Fishway.distance(row.initial,row.ladder)
	var lines=[]
	var improved=not best[i] or steps<best[i]
	if improved:best[i]=steps
	if not open(i):
		opened|=1<<i
		levels[i]=row.ladder
		turns[i]=steps
		rebuild(g,row.zone)
		flow_at=g.t
		flow_zone=row.zone
		var gift=g.Progress.deliver(g,g.db.d.regions[row.zone])
		lines=[row.ending,"退水后，沿浅滩可找到鱼碑、钓台和宝箱。获得 "+gift]
	else:g.audio.cue(g,"chime")
	var report="本次 %d 步    纪录 %d 步    最少 %d 步"%[steps,best[i],ideal]
	if steps==ideal:report+="。水流一气呵成！"
	elif improved:report+="。下次还能少走 %d 步。"%(steps-ideal)
	lines.append(report)
	if not returned and not pool.replay:lines.append("鱼梯  %d / %d    ·    "%[count(opened),levels.size()]+g.guide.summary(g,g.db.river.task))
	g.save_game()
	g.story.talk(g,row.name+" · "+("试演完成" if pool.replay else "鱼梯接通"),lines)

func activate(g,code):
	if code=="I":g.post.travel(g,-g.zone,"X");return
	var cfg=g.db.river
	var z=g.zone
	if z==cfg.entry or code in ["X","Y","U","D","V"]:
		sail(g,crossing(g,z,code))
		return
	var i=z-cfg.origin
	if code in ["B","F","O"] and not open(i):
		g.msg("调好水闸后，这片河床会露出水面。")
		return
	match code:
		"N":keeper(g,i)
		"Q":converse(g,i)
		"W":
			if not met&(1<<i):
				g.msg("先去见"+g.db.d.regions[z].npc+"，了解闸门的情况。")
			elif g.db.d.fishways[i].duel and z not in g.realm.defeated:
				g.msg("调水前，先通过"+g.realm.TRAINERS[z].npc+"的考验。")
			else:pool.begin(g,i)
		"H","B":g.story.interact(g,code)
		"a","b","c":g.work.harvest(g,g.db.d.isles.size()+i,code)
		"O":clue(g,i)
		"u","v","w":chime(g,i,code)
		"F":
			var dest=g.guide.destination
			if dest.size()==4 and dest[0]==z and dest[1]=="F":
				if not g.realm.matches(z,dest[3],g.realm.day,g.realm.minutes):ask(g,"watch",dest[3])
				else:g.sea.interact(g,"F")
			elif jobs[i]==1 and g.db.d.river_jobs[i].condition=="轮值" and fishing[i]==(2 if g.realm.night() else 1):
				ask(g,"watch","白天" if g.realm.night() else "夜晚")
			else:g.sea.interact(g,"F")
