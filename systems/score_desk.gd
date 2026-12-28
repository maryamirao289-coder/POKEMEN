extends RefCounted
const Arrangement=preload("res://systems/arrangement.gd")
const BUTTONS=[KEY_SPACE,KEY_F,KEY_Z,KEY_R,KEY_ENTER,KEY_ESCAPE]
const BACK=Rect2(13,9,45,20)
var custom=false
var piece=0
var lines=[]
var phase=[]
var history=[]
var width=0
var lane=0
var cursor=0
var playing=false
var pulse=-1
var elapsed=0.0
var notice=""
var discard_armed=false
var replay=false

func setup(g,id,compose):
	custom=compose
	piece=id
	history=[]
	lane=0
	cursor=0
	stop()
	discard_armed=false
	notice=""
	g.mode="score_desk"
	g.moving=false
	g.ui.wait_release=true

func begin(g,id):
	setup(g,id,false)
	var row=g.db.d.charts[id]
	lines=Arrangement.voices(row)
	width=row.lead_line.length()
	replay=g.tour.open(id) if id<g.tour.jobs.size() else g.tour.solved(id-g.tour.jobs.size())
	phase=Arrangement.initial(row) if replay else g.tour.parts[id].duplicate()

func begin_custom(g,i):
	setup(g,i,true)
	replay=false
	width=g.db.tour.bars
	phase=[0,0,0]
	lines=[]
	for r in 3:lines.append(g.tour.songs[i].substr(r*width,width))

func stop():
	playing=false
	pulse=-1
	elapsed=0.0

func sound(g,r,x):
	var value=Arrangement.value(lines[r],x,phase[r])
	if not value:return
	var midi=g.db.d.notes[value].pitch+(1-r)*g.db.tour.octave
	g.audio.tone(g,roundi(440.0*pow(2.0,(midi-69)/12.0)))

func strike(g):
	for r in lines.size():sound(g,r,pulse)

func tick(g,dt):
	if not playing:return
	elapsed+=dt
	var beat=g.db.tour.beat_ms/1000.0
	if elapsed<beat:return
	pulse+=floori(elapsed/beat)
	elapsed=fposmod(elapsed,beat)
	if pulse>=width:
		stop()
		return
	strike(g)

func play(g):
	if playing:stop();return
	discard_armed=false
	playing=true
	pulse=0
	elapsed=0.0
	strike(g)

func cell(r,x):
	var span=360/width
	return Rect2(60+(360-width*span)/2+x*span,80+r*31,span-2,27)

func arrow(r,d):
	return Rect2(19 if d<0 else 425,80+r*31,36,27)

func button(i):
	return Rect2(12+i*77,228,72,26)

func target(x):return Arrangement.total(lines,[0,0,0],x)
func total(x):return Arrangement.total(lines,phase,x)
func matches():return not custom and Arrangement.matches(lines,phase)

func save_step(g):
	history.append([lines.duplicate(),phase.duplicate(),lane,cursor])
	if history.size()>g.db.tour.undo_limit:history.pop_front()
	discard_armed=false
	notice=""
	stop()

func shift(g,d):
	save_step(g)
	phase=Arrangement.step(phase,lane,-d,width)
	sound(g,lane,0)
	if matches():notice="全部对齐。按 Enter 或点「登台」完成合奏。"

func set_note(g,v):
	save_step(g)
	var ch=".123"[v]
	lines[lane][cursor]=ch
	sound(g,lane,cursor)

func help(g):
	if custom:
		# Try the local melody without losing a player's arrangement.
		save_step(g)
		var source=Arrangement.voices(g.db.d.charts[piece])
		for i in 3:lines[i]=(source[i] if i<source.size() else "").rpad(width,".").left(width)
		notice="已借用这里的旋律。可以改写，按 Z 撤销。"
		play(g)
		return
	for offset in lines.size():
		var i=(lane+offset)%lines.size()
		if not phase[i]:continue
		lane=i
		var dir=1 if phase[i]*2<=width else -1
		shift(g,dir)
		if not matches():notice="帮你将第 %d 行向%s移了一格。再按 F 可以继续。"%[i+1,"右" if dir>0 else "左"]
		return
	notice="已经对齐。按 Enter 或点「登台」完成合奏。"

func submit(g):
	stop()
	if custom:
		var old=g.tour.songs[piece]
		g.tour.songs[piece]="".join(lines)
		if not g.save_game():
			g.tour.songs[piece]=old
			notice="保存失败。乐谱仍在，请检查存储空间后重试。"
			return
		g.guide.stop()
		g.mode="map"
		g.delay=0.15
		g.msg("已存入"+g.port.NAMES[g.zone]+"的谱台。下次可继续改写。")
	elif matches():
		g.tour.complete(g,piece)
	else:
		for x in width:
			if target(x)!=total(x):
				notice="第 %d 拍现在是 %d，目标 %d。移动整行或按 F 提示。"%[x+1,total(x),target(x)]
				break

func leave(g):
	stop()
	if custom:
		if "".join(lines)!=g.tour.songs[piece] and not discard_armed:
			notice="还没保存。按 Enter 保存，再按 Esc 才会舍弃改动。"
			discard_armed=true
			return
	elif not replay:g.tour.parts[piece]=phase.duplicate()
	g.guide.stop()
	g.leave("已保留排练进度。" if not custom and not replay else "离开谱台。")

func press(g,k):
	if k==KEY_ESCAPE:leave(g);return
	discard_armed=false
	notice=""
	if k==KEY_SPACE:play(g);return
	if k in [KEY_ENTER,KEY_KP_ENTER,KEY_E]:submit(g);return
	if k==KEY_F:help(g);return
	if k==KEY_Z:
		stop()
		if not history:notice="已经是最初的乐谱。";return
		var last=history.pop_back()
		lines=last[0]
		phase=last[1]
		lane=last[2]
		cursor=last[3]
		return
	if k==KEY_R:
		save_step(g)
		if custom:
			for i in 3:lines[i]=".".repeat(width)
		else:phase=Arrangement.initial(g.db.d.charts[piece])
		return
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
		lane=wrapi(lane+(-1 if k in [KEY_UP,KEY_W] else 1),0,lines.size())
		return
	if k in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		var dx=-1 if k in [KEY_LEFT,KEY_A] else 1
		if custom:cursor=wrapi(cursor+dx,0,width)
		else:shift(g,dx)
		return
	if custom and k in [KEY_0,KEY_1,KEY_2,KEY_3,KEY_DELETE,KEY_BACKSPACE]:
		set_note(g,k-KEY_0 if k in [KEY_1,KEY_2,KEY_3] else 0)
		cursor=(cursor+1)%width

func input(g,e):
	if e is InputEventKey and e.pressed and not e.echo:press(g,e.keycode);return
	if not e is InputEventMouseButton or not e.pressed:return
	var p=e.position
	if e.button_index==MOUSE_BUTTON_RIGHT:
		if custom:
			for r in lines.size():
				for x in width:
					if cell(r,x).has_point(p):
						lane=r;cursor=x;set_note(g,0);return
		leave(g)
		return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if BACK.has_point(p):leave(g);return
	for i in BUTTONS.size():
		if button(i).has_point(p):press(g,BUTTONS[i]);return
	for r in lines.size():
		for d in [-1,1]:
			if arrow(r,d).has_point(p):
				lane=r
				if custom:cursor=wrapi(cursor+d,0,width)
				else:shift(g,d)
				return
		for x in width:
			if cell(r,x).has_point(p):
				lane=r
				cursor=x
				if custom:set_note(g,(Arrangement.value(lines[r],x,0)+1)%g.db.d.notes.size())
				elif x:shift(g,-x)
				else:notice="选中第 %d 行。点左右箭头移动整行。"%[r+1]
				return
