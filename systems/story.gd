extends RefCounted
var fields=JSON.parse_string(FileAccess.get_file_as_string("res://data/fields.json"))
const KEY_ZONES=[2,7,11]
const NOTES=["低","中","高"]
var TUNES=[]
var PEOPLE=[]
func setup(db):
	var isles=JSON.parse_string(FileAccess.get_file_as_string("res://data/isles.json"))
	fields.resize(db.mail.origin-2)
	fields.append_array(isles)
	fields.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://data/rail.json")))
	fields.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://data/river.json")))
	fields.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://data/sand.json")))
	fields.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://data/tour.json")))
	fields.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://data/monsoon.json")))
	fields[db.monsoon.entry-2].grid[db.monsoon.entry_y][db.monsoon.entry_x]="J"
	fields[db.tour.entry-2].grid[db.tour.entry_y][db.tour.entry_x]="P"
	fields[db.sand.entry-2].grid[db.sand.entry_y][db.sand.entry_x]="E"
	TUNES.clear()
	PEOPLE.clear()
	for r in db.d.regions:
		if r.id<2:continue
		TUNES.append(r.tune)
		PEOPLE.append(r.npc)
var bells=[]
var scores=[]
var chests=[]
var finished=false
var quiet=false
var lines=[]
var page=0
var answer=""
var start_fight=false
var after=[]
var heading=""
func tile(zone,p):
	if p.x<0 or p.x>29 or p.y<0 or p.y>16:return "#"
	return fields[zone-2].grid[p.y][p.x]
func goal(g):
	if finished:
		if not g.sea.flags&16:return "双岛点灯后回潮灯港"
		if not g.post.delivered:return "归航后记   ·   潮灯港西渡口"
		if not g.rail.returned:return "云岭线  ·  V 第四页追踪列车"
		if not g.river.returned:return "洄声水道  ·  V 第五页追踪洄游"
		if not g.sand.ending:return "逐星沙海  ·  V 第六页追踪旧海"
		if not g.tour.ending:return "极光巡演  ·  V 第七页追踪乐团"
		if not g.monsoon.ending:return "南麓织雨  ·  V 第八页追踪迁徙"
		return "全线通航  ·  探索旅程与异闻"
	if not g.badges:return "集齐三位伙伴，挑战村东暮星鸮" if g.units.size()<g.db.d.guidance[0].party else "村庄东桥  ·  挑战暮星鸮"
	if 2 not in bells:return "竹溪林  ·  奏响竹笛"
	if 7 not in bells:return "风车岭  ·  重启风车"
	if g.badges<2:return "月影湖  ·  挑战码头月辉鸮"
	if 11 not in bells:return "晨曦庭  ·  校准日晷"
	return "星落潭  ·  在星台迎战星龙"
func ready():
	for id in KEY_ZONES:
		if id not in bells:return false
	return true
var stamp_awarded=false
func talk(g,title,texts,fight=false):
	stamp_awarded=false
	g.mode="dialog"
	g.moving=false
	heading=title
	lines=texts
	page=0
	start_fight=fight
func intro(g):
	talk(g,"序章   ·   停摆的风铃",["铃医师说，风暴吹断了灯塔的铃绳。昨晚，有三只幼崽没找到回湾的路。","村东的暮星鸮守着旧航图。带三位伙伴去找它，看看它还认不认得铃声。","铃医师展开湿透的值夜簿。最后一班船靠岸时，灯塔熄了，海峡那头却还有两点光。","南边的草丛里有幼崽的脚印。点击地面行走，点击居民交谈。","每走一步草丛都有机会遇敌。体力越低越容易收服，失败会被反击。按 M 查分布，V 追踪目标。","出战上限 Lv.%d。越级伙伴保留原等级，获得徽章后逐步发挥实力。按 Q 查看下一步。"%g.db.command_limit])
func melody(zone):
	var a=[]
	for n in TUNES[zone-2]:a.append(NOTES[int(n)])
	return " → ".join(a)
func near(g):
	if g.ui.targeted and tile(g.zone,g.ui.target) in ["H","L","N","B"]:return tile(g.zone,g.ui.target)
	var found=""
	var dist=2.1
	for y in range(-2,3):
		for x in range(-2,3):
			var d=Vector2i(x,y)
			var code=tile(g.zone,g.pos+d)
			if code in ["H","L","N","B"] and d.length()<dist:
				dist=d.length()
				found=code
	return found
func interact(g,code):
	var z=g.zone
	var a=fields[z-2]
	match code:
		"H":
			g.heal()
			g.leave("营地休整完毕，全队体力已恢复。")
		"N":
			talk(g,PEOPLE[z-2],[a.lore,"记住 "+a.land+" 的旋律。  "+melody(z)+"   ·   找到带感叹号的遗迹。"])
			g.guide.record(g)
		"B":
			if z in chests:g.msg("箱子空了。")
			else:
				chests.append(z)
				var cfg=g.db.field
				var held=g.Inventory.receive(g,cfg.chest_item,cfg.chest_count)
				g.coins+=cfg.chest_coins
				g.audio.cue(g,"chime")
				g.leave("行旅补给  ·  %s ×%d，金币 +%d。"%[g.db.d.items[cfg.chest_item].name,cfg.chest_count,cfg.chest_coins]+held)
		"L":
			if z==13 and not ready():
				talk(g,"星台",["石盘有三道凹槽，分别刻着竹叶、风车与太阳。先让三处遗迹重新响起。"])
			elif z in bells:
				if z==13:finale(g)
				else:g.msg(a.land+" 的共鸣仍在。  "+goal(g))
			else:
				answer=""
				g.choice=0
				g.mode="tune"
				g.note="记下的旋律    "+melody(z) if z in scores else "向导知道旋律。选音后按空格敲击。"
		_:g.msg("靠近 ? 向导、! 遗迹、宝箱或营地按 E。按 L 查看主线。")
func finale(g):
	talk(g,"终章   ·   守夜的星龙",["湖底传来一声长鸣。流火星龙正用身体挡住灯塔的光。","守塔人轻声说，它在等掉队的幼崽。让它听见三段回声，它才会让开航路。","流火星龙  Lv.%d" % g.db.d.campaign[0].final+"    空格迎战   /   Esc 暂离"],true)
func input(g,k,ok,x):
	if g.mode=="dialog":
		if k==KEY_ESCAPE:
			g.summon=-1
			g.mode="map"
			g.delay=0.2
		elif x<0:
			page=maxi(0,page-1)
		elif ok:
			page+=1
			if page==lines.size():
				if g.summon>=0:
					var o=g.db.d.omens[g.summon]
					g.summon=-1
					g.encounter(o.species,g.Progress.trial_level(g,o),g.db.legendary(o.species))
				elif start_fight:g.encounter(g.db.d.guardians[2].species,g.db.d.campaign[0].final,true)
				else:
					g.mode="map"
					g.delay=0.18
					g.timer=0
		return
	if k==KEY_ESCAPE:
		g.mode="map"
		g.timer=0
		return
	if k==KEY_BACKSPACE:
		if answer.length():answer=answer.left(-1)
		return
	if k in [KEY_1,KEY_2,KEY_3]:
		g.choice=k-KEY_1
		ok=true
	g.choice=wrapi(g.choice+x,0,3)
	if ok:
		g.beep([g.db.field.tone_low,g.db.field.tone_mid,g.db.field.tone_high][g.choice])
		answer+=str(g.choice)
		if answer.length()<3:return
		if answer!=TUNES[g.zone-2]:
			answer=""
			g.note="音序不对，再试一次。提示  "+melody(g.zone)
			return
		bells.append(g.zone)
		var prize=g.Progress.deliver(g,g.db.d.regions[g.zone])
		g.save_game()
		if g.zone==13:
			finale(g)
			lines.push_front("星台奏响了。获得 "+prize+"。")
		else:
			var echo={2:"竹笛响过三遍，溪边的小爪印不再绕圈。竹管里落出一截铃绳。绳结上压着一片风车岭的麦穗。",7:"叶片又转起来了。一只麦秆小船顺水漂向湖心，船里藏着守塔人妹妹的信。湖上的月辉鸮听见声响，向码头飞去。",11:"日晷投下三道光。信上最后一行字显了出来：星龙没有拦住归路，它在替幼崽挡风。"}
			talk(g,"遗迹共鸣   /   "+fields[g.zone-2].land,[echo.get(g.zone,"远处的星灵跟着唱了起来，回声传向灯塔。"),"获得 "+prize+"。    "+goal(g)])
func victory(g):
	if g.zone==13:
		finished=true
		after=["星龙收起双翼。三只小小的身影跟着铃声，从雾里一前一后钻出来。","最小的那只咬住了铃绳，尾尖亮了两下。守塔人翻开值夜簿，认出了海峡那边的求救灯号。","灯塔重新照亮了湾口。铃医师把旧铃绳系在你的背包上。","铃绳上还系着半张海图。领航员说，海峡的两座灯已经很久没有一同亮过了。","终章 · 到潮灯港登船，点亮两岛北灯，再回码头与领航员会合。"]
		if g.tower.best>=10:after.append("云层散开，雾钟上方出现一座悬空的花园。阿澄正在等你。")
	elif g.badges<=g.zone:
		g.badges=g.zone+1
		after=["暮星鸮交给你一幅航图。三段铃声分别保存在竹溪林、风车岭和晨曦庭。","获得风铃徽章。点击左上目标前往竹溪林，先向带问号的竹匠打听曲调。","月影湖有船前往洄音埠。想帮小鱼回家，可以按 V 翻到第五页，追踪「逆流的月牙」。"] if g.zone==0 else ["月辉鸮用喙轻敲船舷。两短一长，和守夜簿里记下的灯号一样。","月辉鸮飞向湖心，雾散了。守塔人的妹妹在晨曦庭等你。","获得月影徽章。古矿场东南的列车通车了！按 V 翻到第四页，可追踪云岭线。"]
		if g.badges==1:after.append("阿弥捎来一张褪色的船票。潮灯港旧雾钟又响了，按 F 或点钟塔赴约。")
		elif g.tower.best>=5:after.append("月影徽章与钥匙合上了。齿轮工坊的大门已经开启。")
func follow(g):
	if after.size():
		talk(g,"旅途见闻",after)
		after=[]
