extends RefCounted
# Two independent pairs keep the area theme and weather bed continuous.
# One background request per pair. A quick change of scene cannot queue
# dozens of streams or replace the audible track with an unfinished load.
var mix
var scores=[]
var by_key={}
var by_element={}
var volumes=[]
var defaults=[]
var preview=-1
var stream_pairs=[]
var voices=[]
var next_voice=0
var tones={}
var effects={}
var loops={}
var pending=["-","-"]
var cache_size
var probe_seconds
var next_probe=0.0
var driver=""
var output_issue=""
var retry_until=-1.0
var dropped_cues=0
var stalled_frames=0
var last_tick_ms=-1
var longest_gap_ms=0
var clock=0.0
var last_click=-1.0
var ready=false
var enabled=false
var turn_key=-1
var impact=false
var finale=""
var area_marks={}
var last_bgm=-1
var air="-"
var position=0.0
var length=0.0
var bgm=""
var last_cue=""

func setup(g):
	mix=g.db.d.mixer[0]
	probe_seconds=mix.get("probe_ms",2000)/1000.0
	cache_size=mix.get("cache_size",5)
	enabled=DisplayServer.get_name()!="headless"
	scores=g.db.d.scores
	defaults=[mix.default_music,mix.default_fx,mix.default_air]
	volumes=defaults.duplicate()
	for row in scores:by_key[row.source]=row
	for row in g.db.d.sounds:
		by_key[row.source]=row
		if row.kind=="战斗":by_element[row.name]=row.source
		# All short cues together are smaller than a single long score.
		if enabled and row.kind!="环境":fetch(row.source,false)
	for i in 2:
		var pair=[]
		for j in 2:
			var player=AudioStreamPlayer.new()
			g.add_child(player)
			pair.append({"node":player,"key":"-","gain":0.0,"base":0.0})
		stream_pairs.append(pair)
	for i in mix.voices:
		var voice=AudioStreamPlayer.new()
		g.add_child(voice)
		voices.append(voice)
	ready=true
	if enabled:probe_output(true)

# The default endpoint belongs to the OS. Never change the system volume,
# store a device name or route sound to another named device on disconnect.
func diagnose(backend,missing,stalled):
	if backend=="Dummy":return "无声驱动"
	if missing:return "未连接输出"
	if stalled:return "混音中断"
	return ""

func probe_output(inspect_devices=false):
	if not ready or not enabled:return
	next_probe=clock+probe_seconds
	driver=AudioServer.get_driver_name()
	var stale=AudioServer.get_time_since_last_mix()>=probe_seconds
	var missing=false
	# WASAPI enumeration can block. Avoid it on the normal gameplay path.
	if driver=="WASAPI" and (inspect_devices or stale or output_issue):
		var devices=AudioServer.get_output_device_list()
		missing=devices.is_empty() or (devices.size()==1 and devices[0]=="Default")
	var previous=output_issue
	output_issue=diagnose(driver,missing,stale)
	if output_issue!=previous:
		print("Audio @",Time.get_ticks_msec()," ms: ",driver," ",output_issue if output_issue else "resumed")
		if output_issue=="混音中断" and driver=="WASAPI":AudioServer.output_device="Default"
		if not output_issue:restart_loops()
	elif not output_issue:restart_loops(true)

func restart_loops(only_stopped=false):
	for pair in stream_pairs:
		for state in pair:
			var player=state.node
			if not player.stream or state.key=="-":continue
			if only_stopped and player.playing:continue
			var offset=player.get_playback_position() if player.playing else (position if state.key==bgm else 0.0)
			player.stop()
			state.gain=0.0
			player.volume_db=-80
			player.play(fposmod(offset,player.stream.get_length()))

func reconnect():
	if not ready:return
	retry_until=clock+probe_seconds
	if not enabled:return
	# A fallback to Dummy is permanent for this engine process. Retrying a
	# sound there would give false confirmation even though no audio is sent.
	var previous=output_issue
	if AudioServer.get_driver_name()!="Dummy":AudioServer.output_device="Default"
	probe_output(true)
	if not output_issue and not previous:restart_loops()
	trace_mix("retry")

# Game delta is clamped after a hitch. Measure wall time also during battle
# frames, where the animation owns the update instead of the world clock.
func sample_frame():
	var now=Time.get_ticks_msec()
	if last_tick_ms>=0 and now-last_tick_ms>=mix.action_ms:
		stalled_frames+=1
		longest_gap_ms=maxi(longest_gap_ms,now-last_tick_ms)
	last_tick_ms=now

func trace_mix(event):
	print("Audio ",event," @",Time.get_ticks_msec()," ms: ",driver," slow_frames=",stalled_frames," max_gap_ms=",longest_gap_ms," dropped_cues=",dropped_cues)

func output_hint():
	match output_issue:
		"无声驱动":return "当前进程仍无输出。请连接耳机，保存进度后重启游戏" if clock<retry_until else "启动时未打开音频，请先连接耳机，保存进度后退出并重启游戏"
		"未连接输出":return "请连接耳机，再按 F5 重连系统默认输出"
		"混音中断":return "请按 F5 重连，若仍无声请保存进度后重启游戏"
	if clock<retry_until:return "已请求默认输出，请试听确认。仍无声时请保存进度后重启游戏"
	return ""

# Stop every playing voice while its node is still alive. A driver may
# retain the final mix block until the next audio tick.
func shutdown():
	if not ready:return
	if enabled:trace_mix("stop")
	ready=false
	enabled=false
	for pair in stream_pairs:
		for state in pair:release_channel(state,false)
	for player in voices:
		player.stop()
		player.stream=null
	tones.clear()
	for index in pending.size():collect_track(index,true)
	loops.clear()
	effects.clear()

func preferences(cfg,reading):
	var labels=["music_level","effects_level","air_level"]
	for i in labels.size():
		if reading:
			var value=cfg.get_value("audio",labels[i],defaults[i])
			volumes[i]=clampi(value,0,mix.levels) if value is int else defaults[i]
		else:cfg.set_value("audio",labels[i],volumes[i])

func remember(key,track,looped):
	if track and looped and track.loop_mode==AudioStreamWAV.LOOP_DISABLED:
		track.loop_mode=AudioStreamWAV.LOOP_FORWARD
		track.loop_end=roundi(track.get_length()*track.mix_rate)
	if track:
		if looped:
			loops.erase(key)
			loops[key]=track
			if loops.size()>cache_size:loops.erase(loops.keys()[0])
		else:effects[key]=track
	return track

func fetch(key,looped):
	if looped and loops.has(key):return remember(key,loops[key],true)
	if not looped and effects.has(key):return effects[key]
	return remember(key,load("res://music/"+key+".wav") as AudioStreamWAV,looped)

func collect_track(index,wait=false):
	var key=pending[index]
	if key=="-":return
	var path="res://music/"+key+".wav"
	var status=ResourceLoader.load_threaded_get_status(path)
	if not wait and status==ResourceLoader.THREAD_LOAD_IN_PROGRESS:return
	pending[index]="-"
	if status!=ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		var track=ResourceLoader.load_threaded_get(path) as AudioStreamWAV
		if not wait:remember(key,track,true)

func channel(g,id):
	if not ready or (id==0 and g.realm.muted) or (id==1 and not g.ui.effects):return 0.0
	return float(volumes[id])/mix.levels

func choose(g):
	var mode=g.mode
	if mode=="options" and preview>=0:return preview
	if mode=="slots":mode=g.slots.origin
	if mode=="options":mode=g.ui.origin
	if mode=="league":return g.league.music()
	if mode in ["title","pick"]:
		if g.ui.theme==g.ui.TitleScene.MONSOON:return g.db.d.soundscape[g.db.monsoon.origin].land_day
		return g.db.tour.home_track if g.ui.theme==g.ui.TitleScene.AURORA else mix.theme
	if mode=="tower":return g.tower.chapter(g).track
	if mode=="battle":
		if g.tower.fight=="guard":return mix.trainer
		if g.enemy.get("boss",false):return mix.trial if g.db.legendary(g.enemy.id) else mix.guardian
		return mix.trainer if g.realm.trainer>=0 else mix.wild
	var room=g.realm.room
	var row=g.db.d.soundscape[room if room else g.zone]
	if room:return row.room_night if g.realm.night() else row.room_day
	return row.land_night if g.realm.night() else row.land_day

func atmosphere(g):
	if g.mode in ["title","pick","battle","league","tower"] or (g.mode=="options" and (g.ui.origin=="title" or preview>=0)) or (g.mode=="slots" and g.slots.origin!="map"):return "-"
	var room=g.realm.room
	var row=g.db.d.soundscape[room if room else g.zone]
	match g.realm.local_weather(g):
		"雨":return "rain"
		"风":return "wind"
		"雪":return "snowfall"
		"雾":return "fog"
	return row.room_air if room else row.land_air

func release_channel(state,music):
	var player=state.node
	if player.playing and music and state.key!="-":
		var id=by_key[state.key].id
		if id not in [mix.theme,mix.wild,mix.trainer,mix.guardian,mix.trial] and not state.get("preview",false):
			area_marks[state.key]=player.get_playback_position()
	player.stop()
	player.stream=null
	state.key="-"
	state.gain=0.0

func mix_pair(index,key,level,delta):
	var pair=stream_pairs[index]
	collect_track(index)
	if level<=0.0:key="-"
	if key!="-" and key not in [pair[0].key,pair[1].key]:
		if enabled and not loops.has(key):
			if pending[index]!="-":return
			if ResourceLoader.load_threaded_request("res://music/"+key+".wav","AudioStreamWAV")==OK:
				pending[index]=key
				return
		var slot=pair[0] if pair[0].gain<=pair[1].gain else pair[1]
		release_channel(slot,index==0)
		slot.key=key
		slot.base=db_to_linear(-by_key[key].trim)
		slot.preview=preview>=0
		if enabled:
			var player=slot.node
			player.stream=fetch(key,true)
			player.volume_db=-80
			if player.stream:
				var resume=area_marks.get(key,0.0) if index==0 and preview<0 else 0.0
				player.play(fposmod(resume,player.stream.get_length()))
	for slot in pair:
		if slot.key=="-":continue
		var target=level if key==slot.key else 0.0
		slot.gain=move_toward(slot.gain,target,delta)
		if slot.gain<=0.0 and target==0.0:
			release_channel(slot,index==0)
			continue
		# Equal-power curves for changes of scene, exact silence at zero.
		slot.node.volume_linear=sin(slot.gain*PI*0.5)*slot.base
		if index==0 and slot.key==key and slot.node.stream:
			length=slot.node.stream.get_length()
			position=slot.node.get_playback_position()

func tick(g,dt):
	if not ready:return
	clock+=dt
	if enabled:
		sample_frame()
		if clock>=next_probe:probe_output()
	if g.mode!="options":preview=-1
	var id=choose(g)
	if id!=last_bgm:
		last_bgm=id
		position=0.0
		length=0.0
		bgm=scores[id].source
	air=atmosphere(g)
	var fade=mix.fade_to_menu if g.mode in ["options","title","battle","league"] else mix.fade_ms
	if preview>=0:fade=mix.preview_ms
	mix_pair(0,bgm,0.0 if g.mode=="score_desk" else channel(g,0),dt*1000/float(fade))
	mix_pair(1,air,0.0 if g.mode=="score_desk" else channel(g,2),dt*1000/float(mix.weather_ms))

func voice(g,stream,gain,important=false):
	if not stream:return
	# Prefer a free voice. If saturated, keep the current musical cues intact
	# and let only priority feedback replace the shortest ordinary tail.
	var pick=-1
	var remaining=INF
	for step in voices.size():
		var id=(next_voice+step)%voices.size()
		var candidate=voices[id]
		if not candidate.playing:
			pick=id
			break
		if important and not candidate.get_meta("priority",false):
			var left=candidate.stream.get_length()-candidate.get_playback_position()
			if left<remaining:
				pick=id
				remaining=left
	if pick<0:
		dropped_cues+=1
		return
	var v=voices[pick]
	next_voice=wrapi(pick+1,0,voices.size())
	v.stop()
	v.set_meta("priority",important)
	v.stream=stream
	v.volume_linear=channel(g,1)*gain
	v.play()

func cue(g,key):
	if channel(g,1)<=0 or not by_key.has(key):return
	if key in ["click","back"]:
		if clock-last_click<mix.action_ms/1000.0:return
		last_click=clock
	last_cue=key
	if enabled:voice(g,fetch(key,false),db_to_linear(-by_key[key].trim),key in ["bite","morph","advance","defeat","victory","success"])

func tone(g,hz):
	if channel(g,1)<=0 or not enabled:return
	if hz not in tones:
		var wav=AudioStreamWAV.new()
		wav.mix_rate=mix.pitch_rate
		wav.format=AudioStreamWAV.FORMAT_8_BITS
		var bytes=PackedByteArray()
		var n=roundi(mix.pitch_rate*mix.tone_ms/1000.0)
		for i in n:
			bytes.append(int(mix.tone_peak*sin(i*TAU*hz/mix.pitch_rate)*(1-float(i)/n)) & 255)
		wav.data=bytes
		tones[hz]=wav
	voice(g,tones[hz],1.0,true)

# Battle rules resolve immediately. The two cues follow the displayed
# frame instead, including counterattacks and the reduced-motion setting.
func begin_turn(g,won):
	turn_key=-1
	finale=""
	if g.frames.is_empty():return
	if won:
		if g.events.any(func(e):return e[4]):finale="morph"
		elif g.frames[0][1]=="捕":finale="success"
		elif g.events:finale="advance"
		else:finale="victory"
	elif g.mode!="battle":finale="defeat"
	frame(g)

func frame(g):
	if not g.playing():return
	if enabled:sample_frame()
	var elapsed=clampf(g.frames.size()-g.delay/g.frame_time,0,g.frames.size())
	var current=mini(g.frames.size()-1,floori(elapsed))
	var cast=g.frames[current]
	var kind=cast[1]
	if turn_key!=current:
		turn_key=current
		impact=false
		if kind in ["捕","逃"]:cue(g,"catch")
		elif kind=="补":cue(g,"heal")
		elif kind=="誓":cue(g,"guarded")
		elif kind!="停":cue(g,by_element.get(kind,"normal"))
	if not impact and (elapsed-current)*100>=mix.attack_cue:
		impact=true
		if kind=="逃":cue(g,"breakout")
		elif kind not in ["捕","停","誓","补"]:
			if cast[2]>0:cue(g,"hit")
			elif cast[3].contains("未中"):cue(g,"miss")
			elif cast[3].contains("护盾"):cue(g,"guarded")

func finish(g):
	if finale:cue(g,finale)
	finale=""
	turn_key=-1
