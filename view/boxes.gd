extends "res://view/painter.gd"
const L=preload("res://systems/boxes.gd")
const TEAL="27706e"
const RUST="b43f3e"
const BONE="f2ebd4"
const GRASS="d3e9d7"
const NAMES=["体力","物攻","物防","特攻","特防","速度"]
var b:
	get:return g.panels.boxes
var db:
	get:return g.db

func button(rect,key,title,color=MINT):view.notebooks.btn(rect,key,title,color)

func bar(title):
	r(0,0,480,270,"162d43")
	r(0,0,480,32,"223f57")
	r(0,30,480,2,"467886")
	label(title,11,21,13,PAPER)
	button(L.CLOSE,"Esc","返回","b1cdcf")

func draw():
	if b.screen=="lineup":plans();return
	if b.screen=="compare":comparison();return
	bar("伙伴编队")
	button(L.toolbar(0),"Tab",b.FILTERS[b.tab])
	button(L.toolbar(1),"T",b.element+"属性" if b.element else "全属性")
	button(L.toolbar(2),"R",b.ORDERS[b.sort_by],"b7d9fa")
	button(L.toolbar(3),"/","编号" if not b.search else "清除 %03d"%b.search,GOLD)
	label("同 行    %d / %d"%[g.party().size(),db.rules.max_party],11,43,10,MINT)
	var text="仓库  %d    %d/%d"%[b.staging.size(),b.page+1,b.page_count()]
	chip("‹",137,32,32,"42637c",PAPER,10)
	fit(text,236,43,132,10,PAPER,true)
	chip("›",304,32,32,"42637c",PAPER,10)
	fit("编号  #%03d"%db.number(g.units[b.selected]),347,43,120,9,MINT)
	right("V  切换",468,43,9,PAPER)
	for i in db.rules.max_party:
		var rect=L.travel(i)
		var y=rect.position.y
		if i>=g.units.size():
			r(8,y,122,27,"24445a")
			label("空位",69,y+17,9,"7592a0",true)
			continue
		var u=g.units[i]
		var tint=GOLD if b.selected==i else PAPER if u.hp else "efc2ac"
		r(8,y,122,27,tint)
		if i==g.active:r(8,y+1,3,25,"398370")
		thumbnail(u.id,24,y+13,0.36,db.evolved(u))
		fit(db.title(u),39,y+11,60,9)
		if i==g.active:chip("首发",101,y+1,26,TEAL,PAPER)
		fit(g.panels.level_text(db,u),39,y+22,35,8,RUST if db.battle_level(u)<u.lv else SLATE)
		meter(74,y+17,49,5,float(u.hp)/db.stat(u,0),"c1c4b6","3ba583" if u.hp else RUST)
		if not u.hp:fit("倒下",100,y+11,25,8,RUST)
	for i in L.CAPACITY:
		var p=L.cell(i).position
		if i>=b.visible_slots():
			r(p.x,p.y,38,41,"234257")
			r(p.x+17,p.y+19,4,2,"365568")
			continue
		var ix=b.staging[b.first()+i]
		var u=g.units[ix]
		var a=db.d.spirits[u.id]
		var accent=type_color(a.primary)
		r(p.x,p.y,38,41,GOLD if b.selected==ix else PAPER if u.hp else "f5c6b2")
		if b.selected==ix:r(p.x+1,p.y+1,36,2,"e29232")
		oval(p.x+19,p.y+16,15,13,Color(accent).lerp(Color(PAPER),0.63))
		thumbnail(u.id,p.x+19,p.y+15,0.43,db.evolved(u))
		r(p.x+2,p.y+32,5,7,accent)
		fit(g.panels.level_text(db,u) if u.hp else "倒下",p.x+22,p.y+39,30,8,INK if u.hp and db.battle_level(u)==u.lv else RUST,true)
		if u.get("favorite",false):star(p.x+5,p.y+5,"e57926")
		if u.gear>=0:r(p.x+31,p.y+2,5,5,TEAL);r(p.x+32,p.y+3,3,3,MINT)
	if not b.staging:
		var help="仓库尚未启用" if g.units.size()<=db.rules.max_party else "没有匹配的寄存伙伴"
		fit(help,236,126,176,11,PAPER,true)
		fit("同行满员后自动寄存" if g.units.size()<=db.rules.max_party else "可用 Tab、T 或 / 更换条件",236,145,182,9,FADED,true)
	card(g.units[b.selected])
	fit(b.note if b.note else "方向键选人    PgUp / PgDn 翻页    V 查个体    数字搜家族    绿色方块表示装备",240,237,460,9,GOLD if b.note else PAPER,true)
	for i in 7:
		var names=["对比","首发","已收藏" if g.units[b.selected].get("favorite",false) else "收藏","阵容","配招","道具","图鉴"]
		if b.selected>=db.rules.max_party:names[1]="换入"
		button(L.bottom(i),["E","B","F","L","K","H","I"][i],names[i],GOLD if i in [0,3] else GRASS if i>=4 else MINT)
	if b.screen=="number":number_pad()

const SLATE="4d6574"
func card(u):
	banner(340,46,134,177,PAPER,"6f9e96")
	var color=type_color(db.d.spirits[u.id].primary)
	oval(366,69,18,17,Color(color).lerp(Color(PAPER),0.45))
	thumbnail(u.id,366,68,0.55,db.evolved(u))
	fit(db.title(u),388,64,82,11)
	chip(db.types(u.id),388,70,45,color,INK)
	if u.get("favorite",false):star(455,76,"ef842c")
	fit("个体 %04d   ·   %s"%[u.uid,g.panels.level_text(db,u)],350,98,115,9,RUST if db.battle_level(u)<u.lv else TEAL)
	if b.trait_summary:
		r(347,103,120,15,INK)
		fit("能力",352,114,40,8,PAPER)
		right("实值",420,114,8,PAPER)
		right("个体",462,114,8,MINT)
		for i in 6:
			var y=119+16*i
			if i%2==0:r(347,y,120,16,"e2ebd9")
			label(NAMES[i],352,y+12,9,SLATE)
			right(str(db.stat(u,i)),420,y+12,9,INK)
			right("%d/%d"%[u.iv[i],db.stats.iv_cap],462,y+12,9,TEAL if u.iv[i]==db.stats.iv_cap else SLATE)
		return
	fit("HP  %d / %d"%[u.hp,db.stat(u,0)],350,112,113,9)
	meter(350,116,114,5,float(u.hp)/db.stat(u,0),"d8d4bd","3c9c77")
	fit("装备   "+(db.d.items[u.gear].name if u.gear>=0 else "无"),350,134,115,9,SLATE)
	for i in u.moves.size():
		var skill=db.d.skills[u.moves[i]]
		var y=140+i*19
		if i%2==0:r(347,y,120,19,GRASS)
		chip(skill.element,350,y+3,16,type_color(skill.element),INK)
		fit(skill.name,369,y+13,67,9)
		right("%d 能"%skill.cost,462,y+13,8,SLATE)

func number_pad():
	r(0,0,480,270,"0c1e33be")
	banner(144,24,192,214,PAPER,"53908e")
	fit("按图鉴编号找家族",158,47,121,11)
	chip("返回",281,34,39,INK,PAPER)
	r(158,59,107,20,INK)
	fit("#"+(b.draft if b.draft else " —"),211,74,98,12,GOLD,true)
	chip("清除",274,61,43,TEAL,PAPER)
	fit(b.note if b.note else "进化前后的编号都可以查到。",240,99,169,9,RUST if b.note else TEAL,true)
	for i in 12:
		var rect=L.token(i)
		var label_text=str(i+1) if i<9 else ["退格","0","查找"][i-9]
		button(rect,"",label_text,GOLD if i==11 else GRASS)

func comparison():
	bar("换位对比")
	var a=g.units[b.selected]
	var c=g.units[b.swap]
	fit("先选同行位置，再确认交换。",100,21,274,10,MINT)
	fit("同行位置      ←  →   选择",15,44,204,9,PAPER)
	right("V  实值 / 个体值",464,44,9,MINT)
	for i in db.rules.max_party:
		var p=L.choice(i).position
		var u=g.units[i] if i<g.units.size() else null
		r(p.x,p.y,72,54,GOLD if i==b.swap else "345267" if not u else PAPER)
		if not u:continue
		thumbnail(u.id,p.x+36,p.y+16,0.42,db.evolved(u))
		fit(db.title(u),p.x+36,p.y+40,69,9,INK,true)
		fit(("首发  " if i==g.active else "")+(g.panels.level_text(db,u) if u.hp else "倒下"),p.x+36,p.y+51,68,8,TEAL if u.hp else RUST,true)
	for i in 2:
		var u=a if not i else c
		var x=14 if not i else 336
		banner(x,111,131,96,PAPER,"78a8a2")
		var tag=("从仓库换入" if b.selected>=db.rules.max_party else "同伴 %d"%(b.selected+1)) if not i else ("退至仓库" if b.selected>=db.rules.max_party else "同伴 %d"%(b.swap+1))
		chip(tag,x+7,118,61,TEAL,PAPER)
		fit("ID %04d"%u.uid,x+72,129,52,8,SLATE)
		thumbnail(u.id,x+32,159,0.62,db.evolved(u))
		fit(db.title(u),x+60,148,67,10)
		fit(g.panels.level_text(db,u),x+60,160,63,9,SLATE)
		fit(db.types(u.id),x+60,173,66,9,TEAL)
		fit("HP %d / %d"%[u.hp,db.stat(u,0)],x+9,196,111,10,TEAL if u.hp else RUST)
	for i in 6:
		var v=a.iv[i] if b.trait_summary else db.stat(a,i)
		var w=c.iv[i] if b.trait_summary else db.stat(c,i)
		var y=111+12*i
		r(151,y,178,12,"28465e" if i%2 else "355469")
		right(str(v),184,y+10,9,GOLD if v>w else PAPER)
		label(NAMES[i],240,y+10,8,FADED,true)
		label(str(w),294,y+10,9,GOLD if w>v else PAPER)
		var extent=clampi(ceili(absf(v-w)*24.0/maxf(maxi(v,w),1)),0,24)
		if extent:r(219-extent if v>w else 261,y+4,extent,4,GOLD if v>w else MINT)
	chip("V   "+("个体值" if b.trait_summary else "当前能力"),160,188,160,"3d687e",PAPER,9)
	button(L.CONFIRM,"E","确认换位",GOLD)
	button(L.CANCEL,"Esc","取消",GRASS)
	var who=L.Teams.swap_lead(g,b.selected,b.swap)
	var change=who==b.swap and b.selected>=db.rules.max_party
	fit(b.note if b.note else "换位后首发    "+db.title(a if change else g.lead())+("  ·  请先复苏" if change and not a.hp else ""),240,258,441,10,GOLD if b.note else PAPER,true)

func plans():
	bar("常用阵容")
	fit("只记录成员、顺序和首发，保留伙伴当前状态。",97,21,301,10,MINT)
	banner(17,38,194,180,"26465a","508581")
	banner(218,38,244,180,PAPER,"85b5a4")
	fit("↑ ↓    选择方案",28,56,165,10,PAPER)
	for i in db.d.navigation[0].presets:
		var p=L.line(i).position
		var info=L.Teams.preset(g,i)
		var title="尚未记录"
		if info:
			for u in g.units:
				if u.uid==info.lead:
					title="%s   ·   %d 位"%[db.title(u),info.team.size()]
					break
		r(p.x,p.y,176,23,GOLD if i==b.slot else "42667a")
		chip("%02d"%(i+1),p.x+4,p.y+4,26,INK,PAPER)
		fit(title,p.x+39,p.y+15,133,10,INK if i==b.slot else PAPER)
	fit("候选成员",231,55,132,10)
	right("现有体力",449,55,9,TEAL)
	var record=L.Teams.preset(g,b.slot)
	if not record:
		fit("这里可以记录当前的同行伙伴。",340,113,208,11,TEAL,true)
		fit("日后按 E 调用，再确认一次生效。",340,139,208,9,SLATE,true)
	for i in b.candidate.size():
		var u=b.candidate[i]
		var y=60+i*25
		if i%2==0:r(226,y,227,25,GRASS)
		thumbnail(u.id,242,y+12,0.33,db.evolved(u))
		fit(db.title(u),257,y+11,74,9)
		fit("%s    %s"%[g.panels.level_text(db,u),db.types(u.id)],257,y+22,81,8,SLATE)
		if b.lead==i:chip("首发",335,y+6,28,TEAL,PAPER)
		elif u.uid not in record.team:chip("补位",335,y+6,28,SLATE,PAPER)
		right("%d / %d"%[u.hp,db.stat(u,0)] if u.hp else "倒下",447,y+16,9,INK if u.hp else RUST)
	if b.request:
		var details="只清除这张方案，所有伙伴都会保留。" if b.request=="清除" else "用当前同行队伍"+b.request+"此方案。" if b.request!="调用" else "按右侧预览换阵，其他伙伴会移到仓库。"
		r(14,218,455,49,"162d43")
		button(L.CONFIRM,"E","确认"+b.request,GOLD)
		button(L.CANCEL,"Esc","取消",GRASS)
		fit(details,240,259,433,10,GOLD,true)
		return
	button(L.SAVE,"R","覆盖" if record else "记录",GOLD)
	button(L.APPLY,"E","调用",MINT if record else "7d92a0")
	button(L.REMOVE,"Del","清除方案","efb18b" if record else "7d92a0")
	fit(b.note if b.note else "原方案不足六位时，用当前伙伴依次补位。倒下的伙伴不能担任首发。",240,260,462,9,GOLD if b.note else PAPER,true)
