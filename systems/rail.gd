extends RefCounted
# Only the next unfinished line section can be signed off. Trainer progress
# remains in the ordinary trainer ledger, even when challenged ahead of time.
var stops=0
var stage=0
var returned=false

func serialize():return {"stops":stops,"stage":stage,"returned":returned}

func restore(data):
	stops=data.get("stops",0)
	stage=data.get("stage",0)
	returned=data.get("returned",false)

static func valid(db,a):
	var s=a.get("rail",{})
	if not s is Dictionary:return false
	var count=db.d.railstops.size()
	var n=s.get("stops",0)
	var state=s.get("stage",0)
	if not n is int or n<0 or n>count or not state is int or state not in range(4):return false
	if not s.get("returned",false) is bool or (s.get("returned",false) and n!=count):return false
	if n==count and state:return false
	if a.zone>=db.rail.origin and a.zone<db.river.origin and (a.zone-db.rail.origin>n or a.badges<db.d.zones[a.zone].badges):return false
	for i in n:
		var r=db.d.railstops[i]
		if r.duel and r.zone not in a.realm.defeated:return false
	return true

func gate(g,z,fast):
	var i=z-g.db.rail.origin
	if i>stops:return "先完成"+g.db.d.railstops[stops].name+"查线"
	if fast and z not in g.records.visited:return "首次到站需乘车，按 G 导航"
	return ""

func objective(g,id):
	var start=g.db.rail.task
	if id>start and id-start-1<stops:return []
	if stops==g.db.d.railstops.size():
		return [] if returned else [g.db.rail.entry,"R","交还签收票"]
	var a=g.db.d.railstops[stops]
	var z=a.zone
	match stage:
		1:return [z,"O",a.landmark]
		2:return [z,"Q",a.npc]
		3:
			if a.duel and z not in g.realm.defeated:return [z,"T",g.realm.TRAINERS[z].npc]
	return [z,"N",g.db.d.regions[z].npc]

func progress(g,id):
	if id==g.db.rail.task:return [stops+int(returned),g.db.d.railstops.size()+1]
	var i=id-g.db.rail.task-1
	var a=g.db.d.railstops[i]
	var count=4+a.duel
	if i<stops:return [count,count]
	if i>stops:return [0,count]
	return [stage+int(a.duel and a.zone in g.realm.defeated and stage==3),count]

func hint(g,id):
	var a=g.db.d.itinerary[id]
	if id==g.db.rail.task:return a.ending if returned else a.text
	if a.ref<stops:return a.ending
	if a.ref>stops:return "先完成"+g.db.d.railstops[stops].name+"的查线，再乘上行列车抵达新站。"
	return a.text

func focus(g):
	var cfg=g.db.rail
	if g.zone==cfg.entry:
		var p=g.guide.point(g,cfg.entry,"R")
		if (g.ui.targeted and g.ui.target!=p) or g.pos.distance_to(p)>1.1:return []
		return ["云岭线 · "+("交还签收票" if stops==g.db.d.railstops.size() and not returned else "乘车至煤雀站"),"rail","R"]
	var i=g.zone-cfg.origin
	var row=g.db.d.railstops[i]
	var code=g.post.find(g)
	var title=""
	match code:
		"X":title="下行 · "+g.db.d.zones[g.zone-1 if i else cfg.entry].name
		"Y":title="上行 · "+g.db.d.zones[g.zone+1].name
		"I":title="进入"+g.port.NAMES[g.zone]
		"N":title="站务 · "+g.db.d.regions[g.zone].npc
		"Q":title="交谈 · "+row.npc
		"T":return [("对战" if g.zone not in g.realm.defeated else "切磋" if g.story.finished else "交谈")+" · "+g.realm.TRAINERS[g.zone].npc,"trainer"]
		"O":title="调查 · "+row.landmark
		"B":title="空宝箱" if g.zone in g.story.chests else "开启宝箱"
		"H":title="营地休整"
	return [title,"rail",code] if title else []

func ride(g,z,code):
	var why=g.post.gate(g,z)
	if why:
		g.msg(why+"    V 第四页追踪")
		return
	var arrival=g.post.arrive(g,z,code)
	if arrival.x<0:
		g.guide.stop()
		g.msg("站台暂时无法通行。")
		return
	var first=z not in g.records.visited
	g.zone=z
	g.realm.room=0
	g.pos=arrival
	g.face=Vector2i.RIGHT if code=="X" else Vector2i.LEFT
	g.steps=0
	g.audio.cue(g,"hop")
	g.leave("抵达 "+g.db.d.zones[z].name+"    ·    V 查线    G 路线图")
	if first and z==g.db.rail.origin:
		g.story.talk(g,"云岭线  ·  试运行",["废弃的窄轨上传来了汽笛声。机车后面只挂了一节空车厢，窗玻璃上结着薄霜。","找站务员调查铃声的来历。按 V 翻到第四页，追踪「春天的第一列车」。"])

func activate(g,code):
	if code=="I":g.post.travel(g,-g.zone,"X");return
	var cfg=g.db.rail
	var z=g.zone
	var i=z-cfg.origin
	if code=="R":
		if stops==g.db.d.railstops.size() and not returned:
			returned=true
			var gift=g.guide.payout(g,cfg.task)
			g.save_game()
			g.story.talk(g,"终点  ·  古矿场",["夜班司机接过签收票，把一块写着「客车」的牌子挂到了车头。车厢里整整齐齐坐满了抱着小树的人。",g.db.d.itinerary[cfg.task].ending,"全线通车。获得 "+gift])
		else:ride(g,cfg.origin,"X")
		return
	if code=="X":ride(g,z-1 if i else cfg.entry,"Y" if i else "R");return
	if code=="Y":ride(g,z+1,"X");return
	if code in ["H","B"]:g.story.interact(g,code);return
	var a=g.db.d.railstops[i]
	var job=g.db.d.itinerary[cfg.task+i+1]
	var conductor=g.db.d.regions[z].npc
	var lines=[]
	var title=conductor
	var before=stage
	match code:
		"N":
			if i<stops:lines=[job.ending]
			elif not stage:
				stage=1
				lines=[job.intro,"去看看"+a.landmark+"。调查完，找"+a.npc+"核实。"]
			elif stage==3 and (not a.duel or z in g.realm.defeated):
				stops+=1
				stage=0
				var reward=g.guide.payout(g,job.id)
				var route="前往东侧上行站台，下一站"+g.db.d.zones[z+1].name+"。" if stops<g.db.d.railstops.size() else "回古矿场东南的云岭线站台交还签收票。"
				lines=[job.ending,"查线完成。"+reward,route]
				g.audio.cue(g,"chime")
			else:lines=["下一步，找"+objective(g,cfg.task)[2]+"。"]
		"O":
			title=a.landmark
			lines=[a.text]
			if i==stops:
				if stage==1:stage=2
				if stage==3:lines.append("记录已核实。下一步，找"+objective(g,cfg.task)[2]+"。")
				elif stage==2:lines.append("向"+a.npc+"核实记录。")
				else:lines.append("先把发现告诉"+conductor+"。")
		"Q":
			title=a.npc
			if i==stops and stage>=2:
				stage=3
				var trainer=g.realm.TRAINERS[z]
				var prompt="去找"+conductor+"交回查线记录吧。"
				if a.duel and z not in g.realm.defeated:
					prompt="先与%s（Lv.%d）换班对战，再回报站务员。挑战前按 F 可以看阵容，按 Esc 可以先去练级。"%[trainer.npc,trainer.level]
				lines=[a.report,prompt]
			else:lines=[a.flavor]
	if stage!=before:g.save_game()
	if lines:g.story.talk(g,title,lines)
