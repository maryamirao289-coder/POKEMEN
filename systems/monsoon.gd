extends "res://systems/monsoon_state.gd"
const Migration=preload("res://systems/migration.gd")
const Loom=preload("res://systems/loom.gd")
const STOPS="XNQTWHBOKUVYDIabc"
const LEFT=Rect2(59,169,177,28)
const RIGHT=Rect2(244,169,177,28)
const CLOSE=Rect2(174,206,132,23)
var loom=Loom.new()
var option=0
var pending=""
var when=[]

func crossing(g,z,code):
	for link in g.guide.data.links:
		if int(link[1])<g.db.monsoon.origin:continue
		if z==int(link[0]) and code==link[2]:return [int(link[1]),link[3]]
		if z==int(link[1]) and code==link[3]:return [int(link[0]),link[2]]
	return []

func focus(g):
	var cfg=g.db.monsoon
	if g.zone==cfg.entry:
		var spot=Vector2i(cfg.entry_x,cfg.entry_y)
		if g.pos.distance_squared_to(spot)!=1 or g.ui.targeted and g.ui.target!=spot:return []
		return ["南麓竹筏 · 青篁渡  Lv.%d"%g.db.d.regions[cfg.origin].rank,"monsoon","J"]
	var i=g.zone-cfg.origin
	var code=g.post.find(g,false,STOPS)
	var v=g.db.d.slopes[i]
	var job=g.db.d.rain_jobs[i]
	var label=""
	match code:
		"X","V","Y","D","U":
			var link=crossing(g,g.zone,code)
			if link:label="前往 "+g.db.d.zones[link[0]].name+"  Lv.%d"%g.db.d.regions[link[0]].rank
		"I":label="进入"+g.port.NAMES[g.zone]
		"N":label=("放雨" if i==jobs.size()-1 and open(i) and not ending else "交谈")+" · "+g.db.d.regions[g.zone].npc
		"Q":label=("交付" if jobs[i] in [1,2] else "山友")+" · "+job.npc
		"T":return [("对战" if g.zone not in g.realm.defeated else "切磋" if g.story.finished else "交谈")+" · "+g.realm.TRAINERS[g.zone].npc+"  Lv.%d"%g.realm.level_for(g,g.zone),"trainer"]
		"W":label=("重织" if open(i) else "织径")+" · "+v.landmark
		"H":label="营地休整"
		"O":label="调查 · "+job.landmark
		"K":label="望镜 · "+("重访" if bonded(g,i) else v.condition+"来客" if jobs[i]==3 else "山友线索")
		"B":label="空宝箱" if g.zone in g.story.chests else "开启宝箱"
		"a","b","c":
			var material=g.db.d.items[v.material]
			var left=g.work.remaining(g,material.value-1,code)
			label=material.name+(" · 再走 %d 步"%left if left else " · 采集")
	return [label,"monsoon",code] if label else []

func travel(g,link):
	if not link:return
	var z=link[0]
	var why=g.post.gate(g,z)
	if why:
		g.guide.stop()
		g.msg(why+"   ·   V 第八页追踪织雨")
		return
	var first=z not in g.records.visited
	g.post.travel(g,z,link[1])
	if g.zone!=z:return
	g.face=g.pos-g.guide.point(g,z,link[1])
	if z==g.db.monsoon.entry:
		g.msg("回到竹溪林    ·    E 登筏    G 地图")
	elif first and z==g.db.monsoon.origin:
		g.story.talk(g,"南麓织雨谷  ·  空着的渡口",["竹溪林的古铃无风自响。顺着铃声，一只空筏从雾里靠了岸，船头系着一缕湿透的蓝丝。","一行泥脚印从筏尾延伸到青篁渡的石阶上。岸边有人在清点绳头。","先问问摆渡人阿箬。V 第八页追踪这段旅程，L 可查看南麓手绘图。"])

func activate(g,code):
	if code=="I":g.post.travel(g,-g.zone,"X");return
	if code in ["X","Y","U","D","V","J"]:travel(g,crossing(g,g.zone,code));return
	var i=g.zone-g.db.monsoon.origin
	var v=g.db.d.slopes[i]
	match code:
		"N":visit(g,v)
		"Q":friendship(g,i)
		"W":begin(g,i,false)
		"H","B":g.story.interact(g,code)
		"a","b","c":g.work.harvest(g,g.db.d.items[v.material].value-1,code)
		"O":observe(g,i)
		"K":watch(g,i)

func begin(g,i,inside):
	var v=g.db.d.slopes[i]
	if inside and not open(i):g.msg("先在屋外的"+v.landmark+"接通兽径。");return
	if not met&(1<<i):g.msg("先找"+g.db.d.regions[g.zone].npc+"听听当地的故事。");return
	if v.duel and v.zone not in g.realm.defeated:g.msg("先通过"+g.realm.TRAINERS[g.zone].npc+"的对战考核。");return
	loom.begin(g,i+int(inside)*jobs.size())

func crossing_story(v):
	if ending:return v.day_letter if ending==1 else v.night_letter
	match v.id:
		0:
			if open(1) and open(2):return "阿箬卷起渠图和旧花样。现在换我来带路，过了伞菌涧的桥，就是母亲每年送信的地方。"
			if open(1):return "渠图上有一排细小的针眼。去织霞镇问问青黛，她认得这些针脚。"
			if open(2):return "青黛把花样给了我。梯灯田的人天天跟水打交道，也许他们能看懂这些豁口。"
		1:
			if open(2) and order.find(2)<order.find(1):return "阿箬把旧花样合在渠图上。你们先在染坊见过的缺口，正挨着最急的一处弯道。"
		2:
			if open(1):return "青黛展开梯灯田的渠图，手在半空停住。『我把水渠转弯的地方，缝得一处都不剩了。』"
		3:
			if open(4) and open(5):return "茶纸和陶印合在了一起。还记得大象过桥的模样吗？过盐潭也得这样，一步一步地走。"
		4:
			if open(5):return "你把陶印压在茶纸上。两封信叠在一起，盐潭的轮廓渐渐清晰。"
		5:
			if not open(4):return "陶印上的路线到了半山就没了。阿陶说，剩下的那半张图，得用一壶茶来换。"
	return v.after

func visit(g,v):
	var i=v.id
	if i==jobs.size()-1 and open(i) and not ending:ask(g,"ending");return
	var lines=[]
	if open(i):
		lines.append(crossing_story(v))
		if jobs[i]<3:lines.append(hint(g,g.db.monsoon.task+1+i))
	else:
		lines.append(v.intro)
		met|=1<<i
		if v.duel and v.zone not in g.realm.defeated:lines.append("先和"+g.realm.TRAINERS[v.zone].npc+"切磋，再去"+v.landmark+"查看兽径。")
		else:lines.append("调查"+v.landmark+"，从彩色线轴走到同号的线头。每条线要走足步数，不能交叉。F 提示，Z 撤销。")
		g.save_game()
	g.story.talk(g,g.db.d.regions[v.zone].npc,lines)

func complete(g,id):
	var i=id%jobs.size()
	var v=g.db.d.slopes[i]
	var row=g.db.d.weaves[id]
	var lines=[]
	var inside=id>=jobs.size()
	if not inside and not open(i):
		order.append(i)
		woven|=1<<i
		drafts[id]=Weave.initial(row)
		var epilogue=crossing_story(v)
		lines=[v.ending,epilogue,"兽径接通，获得 "+g.Progress.deliver(g,g.db.d.regions[v.zone])+"。"]
		if not i:lines.append("桥上多了一排新脚印。白天和夜里过桥的伙伴都不同，翻开 L 南麓图按 I 可以认认它们。")
		var available=[]
		for next in g.db.d.slopes:
			if next.needs&(1<<i) and (next.needs&woven)==next.needs:available.append(next.name)
		if available:lines.append("下一站  ·  "+" 或 ".join(available)+"。留在这里，帮"+g.db.d.rain_jobs[i].npc+"的忙也能找到稀有伙伴。")
		elif count(woven)<jobs.size():lines.append("还差一条线索，去"+g.db.d.zones[route(g)[0]].name+"看看。")
	elif inside and not expert(i):
		master|=1<<i
		drafts[id]=Weave.initial(row)
		var gift=g.Progress.deliver(g,{"coins":0,"item":v.material,"amount":row.samples,"xp":row.xp})
		lines=[row.text,"进阶织样完成，获得 "+gift+"。"]
		if g.db.d.rain_jobs[i].condition=="精绣":lines.append("拿给"+g.db.d.rain_jobs[i].npc+"看看吧。")
	else:lines=["线头收拢，绣面一如当初。重织不重复发奖。",crossing_story(v)]
	g.audio.cue(g,"chime")
	g.save_game()
	g.story.talk(g,("精绣" if inside else "织径")+"  ·  "+row.name,lines)

func friendship(g,i):
	var job=g.db.d.rain_jobs[i]
	var id=g.db.monsoon.task+1+i
	var story=g.db.d.itinerary[id]
	var lines=[]
	if not jobs[i]:
		if open(i):
			jobs[i]=1
			g.save_game()
		lines=[story.intro,hint(g,id)]
	elif jobs[i]==3:lines=[story.ending,watch_hint(g,i)]
	else:
		if jobs[i]==1:
			var destination=objective(g,id)
			if destination[1]!="Q":lines=[hint(g,id)]
			elif job.condition in ["手艺","送物"]:
				if job.condition=="手艺" and (g.db.by_product[job.product].id not in g.work.made or g.bag[job.product]<job.goal):
					g.menu("workshop")
					g.panels.move_to(g,g.db.by_product[job.product].id)
					g.note="制好清茶后，Esc 返回交给"+job.npc+"。"
					return
				if g.bag[job.product]<job.goal:lines=["还没有收齐。多走几步，等材料再生再去采集。"]
				else:ask(g,"give");return
			else:jobs[i]=2
		if jobs[i]==2:
			deliver(g,i)
			return
	g.story.talk(g,job.npc+"  ·  "+story.name,lines)

func deliver(g,i):
	if jobs[i]!=2:return
	var job=g.db.d.rain_jobs[i]
	var id=g.db.monsoon.task+1+i
	var story=g.db.d.itinerary[id]
	jobs[i]=3
	var gift=g.guide.payout(g,id)
	g.audio.cue(g,"chime")
	g.save_game()
	g.story.talk(g,job.npc+"  ·  "+story.name,[story.ending,"获得 "+gift+"。",watch_hint(g,i)+" 若时机未到，可在望镜旁等候。"])

func observe(g,i):
	var job=g.db.d.rain_jobs[i]
	if jobs[i]==1 and job.condition not in ["手艺","送物","精绣","馆印"]:
		if not g.realm.matches(g.zone,job.condition,g.realm.day,g.realm.minutes):
			when=g.realm.next_window(g.zone,job.condition)
			if when:ask(g,"observe")
			else:g.msg("没有合适的时段。")
			return
		jobs[i]=2
		g.audio.cue(g,"chime")
		g.save_game()
	var lines=[job.text]
	if jobs[i]<3:lines.append(hint(g,g.db.monsoon.task+1+i))
	else:lines.append(watch_hint(g,i))
	if open(i) and jobs[i] in [0,3]:
		lines.append(Migration.current(g.db,i,g.realm.night()).text)
	g.story.talk(g,job.landmark,lines)

func watch(g,i):
	var v=g.db.d.slopes[i]
	var job=g.db.d.rain_jobs[i]
	if jobs[i]!=3:
		g.story.talk(g,"蒙着布的望镜",["镜盖上写着『"+job.npc+"保管』。先完成当地山友的委托，才能知道稀有伙伴到访的时机。",hint(g,g.db.monsoon.task+1+i)])
		return
	if bonded(g,i):
		var line=crossing_story(v)
		g.story.talk(g,"望镜  ·  "+v.name,[watch_hint(g,i),g.db.notes[v.family+7],line])
		return
	if not g.realm.matches(g.zone,v.condition,g.realm.day,g.realm.minutes):
		when=g.realm.next_window(g.zone,v.condition)
		if when:ask(g,"watch")
		else:g.msg("没有合适的时段。")
		return
	ask(g,"meet")

func ask(g,mode):
	pending=mode
	option=0
	g.mode="rain_prompt"
	g.moving=false
	g.note=""

func cancel(g):
	g.guide.stop()
	g.leave("要继续时再来这里。")

func confirm(g):
	var i=g.zone-g.db.monsoon.origin
	var v=g.db.d.slopes[i]
	var job=g.db.d.rain_jobs[i]
	if option and pending!="ending":cancel(g);return
	match pending:
		"observe","watch":
			if not when:cancel(g);return
			g.realm.day=when[0]
			g.realm.minutes=when[1]
			if pending=="observe":observe(g,i)
			else:watch(g,i)
		"give":
			if jobs[i]!=1 or g.bag[job.product]<job.goal or job.condition not in ["手艺","送物"]:cancel(g);return
			if job.condition=="手艺" and g.db.by_product[job.product].id not in g.work.made:cancel(g);return
			g.Inventory.spend(g,job.product,job.goal)
			jobs[i]=2
			deliver(g,i)
		"ending":
			if ending or count(woven)!=jobs.size():cancel(g);return
			ending=option+1
			var gift=g.guide.payout(g,g.db.monsoon.task)
			g.save_game()
			g.audio.cue(g,"chime")
			g.story.talk(g,"山谷回信  ·  "+("稻渠迎雨" if ending==1 else "林间护送"),[conclusion(g),g.db.d.itinerary[g.db.monsoon.task].ending,"获得 "+gift+"。八处兽径旁的人们都收到了阿箬的新布，回去听听他们的消息吧。"])
		"meet":
			if jobs[i]!=3 or bonded(g,i) or not g.realm.matches(g.zone,v.condition,g.realm.day,g.realm.minutes):cancel(g);return
			if not g.db.balls.any(func(id):return g.bag[id]>0):
				g.guide.stop()
				g.leave("先去商店或工坊准备收服球，伙伴还会再来。")
				return
			g.guide.stop()
			g.encounter(v.family+7,v.level)

func input(g,e):
	if g.mode=="loom":loom.input(g,e);return
	var k=0
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
		elif e.button_index==MOUSE_BUTTON_LEFT:
			if LEFT.has_point(e.position):option=0;k=KEY_ENTER
			elif RIGHT.has_point(e.position):option=1;k=KEY_ENTER
			elif CLOSE.has_point(e.position):k=KEY_ESCAPE
	if k==KEY_ESCAPE:cancel(g);return
	if k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_TAB]:option=1-option;return
	if k in [KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE]:confirm(g)
