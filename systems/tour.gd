extends "res://systems/tour_state.gd"
const Desk=preload("res://systems/score_desk.gd")
const STOPS="XNQTWHBOKUVYDIabc"
const LEFT=Rect2(69,175,165,26)
const RIGHT=Rect2(246,175,165,26)
const CLOSE=Rect2(177,209,126,23)
var desk=Desk.new()
var ask_mode=""
var option=0
var when=[]

func crossing(g,z,code):
	for link in g.guide.data.links:
		if int(link[1])<g.db.tour.origin or int(link[1])>=g.db.monsoon.origin:continue
		if z==int(link[0]) and code==link[2]:return [int(link[1]),link[3]]
		if z==int(link[1]) and code==link[3]:return [int(link[0]),link[2]]
	return []

func focus(g):
	var cfg=g.db.tour
	if g.zone==cfg.entry:
		var spot=Vector2i(cfg.entry_x,cfg.entry_y)
		if g.pos.distance_squared_to(spot)!=1 or g.ui.targeted and g.ui.target!=spot:return []
		return ["北岸渡船 · 鸣汐埠  Lv.%d"%g.db.d.regions[cfg.origin].rank,"tour","P"]
	var i=g.zone-cfg.origin
	var code=g.post.find(g,false,STOPS)
	var v=g.db.d.venues[i]
	var friend=g.db.d.credits[i]
	var label=""
	match code:
		"X","V","Y","D","U":
			var link=crossing(g,g.zone,code)
			if link:label="前往 "+g.db.d.zones[link[0]].name+"  Lv.%d"%g.db.d.regions[link[0]].rank
		"I":label="进入"+g.port.NAMES[g.zone]
		"N":label=("终演" if i==jobs.size()-1 and open(i) and not ending else "交谈")+" · "+g.db.d.regions[g.zone].npc
		"Q":label=("交付" if jobs[i]==2 else "乐友")+" · "+friend.npc
		"T":return [("对战" if g.zone not in g.realm.defeated else "切磋" if g.story.finished else "交谈")+" · "+g.realm.TRAINERS[g.zone].npc+"  Lv.%d"%g.realm.level_for(g,g.zone),"trainer"]
		"W":label=("重温" if solved(i) else "返场" if open(i) else "首演")+" · "+v.landmark
		"H":label="营地休整"
		"O":label="调查 · "+friend.landmark
		"K":label="留声机 · "+("再听一遍" if recorded(i) else "采音")
		"B":label="空宝箱" if g.zone in g.story.chests else "开启宝箱"
		"a","b","c":
			var material=g.db.d.items[v.material]
			var left=g.work.remaining(g,material.value-1,code)
			label=material.name+(" · 再走 %d 步"%left if left else " · 采集")
	return [label,"tour",code] if label else []

func travel(g,link):
	if not link:return
	var z=link[0]
	var why=g.post.gate(g,z)
	if why:
		g.guide.stop()
		g.msg(why+"   ·   V 第七页追踪巡演")
		return
	var first=z not in g.records.visited
	g.post.travel(g,z,link[1])
	if g.zone!=z:return
	g.face=g.pos-g.guide.point(g,z,link[1])
	if z==g.db.tour.entry:
		g.msg("回到浅潮湾    ·    E 登船    G 地图")
		return
	if first and z==g.db.tour.origin:
		g.story.talk(g,"极光巡演  ·  海雾里的第三声",["海螺里又传来那两声汽笛。船长问你，『你也听见了吗？我们等了十年，还没等到第三声。』","甲板下传来一声轻响。有个白团子正望着岸边的潮汐号。","去找船长云汐听听旧谱。V 第七页追踪巡演，L 可翻阅节目单。"])

func activate(g,code):
	if code=="I":g.post.travel(g,-g.zone,"X");return
	if code in ["X","Y","U","D","V","P"]:travel(g,crossing(g,g.zone,code));return
	var i=g.zone-g.db.tour.origin
	var v=g.db.d.venues[i]
	match code:
		"N":conductor(g,v)
		"Q":friendship(g,i)
		"R":desk.begin_custom(g,i)
		"W":
			if not met&(1<<i):g.msg("先找"+g.db.d.regions[g.zone].npc+"听听当地的故事。")
			elif v.duel and v.zone not in g.realm.defeated:g.msg("排练前，先通过"+g.realm.TRAINERS[g.zone].npc+"的对战考核。")
			elif open(i):ask(g,"repeat")
			else:desk.begin(g,i)
		"H","B":g.story.interact(g,code)
		"a","b","c":g.work.harvest(g,g.db.d.items[v.material].value-1,code)
		"O":errand(g,i)
		"K":
			if not open(i):
				g.story.talk(g,"空白唱片",["这里还没有录音。先在"+v.landmark+"完成首演，再把唱针轻轻放下。"])
				return
			var first=not recorded(i)
			heard|=1<<i
			if first:g.save_game()
			var note="已录下现场声音   ·   %d / %d"%[count(heard),jobs.size()] if first else "随身唱片   ·   "+v.name
			var lines=[g.db.d.charts[i].text]
			if ending:lines.append(v.letter if ending==1 else v.reunion)
			lines.append("去"+g.port.NAMES[v.zone]+"的谱台试试自由编曲。每个场馆可以保存一段自己的旋律。")
			g.audio.cue(g,"chime")
			g.story.talk(g,note,lines)

func conductor(g,v):
	var i=v.id
	if i==jobs.size()-1 and count(played)==jobs.size() and not ending:
		ask(g,"ending")
		return
	var lines=[]
	if not open(i):
		lines.append(v.intro)
		met|=1<<i
		if v.duel and v.zone not in g.realm.defeated:lines.append("先和"+g.realm.TRAINERS[v.zone].npc+"切磋，再去"+v.landmark+"合奏。")
		else:lines.append("在"+v.landmark+"旁排练。左右移动一行，让每列数字的和对上目标。停拍算零，不用赶时间。F 提示一步。")
		g.save_game()
	else:
		lines.append(v.ending if not ending else v.letter if ending==1 else v.reunion)
		if jobs[i]<3:lines.append(hint(g,g.db.tour.task+1+i))
	g.story.talk(g,g.db.d.regions[v.zone].npc,lines)

func complete(g,id):
	var piece=g.db.d.charts[id]
	var i=id%jobs.size()
	var v=g.db.d.venues[i]
	var lines=[piece.text]
	if not open(i):
		played|=1<<i
		parts[id]=[0,0,0]
		lines.append(v.ending)
		lines.append("首演完成，获得 "+g.Progress.deliver(g,g.db.d.regions[v.zone])+"。再访乐器可挑战返场曲。")
		if count(played)<jobs.size():
			var action=route(g)
			lines.append("下一站  ·  "+g.db.d.zones[action[0]].name+"。也可留下来听听留声机，帮"+g.db.d.credits[i].npc+"的忙。")
	elif id>=jobs.size() and not solved(i):
		encores|=1<<i
		parts[id]=[0,0,0]
		var gift=g.Progress.deliver(g,{"coins":0,"item":v.material,"amount":piece.samples,"xp":piece.xp})
		lines.append("掌声响起，获得 "+gift+"。完成全部返场后可在 J 领奖。")
	else:lines.append("重温完成。到场馆里的谱台写一段属于你的旋律吧。")
	g.audio.cue(g,"chime")
	g.save_game()
	g.story.talk(g,("返场" if id>=jobs.size() else "首演")+"  ·  "+piece.name,lines)

func friendship(g,i):
	var friend=g.db.d.credits[i]
	var task=g.db.tour.task+1+i
	var story=g.db.d.itinerary[task]
	var lines=[]
	if not open(i):lines=[story.intro,hint(g,task)]
	elif not jobs[i]:
		jobs[i]=1
		lines=[story.intro,hint(g,task)]
		g.save_game()
	elif jobs[i]==2:
		jobs[i]=3
		lines=[story.ending,"获得 "+g.guide.payout(g,task)+"。"]
		g.audio.cue(g,"chime")
		g.save_game()
	else:lines=[hint(g,task)]
	g.story.talk(g,friend.npc+"  ·  "+story.name,lines)

func errand(g,i):
	var friend=g.db.d.credits[i]
	var v=g.db.d.venues[i]
	var job=g.db.tour.task+1+i
	if not jobs[i]:
		g.story.talk(g,friend.landmark,[hint(g,job)])
		return
	if jobs[i]!=1:
		g.story.talk(g,friend.landmark,[friend.text,hint(g,job)])
		return
	if friend.condition in ["夜晚","风"]:
		if not g.realm.matches(g.zone,friend.condition,g.realm.day,g.realm.minutes):
			when=g.realm.next_window(g.zone,friend.condition)
			if when:ask(g,"wait")
			else:g.msg("没有合适的时段。")
			return
	elif friend.condition=="送物":
		if g.bag[v.material]<friend.goal:
			g.msg("还缺 %d 份%s。V 追踪任务可前往采集点。"%[friend.goal-g.bag[v.material],g.db.d.items[v.material].name])
			return
		ask(g,"give")
		return
	elif objective(g,job)[1]!="O":
		g.story.talk(g,friend.landmark,[hint(g,job)])
		return
	collect(g,i)

func collect(g,i):
	var friend=g.db.d.credits[i]
	jobs[i]=2
	g.save_game()
	g.audio.cue(g,"chime")
	g.story.talk(g,friend.landmark,[friend.text,hint(g,g.db.tour.task+1+i)])

func ask(g,mode):
	ask_mode=mode
	option=int(mode=="repeat" and not solved(g.zone-g.db.tour.origin))
	g.mode="concert_prompt"
	g.moving=false
	g.note=""

func cancel(g):
	g.guide.stop()
	g.leave("排练随时可以继续。")

func confirm(g):
	var i=g.zone-g.db.tour.origin
	match ask_mode:
		"repeat":desk.begin(g,i+option*jobs.size())
		"wait":
			if option:cancel(g);return
			g.realm.day=when[0]
			g.realm.minutes=when[1]
			errand(g,i)
		"give":
			var friend=g.db.d.credits[i]
			var item=g.db.d.venues[i].material
			if option or jobs[i]!=1 or g.bag[item]<friend.goal:cancel(g);return
			g.Inventory.spend(g,item,friend.goal)
			collect(g,i)
		"ending":
			if ending or count(played)!=jobs.size():cancel(g);return
			ending=option+1
			var gift=g.guide.payout(g,g.db.tour.task)
			g.save_game()
			g.audio.cue(g,"chime")
			g.story.talk(g,"终演  ·  给观众的休止符",[conclusion(),g.db.d.itinerary[g.db.tour.task].ending,"获得 "+gift+"。再访六处留声机，听听这场演出改变了什么。"])

func input(g,e):
	if g.mode=="score_desk":desk.input(g,e);return
	var k=0
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
		elif e.button_index==MOUSE_BUTTON_LEFT:
			if LEFT.has_point(e.position):option=0;k=KEY_ENTER
			elif RIGHT.has_point(e.position):option=1;k=KEY_ENTER
			elif CLOSE.has_point(e.position):k=KEY_ESCAPE
	if k==KEY_ESCAPE:cancel(g);return
	if k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:option=1-option
	if k in [KEY_1,KEY_2]:option=k-KEY_1;confirm(g);return
	if k==KEY_T and ask_mode=="wait":option=0;confirm(g);return
	if k in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_Z]:confirm(g)
