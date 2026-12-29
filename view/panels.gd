extends "res://view/painter.gd"
const Layout=preload("res://view/layout.gd")
const TEAL="276b70"
const SLATE="526571"
const RUST="a24039"
const LINEN="f1ebd4"
const SOFT="d8e5d9"
const MIST="ebefdd"
const HELP={
	"workshop":"A D 调份数    点击材料寻路    T 追踪    C 返回",
	"bag":"A D 换目标    U 使用    R 卸下    C 工坊    B 商店",
	"shop":"A D 换目标  ± 调数量  Shift 加速  X 出售  U 使用",
	"team":"E 首发 / 换入   R 调位   C 仓库与阵容   F 收藏",
	"skills":"A D 选槽    W S 选招    E 装入    R 推荐",
	"dex":"数字直达    R 手记    N 地点    T 标记",
	"quests":"E 领取报酬    Tab 筛选    V 旅行任务",
	"travel":"E 快速前往    G 步行去草丛    点击星灵查图鉴"
}
const Finder=preload("res://view/finder.gd")
var search_page
var album_page
var m:
	get:return g.panels
var db:
	get:return g.db

func draw():
	if m.pending=="album":
		if not album_page:album_page=preload("res://view/album.gd").new(view)
		album_page.draw()
		return
	if m.pending=="finder":
		if not search_page:search_page=Finder.new(view)
		search_page.draw()
		return
	if m.pending=="box":view.storage.draw();return
	r(0,0,480,270,"10243eb5")
	banner(9,7,462,256,PAPER,"53908e")
	r(12,10,456,33,INK)
	r(12,41,456,2,"7bc4ae")
	r(15,47,165,177,"d9e5d9")
	r(182,50,1,170,"bdcdbc")
	header()
	var n=m.order.size()
	if n>0 and g.choice in m.order:
		list_page()
		match g.mode:
			"team","dex":profile()
			"shop","bag":inventory()
			"workshop":workshop()
			"skills":skills()
			"travel":travel()
			"quests":quest()
	else:
		label("没有符合条件的记录",240,125,13,SLATE,true)
		fit("按 Tab 换个分类"+("，或按 F 切换属性" if g.mode=="dex" else ""),240,149,300,10,TEAL,true)
	footer()
	if m.pending:overlay()

func header():
	fit(m.NAMES[g.mode],21,32,82,13,PAPER)
	btn(Layout.FILTER,"Tab",m.FILTERS[g.mode][m.tab],MINT)
	var secondary="K 配招"
	match g.mode:
		"workshop":secondary="H 背包"
		"shop","bag":secondary="C 工坊"
		"team":secondary="F 已收藏" if m.order and g.units[g.choice].get("favorite",false) else "F 收藏"
		"dex":secondary="F "+(m.element+"属性" if m.element else "全属性")
		"quests":secondary="V 旅行任务"
		"travel":secondary="G 步行"
		"skills":secondary="已携带 4 招"
	chip(secondary,200,19,76,"36566e",GOLD,9)
	var text="金币 %d"%g.coins
	if g.mode=="dex":
		btn(Layout.INDEX,"/","编号",GOLD)
		text="%d / %d"%[g.records.bonded.size(),db.dex.size()]
	if g.mode=="skills":text="已学 %d 招"%db.known(g.units[g.member]).size()
	if g.mode=="team":
		btn(Layout.TEAM_BOX,"C","编队",GOLD)
		text="寄存 %d"%maxi(0,g.units.size()-db.rules.max_party)
	if g.mode=="travel":text="徽章 %d / 2"%g.badges
	if g.mode=="quests":text="已领 %d / %d"%[g.claimed.size(),db.d.quests.size()]
	if g.mode in ["bag","shop","workshop"]:btn(Layout.INDEX,"F","速查",GOLD)
	if g.mode in ["dex","bag","shop","workshop"]:fit(text,369,31,73,9,PAPER,true)
	elif g.mode=="team":fit(text,377,31,56,9,PAPER,true)
	else:fit(text,344,31,118,10,PAPER,true)
	chip("Esc 返回",409,19,52,"416077",PAPER)

func footer():
	r(14,227,452,31,"263f56")
	chip("‹ 上页",20,235,36,"476780",PAPER)
	chip("下页 ›",424,235,36,"476780",PAPER)
	var hint=g.note if g.note else HELP[g.mode]
	if g.mode=="team" and not g.note and db.command_hint:
		hint="徽章上限 %d  ·  %s"%[db.command_limit,db.command_hint]
		if g.choice in range(g.units.size()):
			var tag=db.title(g.units[g.choice])+" · "
			for msg in db.unlocked_moves:
				if msg.begins_with(tag):hint+="   K 新招 "+msg.trim_prefix(tag)
	if not m.order and not g.note:hint="Tab 切换分类    Esc 返回"
	var index=m.order.find(g.choice)
	if g.mode=="dex":
		btn(m.album.OPEN,"X","图册",MINT)
		fit(hint,118,246,243,9,GOLD if g.note else PAPER)
	else:fit(hint,65,246,300,9,GOLD if g.note else PAPER)
	fit("%d/%d"%[index+1,m.order.size()],393,246,54,9,MINT,true)

func btn(rect,key,title,color=MINT):
	var x=rect.position.x
	var y=rect.position.y
	var w=rect.size.x
	var h=rect.size.y
	r(x+1,y+2,w-2,h-1,"172e4652")
	r(x+1,y,w-2,h,color)
	r(x,y+1,w,h-2,color)
	var a=23 if key.length()>1 else 14
	var mid=y+floori(h*0.5)+4
	if key:keycap(key,x+4,mid,a)
	else:a=-4
	fit(title,x+5+a+(w-a-9)*0.5,mid,w-a-9,9,INK,true)

func actions(items):
	for i in items.size():
		var a=items[i]
		btn(Layout.action(i,items.size()),a[0],a[1],a[2] if a.size()>2 else GOLD if not i else "a7dcca")

func list_page():
	var n=m.order.size()
	var start=m.scroll
	for j in mini(7,n-start):
		var i=m.order[start+j]
		var on=i==g.choice
		var y=51+j*24
		if on:
			r(19,y,156,23,GOLD)
			r(19,y,3,23,"c66a3b")
			r(174,y+7,3,9,"c66a3b")
			r(177,y+9,2,5,"c66a3b")
		elif not j%2:r(19,y,156,23,"eaf0e2")
		var left=27
		var title=""
		var suffix=""
		var tint=SLATE
		var width=39
		match g.mode:
			"team":
				var u=g.units[i]
				thumbnail(u.id,35,y+11,0.30,db.evolved(u))
				left=53
				title=db.title(u)
				if u.get("favorite",false):star(48,y+6,"d65b37")
				suffix=m.level_text(db,u)
				if db.battle_level(u)<u.lv:tint=RUST
				var group="首" if i==g.active else str(i+1) if i<db.rules.max_party else "库"
				chip(group,151,y+5,17,TEAL if i==g.active else INK if i<db.rules.max_party else "657884",PAPER)
				width=56
				meter(52,y+17,93,3,float(u.hp)/db.stat(u,0),"b1b9ad","35926e" if u.hp else RUST)
			"dex":
				var f=db.dex[i]
				label("%03d"%f.id,25,y+15,8,SLATE)
				left=50
				title=f.name
				suffix=g.records.status(f.id)
				if g.records.pin==i:star(113,y+11,RUST)
				if f.id in g.records.bonded:tint=TEAL
				if f.id not in g.records.seen:tint="68777c"
			"workshop":
				var recipe=db.d.recipes[i]
				var a=db.d.items[recipe.item]
				mini_icon(a,35,y+11)
				left=49
				title=a.name
				if i==g.work.plan:chip("追",21,y+3,13,TEAL,PAPER,8)
				elif i in g.work.made:star(26,y+6,"e37e38")
				suffix="×%d"%recipe.amount
				if recipe.stamps>g.post.stamps:suffix="%d 灯"%recipe.stamps;tint=RUST
				elif not g.work.reason(g,recipe):suffix="可制作";tint=TEAL
			"shop","bag":
				var a=db.d.items[i]
				mini_icon(a,35,y+11)
				left=49
				title=a.name
				suffix="×%d"%g.bag[i]
				if g.mode=="shop" and i in db.restricted and not g.bag[i]:suffix="采集" if a.category=="素材" else "工坊";tint=RUST
				elif g.mode=="shop" and a.badges>g.badges and not g.bag[i]:suffix="%d 徽章"%a.badges;tint=RUST
				elif g.bag[i]:tint=TEAL
			"skills":
				var u=g.units[g.member]
				var id=db.known(u)[i]
				var a=db.d.skills[id]
				chip(a.element,25,y+4,17,type_color(a.element))
				title=a.name
				left=49
				suffix="第 %d 格"%(1+u.moves.find(id)) if id in u.moves else "%d 能"%a.cost
				if id in u.moves:tint=TEAL
			"travel":
				var a=db.d.zones[i]
				chip(a.element,25,y+4,17,type_color(a.element))
				left=49
				title=a.name
				if i==g.guide.node(g):suffix="所在";tint=TEAL
				elif a.badges>g.badges:suffix="%d 徽章"%a.badges;tint=RUST
				elif i in g.story.bells:suffix="已共鸣";tint=TEAL
				else:suffix="已到访" if i in g.records.visited else "未到访"
			"quests":
				var q=db.d.quests[i]
				title=q.npc
				var amount=g.Progress.goal(g,q)
				suffix="%d/%d"%[amount,q.goal]
				if i in g.claimed:suffix="已领取"
				elif amount>=q.goal:suffix="可领取";tint=TEAL
		var base=y+(13 if g.mode=="team" else 15)
		fit(title,left,base,166-width-left,10,INK)
		right(suffix,146 if g.mode=="team" else 168,base,8,tint)
	if n>7:
		var height=maxi(5,roundi(168.0*7/n))
		r(178,51,2,168,"b5ccbc")
		r(178,51+roundi((168-height)*start/float(n-7)),2,height,TEAL)

func profile():
	var c=g.choice
	var team=g.mode=="team"
	var u=g.units[c] if team else null
	var f=db.dex[db.number(u)-1 if team else c]
	var id=f.family
	var a=db.d.spirits[id]
	var shade=Color(type_color(a.primary))
	oval(236,96,44,43,shade.lerp(Color(PAPER),0.56))
	oval(236,127,31,5,shade.lerp(Color(INK),0.22))
	star(205,65,"ecaa41")
	star(273,113,TEAL)
	thumbnail(id,236,96,1.0,f.advanced)
	fit(f.name,290,64,99,13)
	chip(m.level_text(db,u) if team else "已标记" if g.records.pin==c else "#%03d"%f.id,396,51,52,INK,GOLD if team and db.battle_level(u)<u.lv else PAPER,9)
	chip(db.types(id),290,71,51,type_color(a.primary),INK)
	fit(a.role+("型" if a.role.length()==1 else "")+("    #%03d"%f.id if team else "    "+g.records.status(f.id)),347,82,103,9,SLATE)
	if team:
		var cap=db.stat(u,0)
		var limited=db.battle_level(u)<u.lv
		chip("原 %d · 出战 %d"%[u.lv,db.battle_level(u)] if limited else "徽章上限 Lv.%d"%db.command_limit,193,125,86,RUST if limited else TEAL,PAPER,9)
		fit("HP %d/%d"%[u.hp,cap],290,99,81,9,TEAL)
		meter(370,93,78,6,float(u.hp)/cap,"ddd4bb","41af85")
		var need=db.needed(u)
		var paused=u.lv>=db.command_limit and need>0
		fit("徽章限级 · 暂停" if paused else "XP %d/%d"%[u.xp,need] if need else "等级上限",290,114,81,9,RUST if paused else SLATE)
		meter(370,108,78,6,float(u.xp)/need if need else 1.0,"ddd4bb","528fb5")
		fit("装备   "+(db.d.items[u.gear].name if u.gear>=0 else "无"),290,130,155,9,SLATE)
	else:
		var evo="由 "+a.name+" 进化" if f.advanced else "Lv.%d → %s"%[a.evolve,a.evolved]
		if not a.evolve and not id in db.fossils:evo="单一形态 · 见异闻录"
		fit(evo,290,100,160,10,TEAL)
		var link=m.habitat(g)
		var z=link.node
		var suffix=("%s  Lv.%d"%[db.d.omens[link.omen].condition,link.low]) if link.has("omen") else "Lv.%d–%d"%[link.low,link.high]
		fit(("钟塔 %d 层"%(link.tower+1) if link.has("tower") else g.guide.place(g,z))+"  "+suffix,290,116,160,9)
		var rarity=("神兽试炼" if db.legendary(id) else "珍稀异闻") if link.has("omen") else "海钓" if z<=-11 else "%s · 占比 %d%%"%[view.tier(link.weight),link.weight]
		if link.has("tower"):rarity="调查点 · %d%% · G 前往"%link.weight
		elif link.has("watch"):rarity="望镜 · "+db.d.slopes[link.watch].condition+(" · 已结缘" if g.monsoon.bonded(g,link.watch) else " · G 出发")
		elif link.has("fossil"):rarity="复原 · "+db.d.relics[link.fossil].condition+(" · 已结缘" if g.sand.jobs[link.fossil]==3 else " · G 出发")
		elif link.has("water"):rarity=link.water+"河钓 · "+("已开放" if g.river.open(z-db.river.origin) else "需开闸")
		elif z>=0 and not link.has("omen"):
			var weight=db.share(g,z,id)
			if db.tracking(g,z)==id:rarity="寻踪笛 · %d%% → %d%%"%[link.weight,weight]
			else:rarity="%s · 占比 %d%%"%[view.tier(link.weight),weight]
		if db.habitats[id].size()>1:rarity+="   N 换地点"
		fit(rarity,290,131,159,9,SLATE)
	r(191,141,258,1,"cdd4b9")
	for i in 6:
		var v=db.stat(u,i) if team else f[["hp","atk","defense","magic","resist","speed"][i]]
		var x=191+(i%3)*87
		var y=155+floori(i/3.0)*22
		label(["体力","物攻","物防","特攻","特防","速度"][i],x,y,9,SLATE)
		right(str(v),x+78,y,9)
		meter(x,y+4,78,4,float(v)/(200 if team else 100),"dcd7bf",["4da683","e88755","c09956","557fc0","8b78ae","399da7"][i])
	if team:actions([["E","换入" if c>=db.rules.max_party else "首发"],["R","调位"],["K","配招"],["H","道具"]])
	else:
		var tag="育幼" if g.records.nest<0 else "迎接" if not g.Nursery.remaining(g) else "%d 步"%g.Nursery.remaining(g)
		actions([["E","形态" if a.evolve else "单形"],["L","招式"],["G","复原" if id in db.fossils else "异闻" if not a.evolve else "导航"],["C",tag,"ffbb86" if g.Nursery.eligible(g,id) or not g.Nursery.remaining(g) else MINT],["R","手记","97cfea"]])

func mini_icon(a,x,y):
	scenery(a.sheet,a.icon,x,y+8)
func inventory():
	var a=db.d.items[g.choice]
	var shop=g.mode=="shop"
	var u=g.units[g.member]
	mini_icon(a,202,58)
	fit(a.name,217,64,152,13)
	if g.choice in g.reserve:
		chip("持有%d + 寄存%d"%[g.bag[g.choice],g.reserve[g.choice]],339,51,109,INK,GOLD,8)
	else:chip("持有 %d"%g.bag[g.choice],377,51,71,INK,PAPER,9)
	fit(g.Inventory.details(g,a),192,82,258,9,SLATE)
	if shop:
		if a.id in db.restricted:fit(("采集" if a.category=="素材" else "工坊制品")+"   卖出 %d 金币"%(a.sell*m.quantity),192,104,146,10,TEAL)
		elif g.badges<a.badges:fit("需 %d 枚徽章开放购买"%a.badges,192,104,145,10,RUST)
		else:fit("买 %d    卖 %d    金币"%[m.quantity*a.price,m.quantity*a.sell],192,104,146,10)
		chip("−",345,93,21,SOFT,INK,10)
		fit("× %d"%m.quantity,398,104,54,11,TEAL,true)
		chip("+",427,93,21,SOFT,INK,10)
	else:
		var price="单价 %d"%a.price if a.id not in db.restricted else "仅可卖出"
		fit(a.category+"    "+price+"    卖出 %d 金币"%a.sell,192,104,254,10,TEAL)
	if a.effect=="技能书":fit(db.effect_text(db.d.skills[a.value]),192,119,253,9,TEAL)
	elif a.category=="装备":fit(gear_changes(u,a.id),192,119,253,9,TEAL)
	elif a.category=="收服":fit("条件  "+db.ball_by_id[a.id].condition,192,119,254,9,TEAL)
	else:fit("A / D 切换使用对象    K 查看配招",192,119,258,8,SLATE)
	r(190,125,259,42,SOFT)
	chip("‹",192,139,18,TEAL,PAPER,11)
	chip("›",429,139,18,TEAL,PAPER,11)
	thumbnail(u.id,233,145,0.5,db.evolved(u))
	var group="首发" if g.member==g.active else "同行" if g.member<db.rules.max_party else "仓库"
	fit("%s   %s  %s"%[group,db.title(u),m.level_text(db,u)],257,141,165,10)
	var status="HP %d/%d    装备 %s"%[u.hp,db.stat(u,0),db.d.items[u.gear].name if u.gear>=0 else "无"]
	if a.effect=="技能书":status=g.Inventory.study_hint(db,u,a.value)
	fit(status,257,157,165,9,SLATE)
	var issue=g.Inventory.reason(g,a.id,g.member,false)
	var ready="可穿戴 · 旧装备退回" if a.category=="装备" else "可使用"
	var target=m.can_target(g)
	var preview=a.category in ["装备","技能书"]
	if preview:
		btn(Layout.FIT_OPEN,"V","试配" if a.effect=="技能书" else "试穿",GOLD)
		if a.effect=="技能书":ready=learners(a.value);issue=""
	fit(issue if issue else ready,192,184,113 if preview else 184 if target else 255,9,RUST if issue else TEAL)
	if target:btn(Layout.SUITABLE,"T","去采集" if a.category=="素材" else "找伙伴",SOFT)
	if shop:actions([["E","买入" if a.id not in db.restricted else "不可买",GOLD if a.id not in db.restricted else "c8cdbe"],["X","出售"],["U","学技能" if a.effect=="技能书" else "使用"]])
	else:actions([["U","学技能" if a.effect=="技能书" else "装备" if a.category=="装备" else "使用"],["R","卸下装备"],["B","商店"]])

const GEAR_STATS=["体力","物攻","物防","特攻","特防","速度"]

func gear_changes(u,id):
	var sample=g.Inventory.try_gear(u,id)
	var changes=[]
	for stat in range(1,GEAR_STATS.size()):
		var delta=db.stat(sample,stat)-db.stat(u,stat)
		if delta:changes.append(GEAR_STATS[stat]+"%+d"%delta)
	return "  ".join(changes) if changes else "与当前装备属性相同"

func learners(mid):
	var ready=[]
	var learned=0
	for i in mini(g.units.size(),db.rules.max_party):
		var u=g.units[i]
		if mid in db.known(u):learned+=1
		elif db.book_ok(u,mid):ready.append(str(i+1))
	if ready:return "同行可学  "+"、".join(ready)+" 号"
	return "同行已会 %d · 无需再学"%learned if learned else "同行无人可学"

func fitting():
	var a=db.d.items[m.fitting_item(g)]
	var book=a.effect=="技能书"
	var u=g.units[g.member]
	var issue=g.Inventory.fitting_issue(g,a.id,g.member,m.book_slot)
	fit(("技能试配   " if book else "装备试穿   ")+a.name,90,39,213,11,PAPER)
	right("持有 ×%d"%g.bag[a.id],390,39,9,GOLD)
	btn(Layout.FIT_PREV,"","◀",SOFT)
	btn(Layout.FIT_TARGET,"T","找人",MINT)
	btn(Layout.FIT_NEXT,"","▶",SOFT)
	var group="同行" if g.member<db.rules.max_party else "仓库"
	thumbnail(u.id,130,59,0.32,db.evolved(u))
	fit("%s %d  ·  %s   %s"%[group,g.member+1,db.title(u),m.level_text(db,u)],146,64,153,10)
	var action="确认穿戴"
	var learned=book and a.value in db.known(u)
	if book:
		var skill=db.d.skills[a.value]
		action="仅学习" if m.book_slot<0 else "学会并装入第 %d 格"%(m.book_slot+1)
		fit(db.description(skill),90,84,176,9,INK)
		fit(g.Inventory.study_hint(db,u,a.value),268,84,122,9,TEAL)
		fit(db.effect_text(skill),90,98,301,9,SLATE)
		for i in 5:
			var p=Layout.fit_slot(i).position
			var current=m.book_slot==i-1
			r(p.x,p.y,302,16,GOLD if current else SOFT if i%2 else MIST)
			keycap(str(i),p.x+4,p.y+12)
			if not i:
				fit("已经学过，可以免费配招。" if learned else "只学习，保留目前四招。以后按 K 可免费配招",p.x+25,p.y+12,267,9,TEAL)
				continue
			var old=db.d.skills[u.moves[i-1]]
			fit(old.name,p.x+25,p.y+12,62,9)
			fit(db.description(old),p.x+91,p.y+12,150,8,SLATE)
			var change="换为 "+skill.name if current else "替换"
			if learned:change="已携带" if old.id==a.value else ""
			fit(change,p.x+245,p.y+12,55,8,TEAL)
	else:
		var old=db.d.items[u.gear].name if u.gear>=0 else "未佩戴"
		fit("当前  "+old+"    →    "+a.name+"    ·    换下的装备退回背包",90,85,301,9,TEAL)
		fit("能力",97,100,45,9,SLATE)
		right("原值",176,100,9,SLATE)
		right("试穿",226,100,9,SLATE)
		right("变化",272,100,9,SLATE)
		right("同条件估算",381,100,9,SLATE)
		var sample=g.Inventory.try_gear(u,a.id)
		for stat in range(1,GEAR_STATS.size()):
			var y=103+(stat-1)*17
			var before=db.stat(u,stat)
			var after=db.stat(sample,stat)
			var delta=after-before
			var tint=TEAL if delta>0 else RUST if delta<0 else SLATE
			r(89,y,302,16,SOFT if stat%2 else MIST)
			fit(GEAR_STATS[stat],97,y+12,45,9)
			right(str(before),176,y+12,9,SLATE)
			right(str(after),226,y+12,9,INK)
			right("%+d"%delta if delta else "—",272,y+12,9,tint)
			var detail="—"
			if stat==5:
				detail="同优先级胜过速度 < %d"%after
			elif delta:
				var factor=float(after+db.math.ratio_offset)/(before+db.math.ratio_offset)
				var attack=stat in [1,3]
				detail=("伤害 " if attack else "承伤 ")+"%+.1f%%"%(((factor if attack else 1.0/factor)-1.0)*100.0)
			right(detail,381,y+12,8,tint)
	var tip="A D 换人    ↑ ↓ 选替换位   ·   确认后消耗 1 本" if book else "A D 换人   ·   估算按常规招式，不含取整与临时状态"
	if a.id in db.bindings:tip="每场一次   ·   "+db.bindings[a.id].text
	if learned:
		action="免费配招"
		issue=""
		tip="A D 换人   ·   已掌握，不会再次消耗技能书"
	fit(g.note if g.note else issue if issue else tip,240,202,301,9,RUST if issue or g.note else TEAL,true)
	btn(Layout.MODAL_OK,"E","暂不可用" if issue else action,SOFT if issue else GOLD)
	btn(Layout.MODAL_NO,"Esc","返回")

func workshop():
	var recipe=db.d.recipes[g.choice]
	var product=db.d.items[recipe.item]
	var amount=recipe.amount*m.quantity
	mini_icon(product,203,59)
	fit("%s ×%d"%[product.name,amount],218,64,150,12)
	chip("持有 %d"%g.bag[product.id],378,51,71,INK,PAPER,9)
	var preview=product.category in ["装备","技能书"]
	if preview:btn(Layout.FIT_RECIPE,"V","试配" if product.effect=="技能书" else "试穿",GOLD)
	var text=g.Inventory.details(g,product)
	if product.category=="装备":text=gear_changes(g.units[g.member],product.id)
	fit(text,192,82,179 if preview else 257,9,SLATE)
	var origin="河岸" if db.d.items[recipe.first].value>db.d.isles.size() else "%d/%d 灯"%[g.post.stamps,db.d.isles.size()]
	fit("工费 %d 金币  ·  "%(recipe.fee*m.quantity)+origin,192,104,147,10,TEAL)
	chip("−",345,93,21,INK,PAPER,10)
	fit("%d 份"%m.quantity,398,104,53,10,TEAL,true)
	chip("+",427,93,21,INK,PAPER,10)
	for i in 2:
		var rect=[Layout.FIRST_MATERIAL,Layout.SECOND_MATERIAL][i]
		var x=rect.position.x
		var y=rect.position.y
		var id=[recipe.first,recipe.second][i]
		var needed=[recipe.cost_a,recipe.cost_b][i]*m.quantity
		var item=db.d.items[id]
		var enough=g.bag[id]>=needed
		var color=TEAL if enough else RUST
		r(x,y,rect.size.x,rect.size.y,SOFT if enough else "f4dfc1")
		r(x,y,3,rect.size.y,color)
		mini_icon(item,x+17,y+15)
		fit(item.name,x+29,y+18,53,10)
		right("%d/%d"%[g.bag[id],needed],x+rect.size.x-6,y+18,8,color)
		fit("›  "+g.work.origin(g,item),x+10,y+36,rect.size.x-15,9,color)
	var issue=g.work.reason(g,recipe,m.quantity)
	var description="材料齐备   ·   "+("已制作" if g.choice in g.work.made else "首次制作会记入配方册")
	var marked=g.choice==g.work.plan
	if marked and not issue:description="材料齐备   ·   追踪剩余 %d 份"%g.work.batches
	fit(issue if issue else description,192,183,181,9,RUST if issue else TEAL)
	btn(Layout.PLAN,"T",("取消追踪" if g.work.batches==m.quantity else "更新份数") if marked else "追踪",GOLD if marked else SOFT)
	actions([["E","制作"],["G","找材料"],["B","商店"]])

func skills():
	var u=g.units[g.member]
	var a=db.d.skills[db.known(u)[g.choice]]
	fit(db.title(u)+"  "+m.level_text(db,u),192,63,129,12)
	fit("保留至少一招零消耗攻击",448-view.width("保留至少一招零消耗攻击",9),62,122,9,TEAL)
	for i in 4:
		var rect=Layout.slot(i)
		var entry=db.d.skills[u.moves[i]]
		var x=rect.position.x
		var y=rect.position.y
		r(x,y,129,29,GOLD if i==g.slot else SOFT)
		keycap(str(i+1),x+5,y+18)
		fit(entry.name,x+24,y+18,73,10)
		chip(entry.element,x+104,y+7,18,type_color(entry.element))
	fit("%s   %s%s   优先 %+d"%[a.name,a.element,a.kind,a.priority],192,151,256,10)
	fit("威力 %d     命中 %d%%     能量 %d"%[a.power,a.accuracy,a.cost],192,167,256,9,SLATE)
	fit(db.effect_text(a),192,183,256,9,TEAL)
	actions([["E","装入第 %d 格"%(g.slot+1)],["R","查看推荐"]])

func travel():
	var z=db.d.zones[g.choice]
	var pool=db.distribution(g,g.choice)
	var focus=db.tracking(g,g.choice)
	fit(z.name,191,62,100,12)
	var weather=g.realm.weather(z.id)
	right("%s    草丛每步 %d%%"%[weather,g.World.rate(g,z.id)],448,61,9,TEAL)
	var hint="寻踪笛生效 · 遇敌后占比" if focus>=0 else "下表为遇敌后占比"
	fit("Lv.%d–%d    需 %d 徽章    %s"%[pool.map(func(a):return a.low).min(),pool.map(func(a):return a.high).max(),z.badges,hint],191,78,256,9,TEAL if focus>=0 else SLATE)
	for i in pool.size():
		var entry=pool[i]
		var rect=Layout.habitat(i)
		var x=rect.position.x
		var y=rect.position.y
		var id=entry.species
		var a=db.d.spirits[id]
		var evo=entry.low>=a.evolve
		r(x,y,129,20,"b4ebcf" if focus==id else MIST if i%4<2 else LINEN)
		thumbnail(id,x+11,y+10,0.25,evo)
		fit(a.evolved if evo else a.name,x+23,y+14,56,9)
		var grade="寻踪" if focus==id else view.tier(db.areas[g.choice][i].weight)
		var rare=grade in ["稀有","珍稀"]
		right(grade+" %d%%"%entry.weight,x+125,y+14,8,RUST if rare else SLATE)
	actions([["E","快速前往"],["G","步行去草丛"]])

func quest():
	var q=db.d.quests[g.choice]
	var collected=q.id in g.claimed
	var done=g.Progress.goal(g,q)
	var complete=done>=q.goal
	fit(q.npc,192,65,153,13)
	chip("已领取" if collected else "可领取" if complete else "进行中",383,52,65,MINT if collected else GOLD if complete else SOFT,INK,9)
	fit(q.ending if collected else q.intro,192,87,257,10,TEAL)
	fit(q.text,192,108,257,10)
	fit(q.condition+"   %d / %d"%[done,q.goal],192,132,110,10,SLATE)
	meter(297,125,151,7,float(done)/q.goal,"dbd5bf","37ad87")
	r(190,143,260,43,SOFT)
	mini_icon(db.d.items[q.item],207,164)
	fit("%s ×%d    金币 +%d"%[db.d.items[q.item].name,q.amount,q.coins],225,161,220,10)
	fit("未到上限的同行伙伴各得 %d 经验"%q.xp,225,177,218,9,TEAL)
	actions([["E","已领取" if collected else "领取报酬",SOFT if collected or not complete else GOLD],["V","旅行任务"]])

var book_view
func overlay():
	r(0,0,480,270,"0e2337ac")
	if m.pending in ["folio","index"]:
		if not book_view:book_view=preload("res://view/folio.gd").new(view)
		book_view.draw(self)
		return
	banner(76,20,328,228,PAPER,"80b29e")
	r(79,23,322,23,INK)
	match m.pending:
		"fitting":
			fitting()
			return
		"swap":
			fit(g.note if g.note else "将 "+db.title(g.units[g.choice])+" 调到哪一位？",91,39,300,10,GOLD if g.note else PAPER)
			for i in g.party().size():
				var u=g.units[i]
				var y=50+i*26
				r(96,y,288,25,GOLD if m.swap==i else MIST)
				thumbnail(u.id,114,y+12,0.3,db.evolved(u))
				fit("%d   %s   %s"%[i+1,db.title(u),m.level_text(db,u)],131,y+16,125,10)
				fit("HP %d/%d"%[u.hp,db.stat(u,0)],258,y+16,77,9,TEAL if u.hp else RUST)
				if i==g.active:chip("首发",343,y+6,32,INK,PAPER)
		"recommend":
			label("推荐配招    /    确认后更换四格",92,39,10,PAPER)
			for i in m.proposal.size():
				var a=db.d.skills[m.proposal[i]]
				var y=52+i*38
				r(91,y,298,36,SOFT if i%2 else LINEN)
				chip(a.element,99,y+4,17,type_color(a.element))
				fit("%s   %s   %d 威力   %d%% 命中   %d 能量"%[a.name,a.kind,a.power,a.accuracy,a.cost],123,y+14,261,9)
				fit(db.effect_text(a),123,y+29,261,9,TEAL)
		"nursery":
			nursery()
			return
		"learn":
			var f=db.dex[g.choice]
			var pool=db.pool_for({"id":f.family})
			var start=clampi(m.learn-3,0,maxi(0,pool.size()-7))
			fit(f.name+"    /    升级招式",92,39,198,11,PAPER)
			right("%d / %d"%[m.learn+1,pool.size()],389,39,9,GOLD)
			for j in mini(7,pool.size()-start):
				var item=pool[start+j]
				var a=db.d.skills[item.move]
				var y=51+j*19
				r(84,y,312,18,GOLD if m.learn==start+j else LINEN if j%2 else MIST)
				label("Lv.%d"%item.level,93,y+13,9,TEAL)
				fit(a.name,130,y+13,69,9)
				fit(db.description(a),205,y+13,187,8,SLATE)
			fit(db.effect_text(db.d.skills[pool[m.learn].move]),90,200,297,9,TEAL)
	var learn=m.pending=="learn"
	btn(Layout.MODAL_OK,"E","下一页" if learn else "确认调位" if m.pending=="swap" else "应用组合",GOLD)
	btn(Layout.MODAL_NO,"Esc","关闭" if learn else "取消")

func nursery():
	var family=g.records.nest if g.records.nest>=0 else db.dex[g.choice].family
	var a=db.d.spirits[family]
	var cfg=db.d.nursery[0]
	var left=g.Nursery.remaining(g)
	var ready=left==0
	var issue=g.Nursery.reason(g,family)
	label("风铃会馆   /   育幼手册",92,39,11,PAPER)
	right("金币 %d"%g.coins,390,39,9,GOLD)
	r(87,54,306,92,MIST)
	oval(140,101,42,41,Color(type_color(a.primary)).lerp(Color(PAPER),0.65))
	thumbnail(family,140,99,1.0)
	fit(a.name+"    Lv.%d"%cfg.level,195,76,188,13)
	fit("照护 "+a.evolved+" 的幼灵" if a.evolve else "没有初始形态",195,95,188,10,TEAL)
	if left<0:
		fit("费用 %d 金币    同行 %d 步"%[cfg.coins,cfg.steps],195,115,188,10)
		fit("保留原有伙伴，幼灵单独入队",195,134,188,9,SLATE)
		fit(issue if issue else "可以申请。小秋已为你备好育幼铃。",240,164,300,10,RUST if issue else TEAL,true)
		fit("先结缘进化形态，若缺少初始形态就能领养一次。",240,184,298,9,SLATE,true)
	else:
		fit("可以迎接新伙伴了" if ready else "还需同行 %d 步"%left,195,115,188,10,TEAL)
		meter(195,126,172,7,1.0-float(left)/cfg.steps,"b9c6bc","3da67c")
		fit("铃铛轻轻晃动，小家伙已经记住了你的脚步。" if ready else "带着育幼铃去旅行，步行时就能积累进度。",240,164,298,10,TEAL,true)
		fit("幼灵单独入队，队伍已满时送入仓库。" if ready else "存档会保留进度。在图鉴中按 C 可以随时查看。",240,184,298,9,SLATE,true)
	btn(Layout.MODAL_OK,"E","迎接幼灵" if ready else "知道了" if left>0 or issue else "确认领养",GOLD)
	btn(Layout.MODAL_NO,"Esc","返回")
