extends RefCounted
# Selection is always a stable database ID (or an index into g.units). The
# filtered list stores IDs too. Never apply a transaction to a visible row.
const NAMES={"workshop":"随行工坊","bag":"旅行背包","team":"伙伴与仓库","skills":"技能配置","shop":"行旅商店","quests":"调查委托","travel":"探索地图","dex":"星灵图鉴"}
const FILTERS={
	"team":["全部","同行","仓库","收藏","可进化"],
	"bag":["持有","补给","收服","装备","技能书","素材","全部"],
	"shop":["全部","补给","收服","装备","技能书","素材","可购买"],
	"workshop":["全部","可制作","已制作","补给","收服","装备","技能书"],
	"dex":["全部","本地","未收录","已收录","异闻","待育幼","初始形态","进化形态","邮路","云岭","水道","沙海","北岸","钟塔","南麓"],
	"skills":["全部","攻击","辅助","已携带","零消耗"],
	"quests":["全部","可领取","进行中","已完成"],
	"travel":["全部","可前往","未到访"]
}
var boxes=preload("res://systems/boxes.gd").new()
var album=preload("res://systems/album.gd").new()
var finder=preload("res://systems/finder.gd").new()
var folio=preload("res://systems/folio.gd").new()
var order=[]
var tab=0
var element=""
var quantity=1
var pending=""
var swap=0
var habitat_index=0
var learn=0
var proposal=[]
var book_slot=-1
var history=[]
var from_folio=false
var scroll=0

static func level_text(db,u):
	var active=db.battle_level(u)
	return "%d→%d"%[u.lv,active] if active<u.lv else "Lv.%d"%u.lv

func open(g):
	pending=""
	from_folio=false
	history=[]
	if g.mode=="dex":album.ready=false
	if not NAMES.has(g.mode):return
	element=""
	tab=0
	reset_cursor(g)
	rebuild(g)
	if g.mode=="bag" and order.is_empty():tab=FILTERS.bag.size()-1;rebuild(g)

func reset_cursor(g):
	g.note=""
	quantity=1
	habitat_index=0
	learn=0
	proposal=[]

func subpage(g,key,selected,who):
	var stack=history.duplicate()
	stack.append([g.mode,g.choice,g.member,tab,element,g.slot,quantity,habitat_index,pending,folio.volume])
	g.menu(key)
	history=stack
	g.member=who
	g.choice=selected
	rebuild(g)

func back(g):
	if pending!="":
		pending="folio" if pending=="learn" and from_folio else ""
		from_folio=false
		g.note=""
		return
	if history.size():
		var a=history.pop_back()
		g.mode=a[0]
		g.choice=a[1]
		g.member=a[2]
		tab=a[3]
		element=a[4]
		g.slot=a[5]
		reset_cursor(g)
		quantity=a[6]
		habitat_index=a[7]
		rebuild(g)
		if g.choice==a[1] and order:
			pending=a[8]
			folio.volume=a[9]
			if pending=="box":boxes.rebuild(g)
	else:
		if g.tower.menu_return:
			g.tower.menu_return=false
			g.tower.wait_release=true
			g.mode="tower"
			g.tower.write(g)
			return
		g.leave("")
		g.timer=0

func matches_filter(g,i,kind):
	if kind=="全部" and not element:return true
	var db=g.db
	match g.mode:
		"team":
			var u=g.units[i]
			if kind=="同行":return i<db.rules.max_party
			if kind=="仓库":return i>=db.rules.max_party
			if kind=="收藏":return u.get("favorite",false)
			return db.d.spirits[u.id].evolve>0 and not db.evolved(u)
		"shop","bag":
			if g.mode=="bag" and not g.bag[i]:return false
			if kind=="持有":return true
			var a=db.d.items[i]
			if kind=="可购买":return i not in db.restricted and g.badges>=a.badges and g.coins>=a.price and g.bag[i]<db.economy.inventory_limit
			return kind==a.category
		"workshop":
			var recipe=db.d.recipes[i]
			if kind=="可制作":return g.work.reason(g,recipe).is_empty()
			if kind=="已制作":return i in g.work.made
			return db.d.items[recipe.item].category==kind
		"skills":
			var u=g.units[g.member]
			var m=db.d.skills[db.known(u)[i]]
			if kind=="已携带":return m.id in u.moves
			if kind=="零消耗":return not m.cost
			return (m.power>0)==(kind=="攻击")
		"dex":
			var f=db.dex[i]
			var a=db.d.spirits[f.family]
			if element and element not in [a.primary,a.secondary]:return false
			match kind:
				"钟塔":return f.family in db.clock_families
				"本地":return db.habitats[f.family].any(func(h):return not h.has("tower") and h.node==g.guide.node(g))
				"未收录":return f.id not in g.records.bonded
				"已收录":return f.id in g.records.bonded
				"异闻":return db.omens.has(f.family)
				"待育幼":return not f.advanced and g.Nursery.eligible(g,f.family)
				"初始形态":return not f.advanced
				"进化形态":return f.advanced
				"邮路":return f.family in db.mail_families
				"云岭":return f.family in db.rail_families
				"水道":return f.family in db.river_families
				"南麓":return f.family in db.south_families
				"北岸":return f.family in db.tour_families
				"沙海":return f.family in db.sand_families or f.family in db.fossils
		"quests":
			if kind=="已完成":return i in g.claimed
			if i in g.claimed:return false
			var q=db.d.quests[i]
			return (g.Progress.goal(g,q)>=q.goal)==(kind=="可领取")
		"travel":
			if kind=="可前往":return g.post.gate(g,i,true)==""
			return i not in g.records.visited
	return true

func rebuild(g):
	order=[]
	var kind=FILTERS[g.mode][tab]
	for i in g.size_of():
		if matches_filter(g,i,kind):order.append(i)
	if order.size() and g.choice not in order:g.choice=order[0]
	scroll=0
	center(g)

func center(g):
	scroll=clampi(order.find(g.choice)-3,0,maxi(0,order.size()-7))

func move_to(g,i,follow=true):
	reset_cursor(g)
	g.choice=i
	if follow:center(g)

func choose_partner(g):
	var i=g.choice
	if i>=g.db.rules.max_party:
		swap=g.active
		pending="swap"
		return
	if not g.units[i].hp:g.note="伙伴已倒下，可用晨露芽复苏或在营地休整";return
	if not boxes.Teams.commit(g,g.units,i):
		g.note="无法保存，已保留原首发。"
		return
	g.note=g.db.title(g.lead())+" 已设为首发"

func confirm_swap(g):
	var i=g.choice
	if i==swap:g.note="位置未变";pending="";return
	if i>=g.db.rules.max_party and swap==g.active and not g.units[i].hp:
		g.note="首发需要能出战，请先治疗或更换首发"
		return
	if not boxes.Teams.exchange(g,i,swap):
		g.note="无法保存，已保留原位置。"
		return
	pending=""
	g.choice=swap
	tab=0
	rebuild(g)
	g.note=g.db.title(g.units[swap])+" 已调至同行第 %d 位"%[swap+1]

func habitat(g):
	var list=g.db.habitats[g.db.dex[g.choice].family]
	var here=g.guide.node(g)
	for i in list.size():
		if not list[i].has("tower") and list[i].node==here:return list[(i+habitat_index)%list.size()]
	for i in list.size():
		var z=list[i].node
		if z<0 or g.badges>=g.db.d.zones[z].badges:return list[(i+habitat_index)%list.size()]
	return list[habitat_index%list.size()]

func walk_to_habitat(g,link):
	if g.tower.menu_return:g.note="请先离开钟塔再寻路";return
	if link.has("tower"):
		g.tower.open(g,link.tower)
		return
	if link.has("watch"):
		g.guide.water_trip(g,[link.node,"K","望镜找伙伴"])
		return
	if link.has("fossil"):
		g.guide.track(g,g.db.sand.task+1+link.fossil)
		return
	if link.has("omen"):
		g.menu("omens")
		g.choice=link.omen
		return
	var z=link.node
	if z<0:
		if z<=-11:g.guide.start(g,[z,"F"])
		else:
			var point=g.guide.point(g,z,"X")
			for dir in g.realm.DIRS:
				var p=point+dir
				if not g.port.blocked(-z,p):
					g.guide.start(g,[z,[p.x,p.y]])
					return
		return
	if link.has("water"):
		g.guide.water_trip(g,[z,"F",link.water+"河钓",link.water])
		return
	var reason=g.post.gate(g,z)
	if reason and z<g.db.river.origin:
		g.note=reason+"    V 追踪任务"
		return
	var target=Vector2i(-1,-1)
	var nearest=INF
	var center_pos=g.pos if z==g.guide.node(g) else g.realm.SIZE/2
	for y in g.realm.SIZE.y:
		for x in g.realm.SIZE.x:
			var p=Vector2i(x,y)
			if g.realm.ground(z,p)!="g" or g.realm.resident(g,z,p):continue
			var distance=p.distance_squared_to(center_pos)
			if distance<nearest:nearest=distance;target=p
	if nearest==INF:g.note="暂无已知栖息地";return
	if z>=g.db.river.origin:g.guide.water_trip(g,[z,[target.x,target.y]])
	else:g.guide.start(g,[z,[target.x,target.y]])
	if g.mode=="map" and g.story.quiet:g.msg("避敌已开启。到达草丛后按 R 恢复遇敌。")

func use(g):
	var i=g.choice
	var issue=g.Inventory.reason(g,i,g.member)
	if issue:g.note=issue;return
	var a=g.db.d.items[i]
	if a.effect=="技能书":
		show_fitting(g)
		return
	if i in g.db.gear:
		commit_fitting(g)
		return
	if g.use_item(i,g.member):
		var u=g.units[g.member]
		var message=g.db.title(u)+" 已使用 "+a.name
		if a.effect in ["全队回复","营地"]:message="同行伙伴恢复体力，已使用 "+a.name
		if a.effect=="引灵":message="香气将持续 %d 步，草丛遇敌率上升"%a.value
		g.save_game()
		rebuild(g)
		g.note=message

func fitting_item(g):
	return g.db.d.recipes[g.choice].item if g.mode=="workshop" else g.choice

func show_fitting(g):
	if g.db.d.items[fitting_item(g)].category not in ["装备","技能书"]:return
	pending="fitting"
	book_slot=-1
	g.note=""

func commit_fitting(g):
	var id=fitting_item(g)
	var a=g.db.d.items[id]
	var issue=g.Inventory.commit_fitting(g,id,g.member,book_slot)
	if issue:g.note=issue;return
	var message=g.db.title(g.units[g.member])
	if id in g.db.gear:message+=" 已装备 "+a.name
	else:
		message+=" 学会了 "+g.db.d.skills[a.value].name
		message+="，按 K 配招" if book_slot<0 else "，已装入第 %d 格"%(book_slot+1)
	pending=""
	rebuild(g)
	g.note=message

func fitting_input(g,k,ok,x,y):
	var id=fitting_item(g)
	if k==KEY_V:back(g);return
	var item=g.db.d.items[id]
	if (k==KEY_K or ok) and item.effect=="技能书":
		var index=g.db.known(g.units[g.member]).find(item.value)
		if index>=0:
			subpage(g,"skills",index,g.member)
			return
	if ok:commit_fitting(g);return
	g.note=""
	if x or k==KEY_T:
		book_slot=-1
		if x:g.member=wrapi(g.member+x,0,g.units.size())
		else:next_recipient(g,id)
	elif item.effect=="技能书":
		if y:book_slot=wrapi(book_slot+y,-1,4)
		if k>=KEY_0 and k<=KEY_4:book_slot=k-KEY_1

func nursery_page(g):
	g.note=""
	var id=g.records.nest
	if id<0 and not g.Nursery.eligible(g,g.db.dex[g.choice].family):
		for f in g.db.dex:
			if not f.advanced and g.Nursery.eligible(g,f.family):id=f.family;break
	if id>=0:
		tab=0
		element=""
		g.choice=g.db.form_start[id]-1
		rebuild(g)
	pending="nursery"

# Switch between shop, bag and workshop without losing the selected item.
# Collapse direct round trips instead of pushing the same two menus forever.
func locate(g,screen,id):
	pending=""
	if screen!=g.mode:
		if history and history.back()[0]==screen and history.back()[8]=="":
			var who=g.member
			back(g)
			g.member=who
		else:subpage(g,screen,id,g.member)
	if id not in order:
		tab=FILTERS[screen].find("全部")
		rebuild(g)
	move_to(g,id)

func can_target(g):
	var item=g.db.d.items[g.choice]
	return item.category in ["装备","技能书","素材"] or item.effect in ["回复","复苏","清愈","净化"]

func next_recipient(g,id=-1):
	if id<0:
		if not can_target(g):g.note=g.Inventory.details(g,g.db.d.items[g.choice]);return
		id=g.choice
	if g.db.d.items[id].category=="素材":
		g.work.seek_item(g,g.db.d.items[id])
		return
	for n in g.units.size():
		var i=(g.member+n+1)%g.units.size()
		if not g.Inventory.reason(g,id,i,false):
			g.member=i
			if pending!="fitting":
				g.note=("同行" if i<g.db.rules.max_party else "仓库")+"   "+g.db.title(g.units[i])+"   ·   "+("V 试配" if g.db.d.items[id].category in ["装备","技能书"] else "U 使用")
			return
	g.note="暂无适用的伙伴"

func overlay_input(g,k,ok,x,y):
	if pending=="album":album.input(g,k,ok,x,y);return
	if pending=="finder":finder.input(g,k,ok,x,y);return
	if pending=="box":boxes.handle(g,k,ok,x,y);return
	if k==KEY_ESCAPE:back(g);return
	match pending:
		"fitting":fitting_input(g,k,ok,x,y)
		"folio","index":folio.input(g,k,ok,x,y)
		"swap":
			if ok:confirm_swap(g)
			elif x or y:swap=wrapi(swap+x+y,0,g.party().size());g.note=""
		"recommend":
			if k==KEY_R:back(g);return
			if ok:
				g.note=g.Inventory.revise(g,g.member,proposal)
				pending=""
				if not g.note:g.note="已应用推荐组合，随时可以自行修改"
				rebuild(g)
		"nursery":
			if k==KEY_C:back(g);return
			if ok:
				var family=g.db.dex[g.choice].family
				g.note=g.Nursery.confirm(g,family)
				pending=""
				rebuild(g)
				if g.db.form_start[family] in g.records.bonded and not order.size():tab=0;rebuild(g)
		"learn":
			if k==KEY_L:back(g);return
			if ok:x=1
			var n=g.db.pool_for({"id":g.db.dex[g.choice].family}).size()
			if x or y:learn=wrapi(learn+x*7+y,0,n)
			if k==KEY_HOME:learn=0
			if k==KEY_END:learn=n-1

func input(g,k,ok,x,y,menus):
	if pending!="":overlay_input(g,k,ok,x,y);return
	if k==KEY_ESCAPE or menus.get(k)==g.mode:back(g);return
	if g.mode=="atlas":
		if menus.has(k):g.menu(menus[k])
		return
	if not FILTERS.has(g.mode):return
	if g.mode in ["shop","bag","workshop"] and k in [KEY_F,KEY_SLASH]:
		finder.begin(g)
		return
	if g.mode in ["shop","bag","workshop"] and order and k==KEY_V:
		show_fitting(g)
		return
	if g.mode in ["bag","shop"] and order:
		if k==KEY_T:next_recipient(g);return
		if (g.mode=="bag" and k==KEY_B) or (g.mode=="shop" and k==KEY_H):
			locate(g,menus[k],g.choice)
			return
	if g.mode=="dex" and k==KEY_X:album.begin(g);return
	if g.mode=="dex" and (k==KEY_SLASH or folio.digit(k)>=0):
		folio.jump(g,k,false)
		return
	if k==KEY_TAB or (k==KEY_F and g.mode=="dex"):
		if k==KEY_TAB:tab=(tab+1)%FILTERS[g.mode].size()
		else:
			var types=[""]+g.canvas.PALETTE.keys()
			element=types[(types.find(element)+1)%types.size()]
		reset_cursor(g)
		rebuild(g)
		return
	if k==KEY_C and g.mode=="team":boxes.open(g);return
	if k==KEY_C and g.mode in ["bag","shop","workshop"]:
		if g.mode=="workshop":back(g)
		else:subpage(g,"workshop",0 if order.is_empty() else g.work.key_recipe(g,g.choice),g.member)
		return
	if k==KEY_K and g.mode in ["team","bag","shop"] and (g.mode!="team" or order.size()):
		subpage(g,"skills",0,g.choice if g.mode=="team" else g.member)
		return
	if k==KEY_H and g.mode=="team" and order.size():
		subpage(g,"bag",0,g.choice)
		return
	if g.mode=="workshop":
		if k==KEY_T and order:g.work.toggle(g);return
		if k==KEY_H:subpage(g,"bag",0 if not order else g.db.d.recipes[g.choice].item,g.member);return
		if k==KEY_B:subpage(g,"shop",0,g.member);return
		if k==KEY_G:
			if order:g.work.seek(g,g.db.d.recipes[g.choice])
			return
		if x or k in [KEY_MINUS,KEY_KP_SUBTRACT,KEY_PLUS,KEY_KP_ADD,KEY_EQUAL]:
			var step=g.db.economy.bulk_step if Input.is_key_pressed(KEY_SHIFT) else 1
			quantity=clampi(quantity+(-step if x<0 or k in [KEY_MINUS,KEY_KP_SUBTRACT] else step),1,g.db.economy.purchase_limit)
			g.note=""
			return
	if menus.has(k) and not (k==KEY_G and g.mode in ["dex","travel"]):
		g.menu(menus[k])
		return
	if g.mode=="dex" and k==KEY_C:
		if g.records.nest>=0 or order.is_empty():nursery_page(g)
		else:pending="nursery";g.note=""
		return
	if order.is_empty():return
	if x and g.mode=="skills":g.slot=wrapi(g.slot+x,0,4);g.note="";return
	if x and g.mode in ["shop","bag"]:g.member=wrapi(g.member+x,0,g.units.size());g.note="";return
	if k in [KEY_PAGEUP,KEY_PAGEDOWN]:x=1 if k==KEY_PAGEDOWN else -1
	if k==KEY_HOME:move_to(g,order[0]);return
	if k==KEY_END:move_to(g,order[-1]);return
	if x or y:
		move_to(g,order[posmod(order.find(g.choice)+y+x*7,order.size())])
		return
	var i=g.choice
	var db=g.db
	match g.mode:
		"team":
			if ok:choose_partner(g)
			if k==KEY_R:
				if g.party().size()<=1:g.note="暂无可交换的同行伙伴"
				else:swap=g.active;pending="swap";g.note=""
			if k==KEY_F:
				var u=g.units[i]
				u.favorite=not u.get("favorite",false)
				g.note=("已收藏 " if u.favorite else "已取消收藏 ")+db.title(u)
				rebuild(g)
				g.save_game()
		"skills":
			var u=g.units[g.member]
			if k==KEY_R:proposal=db.suggested(u);pending="recommend"
			elif ok:
				var m=db.known(u)[i]
				var sample=u.duplicate()
				if db.equip(sample,g.slot,m):
					g.note=g.Inventory.revise(g,g.member,sample.moves)
					if not g.note:g.note=db.d.skills[m].name+" 已配备到第 %d 格"%(g.slot+1)
					rebuild(g)
				else:g.note="请至少保留一招零消耗攻击"
		"workshop":
			if ok:
				g.note=g.work.make(g,i,quantity)
				rebuild(g)
				if g.choice!=i:quantity=1
		"shop","bag":
			if g.mode=="shop" and (ok or k==KEY_X):
				g.note=g.Inventory.trade(g,k==KEY_X,quantity)
				rebuild(g)
			elif g.mode=="shop" and k in [KEY_MINUS,KEY_KP_SUBTRACT,KEY_PLUS,KEY_KP_ADD,KEY_EQUAL]:
				var step=db.economy.bulk_step if Input.is_key_pressed(KEY_SHIFT) else 1
				quantity=clampi(quantity+(-step if k in [KEY_MINUS,KEY_KP_SUBTRACT] else step),1,db.economy.purchase_limit)
				g.note=""
			elif k==KEY_U or ok:use(g)
			elif k==KEY_R:
				g.note=g.Inventory.remove(g,g.member)
				rebuild(g)
		"travel":
			var reason=g.post.gate(g,i,ok)
			if reason:g.note=reason
			elif ok:g.travel(i)
			elif k==KEY_G:walk_to_habitat(g,{"node":i})
		"quests":
			if k==KEY_V:g.menu("tracking");g.choice=g.guide.tracked
			elif ok:
				g.note=g.Progress.claim(g)
				rebuild(g)
		"dex":
			var f=db.dex[i]
			if ok:
				if not db.d.spirits[f.family].evolve:g.note="单一形态，按 G 打开对应异闻";return
				var target=i+(-1 if f.advanced else 1)
				if target not in order:tab=0;rebuild(g)
				move_to(g,target)
			elif k==KEY_R:folio.begin(g)
			elif k==KEY_L:pending="learn";learn=0
			elif k==KEY_G:walk_to_habitat(g,habitat(g))
			elif k==KEY_N:habitat_index=(habitat_index+1)%db.habitats[f.family].size();g.note=""
			elif k==KEY_T:
				g.records.pin=-1 if g.records.pin==i else i
				g.note="已取消标记" if g.records.pin<0 else "已标记 "+f.name+"，按 G 前往栖息地"
				if g.records.pin>=0 and f.family in db.fossils:
					g.note="已标记 "+f.name+"。按 G 追踪复原委托。"
				elif g.records.pin>=0 and db.tracking(g,habitat(g).node)==f.family:
					g.note="寻踪笛 · 在原栖息地遇敌后，该家族占 %d%%。草丛遇敌率不变。"%db.d.survey[0].share
				g.save_game()

const ACTIONS={
	"workshop":[KEY_ENTER,KEY_G,KEY_B],
	"team":[KEY_ENTER,KEY_R,KEY_K,KEY_H],"dex":[KEY_ENTER,KEY_L,KEY_G,KEY_C,KEY_R],
	"bag":[KEY_U,KEY_R,KEY_B],"shop":[KEY_ENTER,KEY_X,KEY_U],"travel":[KEY_ENTER,KEY_G],
	"skills":[KEY_ENTER,KEY_R],"quests":[KEY_ENTER,KEY_V]
}

func mouse(g,p):
	if pending=="box":return boxes.click(g,p)
	if pending=="finder":return finder.mouse(g,p)
	if pending=="album":return album.mouse(g,p)
	if g.mode=="dex" and not pending and album.OPEN.has_point(p):return KEY_X
	var layout=g.Layout
	if layout.CLOSE.has_point(p):return KEY_ESCAPE
	if pending!="":
		if pending in ["folio","index"]:return folio.mouse(g,p)
		if layout.MODAL_NO.has_point(p):return KEY_ESCAPE
		if layout.MODAL_OK.has_point(p):return KEY_ENTER
		if pending=="fitting":
			if layout.FIT_PREV.has_point(p):return KEY_A
			if layout.FIT_NEXT.has_point(p):return KEY_D
			if layout.FIT_TARGET.has_point(p):return KEY_T
			if g.db.d.items[fitting_item(g)].effect=="技能书":
				for i in 5:
					if layout.fit_slot(i).has_point(p):return KEY_0+i
			return 0
		if pending=="swap":
			for i in g.party().size():
				if layout.swap(i).has_point(p):swap=i;g.note=""
		elif pending=="learn":
			var n=g.db.pool_for({"id":g.db.dex[g.choice].family}).size()
			var start=clampi(learn-3,0,maxi(0,n-7))
			for i in mini(7,n-start):
				if layout.learn(i).has_point(p):learn=start+i
		return 0
	if layout.FILTER.has_point(p):return KEY_TAB
	if layout.SECONDARY.has_point(p):
		if g.mode in ["dex","team"]:return KEY_F
		if g.mode in ["shop","bag"]:return KEY_C
		if g.mode=="workshop":return KEY_H
		if g.mode=="travel":return KEY_G
		if g.mode=="quests":return KEY_V
	if g.mode in ["bag","shop","workshop"] and layout.INDEX.has_point(p):return KEY_F
	if g.mode=="team" and layout.TEAM_BOX.has_point(p):return KEY_C
	if g.mode=="dex" and layout.INDEX.has_point(p):return KEY_SLASH
	if order.is_empty():return 0
	if p.y>=229:
		if p.x<59:return KEY_PAGEUP
		if p.x>420:return KEY_PAGEDOWN
	for i in mini(7,order.size()-scroll):
		if layout.row(i).has_point(p):
			move_to(g,order[i+scroll],false)
			return 0
	var keys=ACTIONS[g.mode]
	for i in keys.size():
		if layout.action(i,keys.size()).has_point(p):return keys[i]
	match g.mode:
		"dex":
			if layout.DISCOVER.has_point(p):return KEY_ENTER
			if layout.RANGE_BUTTON.has_point(p):return KEY_N
			if layout.PIN.has_point(p):return KEY_T
		"team":
			if layout.DISCOVER.has_point(p):
				subpage(g,"dex",g.db.number(g.units[g.choice])-1,g.member)
		"workshop":
			if layout.FIT_RECIPE.has_point(p):return KEY_V
			if layout.INCREMENT.has_point(p):return KEY_PLUS
			if layout.DECREMENT.has_point(p):return KEY_MINUS
			if layout.PLAN.has_point(p):return KEY_T
			if layout.FIRST_MATERIAL.has_point(p):g.work.seek(g,g.db.d.recipes[g.choice],0);return 0
			if layout.SECOND_MATERIAL.has_point(p):g.work.seek(g,g.db.d.recipes[g.choice],1);return 0
		"bag","shop":
			if layout.FIT_OPEN.has_point(p):return KEY_V
			if layout.SUITABLE.has_point(p) and can_target(g):return KEY_T
			if layout.PREV_UNIT.has_point(p):return KEY_A
			if layout.NEXT_UNIT.has_point(p):return KEY_D
			if g.mode=="shop":
				if layout.INCREMENT.has_point(p):return KEY_PLUS
				if layout.DECREMENT.has_point(p):return KEY_MINUS
		"skills":
			for i in 4:
				if layout.slot(i).has_point(p):g.slot=i;return KEY_ENTER
		"travel":
			var pool=g.db.areas[g.choice]
			for i in pool.size():
				if layout.habitat(i).has_point(p):
					subpage(g,"dex",g.db.form_start[pool[i].species]-1,g.member)
					break
	return 0
