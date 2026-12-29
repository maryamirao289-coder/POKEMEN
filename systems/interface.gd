extends RefCounted
var pointer=Vector2(-1,-1)
var navigator=preload("res://systems/routing.gd").new()
var busy=false
var targeted=false
var target=Vector2i.ZERO
var local=-1
var route=[]
var interact=false
var exit_dir=Vector2i.ZERO
var camera=Vector2.ZERO
var origin="title"
var effects=true
var listening=preload("res://systems/listening.gd").new()
enum TitleScene {RIVER,COAST,DAWN,SAND,AURORA,MONSOON}
const THEMES=["洄声水道","海岸灯塔","晨曦山村","逐星沙海","极光巡演","南麓织雨谷"]
var theme=TitleScene.MONSOON
var battle_speed=1.0
var motion=true
var full=false
var speeds=[]
var speed_index=0
var markers=true
var config=ConfigFile.new()
var production=false
var confirm=false
var evolved=false
var signs=[]
var transition=0.0
var last_room=-1
var last_zone=-1
var wait_release=false
const BUTTONS=[KEY_Q,KEY_H,KEY_I,KEY_B,KEY_M,KEY_L,KEY_C,KEY_F6,KEY_ESCAPE]
const HOTKEYS=["Q","H","I","B","M","L","C","F6","Esc"]
const LABELS=["队伍","背包","图鉴","商店","旅行","手记","工坊","存档","设置"]
func setup(g):
	var prefs=g.db.d.presentation[0]
	speeds=[prefs.normal_speed/100.0,prefs.brisk_speed/100.0,prefs.fast_speed/100.0]
	battle_speed=speeds[0]
	production=g.path.begins_with("user://")
	if not production:return
	config.load("user://preferences.cfg")
	g.audio.preferences(config,true)
	load_theme(config)
	effects=config.get_value("audio","effects",true)==true
	markers=config.get_value("map","markers",true)==true
	g.guide.mini=config.get_value("map","mini",true)==true
	motion=config.get_value("display","motion",true)==true
	g.realm.muted=config.get_value("audio","mute",g.realm.muted)==true
	var pref=config.get_value("battle","speed",0)
	speed_index=clampi(pref,0,speeds.size()-1) if pref is int else 0
	battle_speed=speeds[speed_index]
	full=config.get_value("display","full",false)==true
	if full:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:fit_window.call_deferred()
	title(g)
func load_theme(settings):
	var old=TitleScene.COAST if settings.get_value("display","classic",false)==true else TitleScene.RIVER
	var saved=settings.get_value("display","theme",old if settings.has_section_key("display","classic") else TitleScene.MONSOON)
	theme=saved if saved is int and saved>=0 and saved<THEMES.size() else old
func preferences(g):
	if not production:return
	g.audio.preferences(config,false)
	config.set_value("display","theme",theme)
	config.set_value("audio","effects",effects)
	config.set_value("audio","mute",g.realm.muted)
	config.set_value("map","markers",markers)
	config.set_value("map","mini",g.guide.mini)
	config.set_value("display","motion",motion)
	config.set_value("display","full",full)
	config.set_value("battle","speed",speed_index)
	if config.save("user://preferences.cfg")!=OK:g.note="设置暂时无法保存"
# Resize only an oversized client. Account for the title bar and taskbar
# before choosing an integer multiple of the project's pixel canvas.
static func fitted_size(base,client,desktop,frame):
	var space=desktop-frame
	if base.x<=0 or base.y<=0 or space.x<=0 or space.y<=0:return client
	if client.x<=space.x and client.y<=space.y:return client
	var scale=mini(space.x/base.x,space.y/base.y)
	if scale<1:return Vector2i(mini(space.x,client.x),mini(space.y,client.y))
	return base*scale

func fit_window():
	if not production or full or DisplayServer.get_name()=="headless":return
	if DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_WINDOWED:return
	var bounds=DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var client=DisplayServer.window_get_size()
	var frame=DisplayServer.window_get_size_with_decorations()-client
	var base=Vector2i(ProjectSettings.get_setting("display/window/size/viewport_width"),ProjectSettings.get_setting("display/window/size/viewport_height"))
	var wanted=fitted_size(base,client,bounds.size,frame)
	if wanted==client:return
	var offset=DisplayServer.window_get_position()-DisplayServer.window_get_position_with_decorations()
	DisplayServer.window_set_size(wanted)
	DisplayServer.window_set_position(bounds.position+(bounds.size-wanted-frame)/2+offset)

func window(g):
	full=not full
	if production:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED)
		if not full:fit_window.call_deferred()
	preferences(g)
func hover(g,p):
	var count=5 if g.mode=="title" else 3 if g.mode=="pick" else 7
	for i in count:
		var cell=g.Layout.title(i) if g.mode=="title" else g.Layout.starter(i) if g.mode=="pick" else g.Layout.option(i)
		if cell.has_point(p):
			if g.choice!=i and confirm:confirm=false;g.note=""
			g.choice=i
			return
func title(g):
	listening.close(g)
	g.mode="title"
	g.moving=false
	g.choice=int(g.units.is_empty())
	g.note=g.recovery
	confirm=false
func settings(g):
	origin=g.mode
	g.menu("options")
func front(g,k,ok,y,x):
	if g.mode=="options":
		if k==KEY_R:listening.open(g);return
		if k==KEY_C:
			theme=(theme+1)%THEMES.size()
			preferences(g)
			return
		if k==KEY_T and origin=="map":
			if g.save_game():title(g)
			else:g.note="保存失败。请按 Esc 返回检查。"
			return
		if k==KEY_ESCAPE or (ok and g.choice==6):
			g.mode=origin
			g.choice=0 if origin=="map" else 3
			g.note=""
			return
		g.choice=wrapi(g.choice+y,0,7)
		if ok or x:
			match g.choice:
				0:g.realm.muted=not g.realm.muted
				1:
					speed_index=wrapi(speed_index+(x if x else 1),0,speeds.size())
					battle_speed=speeds[speed_index]
				2:effects=not effects
				3:motion=not motion
				4:markers=not markers
				5:window(g);return
			preferences(g)
		return
	if k==KEY_P:
		g.league.open(g)
		return
	if k==KEY_ESCAPE:
		confirm=false
		g.note=""
		return
	if y:
		confirm=false
		g.note=""
		g.choice=wrapi(g.choice+y,0,5)
	if not ok:return
	match g.choice:
		0:
			if g.units.is_empty():g.note="暂无自动存档"
			else:g.mode="map";g.timer=0;g.delay=0.2;g.note=""
		1:
			if not g.units.is_empty() and not confirm:
				confirm=true
				g.note="保留原进度并新建自动档，再按一次确认"
				return
			g.menu("pick")
		2:g.slots.open(g)
		3:settings(g)
		4:g.league.open(g)
func reset(g):
	g.records=preload("res://systems/records.gd").new()
	g.tower.restore({})
	g.rail.restore({})
	g.river.restore(g,{})
	g.sand.setup(g.db)
	g.tour.setup(g.db)
	g.monsoon.setup(g.db)
	g.museum.restore(g.db)
	g.post.setup(g.db)
	g.work.setup(g.db)
	g.recovery=""
	g.frames=[]
	g.cast_pair=[]
	g.inspect_turn=false
	g.flee_confirm=false
	g.picker=""
	g.timer=0
	g.delay=0
	g.enemy={}
	g.story.after=[]
	g.save_error=false
	g.save_notice=0.0
	g.guide.stop()
	g.omen=-1
	g.summon=-1
	var show_mini=g.guide.mini
	g.guide=preload("res://systems/guide.gd").new()
	g.guide.setup(g)
	g.guide.mini=show_mini
	g.units=[]
	g.active=0
	g.badges=0
	g.coins=g.db.d.exploration[0].coins
	g.bag=g.db.initial_bag()
	g.reserve={}
	g.next_uid=1
	g.claimed=[]
	g.events=[]
	g.zone=0
	g.pos=Vector2i(10,9)
	g.face=Vector2i.DOWN
	g.steps=0
	g.moving=false
	g.story=preload("res://systems/story.gd").new()
	g.story.setup(g.db)
	g.port=preload("res://systems/harbor.gd").new()
	g.port.setup(g.db)
	g.sea.flags=0
	var w=g.realm
	w.day=1
	w.minutes=g.db.field.start_time
	w.room=0
	w.delivered=0
	w.defeated=[]
	w.pending=-1
	w.trainer=-1
	w.round_index=0
func cancel():
	busy=false
	interact=false
	targeted=false
	local=-1
	route=[]
	exit_dir=Vector2i.ZERO
func plan(g,screen,precise=false):
	cancel()
	g.timer=0
	var room=g.realm.room
	var p=Vector2i(((screen-camera)/16).floor())
	var bounds=Rect2i(0,0,30,17)
	interact=false
	var sign_hit=false
	for sign in ([] if precise else signs):
		if sign[0].has_point(screen):
			p=sign[1]
			if sign.size()>2:
				local=sign[2]
				if local>=0:
					p=g.port.at(local)
					interact=true
			sign_hit=true
			break
	# Radar clicks refer to individual cells. Only direct clicks on the map
	# should snap to protruding roofs, heads, boats or a guardian's sprite.
	if not precise and room==0 and not g.zone and p.x==5 and p.y in [13,14]:p=g.port.ENTRY
	if not room and not bounds.has_point(p):
		var d=Vector2i(signi(p.x) if p.x<0 else int(p.x>=30),signi(p.y) if p.y<0 else int(p.y>=17))
		if d not in g.realm.DIRS or g.realm.neighbor(g.zone,d)<0:g.msg("这里没有通路");return
		if not sign_hit and navigator.adjacent(g,d,p):return
		exit_dir=d
		p=Vector2i(0 if d.x<0 else 29 if d.x else 10,0 if d.y<0 else 16 if d.y else 10)
	if not sign_hit and ((room==0 and not g.zone) or room==3):
		for i in range(0 if not room else 4,4 if not room else 8):
			var foot=g.port.feet(i)
			if (p==g.port.at(i) if precise else Rect2(foot-Vector2(8,24),Vector2(16,25)).has_point(screen-camera)):
				p=g.port.at(i)
				local=i
				interact=true
				break
	if local<0:
		if room>=g.db.mail.origin:
			if not precise:
				for dy in [0,1]:
					var near=p+Vector2i(0,dy)
					if g.port.tile(room,near) in g.post.INDOORS:
						p=near
						break
			interact=g.port.tile(room,p) in g.post.INDOORS
		elif room>=3:
			if room==3 and not precise and p.x in [4,5,6] and p.y in [13,14]:p=Vector2i(5,13)
			if room==3 and not precise and p.x in [17,18] and p.y in [11,12] and local<0:p=Vector2i(17,12)
			if room==3 and not precise and Rect2(392,52,32,32).has_point(screen-camera):p=Vector2i(25,4)
			if room in [9,10]:
				if p.y in range(4,8) and p.x in range(10,20):p=Vector2i(14,8)
				if p.y in [10,11] and p.x in range(7,11):p=Vector2i(9,9)
				if p.y in [10,11] and p.x in range(19,23):p=Vector2i(20,9)
			if room==3 and not precise and not sign_hit and p.y in range(4,7) and (p.x in range(4,9) or p.x in range(17,22)):p=Vector2i(6 if p.x<10 else 19,6)
			var code=g.port.tile(room,p)
			interact=code in g.port.HINTS or code in ["T","V","F","Q"]
		elif room:
			if p.y<=7 and p.x in range(10,20):p=Vector2i(15,8)
			if not precise:
				for foot in [Vector2i(8,9),Vector2i(21,10)]:
					if Rect2(Vector2(foot*16)-Vector2(0,13),Vector2(16,29)).has_point(screen-camera):p=foot
			interact=p in [Vector2i(8,9),Vector2i(21,10),Vector2i(15,8),Vector2i(15,13)]
		else:
			if not g.zone and p.y in range(3,7) and (p.x in range(4,9) or p.x in range(12,17)):
				p=Vector2i(6 if p.x<10 else 14,7)
			if not precise and g.zone in [0,1] and p.x==25 and p.y in range(5 if g.zone else 7,8 if g.zone else 10):p.y=7 if g.zone else 9
			if not g.zone:interact=p in [Vector2i(6,7),Vector2i(14,7),Vector2i(12,8),Vector2i(25,9),g.port.ENTRY]
			if g.zone==1:interact=p in [Vector2i(6,11),Vector2i(25,7),Vector2i(g.db.river.entry_x,g.db.river.entry_y)]
			if g.zone>=g.db.river.origin:
				var stops=g.monsoon.STOPS if g.zone>=g.db.monsoon.origin else g.tour.STOPS if g.zone>=g.db.tour.origin else g.sand.STOPS if g.zone>=g.db.sand.origin else g.river.STOPS
				var tile=g.realm.ground(g.zone,p)
				if tile=="h":p=g.guide.point(g,g.zone,"I")
				elif not precise and tile not in stops:
					var lower=p+Vector2i.DOWN
					if g.realm.ground(g.zone,lower) in ["N","Q","T","H","W","O","I","K"]:p=lower
				interact=g.realm.ground(g.zone,p) in stops
			elif g.zone>=g.db.mail.origin:
				var cell=g.realm.ground(g.zone,p)
				if cell=="h" or cell=="D":p=g.guide.point(g,g.zone,"I" if g.zone>=g.db.rail.origin else "D")
				elif cell=="l":p.y+=1
				elif not precise and cell not in g.post.STOPS:
					var lower=p+Vector2i.DOWN
					if g.realm.ground(g.zone,lower) in ["N","Q","H","T","O"]:p=lower
				interact=g.realm.ground(g.zone,p) in g.post.STOPS
			elif g.zone>=2:
				for dy in ([0] if precise else [0,1,2]):
					if g.realm.ground(g.zone,p+Vector2i(0,dy)) in ["N","H","B","L","S","R","E","P","J"]:
						p.y+=dy
						interact=true
						break
			if g.realm.trainers.has(g.zone):
				var t=g.realm.trainers[g.zone]
				if (not precise and not sign_hit and Rect2(Vector2(t)*16-Vector2(0,20),Vector2(16,36)).has_point(screen-camera)) or t==p:
					p=t
					interact=true
	if not bounds.has_point(p):cancel();return
	target=p
	find_path(g,p)
func find_path(g,p):
	var planned=navigator.find(g,p,interact)
	if planned!=null:
		route=planned
		busy=true
		return
	cancel()
	g.msg("无法到达，试试附近的入口。")
func advance(g):
	if local>=0 and target!=g.port.at(local):
		target=g.port.at(local)
		find_path(g,target)
		if not busy:g.guide.stop()
		return
	if route.size():
		var before=g.pos
		g.World.walk(g,route.pop_front())
		if g.mode in ["battle","dialog"]:g.guide.suspend(g)
		elif g.mode!="map":cancel()
		elif before==g.pos:
			find_path(g,target)
			if not busy:g.guide.stop()
		return
	var old=g.guide.node(g)
	if exit_dir!=Vector2i.ZERO:g.World.walk(g,exit_dir)
	elif interact:
		targeted=true
		if target!=g.pos:g.face=target-g.pos
		g.World.interact(g)
	cancel()
	g.guide.finish(g,old)
func mouse(g,e):
	var p=e.position
	if g.mode=="atlas" and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		g.guide.scale_map(g,1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else -1,p)
		return 0
	if e.button_index==MOUSE_BUTTON_RIGHT:
		if g.mode=="map" and (g.guide.waiting or busy):
			g.guide.stop()
			cancel()
			return 0
		return KEY_ESCAPE
	if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if g.mode=="dex" and g.panels.pending=="album":return KEY_PAGEUP if e.button_index==MOUSE_BUTTON_WHEEL_UP else KEY_PAGEDOWN
		if g.mode=="team" and g.panels.pending=="box" and not g.panels.boxes.screen:return KEY_PAGEUP if e.button_index==MOUSE_BUTTON_WHEEL_UP else KEY_PAGEDOWN
		if g.mode in ["tracking","journal","team","bag","workshop","shop","skills","dex","quests","travel"]:return KEY_UP if e.button_index==MOUSE_BUTTON_WHEEL_UP else KEY_DOWN
		return 0
	if e.button_index!=MOUSE_BUTTON_LEFT:return 0
	if g.mode=="slots":return g.slots.mouse(g,p)
	if g.mode=="battle":
		if g.Layout.INFO.has_point(p):return KEY_F
		if g.Layout.RESTRAINT.has_point(p) and g.Combat.can_catch(g):return KEY_R
		if g.Layout.PURIFY.has_point(p) and g.lead().state!="":return KEY_C
		for i in 8:
			if g.Layout.battle(i).has_point(p):g.choice=i;return KEY_ENTER
		return 0
	if g.mode=="options" and g.Layout.AUDIO_BUTTON.has_point(p):return KEY_R
	if g.mode=="options" and g.Layout.STYLE_BUTTON.has_point(p):return KEY_C
	if g.mode=="options" and Rect2(250,232,204,26).has_point(p):return KEY_T if origin=="map" else KEY_ESCAPE
	if g.mode in ["title","options"]:
		for i in (5 if g.mode=="title" else 7):
			var cell=g.Layout.title(i) if g.mode=="title" else g.Layout.option(i)
			if cell.has_point(p):
				if g.choice!=i:confirm=false
				g.choice=i
				return KEY_ENTER
		return 0
	if g.mode=="pick":
		if Rect2(7,6,62,24).has_point(p):return KEY_F6
		if Rect2(411,6,62,24).has_point(p):return KEY_ESCAPE
		for i in 3:
			if g.Layout.starter(i).has_point(p):g.choice=i;return KEY_ENTER
		return 0
	if g.mode in ["tracking","journal"]:return g.guide.mouse(g,p)
	if g.mode=="dialog":
		if g.realm.can_scale(g) and g.Layout.DIALOG_SCALE.has_point(p):return KEY_R
		if g.Layout.DIALOG_CLOSE.has_point(p):return KEY_ESCAPE
		if g.Layout.DIALOG_BACK.has_point(p):return KEY_LEFT
		return KEY_ENTER
	if g.mode=="map":return map_mouse(g,p)
	if g.mode=="tune":
		if g.Layout.TUNE_CLOSE.has_point(p):return KEY_ESCAPE
		if g.Layout.TUNE_UNDO.has_point(p):return KEY_BACKSPACE
		for i in 3:
			if g.Layout.tone(i).has_point(p):g.choice=i;return KEY_ENTER
		return 0
	if g.mode=="atlas":
		if p.y<42:
			if g.Layout.ATLAS_BASE.has_point(p):g.guide.open_chart(g,false);return 0
			if g.Layout.ATLAS_SOUTH.has_point(p):g.guide.open_chart(g,true,false,false,false,false,true);return 0
			if g.Layout.ATLAS_TOUR.has_point(p):g.guide.open_chart(g,true,false,false,false,true);return 0
			if g.Layout.ATLAS_SAND.has_point(p):g.guide.open_chart(g,true,false,false,true);return 0
			if g.Layout.ATLAS_RIVER.has_point(p):g.guide.open_chart(g,true,true,true);return 0
			if g.Layout.ATLAS_RAIL.has_point(p):g.guide.open_chart(g,true,true);return 0
			if g.Layout.ATLAS_MAIL.has_point(p):g.guide.open_chart(g,true);return 0
			if p.x>=430:return KEY_ESCAPE
			if p.x>=382:g.guide.scale_map(g,1)
			elif p.x>=332:g.guide.scale_map(g,-1)
			elif p.x>=274 and g.guide.south_page and g.guide.zoom==100:g.guide.open_south_log(g)
			elif p.x>=274 and g.guide.tour_page and g.guide.zoom==100:g.guide.open_tour_log(g)
			elif p.x>=274 and g.guide.sand_page and g.guide.zoom==100:g.guide.open_sand_log(g)
			elif p.x>=274 and g.guide.river_page and g.guide.zoom==100:g.guide.open_river_log(g)
			elif p.x>=274:g.guide.zoom=100;g.guide.pan=Vector2.ZERO
			return 0
		if g.Layout.ATLAS_GO.has_point(p):return KEY_ENTER
		if p.y>=248:return 0
		for i in 4:
			if Rect2(11+i*116,202,110,22).has_point(p):
				g.guide.chart_stop(g,i)
				return 0
		for id in g.guide.chart_ids(g):
			if p.y<197 and g.guide.cell(g,id).has_point(p):
				g.guide.visit_chart(g,id)
				return 0
		g.guide.drag=true
		g.guide.anchor=p
		return 0
	if g.mode in g.panels.NAMES:return g.panels.mouse(g,p)
	return g.sea.mouse(g,e)

func map_mouse(g,p):
	var layout=g.Layout
	if layout.HUD_PLACE.has_point(p):return KEY_M
	if layout.HUD_LEAD.has_point(p):return KEY_Q
	if layout.HUD_PARTY.has_point(p):return KEY_L
	if layout.HUD_COINS.has_point(p):return KEY_B
	if layout.HUD_TIME.has_point(p):return KEY_G
	if layout.HUD_TOWER.has_point(p):return KEY_F
	if layout.HUD_TRACK.has_point(p):
		if g.omen>=0:return KEY_Y
		if g.guide.next(g,g.guide.tracked).is_empty():return KEY_V
		g.guide.track(g,g.guide.tracked)
		return 0
	if layout.HUD_TASK.has_point(p):return KEY_V
	if layout.HUD_MYTH.has_point(p):return KEY_Y
	if layout.HUD_QUIET.has_point(p):return KEY_R
	if layout.HUD_REST.has_point(p):return KEY_T
	if layout.HUD_ATLAS.has_point(p):return KEY_G
	if layout.HUD_MINI.has_point(p):return KEY_N
	if layout.HUD_PIN.has_point(p) and g.records.pin>=0:return KEY_U
	if layout.HUD_FOCUS.has_point(p):
		if busy:return KEY_ESCAPE
		if g.World.focus(g):return KEY_E
	for i in BUTTONS.size():
		if layout.dock(i).has_point(p):return BUTTONS[i]
	if p.y<48 or p.y>=244 or p.x<0 or p.x>=480:return 0
	g.guide.stop()
	if g.guide.mini and layout.radar(g).has_point(p):
		var tile=Vector2i((p-layout.radar(g).position)/3)
		plan(g,camera+Vector2(tile*16)+Vector2(8,10),true)
	else:plan(g,p)
	return 0
