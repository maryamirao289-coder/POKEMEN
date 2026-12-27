extends RefCounted
const Logic=preload("res://systems/nonogram.gd")
const LAYOUT=Rect2(9,35,245,224)
const UNDO=Rect2(269,173,89,23)
const RESET=Rect2(363,173,96,23)
const HINT=Rect2(269,200,89,23)
const MARK=Rect2(363,200,96,23)
const CLOSE=Rect2(269,231,190,23)
var id=0
var puzzle
var board=""
var cursor=Vector2i.ZERO
var undo=[]
var options=[]
var labels=[]
var replay=false
var marking=false
var reset_confirm=false
var tip=""
var preview=[]
var pitch=20
var origin=Vector2i.ZERO

func start(g,index):
	puzzle=g.db.d.strata[index]
	id=index
	replay=g.sand.solved(id-g.sand.jobs.size()) if id>=g.sand.jobs.size() else g.sand.open(id)
	board=".".repeat(puzzle.pattern.length()) if replay else g.sand.boards[id]
	cursor=Vector2i.ZERO
	var n=puzzle.width
	pitch=mini(30,164/n)
	origin=Vector2i(151-pitch*n/2,166-pitch*n/2)
	undo=[]
	marking=false
	reset_confirm=false
	tip=""
	preview=[]
	options=Logic.possible(puzzle)
	labels=[]
	for i in n*2:labels.append(Logic.runs(Logic.line(puzzle.pattern,n,i)))
	g.mode="dig"
	g.moving=false
	g.note=""

func index_at():
	return cursor.y*puzzle.width+cursor.x

func record(g):
	undo.append(board)
	if undo.size()>g.db.sand.undo_limit:undo.pop_front()

func sync(g):
	if not replay:g.sand.boards[id]=board
	preview=[]
	tip=""
	reset_confirm=false
	if Logic.solved(puzzle,board):g.sand.complete(g,id)

func mark(g,ch):
	record(g)
	var index=index_at()
	board[index]=ch if board[index]!=ch else "."
	g.audio.cue(g,"click")
	sync(g)

func hint(g):
	reset_confirm=false
	if preview:
		record(g)
		board[preview[0]]=preview[1]
		sync(g)
		return
	var n=puzzle.width
	for i in board.length():
		if board[i]=="." or (board[i]=="#")==(puzzle.pattern[i]=="#"):continue
		preview=[i,".",-1]
		break
	if not preview:preview=Logic.deduction(n,options,board)
	if not preview:return
	cursor=Vector2i(preview[0]%n,preview[0]/n)
	var line=preview[2]
	if line<0:tip="此处和线索冲突，再按 F 擦除。"
	else:
		var side="行" if line<n else "列"
		tip="第 %d %s能确定此格%s，再按 F 落笔。"%[1+line%n,side,"有化石" if preview[1]=="#" else "应留空"]

func input(g,e):
	var key=0
	if e is InputEventMouse:
		var cell=Rect2(Vector2(origin),Vector2.ONE*pitch*puzzle.width)
		if cell.has_point(e.position):
			var pos=Vector2i((e.position-Vector2(origin))/pitch)
			if pos!=cursor and e is InputEventMouseMotion and not preview:cursor=pos
			if e is InputEventMouseButton and e.pressed:
				cursor=pos
				if e.button_index==MOUSE_BUTTON_LEFT:mark(g,"x" if marking else "#")
				elif e.button_index==MOUSE_BUTTON_RIGHT:mark(g,"x")
			return
		if not e is InputEventMouseButton or not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT:return
		if UNDO.has_point(e.position):key=KEY_Z
		elif RESET.has_point(e.position):key=KEY_R
		elif HINT.has_point(e.position):key=KEY_F
		elif MARK.has_point(e.position):marking=not marking;return
		elif CLOSE.has_point(e.position):key=KEY_ESCAPE
	elif e is InputEventKey and e.pressed and not e.echo:key=e.keycode
	if not key:return
	if key==KEY_ESCAPE:
		g.leave("试解结束，原有拓本已保留。" if replay else "进度已记下，下次可接着发掘。")
		return
	if key==KEY_F:hint(g);return
	preview=[]
	tip=""
	if key==KEY_R:
		if not reset_confirm:reset_confirm=true;tip="再次确认重置，可用 Z 撤销。";return
		record(g)
		board=".".repeat(board.length())
		sync(g)
		return
	reset_confirm=false
	match key:
		KEY_Z,KEY_BACKSPACE:
			if undo:board=undo.pop_back();sync(g)
		KEY_ENTER,KEY_SPACE,KEY_E:mark(g,"x" if marking else "#")
		KEY_X:mark(g,"x")
		KEY_LEFT,KEY_A:cursor.x=wrapi(cursor.x-1,0,puzzle.width)
		KEY_RIGHT,KEY_D:cursor.x=wrapi(cursor.x+1,0,puzzle.width)
		KEY_UP,KEY_W:cursor.y=wrapi(cursor.y-1,0,puzzle.width)
		KEY_DOWN,KEY_S:cursor.y=wrapi(cursor.y+1,0,puzzle.width)
