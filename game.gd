extends Node2D
const Layout=preload("res://view/layout.gd")
const Combat=preload("res://systems/combat.gd")
const Nursery=preload("res://systems/nursery.gd")
const Inventory=preload("res://systems/inventory.gd")
const Progress=preload("res://systems/progress.gd")
const Saves=preload("res://systems/saves.gd")
const World=preload("res://systems/world.gd")
var db=preload("res://systems/catalog.gd").new()
var closing=false
var arena_server
var launcher:StreamPeerTCP
var launcher_ready=false
var league=preload("res://systems/league.gd").new()
var tower=preload("res://systems/tower.gd").new()
var rail=preload("res://systems/rail.gd").new()
var museum=preload("res://systems/museum.gd").new()
var monsoon=preload("res://systems/monsoon.gd").new()
var tour=preload("res://systems/tour.gd").new()
var sand=preload("res://systems/sand.gd").new()
var river=preload("res://systems/river.gd").new()
var post=preload("res://systems/post.gd").new()
var work=preload("res://systems/workshop.gd").new()
var canvas=preload("res://view/canvas.gd").new()
var audio=preload("res://systems/soundscape.gd").new()
var sprite_cache={}
var story=preload("res://systems/story.gd").new()
var port=preload("res://systems/harbor.gd").new()
var realm=preload("res://systems/realm.gd").new()
var guide=preload("res://systems/guide.gd").new()
var prep=preload("res://systems/preparation.gd").new()
var myths=preload("res://systems/myths.gd").new()
var panels=preload("res://systems/menus.gd").new()
var ui=preload("res://systems/interface.gd").new()
var sea=preload("res://systems/ocean.gd").new()
var path="user://"+Saves.CURRENT_NAME
var records=preload("res://systems/records.gd").new()
var slots=preload("res://systems/slots.gd").new()
var trusted={}
var save_cards={}
var saved_box={}
var recovery=""
var save_notice=0.0
var restraint=true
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
var bag=[]
var reserve={}
var claimed=[]
var stage=Vector2i.ZERO
var climate="晴"
var enemy={}
var turn=1
var choice=0
var note=""
var member=0
var slot=0
var frames=[]
var cast_pair=[]
var frame_time=0.0
var inspect_turn=false
var flee_confirm=false
func playing():return frame_time>0 and frames.size()>0 and delay>0
func play_turn(k):
	frames=[]
	cast_pair=[lead().duplicate(true),enemy.duplicate(true)]
	var wins=records.wins
	Combat.act(self,frames,k==KEY_C)
	if frames.size():
		var cfg=db.d.presentation[0]
		frame_time=(cfg.capture_ms if frames[0][1]=="捕" else cfg.attack_ms)/1000.0/ui.battle_speed
		delay=frame_time*frames.size()
		audio.begin_turn(self,records.wins>wins)
var events=[]
var starters=[]
func beep(hz):audio.tone(self,hz)
func _ready():
	if "--arena-server" in OS.get_cmdline_user_args():
		# quit() is deferred until the end of the frame. The launcher must
		# never receive a ready byte if binding the match port failed.
		set_process(false)
		set_process_input(false)
		arena_server=preload("res://systems/online/server.gd").new()
		var args=OS.get_cmdline_user_args()
		canvas.free()
		var idx=args.find("--console-port")
		var console_port=0
		if idx>=0:
			var port_arg=args[idx+1] if idx+1<args.size() else ""
			if not port_arg.is_valid_int() or int(port_arg)<1 or int(port_arg)>65535:
				get_tree().quit(1)
				return
			console_port=int(port_arg)
		if not arena_server.launch(db):
			get_tree().quit(1)
			return
		if console_port:
			launcher=StreamPeerTCP.new()
			if launcher.connect_to_host("127.0.0.1",console_port)!=OK:
				get_tree().quit(1)
				return
		set_process(true)
		return
	starters=db.d.starters.map(func(row):return row.species)
	bag=db.initial_bag()
	coins=db.d.exploration[0].coins
	story.setup(db)
	post.setup(db)
	river.setup(db)
	sand.setup(db)
	tour.setup(db)
	monsoon.setup(db)
	museum.restore(db)
	work.setup(db)
	port.setup(db)
	add_child(canvas)
	canvas.font.font_names=["Microsoft YaHei","SimHei","Noto Sans CJK SC"]
	canvas.font.font_weight=650
	audio.setup(self)
	realm.setup(self)
	guide.setup(self)
	Saves.resume_game(self)
	ui.setup(self)
	if ui.production and audio.enabled:get_tree().auto_accept_quit=false
func grass(p):return World.grass(self,p)
func blocked(p):return World.blocked(self,p)
func forest(p):return World.forest(self,p)
func lakeside():return zone in [1,4,8,9,12,13]
func encounter(id,lv,boss=false):
	Progress.sync_command(self)
	Combat.begin(self,id,lv,boss)
func party():return units.slice(0,db.rules.max_party)
func lead():return units[active]
func heal():
	for u in units:
		db.reset(u)
		u.hp=db.stat(u,0)
func save_game():
	Progress.sync_command(self)
	return Saves.save_game(self)
func reward(caught):
	if tower.fight:tower.finish(self,true,caught)
	else:Progress.reward(self,caught)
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
	var why=post.gate(self,id,true)
	if why:msg(why);return
	realm.room=0
	zone=id
	steps=0
	pos=post.arrive(self,id,"X") if zone>=db.mail.origin else Vector2i(14,13) if zone>=2 else Vector2i(10,12 if lakeside() else 9)
	leave("抵达 "+db.d.zones[id].name+"   ·   草丛调查   /   M 返回地图")
func use_item(id,index=-1):
	return Inventory.apply(self,id,active if index<0 else index)
func menu(key):
	ui.cancel()
	ui.evolved=false
	mode=key
	guide.drag=false
	note=""
	choice=active if key=="team" else zone if key=="travel" else 0
	slot=0
	member=active
	panels.open(self)
	if key=="omens":myths.open(self)
	if key=="atlas":guide.open_chart(self,zone>=db.mail.origin,zone>=db.rail.origin,zone>=db.river.origin,zone>=db.sand.origin,zone>=db.tour.origin,zone>=db.monsoon.origin)
func size_of():
	match mode:
		"team":return units.size()
		"skills":return db.known(units[member]).size()
		"quests":return db.d.quests.size()
		"workshop":return db.d.recipes.size()
		"travel":return db.d.zones.size()
		"dex":return db.dex.size()
		"bag","shop":return db.d.items.size()
		"pick":return 3
	return 8
func _input(e):
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F11:
		ui.window(self)
		return
	if e is InputEventKey:ui.pointer=Vector2(-1,-1)
	elif e is InputEventMouse:ui.pointer=e.position
	if mode=="league":
		league.input(self,e)
		return
	if prep.visible:
		prep.input(self,e)
		return
	# Tower buttons have their own hit areas and share the preparation sheet.
	if mode!="tower" and prep.source(self):
		var button=Layout.RAIN_PREPARE if mode=="rain_prompt" else Layout.MYTH_PREPARE if mode=="omens" else Layout.DIALOG_PREPARE
		var clicked=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and button.has_point(e.position)
		if clicked or (e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F):
			prep.open(self)
			return
	if mode=="options" and ui.listening.showing:
		ui.listening.input(self,e)
		return
	if e is InputEventMouseMotion and mode in ["title","options","pick"]:
		ui.hover(self,e.position)
		return
	if playing():
		if (e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_SPACE) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT):
			delay=0
			audio.finish(self)
			frames=[]
		return
	if mode=="battle" and inspect_turn:
		if e is InputEventKey and e.pressed and not e.echo or e is InputEventMouseButton and e.pressed:inspect_turn=false
		return
	if mode=="tower":tower.input(self,e);return
	if mode in ["album","identify"]:museum.input(self,e);return
	if mode in ["loom","rain_prompt"]:monsoon.input(self,e);return
	if mode in ["score_desk","concert_prompt"]:tour.input(self,e);return
	if mode in ["dig","revive","sand_prompt"]:sand.input(self,e);return
	if mode=="fishway":river.pool.input(self,e);return
	if mode=="river_prompt":river.prompt_input(self,e);return
	if mode=="lamps":post.lamps.input(self,e);return
	if mode=="shipping":post.input(self,e);return
	if mode=="omens":myths.input(self,e);return
	if picker!="":special_input(e);return
	if mode=="atlas":
		if e is InputEventMouseMotion and guide.drag:
			guide.shift(e.position-guide.anchor)
			guide.anchor=e.position
			return
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed:
			guide.drag=false
			return
	if mode=="tracking" and e is InputEventMouseMotion:
		guide.hover(self,e.position)
		return
	if e is InputEventMouseMotion and mode=="battle":
		for i in 8:
			if Layout.battle(i).has_point(e.position):
				if i!=choice:flee_confirm=false
				choice=i
		return
	var k=0
	if e is InputEventMouseButton and e.pressed:k=ui.mouse(self,e)
	elif e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	if not k:return
	if mode=="map" and k==KEY_N:
		guide.mini=not guide.mini
		ui.preferences(self)
		return
	if mode=="map" and k==KEY_ESCAPE and (guide.waiting or ui.busy):
		guide.stop()
		ui.cancel()
		return
	if mode=="map":guide.stop()
	ui.cancel()
	var ok=k in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_Z]
	var x=int(k in [KEY_D,KEY_RIGHT])-int(k in [KEY_A,KEY_LEFT])
	var y=int(k in [KEY_S,KEY_DOWN])-int(k in [KEY_W,KEY_UP])
	if mode in ["title","options","slots","pick","team","bag","dex","shop","skills","journal","tracking","workshop","travel","quests","atlas"]:
		if k==KEY_ESCAPE:audio.cue(self,"back")
		elif ok:audio.cue(self,"click")
	var menus={KEY_H:"bag",KEY_G:"atlas",KEY_Q:"team",KEY_K:"skills",KEY_B:"shop",KEY_J:"quests",KEY_M:"travel",KEY_I:"dex"}
	if mode=="atlas":
		if k==KEY_L and guide.south_page:guide.open_south_log(self);return
		if k==KEY_L and guide.tour_page:guide.open_tour_log(self);return
		if k==KEY_L and guide.sand_page:guide.open_sand_log(self);return
		if k==KEY_L and guide.river_page:guide.open_river_log(self);return
		if k==KEY_TAB:
			guide.cycle_chart(self)
			return
		if k==KEY_G:mode="map";return
		if ok:guide.follow_goal(self);return
		if k==KEY_HOME:guide.zoom=100;guide.pan=Vector2.ZERO;return
		if k in [KEY_EQUAL,KEY_PLUS,KEY_KP_ADD]:guide.scale_map(self,1);return
		if k in [KEY_MINUS,KEY_KP_SUBTRACT]:guide.scale_map(self,-1);return
		if x or y:guide.shift(-Vector2(x,y)*db.d.atlas[0].pan_step);return
	if mode in ["tracking","journal"]:guide.log_input(self,k,ok,x,y);return
	if mode in ["title","options"]:ui.front(self,k,ok,y,x);return
	if mode=="slots":slots.manage(self,k,ok,y);return
	if mode in ["cast","fish"]:sea.fish(self,k,ok);return
	if mode in ["map","pick"] and k==KEY_F6:slots.open(self);return
	if k==KEY_P:
		realm.muted=not realm.muted
		ui.preferences(self)
		if mode=="map":msg("音乐关闭" if realm.muted else "音乐开启")
		return
	if mode in ["dialog","tune"]:
		if realm.pending>=0:
			if k==KEY_R:realm.toggle_scale(self);return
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
		if k==KEY_F:tower.open(self)
		elif k==KEY_O:museum.album(self)
		elif k==KEY_Y:menu("omens");choice=maxi(0,omen)
		elif k==KEY_V:menu("tracking");choice=guide.tracked
		elif k==KEY_U and records.pin>=0:
			menu("dex")
			panels.move_to(self,records.pin)
		elif k==KEY_ESCAPE:ui.settings(self)
		elif k==KEY_T:realm.rest(self)
		elif k==KEY_L:
			if zone>=db.monsoon.origin:guide.open_south_log(self)
			elif zone>=db.tour.origin:guide.open_tour_log(self)
			elif zone>=db.sand.origin:guide.open_sand_log(self)
			elif zone>=db.river.origin:guide.open_river_log(self)
			else:menu("journal")
		elif k==KEY_C:work.open(self)
		elif k==KEY_R:
			story.quiet=not story.quiet
			save_game()
			msg("避敌已开启，草丛与洞穴可自由通行。" if story.quiet else "避敌已关闭，恢复正常遇敌。")
		elif menus.has(k):menu(menus[k])
		elif k==KEY_TAB:
			cycle()
			save_game()
			msg("首发  "+db.title(lead()))
		elif k==KEY_F5:
			if save_game():
				audio.cue(self,"save")
				msg("已快速保存")
			else:msg("保存失败，未替换原自动档。请按 F6 检查。")
		elif ok:World.interact(self)
		elif delay<=0 and (x or y):World.walk(self,Vector2i(x,y))
		return
	if mode=="result":
		if (ok or k==KEY_ESCAPE) and delay<=0:
			events.clear()
			mode="map"
			timer=3
			story.follow(self)
		return
	if mode=="battle":
		if k==KEY_F:inspect_turn=true;return
		if k==KEY_R and Combat.can_catch(self):
			restraint=not restraint
			flee_confirm=false
			note="体力高于 %d%% 时保留 1 点体力。留手招式始终生效。"%db.math.safe_hp if restraint else "全力攻击，有可能直接击倒目标。留手招式仍会保留 1 点体力。"
			return
		if k==KEY_ESCAPE:
			flee_confirm=false
			note="已取消"
			return
		var hot=Layout.TURN_KEYS.find(k)
		if k in [KEY_KP_1,KEY_KP_2,KEY_KP_3,KEY_KP_4]:hot=k-KEY_KP_1
		if hot>=0:
			choice=hot
			ok=true
		if choice!=7 or x or y or k==KEY_C:flee_confirm=false
		if ok and choice==4:select_battle("换人")
		elif ok and choice==5:select_battle("补给")
		elif ok and choice==6 and Combat.can_catch(self):select_battle("收服")
		elif ok and choice==7 and (not Combat.can_catch(self) or db.rare(enemy.id)) and not flee_confirm:
			flee_confirm=true
			note="确定退出本次挑战？再次确认离开，Esc 取消"
		elif (ok or k==KEY_C) and delay<=0:play_turn(k)
		else:choice=wrapi(choice+x+y*4,0,8)
		return
	if mode=="pick":
		if k==KEY_ESCAPE:ui.title(self);return
		choice=wrapi(choice+x+y,0,3)
		if ok:Saves.start_new(self,starters[choice])
		return
	if tower.menu_return:menus={KEY_Q:"team",KEY_H:"bag",KEY_K:"skills",KEY_B:"shop"}
	panels.input(self,k,ok,x,y,menus)

# The local launcher keeps this loopback stream open. A closed console and
# an explicit stop both release the game port. Direct CLI servers have no owner.
func check_launcher():
	launcher.poll()
	match launcher.get_status():
		StreamPeerTCP.STATUS_CONNECTING:
			return false
		StreamPeerTCP.STATUS_CONNECTED:
			if not launcher_ready:
				launcher.put_u8(2 if arena_server.hub.ladder.damaged else 1)
				launcher_ready=true
			if launcher.get_available_bytes()==0:return true
	get_tree().quit()
	return false

func _process(dt):
	if arena_server:
		if launcher and not check_launcher():return
		arena_server.poll()
		return
	if mode=="league":
		t+=dt
		league.tick(self,dt)
		audio.tick(self,dt)
		canvas.queue_redraw()
		return
	if units.size() and mode not in ["title","options","pick","slots"]:records.seconds+=dt
	if save_notice>0:save_notice-=dt
	if playing():
		t+=dt
		delay=maxf(0,delay-dt)
		if not delay:
			audio.finish(self)
			frames=[]
		else:audio.frame(self)
		canvas.queue_redraw()
		return
	frames=[]
	ui.transition=maxf(0,ui.transition-dt)
	if ui.last_room!=realm.room or ui.last_zone!=zone:
		if ui.last_room>=0:
			ui.transition=db.d.exploration[0].fade_ms/1000.0
			ui.wait_release=true
		ui.last_room=realm.room
		ui.last_zone=zone
	realm.tick(self,dt)
	if mode=="score_desk":tour.desk.tick(self,dt)
	port.tick(self,dt)
	t+=dt
	if mode=="fish" and t-dt<sea.until and sea.until<=t and t<=sea.until+sea.window/1000.0:audio.cue(self,"bite")
	if mode=="fish" and t>sea.until+sea.window/1000.0:sea.retry(self)
	timer-=dt
	delay-=dt
	if mode=="tower":tower.tick(self)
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
				if is_processing_input() and Input.is_key_pressed(key):ui.wait_release=true
		for pair in [[KEY_UP,KEY_W,Vector2i.UP],[KEY_DOWN,KEY_S,Vector2i.DOWN],[KEY_LEFT,KEY_A,Vector2i.LEFT],[KEY_RIGHT,KEY_D,Vector2i.RIGHT]]:
			if is_processing_input() and not ui.wait_release and (Input.is_key_pressed(pair[0]) or Input.is_key_pressed(pair[1])):
				World.walk(self,pair[2])
				break
	canvas.queue_redraw()
func _notification(what):
	if arena_server:
		if what==NOTIFICATION_PREDELETE:
			arena_server.stop()
			if launcher:launcher.disconnect_from_host()
		return
	if what==NOTIFICATION_WM_CLOSE_REQUEST and not closing:close_window()

func stop_session():
	if mode=="league":
		league.link.close()
		if league.net:league.net.close()
	audio.shutdown()

func drain_time():
	return clampf(AudioServer.get_output_latency()+2.0*AudioServer.get_time_to_next_mix(),0.10,0.35)

func _exit_tree():
	# A direct SceneTree.quit(), including --quit-after, skips WM_CLOSE.
	# The mixer thread still owns its last block, but there are no tree
	# frames left for a timer. Never save in this fallback.
	if arena_server or not ui.production or closing:return
	var live=audio.enabled
	stop_session()
	if live:OS.delay_msec(ceili(1000.0*drain_time()))

func close_window():
	if closing:return
	closing=true
	set_process(false)
	set_process_input(false)
	if mode not in ["league","title","pick","battle"] and not (mode=="options" and ui.origin!="map") and not (mode=="slots" and slots.origin!="map"):
		if (mode=="tower" or tower.menu_return) and tower.page!="select":tower.write(self)
		else:save_game()
	var live=audio.enabled
	stop_session()
	if not ui.production:return
	if live:await get_tree().create_timer(drain_time()).timeout
	get_tree().quit()

var picker=""
var cursor=0
var ball=2
var replacement=0
var remedy=0
var subject=0
var used_items={}
var omen:
	get:return records.tracker
	set(value):records.tracker=value
var summon=-1
func select_battle(kind):
	picker=kind
	cursor=0
	if picker=="补给":
		for a in db.d.remedies:
			if Inventory.target(self,a.item)>=0:
				cursor=a.id
				break
		return
	for i in (db.balls.size() if picker=="收服" else party().size()):
		if (bag[db.balls[i]]>0 if picker=="收服" else i!=active and units[i].hp>0):
			cursor=i
			return
	picker=""
	note="没有可用的收服球" if kind=="收服" else "没有可出战的替补"
func witness(o):return db.witnesses[o.condition].npc
func condition(o):
	return realm.matches(o.zone,o.condition,realm.day,realm.minutes)
func gate(o):
	if db.form_start[o.species] in records.bonded:return "已结缘"
	if db.legendary(o.species) and not story.finished:return "先击败星龙"
	if story.bells.size()<o.goal:return "共鸣 %d 处遗迹"%o.goal
	if o.zone not in story.bells:return "先唤醒当地遗迹"
	return "可以赴约" if condition(o) else "等待"+o.condition
func special_input(e):
	var count=db.balls.size() if picker=="收服" else db.d.remedies.size() if picker=="补给" else party().size()
	var batch=Layout.PICK_COUNT
	var page=cursor/batch
	var pages=ceili(float(count)/batch)
	var first=page*batch
	var visible_rows=mini(count-first,batch)
	var k=0
	if e is InputEventMouseMotion:
		for i in visible_rows:
			if Layout.selector(i).has_point(e.position):cursor=first+i
		return
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	elif e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
			MOUSE_BUTTON_WHEEL_UP:k=KEY_UP
			MOUSE_BUTTON_WHEEL_DOWN:k=KEY_DOWN
			MOUSE_BUTTON_LEFT:
				var p=e.position
				if picker=="收服" and Layout.PICK_SUGGEST.has_point(p):k=KEY_R
				if pages>1 and Layout.PICK_PREV.has_point(p):k=KEY_PAGEUP
				if pages>1 and Layout.PICK_NEXT.has_point(p):k=KEY_PAGEDOWN
				for i in visible_rows:
					if Layout.selector(i).has_point(p):
						cursor=first+i
						k=KEY_ENTER
				if Rect2(334,225,62,26).has_point(p):k=KEY_ESCAPE
	else:return
	if picker=="收服" and k==KEY_R:
		var best=Combat.best_ball(self)
		if best>=0:cursor=db.balls.find(best)
		return
	if pages>1 and k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D,KEY_PAGEUP,KEY_PAGEDOWN,KEY_TAB]:
		var change=1 if k in [KEY_RIGHT,KEY_D,KEY_PAGEDOWN,KEY_TAB] else -1
		cursor=mini(count-1,wrapi(page+change,0,pages)*batch+cursor%batch)
		return
	if k>=KEY_KP_1 and k<KEY_KP_1+visible_rows:k=KEY_1+(k-KEY_KP_1)
	if k>=KEY_1 and k<KEY_1+visible_rows:
		cursor=first+k-KEY_1
		k=KEY_ENTER
	if k==KEY_ESCAPE:
		if picker=="用药":
			cursor=db.d.remedies.find_custom(func(a):return a.item==remedy)
			picker="补给"
		elif picker!="替补":picker=""
		return
	if k in [KEY_ENTER,KEY_SPACE,KEY_E,KEY_Z]:
		if picker=="收服":
			choice=6
			ball=db.balls[cursor]
			if not bag[ball]:return
		elif picker=="补给":
			remedy=db.d.remedies[cursor].item
			subject=Inventory.target(self,remedy)
			if subject<0:return
			if db.d.items[remedy].effect!="全队回复":
				picker="用药"
				cursor=subject
				return
			choice=5
		elif picker=="用药":
			if Inventory.combat_reason(self,remedy,cursor):return
			subject=cursor
			choice=5
		else:
			if cursor==active or units[cursor].hp<=0:return
			if picker=="替补":
				active=cursor
				lead().fresh=true
				picker=""
				note=db.title(lead())+" 接替出战"
				return
			choice=4
			replacement=cursor
		picker=""
		play_turn(KEY_ENTER)
		return
	var delta=int(k in [KEY_S,KEY_DOWN,KEY_RIGHT])-int(k in [KEY_W,KEY_UP,KEY_LEFT])
	cursor=wrapi(cursor+delta,0,count)
