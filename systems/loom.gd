extends RefCounted
const W=preload("res://systems/weave.gd")
const BACK=Rect2(9,6,55,24)
const BUTTONS=[KEY_Z,KEY_R,KEY_F,KEY_E]
const BUTTON_NAMES=["Z 撤销","R 清线","F 提示","E 交卷"]
var piece=0
var row={}
var moves=[]
var selected=0
var history=[]
var replay=false
var drawing=false
var last=Vector2i(-1,-1)
var preview=Vector2i(-1,-1)
var notice=""

func begin(g,id):
	piece=id
	var n=g.monsoon.jobs.size()
	row=g.db.d.weaves[id]
	replay=g.monsoon.expert(id-n) if id>=n else g.monsoon.open(id)
	moves=W.initial(row) if replay else g.monsoon.drafts[id].duplicate()
	selected=0
	for k in moves.size():
		if not done(k):selected=k;break
	drawing=false
	history=[]
	clear()
	g.mode="loom"
	g.moving=false
	g.ui.wait_release=true

func clear():
	preview=Vector2i(-1,-1)
	notice=""

func unit():return 196/row.width
func cell(x,y):
	var w=unit()
	return Rect2(116-row.width*w/2+x*w,140-row.width*w/2+y*w,w,w)
func thread(k):return Rect2(236,94+24*k,232,22)
func button(i):return Rect2(236+58*i,216,56,24)
func locate(p):
	var base=cell(0,0).position
	if not Rect2(base,Vector2.ONE*unit()*row.width).has_point(p):return Vector2i(-1,-1)
	return Vector2i((p-base)/unit())
func path(k):return W.path(row,k,moves[k])
func done(k):return moves[k].length()==W.limit(row,k)
func solved():return W.solved(row,moves)
func select(k):
	selected=wrapi(k,0,moves.size())
	clear()

func change(g,line):
	if line==moves[selected]:return false
	var next=moves.duplicate()
	next[selected]=line
	var why=W.issue(row,next)
	if why:notice=why;return false
	clear()
	history.append([selected,moves[selected]])
	if history.size()>g.db.tour.undo_limit:history.pop_front()
	moves=next
	if done(selected):
		notice="全部接通，按 E 交卷。" if solved() else "这一条接好了。按 Tab 或点击下一只线轴。"
		g.audio.cue(g,"click")
	return true

func step(g,index):
	clear()
	var p=path(selected)
	var target=p.back()+W.DELTA[index]
	if target in p:return change(g,moves[selected].left(p.find(target)))
	return change(g,moves[selected]+W.DIRS[index])

func trace_to(g,target,click):
	var p=path(selected)
	if target==p.back():return
	if click:
		for k in moves.size():
			var line=path(k)
			if target in line:
				select(k)
				change(g,moves[k].left(line.find(target)))
				return
	var delta=target-p.back()
	if delta.x and delta.y:
		if click:notice="沿横线或竖线走，点已织部分可以回退。"
		return
	var index=W.DELTA.find(delta.sign())
	if index<0:return
	for j in absi(delta.x)+absi(delta.y):
		if not step(g,index):break

# A hint never rewrites the player's draft. Flag a wrong prefix first,
# even when the divergent thread is currently out of focus.
func help():
	clear()
	if solved():notice="兽径已经接通，按 E 交卷。";return
	var answers=row.solution.split("|")
	for k in moves.size():
		var good=0
		while good<moves[k].length() and moves[k][good]==answers[k][good]:good+=1
		if good<moves[k].length():
			selected=k
			preview=path(k)[good]
			notice="第 %d 条走偏了。点击发光格，退回这里。"%(k+1)
			return
	for i in moves.size():
		var k=(selected+i)%moves.size()
		if done(k):continue
		selected=k
		var dir=W.DIRS.find(answers[k][moves[k].length()])
		preview=path(k).back()+W.DELTA[dir]
		notice="第 %d 条，下一步往%s。"%[k+1,"上右下左"[dir]]
		return

func leave(g):
	drawing=false
	if not replay:g.monsoon.drafts[piece]=moves.duplicate()
	g.guide.stop()
	g.leave("已保留织样，下次继续。" if not replay else "离开织台。")

func press(g,k):
	clear()
	match k:
		KEY_ESCAPE:leave(g)
		KEY_TAB,KEY_SPACE:select(selected+1)
		KEY_1,KEY_2,KEY_3,KEY_4:
			if k-KEY_1<moves.size():select(k-KEY_1)
		KEY_UP,KEY_W:step(g,0)
		KEY_RIGHT,KEY_D:step(g,1)
		KEY_DOWN,KEY_S:step(g,2)
		KEY_LEFT,KEY_A:step(g,3)
		KEY_Z,KEY_BACKSPACE:
			if history:
				var change_record=history.pop_back()
				selected=change_record[0]
				moves[selected]=change_record[1]
			elif moves[selected]:change(g,moves[selected].left(-1))
			else:notice="还没有落线。"
		KEY_R:change(g,"")
		KEY_F:help()
		KEY_ENTER,KEY_KP_ENTER,KEY_E:
			if solved():
				drawing=false
				g.monsoon.complete(g,piece)
			else:
				for i in moves.size():
					if not done(i):select(i);notice="第 %d 条还差 %d 步。"%[i+1,W.limit(row,i)-moves[i].length()];break

func input(g,e):
	if e is InputEventKey and e.pressed and not e.echo:drawing=false;press(g,e.keycode);return
	if e is InputEventMouseMotion and drawing:
		var target=locate(e.position)
		if target.x>=0 and target!=last:trace_to(g,target,false)
		last=target
		return
	if not e is InputEventMouseButton:return
	drawing=false
	if not e.pressed:return
	if e.button_index==MOUSE_BUTTON_RIGHT:press(g,KEY_Z);return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if BACK.has_point(e.position):leave(g);return
	for i in BUTTONS.size():
		if button(i).has_point(e.position):press(g,BUTTONS[i]);return
	for k in moves.size():
		if thread(k).has_point(e.position):select(k);return
	last=locate(e.position)
	if last.x>=0:
		drawing=true
		trace_to(g,last,true)
