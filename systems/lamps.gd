extends RefCounted
# A lens has two ports. The stored rotation is relative to its restored angle.
# Light follows real ports and cannot pass through two adjacent capped ends.
const DIRS=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]
const CLOSE=Rect2(397,28,55,24)
const HINT=Rect2(317,174,60,25)
const RESET=Rect2(384,174,66,25)
var id=0
var spec
var angle=""
var path=[]
var lookup={}
var shape=[]
var index=0
const UNDO=Rect2(312,200,142,22)
var history=[]
var lit={}
var solved=false
var reached=false
var fault=-1
var beam=0
var turns=0
var note=""
var origin=Vector2i.ZERO
var stride=32

func begin(g,which):
	id=which
	spec=g.db.d.lenses[id]
	path=[Vector2i(0,spec.entry)]
	lookup={path[0]:0}
	shape=[]
	turns=0
	history.clear()
	note=""
	for d in spec.route:
		var point=path[-1]+DIRS["RDLU".find(d)]
		lookup[point]=path.size()
		path.append(point)
	for i in path.size():
		var incoming=2 if not i else DIRS.find(path[i-1]-path[i])
		var outgoing=0 if i==path.size()-1 else DIRS.find(path[i+1]-path[i])
		shape.append((1<<incoming)|(1<<outgoing))
	stride=mini(43,mini(238/spec.width,152/spec.height))
	origin=Vector2i(166-spec.width*stride/2,131-spec.height*stride/2)
	angle=g.post.lenses[id]
	trace()
	index=tip()
	g.mode="lamps"
	g.moving=false
	g.note=""
	if solved:g.post.ignite(g,id)

func center(cell):
	return origin+cell*stride+Vector2i(stride/2,stride/2)

func rect(i):
	return Rect2(Vector2(origin+path[i]*stride),Vector2(stride,stride))

func ports(i):
	var n=int(angle[i])
	return ((shape[i]<<n)|(shape[i]>>(4-n)))&15

# Follow the actual ray from the western aperture. The authored route
# defines tile types and one known solution, never the acceptance test.
func trace():
	lit.clear()
	reached=false
	fault=-1
	var i=0
	var incoming=2
	while i>=0 and i not in lit:
		var mask=ports(i)
		if not (mask&(1<<incoming)):
			fault=i
			break
		var outgoing=[1,2,4,8].find(mask^(1<<incoming))
		if outgoing<0:break
		lit[i]=[lit.size(),incoming,outgoing]
		if i==path.size()-1 and outgoing==0:
			reached=true
			break
		var neighbor=path[i]+DIRS[outgoing]
		if neighbor not in lookup:
			fault=i
			break
		i=lookup[neighbor]
		incoming=(outgoing+2)%4
	beam=lit.size()
	solved=reached and beam==shape.size()
	return solved

func tip():
	for i in shape.size():
		if ports(i)!=shape[i]:return i
	return 0

func remember(g):
	history.append([angle,index,turns])
	if history.size()>g.db.d.signals[0].history:history.pop_front()

func rewind_one(g):
	if history.is_empty():
		note="还没有可撤销的操作"
		return
	var previous=history.pop_back()
	angle=previous[0]
	index=previous[1]
	turns=previous[2]
	g.post.lenses[id]=angle
	trace()
	note="已撤回上一步"
	g.beep(g.db.field.tone_mid)

func rotate(g,steps):
	remember(g)
	var next=wrapi(int(angle[index])+steps,0,4)
	angle=angle.left(index)+str(next)+angle.substr(index+1)
	g.post.lenses[id]=angle
	turns+=1
	var before=beam
	if trace():
		g.post.ignite(g,id)
		return
	if reached:note="光已抵达，还有镜片未亮"
	elif beam==path.size():note="末端还需对准信封"
	g.beep(g.db.field.tone_high if beam>before else g.db.field.tone_low)

func input(g,event):
	var key=0
	if event is InputEventKey and event.pressed and not event.echo:key=event.keycode
	elif event is InputEventMouseButton and event.pressed:
		var p=event.position
		if event.button_index==MOUSE_BUTTON_RIGHT:key=KEY_ESCAPE
		elif event.button_index==MOUSE_BUTTON_LEFT:
			if CLOSE.has_point(p):key=KEY_ESCAPE
			elif HINT.has_point(p):key=KEY_H
			elif RESET.has_point(p):key=KEY_R
			elif UNDO.has_point(p):key=KEY_BACKSPACE
			else:
				for i in path.size():
					if rect(i).has_point(p):
						index=i
						key=KEY_SPACE
						break
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP:key=KEY_Q
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:key=KEY_TAB
	if not key:return
	note=""
	match key:
		KEY_ESCAPE:
			g.leave("已保留透镜角度。再调查信灯可以继续。")
		KEY_BACKSPACE:rewind_one(g)
		KEY_R:
			remember(g)
			angle=spec.roster
			g.post.lenses[id]=angle
			trace()
			index=tip()
			turns=0
			note="初始角度已恢复"
		KEY_H:
			index=tip()
			note="已校准一片透镜"
			rotate(g,4-int(angle[index]))
			index=tip()
		KEY_SPACE,KEY_ENTER,KEY_E,KEY_Z:rotate(g,1)
		KEY_TAB,KEY_Q:
			index=wrapi(index+(-1 if key==KEY_Q else 1),0,path.size())
		_:
			var v=Vector2i(int(key in [KEY_RIGHT,KEY_D])-int(key in [KEY_LEFT,KEY_A]),int(key in [KEY_DOWN,KEY_S])-int(key in [KEY_UP,KEY_W]))
			if v==Vector2i.ZERO:return
			var pos=path[index]+v
			while Rect2i(0,0,spec.width,spec.height).has_point(pos):
				if pos in lookup:index=lookup[pos];break
				pos+=v
