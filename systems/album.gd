extends RefCounted
# A family can have several origins (e.g. both a tower floor and grass).
# Filter links, then group by family, so G always matches the displayed area.
const REGIONS=["全部","本地","群岛","邮路","云岭","水道","沙海","北岸","钟塔","南麓","异闻"]
const STATUS=["全部","未结缘","缺初始","缺进化","已集齐","未集齐"]
const COLS=6
const PAGE=24
const OPEN=Rect2(60,231,52,23)
const RESET=Rect2(337,6,67,22)
const CLOSE=Rect2(408,6,64,22)
const PREV=Rect2(8,238,46,24)
const NEXT=Rect2(249,238,46,24)
const FLIP=Rect2(303,96,83,18)
const PLACE=Rect2(303,196,169,20)
const DETAIL=Rect2(303,221,81,20)
const NOTES=Rect2(389,221,83,20)
const GO=Rect2(303,244,169,19)
var ready=false
var area=0
var status=0
var element=0
var types=[]
var entries=[]
var cursor=0
var advanced=false
var links=[]
var route=0
var owned=[]
var families=0
var complete=0

static func category(i):return Rect2(59+38*i,32,36,19)
static func affinity(i):return Rect2(59+32*i,53,30,19)
static func group(i):return Rect2(59+69*i,74,67,18)
static func tile(i):return Rect2(8+48*(i%COLS),96+35*(i/COLS),46,33)
static func portrait(i,count=2):return Rect2(303+86*i,115,83 if count==2 else 169,78)
func first():return cursor/PAGE*PAGE
func selected():return entries[cursor] if entries else -1
func index(db):return db.form_start[selected()]-1+int(advanced)
func pages():return maxi(1,ceili(float(entries.size())/PAGE))
func habitat():return links[route]

static func belongs(g,link,region):
	var db=g.db
	var z=link.node
	match region:
		"全部":return true
		"本地":
			if g.tower.menu_return:return link.get("tower",-1)==g.tower.floor_id
			return not link.has("tower") and z==g.guide.node(g)
		"钟塔":return link.has("tower")
		"异闻":return link.has("omen")
	if link.has("tower"):return false
	if z<db.mail.origin:return region=="群岛"
	if z<db.rail.origin:return region=="邮路"
	if z<db.river.origin:return region=="云岭"
	if z<db.sand.origin:return region=="水道"
	if z<db.tour.origin:return region=="沙海"
	if z<db.monsoon.origin:return region=="北岸"
	return region=="南麓"

func begin(g):
	var m=g.panels
	types=["全部"]+g.canvas.PALETTE.keys()
	if not ready:
		var category_name=m.FILTERS.dex[m.tab]
		area=maxi(0,REGIONS.find(category_name))
		element=maxi(0,types.find(m.element))
		status=STATUS.find("未集齐") if category_name=="未收录" else 0
	ready=true
	m.pending="album"
	families=0
	complete=0
	owned.clear()
	for s in g.db.d.spirits:
		var number=g.db.form_start[s.id]
		var mask=int(number in g.records.bonded)
		if s.evolve and number+1 in g.records.bonded:mask|=2
		owned.append(mask)
		families+=int(mask!=0)
		complete+=int(mask==(3 if s.evolve else 1))
	var keep=g.db.dex[g.choice].family if g.choice>=0 and g.choice<g.db.dex.size() else -1
	rebuild(g,keep)
	if keep>=0 and keep==selected():advanced=g.db.dex[g.choice].advanced

func progress(s):
	var mask=owned[s.id]
	if not mask:return 1
	if not s.evolve or mask==3:return 4
	return 2 if mask==2 else 3

func rebuild(g,keep=-1):
	entries=[]
	for s in g.db.d.spirits:
		if element and types[element] not in [s.primary,s.secondary]:continue
		if status and (progress(s)==4 if STATUS[status]=="未集齐" else status!=progress(s)):continue
		if area and not g.db.habitats[s.id].any(func(h):return belongs(g,h,REGIONS[area])):continue
		entries.append(s.id)
	choose(g,maxi(0,entries.find(keep)))

func choose(g,i):
	g.note=""
	cursor=posmod(i,entries.size()) if entries else 0
	links=[]
	advanced=false
	route=0
	if not entries:return
	var id=selected()
	advanced=progress(g.db.d.spirits[id])==3
	for h in g.db.habitats[id]:
		if belongs(g,h,REGIONS[area]):links.append(h)
	var local=links.find_custom(func(h):return belongs(g,h,"本地"))
	if local>=0:route=local

func visit(g,folio):
	var m=g.panels
	var i=index(g.db)
	m.pending=""
	if not i in m.order:
		m.tab=0
		m.element=""
		m.rebuild(g)
	m.move_to(g,i)
	var chosen=habitat()
	var all_links=g.db.habitats[selected()]
	for j in all_links.size():
		m.habitat_index=j
		if m.habitat(g)==chosen:break
	if folio:m.folio.begin(g)

func input(g,k,ok,x,y):
	if k in [KEY_ESCAPE,KEY_X,KEY_I]:g.panels.back(g);return
	if k in [KEY_TAB,KEY_F,KEY_C,KEY_BACKSPACE]:
		match k:
			KEY_TAB:area=(area+1)%REGIONS.size()
			KEY_F:element=(element+1)%types.size()
			KEY_C:status=(status+1)%STATUS.size()
			KEY_BACKSPACE:area=0;element=0;status=0
		rebuild(g,selected())
		return
	if not entries:return
	if k==KEY_HOME:choose(g,0)
	elif k==KEY_END:choose(g,entries.size()-1)
	elif k in [KEY_PAGEUP,KEY_PAGEDOWN]:
		var page=posmod(cursor/PAGE+(1 if k==KEY_PAGEDOWN else -1),pages())
		choose(g,mini(page*PAGE+cursor%PAGE,entries.size()-1))
	elif x or y:choose(g,cursor+x+y*COLS)
	elif ok or k==KEY_R:visit(g,k==KEY_R)
	elif k==KEY_T:
		g.note=""
		if g.db.d.spirits[selected()].evolve:advanced=not advanced
		else:g.note="这个家族只有一种形态。"
	elif k==KEY_N:
		g.note=""
		route=(route+1)%links.size()
	elif k==KEY_G:
		g.note=""
		if habitat().has("tower") and not g.tower.menu_return:visit(g,false)
		g.panels.walk_to_habitat(g,habitat())
		if g.mode!="dex":g.panels.pending=""

func mouse(g,p):
	if CLOSE.has_point(p):return KEY_ESCAPE
	if RESET.has_point(p):return KEY_BACKSPACE
	for i in REGIONS.size():
		if category(i).has_point(p):area=i;rebuild(g,selected());return 0
	for i in types.size():
		if affinity(i).has_point(p):element=i;rebuild(g,selected());return 0
	for i in STATUS.size():
		if group(i).has_point(p):status=i;rebuild(g,selected());return 0
	if not entries:return 0
	for i in mini(entries.size()-first(),PAGE):
		if tile(i).has_point(p):
			if first()+i==cursor:return KEY_ENTER
			choose(g,first()+i)
			return 0
	if PREV.has_point(p):return KEY_PAGEUP
	if NEXT.has_point(p):return KEY_PAGEDOWN
	if FLIP.has_point(p):return KEY_T
	var count=2 if g.db.d.spirits[selected()].evolve else 1
	for j in count:
		if portrait(j,count).has_point(p):advanced=bool(j);g.note="";return 0
	if PLACE.has_point(p):return KEY_N
	if DETAIL.has_point(p):return KEY_ENTER
	if NOTES.has_point(p):return KEY_R
	if GO.has_point(p):return KEY_G
	return 0
