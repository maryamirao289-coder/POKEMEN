extends RefCounted
const MAP=[[4,1,8,9,12],[2,0,7,5,13],[3,6,10,11,-1]]
const SIZE=Vector2i(30,17)
const DIRS=[Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]
const TRAINERS={
	0:["见习生小禾",2,[3,18],"先看好我的阵容。你会按属性安排出场顺序吗？"],
	2:["采药人青蒲",3,[5,1],"竹林里有不少双属性伙伴，小心选招。"],
	3:["窑匠阿炭",4,[11,15],"可以用灼伤削弱你的物理攻击。"],
	4:["水手小汐",4,[20,24],"海风起来了，来比比谁能抢到先手。"],
	5:["观测员小弦",6,[30,34],"你看见那道闪电了吗？跟上它！"],
	6:["勘探员石柏",7,[38,41],"岩石看似坚硬，也有薄弱的地方。"],
	7:["牧人安禾",6,[47,52],"听见叶片声了吗？让我们跟着节拍出招。"],
	8:["雪原向导白芷",8,[56,62],"雪地里要留些体力走回去。"],
	9:["药师紫苏",8,[63,69],"准备好净露了吗？中毒可不好受。"],
	10:["铸造师铜钟",10,[75,80],"两道防线，你能接连突破吗？"],
	11:["巡礼者晓光",10,[81,84],"太阳落山前，再切磋一场。"],
	12:["夜行客弦月",11,[90,94],"别被影子迷惑，留心我的下一只伙伴。"],
	13:["守塔学徒星野",12,[100,104,107],"来一场三轮的试炼吧。"]
}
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
var track=""
var music=AudioStreamPlayer.new()
var tunes={}

var coords=[]
var routes=[]
var trainers={}
func _init():
	for id in 14:
		for y in 3:
			if id in MAP[y]:coords.append(Vector2i(MAP[y].find(id),y))
func region(c):
	if c.x<0 or c.y<0 or c.x>=5 or c.y>=3:return -1
	return MAP[c.y][c.x]
func neighbor(id,d):return region(coords[id]+d)
func setup(g):
	g.add_child(music)
	for key in ["bay","night","home","duel"]:
		var wav=load("res://music/"+key+".wav")
		if wav:
			wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
			wav.loop_end=wav.get_length()*wav.mix_rate
			tunes[key]=wav
	for z in 14:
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
func clock_text():return "%02d:%02d"%[int(minutes)/60,int(minutes)%60]
func night():return minutes>=1140 or minutes<360
func weather(z):
	var i=(day*7+int(minutes/240)+z*3)%6
	if z==8:return "雪" if i!=2 else "晴"
	if z==3:return "晴" if i<4 else "风"
	if z in [9,12] and i in [1,3,4]:return "雾"
	return ["晴","晴","雨","风","晴","雨"][i]
func tick(g,dt):
	if g.mode=="map":
		minutes+=dt*3.0
		if minutes>=1440:
			minutes-=1440
			day+=1
	var wanted="duel" if g.mode=="battle" else "home" if room in [1,2,9,10] else "night" if room in [4,5,8] else "night" if night() else "bay"
	var level=-80.0 if muted or track!=wanted else -14.0
	music.volume_db=move_toward(music.volume_db,level,dt*125)
	if track!=wanted and music.volume_db<=-72 and tunes.has(wanted):
		track=wanted
		music.stream=tunes[track]
		music.play()
func rest(g):
	if night():
		if minutes>=1140:day+=1
		minutes=450
	else:minutes=1200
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
func interact(g):
	var p=g.pos
	if room:
		if p.y>=13 and abs(p.x-15)<=1:exit_room(g)
		elif p.distance_to(Vector2i(8,9))<2.0:
			g.story.talk(g,"旅商  ·  秋砚",["借宿不收钱。按 T 就能休整到白天或夜里，顺便恢复全队体力。"])
		elif p.distance_to(Vector2i(21,10))<2:
			g.story.talk(g,"绘图员  ·  北辰",["按 G 查看大陆路网。沿路牌步行到相邻地区，遇到封锁就先去取得徽章。"])
		elif p.y<=9 and p.x>=10 and p.x<=19:g.menu("shop" if room==1 else "quests")
		else:g.msg("走到柜台前按 E 办理业务。向下走出门。")
		return true
	if g.zone==0:
		for i in 2:
			if p==Vector2i(6+8*i,7) and g.ui.local<0:
				enter(g,i+1)
				return true
		for i in 4:
			var a=LOCALS[i]
			if p.distance_to(g.port.at(i))<=1.45 and (not g.ui.targeted or g.ui.local==i):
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
						g.bag[7]+=1
						g.coins+=85
						line="风车又能用了！收下这双轻羽靴和 85 金币。按 B 就能装备。"
					elif delivered==3:line="谢谢你，信里说收成赶得上了。"
				g.save_game()
				g.story.talk(g,a[2],[line])
				return true
	if g.zone==7 and delivered==1 and g.story.near(g)=="N" and (not g.ui.targeted or g.story.tile(7,g.ui.target)=="N"):
		delivered=2
		g.save_game()
		g.story.talk(g,"磨坊主",["齿轮刚好合适！把这封回信带给村里红顶屋旁的阿棠。","风车的曲调是 "+g.story.melody(7)])
		g.guide.record(g)
		return true
	if trainers.has(g.zone) and (not g.ui.targeted or g.ui.target==trainers[g.zone]) and p.distance_to(trainers[g.zone])<=1.45:
		var a=TRAINERS[g.zone]
		if g.zone in defeated:g.story.talk(g,a[0],["这枚胜印是你的了。去找其他训练师切磋吧！"])
		else:
			pending=g.zone
			g.story.talk(g,a[0]+"  ·  Lv."+str(a[1]),[a[3],"对方派出 %d 名伙伴。不能收服训练师的伙伴。空格接受挑战，Esc 离开。"%a[2].size()])
		return true
	return false
func next_enemy(g):
	var a=TRAINERS[trainer]
	g.encounter(a[2][round_index],a[1])
	g.note=a[0]+" 派出了 "+g.db.title(g.enemy)+"   %d / %d"%[round_index+1,a[2].size()]
func win(g):
	var a=TRAINERS[trainer]
	round_index+=1
	if round_index<a[2].size():
		next_enemy(g)
		g.delay=0.48
		return true
	defeated.append(trainer)
	g.coins+=45+a[1]*5
	g.bag[2]+=2
	g.story.after=["获得训练师胜印，额外奖励 %d 金币、星纹铃 ×2。"%[45+a[1]*5],"胜印进度 %d / 13。"%defeated.size()]
	trainer=-1
	return false
