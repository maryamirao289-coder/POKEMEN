extends RefCounted
# The grid stores positions, but ordering and highlighting are keyed by UID.
# Sorting is a view operation. Only a confirmed change publishes g.units.
const Teams=preload("res://systems/formations.gd")
const FILTERS=["所有","可战","已收藏","带装备","可进化","有同族"]
const ORDERS=["最近获得","图鉴编号","等级优先","个体优先","收服顺序"]
const WIDTH=5
const CAPACITY=20
const CLOSE=Rect2(410,5,63,22)
const PAGE_L=Rect2(136,29,34,19)
const PAGE_R=Rect2(304,29,33,19)
const SAVE=Rect2(24,220,138,24)
const APPLY=Rect2(169,220,138,24)
const REMOVE=Rect2(314,220,141,24)
const CONFIRM=Rect2(107,214,129,26)
const CANCEL=Rect2(244,214,129,26)
var tab=0
var element=""
var sort_by=0
var selected=0
var page=0
var staging=[]
var draft=""
var search=0
var screen=""
var swap=0
var slot=0
var request=""
var note=""
var candidate=[]
var lead=-1
var trait_summary=false
var local={}
var grid_order={}
var current_id=0

static func toolbar(i):return Rect2(96+i*77,5,74,22)
static func travel(i):return Rect2(8,48+29*i,122,27)
static func cell(i):return Rect2(137+40*(i%5),48+44*(i/5),38,41)
static func bottom(i):return Rect2(7+i*67,245,64,21)
static func choice(i):return Rect2(15+75*i,51,72,54)
static func line(i):return Rect2(26,65+25*i,176,23)
static func token(i):return Rect2(158+i%3*56,112+i/3*28,53,26)

func open(g):
	var m=g.panels
	m.pending="box"
	m.tab=0
	m.rebuild(g)
	g.note=""
	note=""
	element=""
	tab=0
	sort_by=0
	search=0
	screen=""
	trait_summary=false
	slot=0
	rebuild(g,g.units[g.choice].uid)

func close(g):
	var m=g.panels
	m.tab=0
	g.choice=selected
	m.pending=""
	m.rebuild(g)
	g.note=""

func page_count():return maxi(1,ceili(float(staging.size())/CAPACITY))
func first():return page*CAPACITY
func visible_slots():return mini(CAPACITY,staging.size()-first())
func match_type(g,u):
	var a=g.db.d.spirits[u.id]
	if element!="" and element not in [a.primary,a.secondary]:return false
	if search and u.id!=g.db.dex[search-1].family:return false
	match tab:
		1:return u.hp>0
		2:return u.get("favorite",false)
		3:return u.gear>=0
		4:return a.evolve>0 and not g.db.evolved(u)
		5:return local[u.id]>1
	return true

func value(g,u):
	match sort_by:
		0:return -u.uid
		1:return g.db.number(u)
		2:return -u.lv
		3:return -u.iv.reduce(func(total,n):return total+n,0)
	return u.uid

func rebuild(g,uid=-1,reset=false):
	if uid<0:uid=current_id
	var n=g.db.rules.max_party
	local.clear()
	grid_order.clear()
	for u in g.units:local[u.id]=local.get(u.id,0)+1
	staging=[]
	var same=-1
	for i in g.units.size():
		var u=g.units[i]
		if i>=n:
			if not match_type(g,u):continue
			grid_order[i]=value(g,u)
			staging.append(i)
		if u.uid==uid:same=i
	staging.sort_custom(func(a,b):return g.units[a].uid<g.units[b].uid if grid_order[a]==grid_order[b] else grid_order[a]<grid_order[b])
	page=clampi(page,0,page_count()-1)
	if reset:page=0
	if same<0 or reset:same=staging[first()] if staging else g.active
	if search and (not staging or same<n):
		for i in g.party().size():
			if match_type(g,g.units[i]):same=i;break
	focus(g,same)

func focus(g,i):
	if i<0 or i>=g.units.size():return
	selected=i
	current_id=g.units[i].uid
	if i>=g.db.rules.max_party:page=staging.find(i)/CAPACITY
	note=""

func change_page(g,d):
	if not staging:
		note="当前分类中没有寄存的伙伴。"
		return
	var offset=staging.find(selected)%CAPACITY if selected in staging else 0
	page=posmod(page+d,page_count())
	focus(g,staging[first()+mini(offset,visible_slots()-1)])

func step(g,x,y):
	if selected<g.db.rules.max_party:
		if x and staging:
			var pos=mini(visible_slots()-1,mini(3,selected)*WIDTH+(WIDTH-1 if x<0 else 0))
			focus(g,staging[first()+pos])
		elif y:focus(g,posmod(selected+y,g.party().size()))
		return
	var pos=staging.find(selected)-first()
	if x and (pos%WIDTH+x<0 or pos%WIDTH+x>=WIDTH or pos+x>=visible_slots()):
		focus(g,mini(g.party().size()-1,pos/WIDTH))
		return
	var dest=pos+x+y*WIDTH
	if dest<0:dest=pos+WIDTH*((visible_slots()-1-pos)/WIDTH)
	elif dest>=visible_slots():dest=pos%WIDTH
	focus(g,staging[first()+dest])

func toggle_favorite(g):
	var u=g.units[selected]
	var before=u.get("favorite",false)
	u.favorite=not before
	if not g.save_game():
		u.favorite=before
		note="保存失败，收藏状态未变。"
		return
	rebuild(g)
	note=("已取消收藏 " if before else "已收藏 ")+g.db.title(u)

func pick_partner(g):
	if g.units.size()==1:note="收服更多伙伴后即可比较能力并换位。";return
	screen="compare"
	swap=g.active
	if selected==swap and g.party().size()>1:swap=(swap+1)%g.party().size()
	note=""
func exchange(g):
	if selected==swap:note="请选择另一位伙伴。";return
	var order=Teams.exchanged(g,selected,swap)
	var promoted=Teams.swap_lead(g,selected,swap)
	if not order[promoted].hp:note="新首发已倒下，请先复苏或选择另一位。";return
	if not Teams.exchange(g,selected,swap):note="无法保存，已保留原队伍。";return
	screen=""
	rebuild(g,g.units[swap].uid)
	note=g.db.title(g.units[swap])+" 已调至同行第 %d 位。"%[swap+1]
func promote(g):
	if selected>=g.db.rules.max_party:pick_partner(g);return
	if not g.units[selected].hp:note="请先复苏这位伙伴。";return
	if selected==g.active:note="已是首发。";return
	if not Teams.commit(g,g.units,selected):note="无法保存，首发未变。";return
	note=g.db.title(g.lead())+" 已设为首发。"

func preview(g,next):
	slot=posmod(next,g.db.d.navigation[0].presets)
	screen="lineup"
	request=""
	candidate=Teams.arrange(g,slot).slice(0,g.db.rules.max_party)
	lead=Teams.preset(g,slot).team.find(Teams.preset(g,slot).lead) if candidate else -1
	note=""
func line_input(g,k,ok,d):
	if request:
		if k==KEY_ESCAPE:request="";note="";return
		if not ok:return
		var success=Teams.recall(g,slot) if request=="调用" else Teams.store(g,slot,request=="清除")
		if success:
			var msg="已"+request+"第 %d 套阵容。"%(slot+1)
			rebuild(g,g.lead().uid)
			preview(g,slot)
			note=msg
		else:
			request=""
			note="保存失败，原队伍和方案已保留。"
		return
	if k in [KEY_ESCAPE,KEY_L]:screen="";note="";return
	if d:preview(g,slot+d);return
	if k in [KEY_R,KEY_F5]:request="记录" if not candidate else "覆盖"
	elif k==KEY_DELETE and candidate:request="清除"
	elif ok:
		if not candidate:note="此处尚无阵容，按 R 记录同行伙伴。";return
		if not candidate[lead].hp:note="预设首发已倒下。请先复苏伙伴。";return
		request="调用"
	if request:note=""

func number(g,k,ok):
	var n=g.panels.folio.digit(k)
	if k==KEY_ESCAPE:screen="";note="";return
	if ok:
		var desired=int(draft)
		if desired>g.db.dex.size():note="请填入 1 到 %d 的编号。"%g.db.dex.size();return
		search=desired
		screen=""
		tab=0
		element=""
		rebuild(g,-1,true)
		if search and not match_type(g,g.units[selected]):note="还未拥有该家族。按 / 清除编号。"
		return
	if k in [KEY_BACKSPACE,KEY_LEFT]:draft=draft.left(maxi(0,draft.length()-1))
	elif k in [KEY_DELETE,KEY_SLASH]:draft=""
	elif n>=0:
		if draft.length()>=str(g.db.dex.size()).length():draft=""
		draft+=str(n)
	note=""

func handle(g,k,ok,x,y):
	if screen=="number":number(g,k,ok);return
	if screen=="lineup":line_input(g,k,ok,x+y);return
	if screen=="compare":
		if k==KEY_ESCAPE:screen="";note="";return
		if x or y:swap=posmod(swap+x+y,g.party().size());note=""
		if k==KEY_V:trait_summary=not trait_summary
		if ok:exchange(g)
		return
	if k in [KEY_ESCAPE,KEY_C,KEY_Q]:close(g);return
	if k==KEY_SLASH or g.panels.folio.digit(k)>=0:
		if k==KEY_SLASH and search:
			search=0
			rebuild(g)
			return
		screen="number"
		draft=""
		number(g,k,false)
		return
	if k==KEY_TAB:
		tab=(tab+1)%FILTERS.size()
		rebuild(g,-1,true)
	elif k==KEY_T:
		var types=[""]+g.canvas.PALETTE.keys()
		element=types[(types.find(element)+1)%types.size()]
		rebuild(g,-1,true)
	elif k==KEY_R:
		sort_by=(sort_by+1)%ORDERS.size()
		rebuild(g)
	elif k==KEY_L:preview(g,slot)
	elif k==KEY_F:toggle_favorite(g)
	elif k==KEY_V:trait_summary=not trait_summary
	elif k==KEY_HOME:focus(g,staging[0] if staging else 0)
	elif k==KEY_END:focus(g,staging.back() if staging else g.party().size()-1)
	elif k==KEY_PAGEUP:change_page(g,-1)
	elif k==KEY_PAGEDOWN:change_page(g,1)
	elif k in [KEY_K,KEY_H,KEY_I]:
		var page_name="skills" if k==KEY_K else "bag" if k==KEY_H else "dex"
		g.choice=selected
		g.panels.subpage(g,page_name,g.db.number(g.units[selected])-1 if k==KEY_I else 0,selected)
	elif k==KEY_B:promote(g)
	elif ok:pick_partner(g)
	elif x or y:step(g,x,y)

func click(g,p):
	if screen=="number":
		if g.Layout.INDEX_CLOSE.has_point(p):return KEY_ESCAPE
		if g.Layout.INDEX_CLEAR.has_point(p):return KEY_DELETE
		for i in 12:
			if token(i).has_point(p):return [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_BACKSPACE,KEY_0,KEY_ENTER][i]
		return 0
	if screen=="compare":
		if CONFIRM.has_point(p):return KEY_ENTER
		if CANCEL.has_point(p) or CLOSE.has_point(p):return KEY_ESCAPE
		if Rect2(146,183,184,24).has_point(p):return KEY_V
		for i in g.party().size():
			if choice(i).has_point(p):swap=i;note="";return 0
		return 0
	if screen=="lineup":
		if request:
			if CONFIRM.has_point(p):return KEY_ENTER
			if CANCEL.has_point(p):return KEY_ESCAPE
			return 0
		if CLOSE.has_point(p):return KEY_ESCAPE
		if SAVE.has_point(p):return KEY_R
		if APPLY.has_point(p):return KEY_ENTER
		if REMOVE.has_point(p):return KEY_DELETE
		for i in g.db.d.navigation[0].presets:
			if line(i).has_point(p):preview(g,i)
		return 0
	if CLOSE.has_point(p):return KEY_ESCAPE
	if PAGE_L.has_point(p):return KEY_PAGEUP
	if PAGE_R.has_point(p):return KEY_PAGEDOWN
	if Rect2(342,41,130,178).has_point(p):return KEY_V
	for i in 4:
		if toolbar(i).has_point(p):return [KEY_TAB,KEY_T,KEY_R,KEY_SLASH][i]
	for i in 7:
		if bottom(i).has_point(p):return [KEY_ENTER,KEY_B,KEY_F,KEY_L,KEY_K,KEY_H,KEY_I][i]
	for i in g.party().size():
		if travel(i).has_point(p):focus(g,i);return 0
	for i in visible_slots():
		if cell(i).has_point(p):focus(g,staging[first()+i]);return 0
	return 0
