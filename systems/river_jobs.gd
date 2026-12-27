extends "res://systems/river_state.gd"
const TONES={"u":"低音","v":"中音","w":"高音"}
var prompt=""
var condition=""
var deadline=[]

func missing(g,i):
	for row in g.db.d.fishways:
		if (g.db.d.fishways[i].needs&(1<<row.id)) and not open(row.id):return missing(g,row.id)
	return i

func gate(g,z,fast=false):
	var i=z-g.db.river.origin
	var pending=missing(g,i)
	if i!=pending:return "先接通"+g.db.d.fishways[pending].name
	if fast and z not in g.records.visited:return "首次须乘船抵达，按 G 导航"
	return ""

func target(g,i):
	var row=g.db.d.fishways[missing(g,i)]
	var z=row.zone
	if not met&(1<<row.id):return [z,"N",g.db.d.regions[z].npc]
	if row.duel and z not in g.realm.defeated:return [z,"T",g.realm.TRAINERS[z].npc]
	return [z,"W","接通"+row.name]

func route(g):
	if returned:return []
	var cfg=g.db.river
	if g.zone>=cfg.origin and g.zone<g.db.sand.origin and not open(g.zone-cfg.origin):return target(g,g.zone-cfg.origin)
	for r in g.db.d.fishways:
		if not open(r.id):return target(g,r.id)
	return [cfg.origin,"N","让岑婆听听水声"]

func amount(g,i):
	var job=g.db.d.river_jobs[i]
	match job.condition:
		"送物":return mini(g.bag[job.ref],job.goal)
		"轮值":return count(fishing[i])
	return marks[i]

func progress(g,id):
	if id==g.db.river.task:return [count(opened)+int(returned),levels.size()+1]
	var i=g.db.d.itinerary[id].ref
	var total=g.db.d.river_jobs[i].goal+2
	if jobs[i]==2:return [total,total]
	return [1+amount(g,i) if jobs[i] else 0,total]

func objective(g,id):
	if id==g.db.river.task:return route(g)
	var i=g.db.d.itinerary[id].ref
	if jobs[i]==2:return []
	var a=g.db.d.river_jobs[i]
	var z=g.db.river.origin+i
	if missing(g,i)!=i:return target(g,i)
	if not jobs[i] or amount(g,i)>=a.goal:return [z,"Q",a.npc]
	match a.condition:
		"送物":
			var item=g.db.d.items[a.ref]
			if item.category!="素材":return [z,"Q","补给 · "+item.name]
			var soonest=INF
			var bed="a"
			for code in g.work.BEDS:
				var left=g.work.remaining(g,item.value-1,code)
				if left<soonest:
					bed=code
					soonest=left
			return [z,bed,"采集"+item.name if not soonest else "再走 %d 步采集"%int(soonest)]
		"石琴":
			var code=g.db.river.tune[marks[i]]
			return [z,code,"敲响"+TONES[code]+"石琴"]
		"捎信":return [a.ref,"N","把信捎给岑婆"]
	if not open(i):return target(g,i)
	if a.condition=="轮值":return [z,"F",["昼夜各提竿一次","夜间提竿","白天提竿"][fishing[i]]]
	return [z,"O",a.landmark+(" · "+a.condition if a.condition!="拓碑" else "")]

func hint(g,id):
	var info=g.db.d.itinerary[id]
	if id==g.db.river.task:
		if returned:return info.ending
		if not met:return info.text
		if count(opened)==levels.size():return "八座鱼梯都接通了。回到洄音埠的水车旁，告诉岑婆上游发生的事。"
		var dest=route(g)
		var row=g.db.d.fishways[dest[0]-g.db.river.origin]
		if g.badges<g.db.d.zones[row.zone].badges:return "两支鱼群在染坊会合。先回月影湖赢取第二枚徽章，再前往焙泉坊。"
		if dest[1]=="T":return "过闸要通过把关人的考验。按 F 查看对手阵容，营地可以恢复体力。"
		return "到"+g.guide.place(g,row.zone)+"接通"+row.name+"。让各池水面与金线齐平。退水后可调查鱼碑、开箱和垂钓。"
	var i=info.ref
	var a=g.db.d.river_jobs[i]
	if jobs[i]==2:return info.ending
	if missing(g,i)!=i:return "先接通"+g.db.d.fishways[missing(g,i)].name+"，再和"+a.npc+"碰面。"
	if not jobs[i]:return info.intro
	if amount(g,i)>=a.goal:return "回去找"+a.npc+"交付。"
	return info.text

func converse(g,i):
	var a=g.db.d.river_jobs[i]
	var info=g.db.d.itinerary[g.db.river.task+1+i]
	match jobs[i]:
		0:
			jobs[i]=1
			g.save_game()
			g.story.talk(g,a.npc,[info.intro,info.text])
		1:
			if amount(g,i)>=a.goal:
				if a.condition=="送物":ask(g,"delivery")
				else:complete(g,i)
			elif a.condition=="送物" and a.ref in g.db.by_product:ask(g,"supply")
			else:g.story.talk(g,a.npc,[info.text,"下一步  ·  "+g.guide.summary(g,info.id)])
		2:g.story.talk(g,a.npc,[info.ending])

func complete(g,i):
	var a=g.db.d.river_jobs[i]
	if jobs[i]!=1 or amount(g,i)<a.goal:return
	if a.condition=="送物":g.Inventory.spend(g,a.ref,a.goal)
	jobs[i]=2
	var info=g.db.d.itinerary[g.db.river.task+1+i]
	var gift=g.guide.payout(g,info.id)
	g.save_game()
	g.story.talk(g,a.npc,[info.ending,"河岸委托完成，获得 "+gift])

func clue(g,i):
	var a=g.db.d.river_jobs[i]
	var lines=[a.text]
	stones|=1<<i
	if jobs[i]==1 and a.condition in ["夜晚","风","拓碑"] and marks[i]<a.goal:
		if a.condition!="拓碑" and not g.realm.matches(g.zone,a.condition,g.realm.day,g.realm.minutes):
			g.save_game()
			ask(g,"wait",a.condition)
			return
		marks[i]=a.goal
		lines.append({"拓碑":"你用墨把水线下的两枚鞋印拓在纸上。","夜晚":"零星的萤火亮起来，一笔一画写出了归途。","风":"鸢旗忽然转了过来。顺着山风，纸鸢可以飞到河对岸。"}[a.condition]+"回去找"+a.npc+"吧。")
		g.audio.cue(g,"letter")
	lines.append("已读鱼碑  %d / %d    ·    J 领取石刻社委托奖励"%[count(stones),levels.size()])
	g.save_game()
	g.story.talk(g,a.landmark,lines)

func chime(g,i,code):
	var which="uvw".find(code)
	g.beep([g.db.field.tone_low,g.db.field.tone_mid,g.db.field.tone_high][which])
	var a=g.db.d.river_jobs[i]
	if jobs[i]!=1 or marks[i]>=a.goal:
		g.msg(TONES[code]+"石琴  ·  去找"+a.npc+"听听回声。")
		return
	var tune=g.db.river.tune
	if tune[marks[i]]==code:marks[i]+=1
	else:marks[i]=int(code==tune[0])
	g.save_game()
	if marks[i]==a.goal:
		g.story.talk(g,"洞底的回声",["低音、高音、中音。琴声刚刚止住，岩壁后传来一声清脆的叮当。","把第四声的来历告诉"+a.npc+"吧。"])
	else:g.msg("石琴  %d / %d    ·    下一声 %s"%[marks[i],a.goal,TONES[tune[marks[i]]]])

func ask(g,action,when=""):
	prompt=action
	condition=when
	deadline=g.realm.next_window(g.zone,when) if when else []
	g.mode="river_prompt"
	g.moving=false
	g.note=""

func prompt_input(g,e):
	var k=0
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
		elif e.button_index==MOUSE_BUTTON_LEFT:
			if g.post.CLOSED.has_point(e.position):k=KEY_ESCAPE
			elif g.post.CONFIRM.has_point(e.position):k=KEY_E
			elif g.post.ACTION.has_point(e.position):k=KEY_C
	if k==KEY_ESCAPE:
		g.leave("")
		return
	var i=g.zone-g.db.river.origin
	var item=g.db.d.river_jobs[i].ref
	if k==KEY_C:
		if prompt=="watch":g.sea.interact(g,"F")
		elif prompt=="supply":
			g.menu("workshop")
			g.panels.move_to(g,g.db.by_product[item].id)
		else:g.leave("")
		return
	if k not in [KEY_E,KEY_ENTER,KEY_Z,KEY_SPACE] and not (k==KEY_T and condition):return
	match prompt:
		"delivery":complete(g,i)
		"supply":
			g.menu("shop")
			g.panels.move_to(g,item)
		"wait","watch":
			if not deadline:
				g.leave("没有合适的时段。")
				return
			g.realm.day=deadline[0]
			g.realm.minutes=deadline[1]
			if prompt=="wait":clue(g,i)
			else:
				g.save_game()
				g.sea.interact(g,"F")
