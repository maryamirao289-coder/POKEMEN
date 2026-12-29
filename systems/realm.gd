extends RefCounted
const MAP=[[4,1,8,9,12],[2,0,7,5,13],[3,6,10,11,-1]]
const SIZE=Vector2i(30,17)
const DIRS=[Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]
var TRAINERS={}
var field
var regions
var match_level=0
const LOCALS=[[4,8,"阿棠","商店新到了一批星纹铃。要不要帮我送个小包？","白天请来找我。灯塔的灯亮了，我也该收摊了。"],
[17,8,"舟伯","钓鱼时我常沿东路走到风车岭。看路牌就不会迷路。","夜里风小，湖上的星光最清楚。"],
[9,12,"小满","我的姐姐在蓝顶屋值班。找她就能接到委托。","我在数萤火虫。按 T 可以在这里等到天亮。"],
[24,11,"阿岭","村口的训练师用两只伙伴，准备些回春果再上吧。","守护者没有睡。星落潭也有一位训练师在等你。"]]
var room=0
var minutes=480.0
var day=1
var delivered=0
var defeated=[]
var pending=-1
var trainer=-1
var round_index=0
var muted=false

var coords=[]
var routes=[]
var ground_map=[]
var trainers={}
func _init():
	for id in 14:
		for y in 3:
			if id in MAP[y]:coords.append(Vector2i(MAP[y].find(id),y))
func region(c):
	if c.x<0 or c.y<0 or c.x>=5 or c.y>=3:return -1
	return MAP[c.y][c.x]
func neighbor(id,d):
	if id<0 or id>=14:return -1
	return region(coords[id]+d)
func setup(g):
	field=g.db.field
	regions=g.db.d.regions
	minutes=field.start_time
	for row in g.db.d.trainers:
		var entry=row.duplicate()
		var members=[]
		for id in row.roster.split("|"):members.append(int(id))
		entry.roster=members
		TRAINERS[row.zone]=entry
	for z in g.db.d.zones.size():
		if z>=g.db.mail.origin:
			# The atlas has a separate page for ferry-connected districts.
			var position=g.guide.data.monsoon[z-g.db.monsoon.origin] if z>=g.db.monsoon.origin else g.guide.data.tour[z-g.db.tour.origin] if z>=g.db.tour.origin else g.guide.data.sand[z-g.db.sand.origin] if z>=g.db.sand.origin else g.guide.data.river[z-g.db.river.origin] if z>=g.db.river.origin else g.guide.data.rail[z-g.db.rail.origin] if z>=g.db.rail.origin else g.guide.data.isles[z-g.db.mail.origin]
			coords.append(Vector2i(int(position[0]),int(position[1])))
			routes.append({})
			trainers[z]=g.guide.point(g,z,"T")
			ground_map.append(g.World.build_grid(g,z))
			continue
		var paths={}
		for d in DIRS:
			if neighbor(z,d)<0:continue
			var p=Vector2i(10,10)
			while p.x>=0 and p.y>=0 and p.x<30 and p.y<17:
				paths[p]=d
				p+=d
		if z>=2:
			for x in range(10,15):paths[Vector2i(x,10)]=Vector2i.ZERO
			for y in range(10,14):paths[Vector2i(14,y)]=Vector2i.ZERO
			for p in paths.keys():
				if g.story.tile(z,p) in ["H","N","L","B"]:
					paths.erase(p)
					for dx in range(-1,2):
						for dy in range(-1,2):
							var q=p+Vector2i(dx,dy)
							if g.story.tile(z,q) not in ["H","N","L","B"]:paths[q]=Vector2i.ZERO
		routes.append(paths)
		if z in TRAINERS:
			if z==0:trainers[z]=Vector2i(15,9)
			else:
				for x in [16,18,20,13,8,6,11,9,7,5,12,15,17,19,21,22,23,24,25,26,4,3]:
					var q=Vector2i(x,11)
					var clear=true
					for dx in range(-3,4):
						for dy in range(-3,4):
							if g.story.tile(z,q+Vector2i(dx,dy)) in ["H","L","N","B"]:clear=false
					if clear and paths.has(q+Vector2i.UP) and not paths.has(q) and g.story.tile(z,q) in [".","p","g"]:
						trainers[z]=q
						break
				if not trainers.has(z):trainers[z]=Vector2i(9,5)
		ground_map.append(g.World.build_grid(g,z))
func ground(z,p):
	if p.x<0 or p.y<0 or p.x>=SIZE.x or p.y>=SIZE.y:return "#"
	return ground_map[z][p.y][p.x]
func clock_text():return format_time(minutes)
func format_time(t):return "%02d:%02d"%[int(t)/60,int(t)%60]
func is_night(t):return t>=field.dusk or t<field.dawn
func night():return is_night(minutes)
func scene_key(g):
	var tint=2 if night() else 1 if minutes>=field.dusk-120 or minutes<field.dawn+60 else 0
	return Vector2i(g.guide.node(g),tint)
func weather_at(z,d,t):
	var table=regions[z].climate
	var i=(d*field.day_shift+floori(t/field.forecast_minutes)+z*field.weather_shift)%table.length()
	return table[i]
func weather(z):return weather_at(z,day,minutes)
func local_weather(g):
	if not room:return weather(g.zone)
	var table=g.db.d.harbor[room].climate
	return table[(day*field.day_shift+floori(minutes/field.forecast_minutes))%table.length()]
func matches(z,condition,d,t):
	if condition=="白天":return not is_night(t)
	if condition=="夜晚":return is_night(t)
	return weather_at(z,d,t)==condition
func next_window(z,condition):
	if matches(z,condition,day,minutes):return [day,minutes]
	for d in range(day,day+regions[z].climate.length()+1):
		var slots=[field.dawn,field.dusk] if condition in ["白天","夜晚"] else range(0,1440,field.forecast_minutes)
		for t in slots:
			if d==day and t<=minutes:continue
			if matches(z,condition,d,t):return [d,t]
	return []
func tick(g,dt):
	if g.mode=="map":
		minutes+=dt*field.minutes_per_second
		if minutes>=1440:
			day+=floori(minutes/1440.0)
			minutes=fposmod(minutes,1440.0)
	g.audio.tick(g,dt)
func rest(g):
	if night():
		if minutes>=field.dusk:day+=1
		minutes=field.rest_am
	else:minutes=field.rest_pm
	g.heal()
	g.leave("休整至 "+clock_text()+"，全队恢复了体力。")
func door():return Vector2i(6 if room==1 else 14,7)
func interior_wall(p):
	return not Rect2i(6,6,18,8).has_point(p) or Rect2i(10,6,10,2).has_point(p) or p in [Vector2i(8,9),Vector2i(21,10)] or Rect2i(11,10,3,2).has_point(p)
func resident(g,z,p):
	if z==0:
		for i in 4:
			if p==g.port.at(i):return true
	return trainers.get(z)==p
func enter(g,id):
	room=id
	g.pos=Vector2i(15,12)
	g.leave("欢迎来到"+("潮声杂货铺" if id==1 else "风铃会馆")+"。柜台前按 E，南门离开。")
func exit_room(g):
	g.pos=door()
	room=0
	g.leave("回到了风铃湾。")
func interact(g,action):
	var kind=action[1]
	if kind=="exit":exit_room(g)
	elif kind=="guest":
		g.story.talk(g,"旅商  ·  秋砚",["借宿不收钱。按 T 就能休整到白天或夜里，顺便恢复全队体力。"])
	elif kind=="scribe":
		if room==2:
			g.menu("dex")
			g.panels.nursery_page(g)
		else:g.story.talk(g,"绘图员  ·  北辰",["按 G 查看大陆路网。沿路牌步行到相邻地区，遇到封锁就先去取得徽章。"])
	elif kind=="desk":g.menu("shop" if room==1 else "quests")
	elif kind=="house":enter(g,action[2])
	elif kind=="local":
		var i=action[2]
		var a=LOCALS[i]
		var line=a[4 if night() else 3]
		if i==1 and g.sea.flags&16:line="昨夜两座岛灯隔海对望。我把旧航图收起来了，明天教杏子认星。"
		elif i==1 and g.story.finished:line="铃绳上那半张图，是我年轻时画的。潮灯港的船还在等你。"
		elif i==2 and g.port.has(16):line="昨晚我没数萤火虫。我在数回家的船，一艘也没少。"
		elif i==3 and g.badges>0:line="带着风铃徽章往东走吧。风车停了，磨坊主还在等那包齿轮。" if g.realm.delivered<2 else "你听，风车又转起来了。连这里的麦子都跟着打拍子。"
		if a[2]=="阿棠":
			if delivered==0 and not night():
				delivered=1
				line="请把这包齿轮送给风车岭的磨坊主。带回来信，我给你留一双轻羽靴。"
			elif delivered==1:line="磨坊主就在风车岭的问号旁。"
			elif delivered==2:
				delivered=3
				line="风车又能用了！收下 "+g.guide.payout(g,g.guide.GEARS)+"。按 H 可以装备。"
			elif delivered==3:line="谢谢你，信里说收成赶得上了。"
		g.save_game()
		g.story.talk(g,a[2],[line])
	elif kind=="gears":
		delivered=2
		g.save_game()
		g.story.talk(g,"磨坊主",["齿轮刚好合适！把这封回信带给村里红顶屋旁的阿棠。","风车的曲调是 "+g.story.melody(7)])
		g.guide.record(g)
	elif kind=="trainer":
		var a=TRAINERS[g.zone]
		var won=g.zone in defeated
		if won and not g.story.finished:
			g.story.talk(g,a.npc,["这枚胜印是你的了。等星台恢复平静，我们再来一次进阶切磋！"])
		else:
			g.Progress.sync_command(g)
			pending=g.zone
			match_level=level_for(g,g.zone)
			var intro="又见面了。我按你队伍的水平做了准备。带好主力吧！" if won else a.intro
			var reminder="对方派出 %d 名伙伴。不能收服训练师的伙伴。"%a.roster.size()
			if can_scale(g):reminder+="按 R 切换原级或进阶。"
			g.story.talk(g,challenge_heading(),[intro,reminder+"空格接受挑战，Esc 离开。"])

func scaled_level(g,z):
	var cfg=g.db.training
	var best=1
	for u in g.party():best=maxi(best,g.db.battle_level(u))
	var rank=g.db.d.discipline[0]
	if z not in defeated:
		return maxi(TRAINERS[z].level,best-rank.rank_offset)
	return maxi(TRAINERS[z].level,clampi(best+cfg.rematch_step,cfg.rematch_min,cfg.rematch_max))

func level_for(g,z):
	var auto_rank=g.story.finished and g.Progress.best_level(g)-TRAINERS[z].level>=g.db.d.discipline[0].rank_gap
	if z in defeated or auto_rank:return scaled_level(g,z)
	# Early side-route access stays playable even before the Star Dragon.
	if z>=g.db.mail.origin:
		return mini(TRAINERS[z].level,g.db.command_limit-g.db.d.discipline[0].regional_gap)
	return TRAINERS[z].level

func can_scale(g):
	return pending>=0 and g.story.finished and TRAINERS[pending].level<scaled_level(g,pending)

func challenge_heading():
	return TRAINERS[pending].npc+"  ·  Lv."+str(match_level)+("  ·  进阶" if match_level>TRAINERS[pending].level else "  ·  徽章同步" if match_level<TRAINERS[pending].level else "")

func toggle_scale(g):
	if not can_scale(g):return
	var base=TRAINERS[pending].level
	match_level=scaled_level(g,pending) if match_level==base else base
	g.story.heading=challenge_heading()
	g.audio.cue(g,"click")
func next_enemy(g):
	var a=TRAINERS[trainer]
	g.encounter(a.roster[round_index],match_level)
	g.note=a.npc+" 派出了 "+g.db.title(g.enemy)+"   %d / %d"%[round_index+1,a.roster.size()]
func win(g):
	var a=TRAINERS[trainer]
	round_index+=1
	if round_index<a.roster.size():
		next_enemy(g)
		g.delay=0.48
		return true
	if trainer not in defeated:
		defeated.append(trainer)
		var held=g.Inventory.receive(g,a.item,a.amount)
		var lane="南印" if trainer>=g.db.monsoon.origin else "乐印" if trainer>=g.db.tour.origin else "沙印" if trainer>=g.db.sand.origin else "溪印" if trainer>=g.db.river.origin else "岭印" if trainer>=g.db.rail.origin else "邮印" if trainer>=g.db.mail.origin else "胜印"
		var total=TRAINERS.keys().filter(func(z):return z<g.db.mail.origin).size()
		if lane=="岭印":total=g.db.d.railstops.size()
		if lane=="邮印":total=g.db.d.isles.size()
		if lane=="南印":total=g.db.d.slopes.size()
		if lane=="乐印":total=g.db.d.venues.size()
		if lane=="沙印":total=g.db.d.ruins.size()
		if lane=="溪印":total=g.db.d.fishways.size()
		var count=g.Progress.goal(g,{"condition":lane})
		var status="%s进度 %d / %d。"%( [lane,count,total] )
		if lane=="南印" and g.db.d.slopes[trainer-g.db.monsoon.origin].duel:status+="兽径考核通过，去地标旁织径吧。"
		if lane=="乐印" and g.db.d.venues[trainer-g.db.tour.origin].duel:status+="可以去乐器旁排练了。"
		if lane=="沙印" and g.db.d.ruins[trainer-g.db.sand.origin].duel:status+="可以去探方发掘了。"
		if lane=="溪印" and g.db.d.fishways[trainer-g.db.river.origin].duel:status+="去水闸边调节水位吧。"
		if lane=="岭印" and g.rail.stage==3 and trainer==g.db.rail.origin+g.rail.stops:status+="回到"+g.db.d.regions[trainer].npc+"身边提交记录。"
		g.story.after=["获得 "+a.npc+" 的"+lane+"、%s ×%d。"%[g.db.d.items[a.item].name,a.amount]+held,status]
	trainer=-1
	return false
