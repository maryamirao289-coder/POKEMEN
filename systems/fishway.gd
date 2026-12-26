extends RefCounted
# One step moves one unit across a single boundary. The absolute prefix
# imbalance at that boundary is the exact number of crossings still needed.
const EXIT=Rect2(394,25,60,23)
const HINT=Rect2(27,203,112,25)
const UNDO=Rect2(146,203,101,25)
const RESET=Rect2(254,203,94,25)
const BACK=Rect2(355,203,98,25)
var id=0
var spec
var level=""
var limit=0
var selected=0
var steps=0
var history=[]
var note=""
var direction=0
var replay=false

static func valid_level(s,cap):
	if not s is String or s.length() not in range(3,8):return false
	for ch in s:
		if ch not in "0123456789" or int(ch)>cap:return false
	return true

static func volume(s):
	var v=0
	for ch in s:v+=int(ch)
	return v

static func distance(s,target):
	var difference=0
	var moves=0
	for i in s.length()-1:
		difference+=int(s[i])-int(target[i])
		moves+=absi(difference)
	return moves

static func shifted(s,i,dir,cap):
	if i<0 or i+1>=s.length() or dir not in [-1,1]:return s
	var a=int(s[i])-dir
	var b=int(s[i+1])+dir
	if mini(a,b)<0 or maxi(a,b)>cap:return s
	return s.left(i)+str(a)+str(b)+s.substr(i+2)

static func suggest(s,target,cap):
	var difference=0
	for i in s.length()-1:
		difference+=int(s[i])-int(target[i])
		var dir=signi(difference)
		if dir and shifted(s,i,dir,cap)!=s:return Vector2i(i,dir)
	return Vector2i(-1,0)

func begin(g,which):
	id=which
	spec=g.db.d.fishways[id]
	limit=g.db.river.height
	replay=g.river.open(id)
	level=spec.initial if replay else g.river.levels[id]
	steps=0 if replay else g.river.turns[id]
	history.clear()
	selected=0
	direction=0
	note="让水面齐平金线，鱼就能一级一级跳上来"
	g.mode="fishway"
	g.moving=false
	g.note=""

func remember(g):
	if not replay:
		g.river.levels[id]=level
		g.river.turns[id]=steps

func checkpoint(g):
	history.append([level,steps,selected])
	if history.size()>g.db.river.undo_limit:history.pop_front()

func hint():
	var move=suggest(level,spec.ladder,limit)
	if not move.y:return
	selected=move.x
	direction=move.y
	var first=selected+1+int(direction<0)
	note="试着把第 %d 池的一格水移到第 %d 池"%( [first,first+direction] )

func transfer(g,dir):
	var after=shifted(level,selected,dir,limit)
	if after==level:
		note="出水池已空" if int(level[selected+int(dir<0)])==0 else "接水池已满"
		g.beep(g.db.field.tone_low)
		return
	checkpoint(g)
	var before=distance(level,spec.ladder)
	level=after
	steps+=1
	direction=0
	remember(g)
	if level==spec.ladder:
		g.river.finish(g,id,steps)
		return
	var good=distance(level,spec.ladder)<before
	note="水流平稳，还能再接一段" if good else "和金线的距离变远了，可以撤回"
	g.beep(g.db.field.tone_high if good else g.db.field.tone_mid)

func center(i):return 240+(i*2-level.length()+1)*29

func arrow(i,dir):
	return Rect2(center(i)+12,66 if dir>0 else 152,34,24)

func input(g,event):
	var k=0
	if event is InputEventKey and event.pressed and not event.echo:k=event.keycode
	elif event is InputEventMouseButton and event.pressed:
		var p=event.position
		if event.button_index==MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
		elif event.button_index==MOUSE_BUTTON_LEFT:
			if EXIT.has_point(p) or BACK.has_point(p):k=KEY_ESCAPE
			elif HINT.has_point(p):k=KEY_F
			elif UNDO.has_point(p):k=KEY_BACKSPACE
			elif RESET.has_point(p):k=KEY_R
			else:
				for i in level.length()-1:
					for dir in [1,-1]:
						if arrow(i,dir).has_point(p):
							selected=i
							transfer(g,dir)
							return
	match k:
		KEY_ESCAPE,KEY_X:
			remember(g)
			g.leave("试演结束，纪录已保留。" if replay else "已记住水位，随时可以回来继续。")
		KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D:
			selected=wrapi(selected+(-1 if k in [KEY_LEFT,KEY_A] else 1),0,level.length()-1)
			direction=0
			note="上键向右放水，下键向左放水"
		KEY_UP,KEY_W:transfer(g,1)
		KEY_DOWN,KEY_S:transfer(g,-1)
		KEY_F,KEY_H:hint()
		KEY_BACKSPACE,KEY_Z:
			if not history:
				note="本次还没有操作"
				return
			var prev=history.pop_back()
			level=prev[0]
			steps=prev[1]
			selected=prev[2]
			direction=0
			note="已撤回上一步"
			remember(g)
		KEY_R:
			if level!=spec.initial or steps:checkpoint(g)
			level=spec.initial
			steps=0
			selected=0
			direction=0
			note="已恢复初始水位"
			remember(g)
