extends RefCounted
# The catalogue selects a stable item ID. Opening an entry never performs a
# transaction, even when the target shop row happens to be under the mouse.
const COLUMNS=3
const PAGE=21
const GROUPS=["补给","收服","装备","素材","技能书"]
const STOCK=["全部","持有","可购买","可制作"]
var group=0
var filter_by=0
var entries=[]
var cursor=0
var related=[]
var match_index=0
var elements=[]

func begin(g):
	var m=g.panels
	var id=0
	if m.order:
		id=g.db.d.recipes[g.choice].item if g.mode=="workshop" else g.choice
	elements=["全部"]+g.canvas.PALETTE.keys()
	m.pending="finder"
	group=GROUPS.find(g.db.d.items[id].category)
	filter_by=0
	rebuild(g,id)

func books():return GROUPS[group]=="技能书"
func filters():return elements if books() else STOCK
func first():return cursor/PAGE*PAGE
func selected():return entries[cursor] if entries else -1

func rebuild(g,keep=-1):
	entries.clear()
	for a in g.db.d.items:
		if a.category!=GROUPS[group]:continue
		if filter_by:
			if books():
				if g.db.d.skills[a.value].element!=elements[filter_by]:continue
			else:
				match STOCK[filter_by]:
					"持有":
						if not g.bag[a.id]:continue
					"可购买":
						if a.id in g.db.restricted or a.badges>g.badges or a.price>g.coins or g.bag[a.id]>=g.db.economy.inventory_limit:continue
					"可制作":
						if a.id not in g.db.by_product or g.work.reason(g,g.db.by_product[a.id]):continue
		entries.append(a.id)
	choose(g,maxi(0,entries.find(keep)))

func choose(g,index):
	g.note=""
	cursor=wrapi(index,0,entries.size()) if entries else 0
	match_index=0
	related.clear()
	if not entries:return
	var id=selected()
	if id in g.db.by_product:related.append(g.db.by_product[id].id)
	for r in g.db.d.recipes:
		if id in [r.first,r.second] and r.id not in related:related.append(r.id)

func change_group(g,index):
	group=wrapi(index,0,GROUPS.size())
	filter_by=0
	rebuild(g)

func target(g):
	if g.mode!="workshop":return g.mode
	if related:return "workshop"
	return "bag" if g.bag[selected()] else "shop"

func open(g,screen):
	var id=selected()
	if id<0:return
	if screen=="workshop":
		if not related:
			g.note="这件道具没有关联配方。"
			return
		id=related[match_index]
	g.panels.locate(g,screen,id)

func route(g):
	var a=g.db.d.items[selected()]
	if a.category!="素材":
		g.note="在素材页选择采集品，再按 G 前往产地。"
		return
	g.work.seek_item(g,a)
	if g.mode=="map":g.panels.pending=""

func input(g,k,ok,x,y):
	if k in [KEY_F,KEY_ESCAPE]:g.panels.back(g);return
	var n=g.panels.folio.digit(k)
	if n>=1 and n<=GROUPS.size():change_group(g,n-1);return
	if k==KEY_TAB:change_group(g,group+1);return
	if k==KEY_T:
		filter_by=(filter_by+1)%filters().size()
		rebuild(g,selected())
		return
	if not entries:return
	if k==KEY_HOME:choose(g,0)
	elif k==KEY_END:choose(g,entries.size()-1)
	elif k in [KEY_PAGEUP,KEY_PAGEDOWN]:
		var pages=ceili(entries.size()/float(PAGE))
		var page=wrapi(cursor/PAGE+(1 if k==KEY_PAGEDOWN else -1),0,pages)
		choose(g,mini(page*PAGE+cursor%PAGE,entries.size()-1))
	elif x or y:choose(g,cursor+x+y*COLUMNS)
	elif ok:open(g,target(g))
	elif k==KEY_H:open(g,"bag")
	elif k==KEY_B:open(g,"shop")
	elif k==KEY_C:open(g,"workshop")
	elif k==KEY_G:route(g)
	elif k==KEY_R and related:
		match_index=wrapi(match_index+1,0,related.size())
		g.note=""

func mouse(g,p):
	var l=g.Layout
	if l.FIND_CLOSE.has_point(p):return KEY_ESCAPE
	for i in GROUPS.size():
		if l.find_group(i).has_point(p):change_group(g,i);return 0
	for i in filters().size():
		if l.find_filter(i,books()).has_point(p):
			filter_by=i
			rebuild(g,selected())
			return 0
	if not entries:return 0
	for i in mini(entries.size()-first(),PAGE):
		if l.find_item(i).has_point(p):
			if first()+i==cursor:return KEY_ENTER
			choose(g,first()+i)
			return 0
	if l.FIND_PREV.has_point(p):return KEY_PAGEUP
	if l.FIND_NEXT.has_point(p):return KEY_PAGEDOWN
	if l.FIND_RELATED.has_point(p) and related:return KEY_R if related.size()>1 else KEY_C
	for i in 4:
		if l.find_action(i).has_point(p):return [KEY_H,KEY_B,KEY_C,KEY_G][i]
	if l.FIND_OPEN.has_point(p):return KEY_ENTER
	return 0
