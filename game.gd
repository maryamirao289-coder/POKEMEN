extends Node2D
const Combat=preload("res://systems/combat.gd")
const Progress=preload("res://systems/progress.gd")
const Saves=preload("res://systems/saves.gd")
const World=preload("res://systems/world.gd")
var db=preload("res://systems/catalog.gd").new()
var canvas=preload("res://view/canvas.gd").new()
var sound=AudioStreamPlayer.new()
var sprite_cache={}
var story=preload("res://systems/story.gd").new()
var port=preload("res://systems/harbor.gd").new()
var realm=preload("res://systems/realm.gd").new()
var guide=preload("res://systems/guide.gd").new()
var ui=preload("res://systems/interface.gd").new()
var sea=preload("res://systems/ocean.gd").new()
var path="user://windbell9.json"
var save_error=false
var t=0.0
var delay=0.0
var timer=0.0
var mode="pick"
var pos=Vector2i(10,9)
var face=Vector2i.DOWN
var moving=false
var zone=0
var steps=0
var active=0
var units=[]
var badges=0
var next_uid=1
var coins=120
var bag=[4,2,8,2,0,0,0,0,0,0]
var claimed=[]
var enemy={}
var turn=1
var choice=0
var note=""
var member=0
var slot=0
var events=[]
var starters=[0,9,18]
func beep(hz):
	if not ui.effects:return
	var wav=AudioStreamWAV.new()
	wav.mix_rate=22050
	wav.format=AudioStreamWAV.FORMAT_8_BITS
	var bytes=PackedByteArray()
	for i in 2400:bytes.append(int(26*sin(i*TAU*hz/22050)*(1-i/2400.0)) & 255)
	wav.data=bytes
	sound.stream=wav
	sound.play()

func _ready():
	add_child(canvas)
	canvas.font.font_names=["Microsoft YaHei","SimHei","Noto Sans CJK SC"]
	canvas.font.font_weight=650
	add_child(sound)
	realm.setup(self)
	guide.setup(self)
	Saves.resume_game(self)
	ui.setup(self)
func grass(p):return World.grass(self,p)
func blocked(p):return World.blocked(self,p)
func forest(p):return World.forest(self,p)
func lakeside():return zone in [1,4,8,9,12,13]
func encounter(id,lv,boss=false):Combat.begin(self,id,lv,boss)
func party():return units.slice(0,db.rules.max_party)
func lead():return units[active]
func heal():
	for u in units:
		db.reset(u)
		u.hp=db.stat(u,0)
func save_game():Saves.save_game(self)
func reward(caught):Progress.reward(self,caught)
func msg(s):
	note=s
	timer=3.6
func leave(s):
	ui.cancel()
	realm.trainer=-1
	realm.pending=-1
	mode="map"
	moving=false
	delay=0.19
	msg(s)
	save_game()
func cycle():
	var n=party().size()
	for i in range(1,n):
		var j=(active+i)%n
		if units[j].hp:
			active=j
			return true
	return false
func travel(id):
	realm.room=0
	zone=id
	steps=0
	pos=Vector2i(14,13) if zone>=2 else Vector2i(10,12 if lakeside() else 9)
	leave("抵达 "+db.d.zones[id].name+"   ·   草丛调查   /   M 返回地图")
func use_item(id):
	var u=lead()
	if not bag[id]:return false
	var limit=db.stat(u,0)
	if id==0 and u.hp<limit:u.hp=mini(limit,u.hp+db.d.items[id].value)
	elif id==1 and u.state!="":
		u.state=""
		u.left=0
	elif id==db.d.navigation[0].stew:
		if not party().any(func(a):return a.hp>0 and a.hp<db.stat(a,0)):return false
		for a in party():
			if a.hp:a.hp=mini(db.stat(a,0),a.hp+db.d.items[id].value)
	elif id in [4,5,6,7]:
		if u.gear>=4:bag[u.gear]+=1
		u.gear=id
	else:return false
	bag[id]-=1
	return true
func menu(key):
	ui.cancel()
	ui.evolved=false
	mode=key
	guide.drag=false
	note=""
	choice=active if key=="team" else zone if key=="travel" else 0
	slot=0
	member=active
func size_of():
	match mode:
		"team":return units.size()
		"skills":return db.known(units[member]).size()
		"quests":return db.d.quests.size()
		"travel":return db.d.zones.size()
		"dex":return db.d.spirits.size()
		"bag","shop":return db.d.items.size()
		"pick":return 3
	return 8
func select_member():
	if not units[choice].hp:
		note="请先治疗"
		return
	if choice>=db.rules.max_party:
		var old=lead()
		units[active]=units[choice]
		units[choice]=old
		choice=active
	else:active=choice
	note=db.title(lead())+" 已设为首发"
	save_game()
func _input(e):
	if mode=="atlas":
		if e is InputEventMouseMotion and guide.drag:
			guide.shift(e.position-guide.anchor)
			guide.anchor=e.position
			return
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			guide.drag=false
			return
	if mode=="tracking" and e is InputEventMouseMotion:
		if Rect2(24,36,432,180).has_point(e.position):choice=int((e.position.y-36)/20)
		return
	if e is InputEventMouseMotion and mode=="battle":
		for i in 8:
			if Rect2(7+i%4*117,211+i/4*27,114,25).has_point(e.position):choice=i
		return
	var k=0
	if e is InputEventMouseButton and e.pressed:k=ui.mouse(self,e)
	elif e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	if not k:return
	if mode=="map":guide.stop()
	ui.cancel()
	var ok=k in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_Z]
	var x=int(k in [KEY_D,KEY_RIGHT])-int(k in [KEY_A,KEY_LEFT])
	var y=int(k in [KEY_S,KEY_DOWN])-int(k in [KEY_W,KEY_UP])
	var menus={KEY_H:"bag",KEY_G:"atlas",KEY_Q:"team",KEY_K:"skills",KEY_B:"shop",KEY_J:"quests",KEY_M:"travel",KEY_I:"dex"}
	if mode=="atlas":
		if k in [KEY_EQUAL,KEY_PLUS,KEY_KP_ADD]:guide.scale_map(self,1);return
		if k in [KEY_MINUS,KEY_KP_SUBTRACT]:guide.scale_map(self,-1);return
		if x or y:guide.shift(-Vector2(x,y)*db.d.atlas[0].pan_step);return
	if mode=="tracking":
		if k in [KEY_V,KEY_ESCAPE]:mode="map"
		elif ok:guide.track(self,choice)
		else:choice=wrapi(choice+y,0,3+guide.stages.size())
		return
	if mode in ["title","options"]:ui.front(self,k,ok,y);return
	if mode=="slots":sea.manage(self,k,ok,y);return
	if mode in ["cast","fish"]:sea.fish(self,k,ok);return
	if mode in ["map","pick"] and k==KEY_F6:sea.slots(self);return
	if k==KEY_P:
		realm.muted=not realm.muted
		if ui.production:
			ui.config.set_value("audio","mute",realm.muted)
			ui.config.save("user://preferences.cfg")
		if mode=="map":msg("音乐关闭" if realm.muted else "音乐开启")
		return
	if mode in ["dialog","tune"]:
		if realm.pending>=0:
			if k==KEY_ESCAPE:realm.pending=-1
			elif ok and story.page+1>=story.lines.size():
				realm.trainer=realm.pending
				realm.pending=-1
				realm.round_index=0
				realm.next_enemy(self)
				return
		story.input(self,k,ok,x)
		return
	if mode=="map":
		if k==KEY_V:menu("tracking");choice=guide.tracked
		elif k==KEY_N:guide.mini=not guide.mini
		elif k==KEY_ESCAPE:ui.settings(self)
		elif k==KEY_T:realm.rest(self)
		elif k==KEY_L:story.journal(self)
		elif k==KEY_R:
			story.quiet=not story.quiet
			save_game()
			msg("避敌已开启，草丛与洞穴可自由通行。" if story.quiet else "避敌已关闭，恢复正常遇敌。")
		elif menus.has(k):menu(menus[k])
		elif k==KEY_TAB:
			cycle()
			save_game()
			msg("首发  "+db.title(lead()))
		elif k==KEY_F5:leave("进度已保存")
		elif ok:World.interact(self)
		elif delay<=0 and (x or y):World.walk(self,Vector2i(x,y))
		return
	if mode=="result":
		if ok and delay<=0:
			events.pop_front()
			if not events.size():
				mode="map"
				timer=3
				story.follow(self)
		return
	if mode=="battle":
		if k==KEY_C and delay<=0:
			if use_item(1):
				note="净露解除异常   /   敌方 "+Combat.action(db,enemy,lead(),Combat.ai(db,enemy,lead()))
				turn+=1
				if not lead().hp and not cycle():
					zone=0
					realm.room=0
					steps=0
					pos=Vector2i(10,9)
					heal()
					guide.stop()
					leave("铃医师已救回队伍")
			else:note="没有净露或无需净化"
		elif ok and delay<=0:Combat.act(self)
		else:choice=wrapi(choice+x+y*4,0,8)
		return
	if mode=="pick":
		if k==KEY_ESCAPE:ui.title(self);return
		choice=wrapi(choice+x+y,0,3)
		if ok:
			ui.reset(self)
			units.append(db.create(starters[choice],1,next_uid))
			next_uid+=1
			leave("南侧草丛可收服伙伴。I 图鉴   K 配招   M 地图   J 委托")
			story.intro(self)
		return
	if k==KEY_ESCAPE or menus.get(k)==mode:
		leave("")
		timer=0
		return
	if mode=="dex" and (x or y):ui.evolved=false
	if mode=="dex" and ok:ui.evolved=not ui.evolved;return
	if mode=="team" and k==KEY_K:
		var index=choice
		menu("skills")
		member=index
		return
	if menus.has(k):
		menu(menus[k])
		return
	if x or y:
		note=""
		if mode=="skills":slot=wrapi(slot+x,0,4)
		else:y+=x*7
		choice=wrapi(choice+y,0,size_of())
		return
	match mode:
		"team":
			if ok:select_member()
		"skills":
			if ok:
				var u=units[member]
				if db.equip(u,slot,db.known(u)[choice]):
					note="已配备到第 %d 格"%(slot+1)
					save_game()
				else:note="请至少保留一招零消耗攻击"
		"bag","shop":
			if mode=="shop" and (ok or k==KEY_X):note=Progress.trade(self,k==KEY_X)
			elif k==KEY_U or (mode=="bag" and ok):
				note="已使用或装备" if use_item(choice) else "无法使用。捕捉铃仅限战斗。"
				save_game()
			elif k==KEY_R and lead().gear>=4:
				bag[lead().gear]+=1
				lead().gear=-1
				save_game()
				note="已卸下装备"
		"travel":
			if ok:
				if db.d.zones[choice].badges<=badges:travel(choice)
				else:note="徽章不足"
		"quests":
			if ok:note=Progress.claim(self)
func _process(dt):
	ui.transition=maxf(0,ui.transition-dt)
	if ui.last_room!=realm.room or ui.last_zone!=zone:
		if ui.last_room>=0:
			ui.transition=db.d.exploration[0].fade_ms/1000.0
			ui.wait_release=true
		ui.last_room=realm.room
		ui.last_zone=zone
	realm.tick(self,dt)
	port.tick(self,dt)
	t+=dt
	if mode=="fish" and t>sea.until+sea.window/1000.0:leave("鱼儿溜走了。")
	timer-=dt
	delay-=dt
	if mode=="map" and guide.receipt.size():
		guide.left-=dt
		if guide.left<=0:
			guide.receipt.pop_front()
			guide.left=db.d.atlas[0].receipt_ms/1000.0
	if mode!="map" and ui.busy:
		if mode in ["battle","dialog"]:guide.suspend(self)
		else:ui.cancel()
	if mode=="map" and guide.waiting:
		guide.resume(self)
	if mode=="map" and delay<=0:
		moving=false
		if ui.busy:
			ui.advance(self)
			canvas.queue_redraw()
			return
		if ui.wait_release:
			ui.wait_release=false
			for key in [KEY_UP,KEY_W,KEY_DOWN,KEY_S,KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
				if Input.is_key_pressed(key):ui.wait_release=true
		for pair in [[KEY_UP,KEY_W,Vector2i.UP],[KEY_DOWN,KEY_S,Vector2i.DOWN],[KEY_LEFT,KEY_A,Vector2i.LEFT],[KEY_RIGHT,KEY_D,Vector2i.RIGHT]]:
			if not ui.wait_release and (Input.is_key_pressed(pair[0]) or Input.is_key_pressed(pair[1])):
				World.walk(self,pair[2])
				break
	canvas.queue_redraw()
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and mode not in ["pick","battle"]:save_game()
