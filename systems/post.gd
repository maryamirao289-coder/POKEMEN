extends "res://systems/dispatch.gd"

func travel(g,z,code):
	if z>=0:
		var why=gate(g,z)
		if why:g.msg(why);return
	var destination=arrive(g,z,code)
	if destination.x<0:
		g.msg("渡口暂时无法靠岸。")
		g.guide.stop()
		return
	var first=z not in g.records.visited
	if code in ["X","Y"]:g.audio.cue(g,"hop")
	g.zone=z if z>=0 else 0 if z==-3 else -z
	g.realm.room=-z if z<0 else 0
	g.pos=destination
	g.face=destination-g.guide.point(g,z,code) if code in ["I","D"] else Vector2i.UP if z<0 else Vector2i.LEFT if code=="Y" else Vector2i.RIGHT
	g.steps=0
	var action="O 风物集印册" if absi(z)>=g.db.rail.origin else "V 邮路"
	g.leave("抵达 "+g.guide.place(g,z)+"  ·  E 调查    C 工坊    "+action)
	if first and z==g.db.mail.origin:
		g.story.talk(g,"第一班西渡船",["船娘从船舷下捞上一只空邮筒。筒身刻着八座小灯，最远的那座藏在星穹岬。","去找渡娘禾汀。信灯的光能引来下一班船。按 V 翻到第三页可以跟随邮路。"])

func ferry(g):
	if stamps==g.db.d.isles.size() and not delivered:
		delivered=true
		var prize=g.guide.payout(g,g.db.mail.task)
		g.save_game()
		g.story.talk(g,"终章   ·   写给归航的人",["阿弥拆开最后一封信。水手收起缆绳，她一边读，一边笑着说哥哥还是老样子。","身后传来轻轻的敲击声。两下，停了一会儿，又补了一下。","澄野站在跳板上，手里捧着一只被海水泡得发白的纸鹤。","八座灯连成一条线。邮筒不再空着了。","候风邮路完成，获得 "+prize+"。"])
		return
	travel(g,g.db.mail.origin,"X")

func find(g,indoors=false,stops=STOPS):
	var z=g.zone
	var allowed=INDOORS if indoors else stops
	for dir in [g.face,Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
		var pos=g.pos+dir
		if g.ui.targeted and pos!=g.ui.target:continue
		var code=g.port.tile(z,pos) if indoors else g.realm.ground(z,pos)
		if code and code in allowed:return code
	return ""

func focus(g,indoors=false):
	var z=g.zone
	var i=z-g.db.mail.origin
	var code=find(g,indoors)
	if not code:return []
	var a=g.db.d.isles[i]
	var station=g.db.d.stations[i]
	var title=""
	if indoors:
		title={"X":"返回"+g.guide.place(g,z),"J":"驿站订单","W":"随行工坊","U":"交谈 · "+station.npc,"Z":"炉边休息","G":"翻阅来信"}.get(code,"")
	else:
		match code:
			"N":title="交谈 · "+g.db.d.regions[z].npc
			"Q":title="交谈 · "+a.npc
			"X":title="回到"+g.guide.place(g,z-1 if i else -3)
			"Y":title="去往"+g.guide.place(g,z+1)
			"L":title="查看"+a.name if stamps>i else "校准"+a.name
			"T":return [("对战" if z not in g.realm.defeated else "切磋" if g.story.finished else "交谈")+" · "+g.realm.TRAINERS[z].npc,"trainer"]
			"D":title="进入"+g.port.NAMES[z]
			"H":title="营地休整"
			"B":title="空宝箱" if z in g.story.chests else "开启宝箱"
			"O":title="调查 · "+station.name
			"a","b","c":
				var left=g.work.remaining(g,i,code)
				title=g.db.d.items[a.material].name+(" · %d 步"%left if left else " · 采集")
			"u","v","w":
				if a.condition=="校铃":title="敲响"+BELL_NAMES[code]
				else:title={"寻鸭":"唤回小鸭","雨":"调查叶盏","潜捞":"沉钟打捞","夜晚":"观星镜"}.get(a.condition,"调查")
	return [title,"station" if indoors else "isle",code] if title else []

func activate(g,code):
	var z=g.zone
	var i=z-g.db.mail.origin
	var a=g.db.d.isles[i]
	match code:
		"X":travel(g,z-1 if i else -3,"Y" if i else "R")
		"Y":travel(g,z+1,"X")
		"D":travel(g,-z,"X")
		"H","B":g.story.interact(g,code)
		"N":keeper(g,i)
		"Q":resident(g,i)
		"L":
			if stamps>i:g.story.talk(g,a.name,[a.ending]);return
			if not met:g.msg("先去问问"+g.db.d.regions[z].npc+"，找回信灯的图纸。");return
			if a.duel and z not in g.realm.defeated:
				g.msg("先通过"+g.realm.TRAINERS[z].npc+"的考验。")
				return
			lamps.begin(g,i)
		"a","b","c":g.work.harvest(g,i,code)
		"u","v","w":clue(g,i,code)
		"O":
			var landmark=g.db.d.stations[i]
			g.story.talk(g,landmark.name,[landmark.intro,"前往"+g.port.NAMES[z]+"查看驿站订单。每天可以交付一次，按 C 查看工坊配方。"])

func keeper(g,i):
	var a=g.db.d.isles[i]
	var keeper_name=g.db.d.regions[a.zone].npc
	var notes=[]
	for task in g.db.d.isles:
		if task.condition=="回信" and task.ref==a.zone and jobs[task.id]==1 and not marks[task.id]:
			marks[task.id]=1
			notes.append("枝还记得我。给她捎一包莲子吧，等山上的荷花开了我就去看她。")
	if stamps==i:
		met=true
		notes.append_array([a.intro,a.text])
		notes.append("先找"+g.realm.TRAINERS[a.zone].npc+"取得胜印。" if a.duel and a.zone not in g.realm.defeated else "现在可以调查"+a.name+"了。让光从左侧穿过所有镜片，送到右边的邮筒。")
	elif not notes:
		notes.append(a.ending)
		if i+1<g.db.d.isles.size():notes.append("东边的渡船开往"+g.guide.place(g,a.zone+1)+"。")
	g.save_game()
	g.story.talk(g,keeper_name,notes)

func ignite(g,index):
	if index!=stamps or not met or g.mode!="lamps":return
	var a=g.db.d.isles[index]
	if a.duel and a.zone not in g.realm.defeated:return
	if lamps.id!=index or not lamps.trace():return
	stamps+=1
	met=false
	var gift=g.Progress.deliver(g,g.db.d.regions[a.zone])
	var line="把回信送到潮灯港西渡口。"
	if stamps<g.db.d.isles.size():
		var destination=g.db.d.isles[stamps].zone
		var reason=gate(g,destination)
		line="下一站，"+g.guide.place(g,destination)+"。"
		line+=reason+"。" if reason else "东渡船已靠岸。"
	g.audio.cue(g,"letter")
	g.save_game()
	g.story.talk(g,a.name+"   ·   %d / %d"%[stamps,g.db.d.isles.size()],[a.ending,"获得 "+gift+"。",line])

func resident(g,index):
	var a=g.db.d.isles[index]
	var log=g.db.d.itinerary[g.db.mail.task+index+1]
	if jobs[index]==2:g.story.talk(g,a.npc,[log.ending]);return
	if jobs[index]==0:
		jobs[index]=1
		g.save_game()
		g.story.talk(g,a.npc,[log.intro,log.name+"   ·   "+log.text])
		return
	if task_amount(g,index)<a.goal:
		g.story.talk(g,a.npc,[log.text])
		return
	if a.condition=="送物":
		prompt(g,"delivery")
		return
	complete(g,index)

func complete(g,index):
	if jobs[index]!=1:return
	var a=g.db.d.isles[index]
	if task_amount(g,index)<a.goal:return
	if a.condition=="送物":g.Inventory.spend(g,a.ref,a.goal)
	jobs[index]=2
	var id=g.db.mail.task+index+1
	var reward=g.guide.payout(g,id)
	g.save_game()
	g.story.talk(g,a.npc,[g.db.d.itinerary[id].ending,"委托完成，获得 "+reward+"。"])

func clue(g,index,code):
	var a=g.db.d.isles[index]
	if jobs[index]==0:
		g.msg("先找"+a.npc+"打听这里的事。")
		return
	if jobs[index]==2 or task_amount(g,index)>=a.goal:
		g.msg("已经调查过。"+("回去找"+a.npc+"吧。" if jobs[index]==1 else ""))
		return
	match a.condition:
		"寻鸭":
			var bit=1<<"uvw".find(code)
			if marks[index]&bit:g.msg("这只小鸭已经回船上了。");return
			marks[index]|=bit
			g.beep(949)
			g.leave("小鸭跟着芦哨跑向船篷。已找回 %d / %d。"%[count_bits(marks[index]),a.goal])
		"校铃":
			var step=marks[index]
			var tune=[g.db.field.tone_low,g.db.field.tone_mid,g.db.field.tone_high]
			g.beep(tune[chimes.find(code)])
			if code!=chimes[step]:
				marks[index]=int(code==chimes[0])
				var sequence=[]
				for k in chimes:sequence.append(BELL_NAMES[k])
				g.leave("回声散了。按"+"、".join(sequence)+"的顺序，再敲"+BELL_NAMES[chimes[marks[index]]]+"。")
				return
			marks[index]+=1
			g.leave(BELL_NAMES[code]+"回响   ·   "+("三声齐鸣，回去找鹿鸣吧。" if marks[index]>=a.goal else "下一座是"+BELL_NAMES[chimes[marks[index]]]+"。"))
		"雨","夜晚":
			if a.condition=="夜晚" and stamps<=index:
				g.msg("点亮天穹灯后，镜筒才能对准远方。")
				return
			if not g.realm.matches(a.zone,a.condition,g.realm.day,g.realm.minutes):
				prompt(g,"wait")
				return
			marks[index]=1
			g.save_game()
			g.story.talk(g,"雨声" if a.condition=="雨" else "八点星光",["叶上是细碎的雨点。叶下却一声一声，像是谁在打小鼓。一只蓝环蛙从叶背伸出头来。" if a.condition=="雨" else "夜色深了，海面那一行光点渐渐清晰。你在镜边描下它们的位置。"])
		"潜捞":
			hits=0
			start_ms=g.t
			catch_time=0
			prompt(g,"dive")

func cabin(g,code):
	var z=g.zone
	var i=z-g.db.mail.origin
	var s=g.db.d.stations[i]
	match code:
		"X":travel(g,z,"D")
		"Z":
			g.heal()
			g.leave("炉火很暖。同行伙伴体力已恢复。按 T 可休整到天亮或夜晚。")
		"J":prompt(g,"order")
		"G":
			if i not in letters:letters.append(i)
			g.save_game()
			g.story.talk(g,s.source,[s.text,"驿站来信收录   %d / %d"%[letters.size(),g.db.d.stations.size()]])
		"W":
			var recipe=today(g,i)
			if g.db.d.isles[i].condition=="送物" and jobs[i]==1:recipe=g.db.by_product[g.db.d.isles[i].ref]
			g.menu("workshop")
			g.panels.move_to(g,recipe.id)
		"U":
			g.story.talk(g,s.npc,[s.intro,"今天收的是"+g.db.d.items[today(g,i).item].name+"。订单板每天换单，工坊可在驿站里使用，也能在野外按 C 打开。"])

func prompt(g,kind):
	g.mode="shipping"
	g.moving=false
	g.note=""
	modal=kind

func order(g,index):
	if ordered[index]>=g.realm.day:return "今天的包裹已经寄出了。"
	var recipe=today(g,index)
	if g.bag[recipe.item]<recipe.amount:return "数量不足，按 C 打开对应配方。"
	var s=g.db.d.stations[index]
	if g.bag[s.item]+s.amount>g.db.economy.inventory_limit:return "奖励道具库存已满。"
	g.Inventory.spend(g,recipe.item,recipe.amount)
	g.coins+=s.coins
	g.bag[s.item]+=s.amount
	orders+=1
	ordered[index]=g.realm.day
	g.audio.cue(g,"letter")
	g.leave("驿单已寄出  ·  金币 +%d   %s ×%d"%[s.coins,g.db.d.items[s.item].name,s.amount])
	return ""

func gauge(g):
	var cfg=g.db.d.salvage[0]
	return 100.0*pingpong((g.t-start_ms)*2000.0/cfg.period_ms,1.0)

func band(g):
	var cfg=g.db.d.salvage[0]
	return cfg.center if hits%2==0 else 100-cfg.center

func input(g,event):
	var key=0
	if event is InputEventKey and event.pressed and not event.echo:key=event.keycode
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:key=KEY_ESCAPE
		elif event.button_index==MOUSE_BUTTON_LEFT:
			if CLOSED.has_point(event.position):key=KEY_ESCAPE
			elif ACTION.has_point(event.position):key=KEY_C
			elif CONFIRM.has_point(event.position):key=KEY_ENTER
	var i=g.zone-g.db.mail.origin
	if key==KEY_ESCAPE:
		g.leave("")
		return
	if key==KEY_C:
		if modal in ["order","delivery"]:
			var recipe=today(g,i) if modal=="order" else g.db.by_product[g.db.d.isles[i].ref]
			g.menu("workshop")
			g.panels.move_to(g,recipe.id)
		else:g.leave("")
		return
	if key not in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_Z]:return
	match modal:
		"order":
			var issue=order(g,i)
			if issue:g.note=issue
		"delivery":complete(g,i)
		"wait":
			var a=g.db.d.isles[i]
			var window=g.realm.next_window(g.zone,a.condition)
			if not window:
				g.leave("没有可等待的时段。")
				return
			g.realm.day=window[0]
			g.realm.minutes=window[1]
			clue(g,i,"u")
		"dive":
			var cfg=g.db.d.salvage[0]
			if g.t<catch_time:return
			catch_time=g.t+cfg.delay_ms/1000.0
			if absf(gauge(g)-band(g))>cfg.band*0.5:
				g.note="绳索滑开了。等游标回到亮区再试，进度保留。"
				return
			hits+=1
			g.beep(g.db.field.tone_mid)
			g.note="拉稳了，继续！"
			if hits>=cfg.hits:
				marks[i]=1
				g.save_game()
				g.story.talk(g,"沉海铜钟",["银光渐渐浮出水面。原来是铜钟失落的铃舌。聆子就在岸边等你。"])
