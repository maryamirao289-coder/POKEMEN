extends "res://tests/harness.gd"

func check_mix(a):
	for pair in a.stream_pairs:
		assert(pair.size()==2)
		for state in pair:
			assert(state.gain>=0.0 and state.gain<=1.0)
			if a.enabled and state.gain>0:
				assert(state.node.stream and state.node.playing)
				assert(state.node.volume_linear<=state.base+0.00001)

func stream_checks(a):
	assert(a.diagnose("Dummy",false,false)=="无声驱动")
	assert(a.diagnose("WASAPI",true,false)=="未连接输出")
	assert(a.diagnose("WASAPI",false,true)=="混音中断")
	assert(not a.diagnose("WASAPI",false,false))
	assert(a.loops.size()==a.cache_size)
	assert(a.fetch("click",false)==a.effects.click)
	# Run the real stream transition even in CI. Dummy still mixes, but the
	# simulated driver must never be mistaken for a working output device.
	var original=a.enabled
	a.enabled=true
	a.probe_output(true)
	if AudioServer.get_driver_name()=="Dummy":
		assert(a.output_issue=="无声驱动" and a.output_hint().contains("重启"))
	a.fetch("bay",true)
	a.mix_pair(0,"bay",1.0,1.0)
	a.loops.erase("dawn")
	a.mix_pair(0,"dawn",1.0,0.1)
	assert(a.pending[0]=="dawn" and a.stream_pairs[0][0].node.playing)
	# The requested music changes again before that load finishes.
	for i in 120:
		a.mix_pair(0,"aurora",1.0,1.0)
		if a.pending[0]=="-":break
		await process_frame
	assert(a.pending[0]=="-" and a.loops.size()<=a.cache_size)
	var playing=a.stream_pairs[0].filter(func(s):return s.node.playing)
	assert(playing.size()==1 and playing[0].key=="aurora")
	a.restart_loops()
	assert(playing[0].node.playing)
	a.mix_pair(0,"-",0.0,1.0)
	for i in a.voices.size():a.cue(g,"swirl")
	var before=a.dropped_cues
	a.cue(g,"hit")
	assert(a.dropped_cues==before+1)
	a.cue(g,"success")
	assert(a.voices.any(func(v):return v.stream==a.effects.success))
	for player in a.voices:player.stop()
	a.enabled=original

func go():
	boot()
	g.set_process(false)
	var a=g.audio
	for r in a.scores+g.db.d.sounds:
		var looped="bpm" in r or r.kind=="环境"
		var wav=a.fetch(r.source,looped)
		assert(wav and wav.get_length()>0.02,r.source)
		if looped:
			assert(wav.loop_mode==AudioStreamWAV.LOOP_FORWARD)
			assert(absf(float(wav.loop_end)/wav.mix_rate-wav.get_length())<0.0001)
		else:assert(wav.loop_mode==AudioStreamWAV.LOOP_DISABLED)
	await stream_checks(a)
	var cfg=ConfigFile.new()
	a.preferences(cfg,false)
	cfg.set_value("audio","air_level","bad")
	cfg.set_value("audio","music_level",10000)
	cfg.set_value("audio","effects_level",-1)
	a.preferences(cfg,true)
	assert(a.volumes==[a.mix.levels,0,a.defaults[2]])
	a.volumes=a.defaults.duplicate()
	g.ui.title(g)
	a.tick(g,1.0)
	assert(a.bgm=="ferry" and a.air=="-")
	click(330,198)
	assert(g.mode=="options")
	assert(g.ui.theme==g.ui.TitleScene.MONSOON)
	click(175,244)
	assert(g.ui.theme==g.ui.TitleScene.RIVER)
	click(175,244)
	assert(g.ui.theme==g.ui.TitleScene.COAST)
	key(KEY_C)
	assert(g.ui.theme==g.ui.TitleScene.DAWN)
	click(175,244)
	assert(g.ui.theme==g.ui.TitleScene.SAND)
	click(175,244)
	assert(g.ui.theme==g.ui.TitleScene.AURORA and a.scores[a.choose(g)].source=="aurora")
	key(KEY_C)
	assert(g.ui.theme==g.ui.TitleScene.MONSOON)
	cfg.set_value("display","classic",true)
	g.ui.load_theme(cfg)
	assert(g.ui.theme==g.ui.TitleScene.COAST)
	cfg.set_value("display","theme",g.ui.TitleScene.DAWN)
	g.ui.load_theme(cfg)
	assert(g.ui.theme==g.ui.TitleScene.DAWN)
	for bad in [-1,"sea",123]:
		cfg.set_value("display","theme",bad)
		g.ui.load_theme(cfg)
		assert(g.ui.theme==g.ui.TitleScene.COAST)
	click(65,244)
	var m=g.ui.listening
	assert(m.showing)
	var volumes=a.volumes.duplicate()
	key(KEY_F5)
	assert(m.showing and a.retry_until>a.clock)
	a.retry_until=-1
	click(337,24)
	assert(m.showing and a.retry_until>a.clock and a.volumes==volumes)
	key(KEY_TAB)
	key(KEY_LEFT)
	assert(a.volumes[0]==a.defaults[0]-1)
	key(KEY_SPACE)
	assert(g.realm.muted)
	key(KEY_SPACE)
	assert(not g.realm.muted)
	click(187,174)
	assert(a.volumes[1]==a.mix.levels and g.ui.effects)
	click(88,200)
	assert(a.volumes[2]==0)
	click(175,225)
	assert(a.volumes==a.defaults)
	m.focus=0
	m.disc=0
	m.first=0
	for id in a.scores.size():
		key(KEY_ENTER)
		a.tick(g,0.05)
		assert(a.preview==id and a.bgm==a.scores[id].source and a.air=="-")
		check_mix(a)
		key(KEY_DOWN)
	assert(m.first==0 and m.disc==0)
	key(KEY_LEFT)
	assert(m.first==(a.scores.size()-1)/g.Layout.LISTEN_PAGE*g.Layout.LISTEN_PAGE)
	click(345,101)
	assert(a.preview==m.first+2)
	click(57,225)
	assert(a.preview==-1)
	click(419,23)
	assert(not m.showing)
	key(KEY_ESCAPE)
	click(341,123)
	key(KEY_ENTER)
	clear_text()
	assert(g.mode=="map")
	var checked=0
	for i in g.db.d.soundscape.size():
		g.zone=i
		for indoor in [false,true]:
			if indoor and i>=g.db.d.harbor.size():continue
			g.realm.room=i if indoor else 0
			var row=g.db.d.soundscape[i]
			for night in [false,true]:
				g.realm.minutes=g.db.field.rest_pm if night else g.db.field.rest_am
				a.tick(g,0.031)
				var expected=row.room_night if night else row.room_day
				if not indoor:expected=row.land_night if night else row.land_day
				assert(a.last_bgm==expected)
				checked+=1
				check_mix(a)
	g.zone=0
	g.realm.room=0
	g.realm.minutes=g.db.field.rest_am
	a.tick(g,1.0)
	assert(a.bgm=="bay")
	key(KEY_P)
	a.tick(g,2.0)
	for state in a.stream_pairs[0]:
		assert(not state.node.playing and state.key=="-")
	key(KEY_P)
	a.tick(g,2.0)
	assert(a.bgm=="bay")
	g.encounter(0,2)
	a.tick(g,0.25)
	assert(a.last_bgm==a.mix.wild and a.air=="-")
	g.enemy.boss=true
	a.tick(g,0.25)
	assert(a.last_bgm==a.mix.guardian)
	g.enemy.id=g.db.d.trials[0].species
	a.tick(g,0.25)
	assert(a.last_bgm==a.mix.trial)
	for speed in g.ui.speeds:
		g.ui.battle_speed=speed
		g.ui.motion=false
		g.frames=[[true,"火",4,"焰爪 -4"],[false,"草",0,"飞叶 未中"]]
		g.frame_time=g.db.d.presentation[0].attack_ms/1000.0/speed
		g.delay=g.frame_time*2
		a.begin_turn(g,false)
		assert(a.last_cue=="burn")
		g._process(g.frame_time*0.77)
		assert(a.last_cue=="hit")
		g._process(g.frame_time*0.3)
		assert(a.last_cue=="leaf")
		g._process(g.frame_time*0.63)
		assert(a.last_cue=="miss")
		var skip=InputEventKey.new()
		skip.keycode=KEY_SPACE
		skip.pressed=true
		g._input(skip)
		assert(not g.playing() and not g.frames)
	g.frames=[[true,"捕",2,"收服"]]
	g.delay=g.frame_time
	a.begin_turn(g,true)
	assert(a.last_cue=="catch")
	var skip_click=InputEventMouseButton.new()
	skip_click.button_index=MOUSE_BUTTON_LEFT
	skip_click.position=Vector2(240,120)
	skip_click.pressed=true
	g._input(skip_click)
	assert(a.last_cue=="success" and not g.playing() and not a.finale)
	a.shutdown()
	assert(not a.ready)
	assert(not a.loops and not a.effects and a.pending==["-","-"])
	for pair in a.stream_pairs:
		for slot in pair:assert(not slot.node.playing and not slot.node.stream)
	for player in a.voices:assert(not player.playing and not player.stream)
	# stream_checks explicitly starts the Dummy mixer even in headless CI.
	if DisplayServer.get_name()=="headless":await create_timer(0.32).timeout
	g.free()
	await drain_audio()
	print("PASS AUDIO 96 resources, ",checked," selections, 53 previews, 3 speeds, controls, fades and cues")
	quit()
