extends RefCounted
# A subpage of the preparation sheet, never a second adventure menu.
# Changing tabs or trying a swap keeps the pending encounter and the route.
const Matchup=preload("res://systems/matchup.gd")
const PAGE=6
const MOVES=0
const MANUALS=1
const GEAR=2
const ACCEPT=Rect2(371,228,98,33)
const RECOMMEND=Rect2(222,228,70,33)
const COUNTER=Rect2(296,228,70,33)
const PREVIOUS=Rect2(366,36,26,22)
const NEXT=Rect2(436,36,26,22)
var visible=false
var tab=0
var rows=[]
var cursor=0
var slot=0
var confirm=false
var proposal=[]
var plan={}
var notice=""
var member=0

static func category(i):return Rect2(14+i*65,38,62,21)
static func position(i):return Rect2(14,119+i*21,191,20)
static func cell(i):return Rect2(222,59+i*19,240,18)
func page():return cursor/PAGE
func pages():return maxi(1,ceili(float(rows.size())/PAGE))
func item():return rows[cursor] if rows else -1
func mid(g,value):return value if tab==MOVES else g.db.d.items[value].value

func reset_preview():
	confirm=false
	proposal=[]
	plan={}
	notice=""

func open(g,list):
	visible=true
	member=g.prep.selected
	slot=0
	rebuild(g,list)

func rebuild(g,list):
	tab=list
	rows=[]
	cursor=0
	reset_preview()
	var db=g.db
	var u=g.units[member]
	var known=db.known(u)
	if tab==GEAR:
		if u.gear>=0:rows.append(-1)
		for id in db.gear:
			if g.bag[id] and id!=u.gear:rows.append(id)
		return
	if tab==MOVES:rows=known
	else:
		for id in db.books:
			if g.bag[db.books[id]] and id not in known and db.book_ok(u,id):rows.append(db.books[id])
	var factors={}
	for id in rows:
		var m=db.d.skills[mid(g,id)]
		factors[id]=db.factor(m.element,g.prep.target) if m.power else 0.0
	rows.sort_custom(func(a,b):return factors[a]>factors[b] if factors[a]!=factors[b] else a<b)

func request_default(g):
	rebuild(g,MOVES)
	proposal=g.db.suggested(g.units[member])
	confirm=true
	notice="推荐会替换四格。确认应用，Esc 取消。"

func request_counter(g):
	rebuild(g,MOVES)
	plan=Matchup.build(g,g.units[member],g.prep)
	proposal=plan.moves
	confirm=true
	notice="对策仅使用已学招式，确认后替换四格。"

func apply(g):
	var u=g.units[member]
	var issue=""
	var success=""
	if proposal:
		issue=g.Inventory.revise(g,member,proposal)
		success="已采用推荐组合"
		reset_preview()
	elif not rows:return
	elif tab==MOVES:
		var sample=u.duplicate()
		if not g.db.equip(sample,slot,item()):
			notice="至少保留一招零消耗攻击，请选其他位置。"
			return
		issue=g.Inventory.revise(g,member,sample.moves)
		success="已将%s配入第 %d 格"%[g.db.d.skills[item()].name,slot+1]
	elif tab==GEAR and item()<0:
		var old=u.gear
		success=g.Inventory.remove(g,member)
		if u.gear==old:issue=success
	else:
		var id=item()
		issue=g.Inventory.fitting_issue(g,id,member,slot)
		if not issue and tab==MANUALS and not confirm:
			confirm=true
			notice="将消耗 1 本，装入第 %d 格。再按确认学习。"%(slot+1)
			return
		confirm=false
		if not issue:issue=g.Inventory.commit_fitting(g,id,member,slot)
		success=("已学会并装入 " if tab==MANUALS else "已装备 ")+g.db.d.items[id].name.trim_prefix("卷·")
	if issue:
		notice=issue
		return
	if tab!=MOVES:rebuild(g,tab)
	notice=success
	g.prep.key_item=g.prep.supplies(g)
	g.prep.update(g)
	g.prep.note=success

func input(g,e):
	var key=0
	if e is InputEventKey and e.pressed and not e.echo:key=e.keycode
	elif e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_RIGHT:key=KEY_ESCAPE
			MOUSE_BUTTON_WHEEL_UP:key=KEY_UP
			MOUSE_BUTTON_WHEEL_DOWN:key=KEY_DOWN
			MOUSE_BUTTON_LEFT:
				var pt=e.position
				if g.Layout.PREP_CLOSE.has_point(pt):key=KEY_ESCAPE
				elif ACCEPT.has_point(pt):key=KEY_ENTER
				elif RECOMMEND.has_point(pt):key=KEY_R
				elif COUNTER.has_point(pt):key=KEY_T
				elif plan:
					for i in 3:
						if category(i).has_point(pt):rebuild(g,i);return
					return
				elif PREVIOUS.has_point(pt):key=KEY_PAGEUP
				elif NEXT.has_point(pt):key=KEY_PAGEDOWN
				else:
					for i in 3:
						if category(i).has_point(pt):rebuild(g,i);return
					if tab!=GEAR:
						for i in 4:
							if position(i).has_point(pt):slot=i;reset_preview();return
					for i in PAGE:
						var at=page()*PAGE+i
						if at<rows.size() and cell(i).has_point(pt):
							cursor=at
							reset_preview()
							return
	if not key:return
	if key in [KEY_ESCAPE,KEY_F]:
		if confirm:reset_preview()
		else:visible=false
		return
	if key in [KEY_SPACE,KEY_ENTER,KEY_E,KEY_Z]:apply(g);return
	if key==KEY_TAB:rebuild(g,(tab+1)%3);return
	if key==KEY_T:
		if plan:reset_preview()
		else:request_counter(g)
		return
	if key==KEY_R:
		if proposal and not plan:reset_preview()
		else:request_default(g)
		return
	if key==KEY_H:rebuild(g,GEAR);return
	if key==KEY_K:rebuild(g,MOVES);return
	reset_preview()
	if key>=KEY_1 and key<=KEY_4:slot=key-KEY_1
	if tab!=GEAR:
		var x=int(key in [KEY_RIGHT,KEY_D])-int(key in [KEY_LEFT,KEY_A])
		slot=posmod(slot+x,4)
	if not rows:return
	var y=int(key in [KEY_DOWN,KEY_S])-int(key in [KEY_UP,KEY_W])
	cursor=posmod(cursor+y,rows.size())
	if key==KEY_HOME:cursor=0
	if key==KEY_END:cursor=rows.size()-1
	if key==KEY_PAGEUP:cursor=posmod(page()-1,pages())*PAGE
	if key==KEY_PAGEDOWN:cursor=posmod(page()+1,pages())*PAGE
