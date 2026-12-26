extends "res://view/painter.gd"
const Layout=preload("res://view/layout.gd")
const TEAL="226b67"
const RUST="984433"
const MUTED="546675"
const LINEN="eee4cb"
var f:
	get:return g.panels.finder
var db:
	get:return g.db

func button(rect,text,chosen=false,disabled=false):
	var hot=rect.has_point(g.ui.pointer)
	var p=rect.position
	var col=LINEN if disabled else GOLD if chosen or hot else "d8e8dd"
	r(p.x,p.y,rect.size.x,rect.size.y,col)
	r(p.x,p.y+rect.size.y-2,rect.size.x,2,"c6b89a" if disabled else RUST if chosen or hot else "92b8a9")
	fit(text,rect.get_center().x,rect.get_center().y+3,rect.size.x-4,9 if rect.size.x<=20 else 10,MUTED if disabled else INK,true)

func row(i):
	var a=db.d.items[f.entries[i]]
	var cell=Layout.find_item(i%f.PAGE)
	var p=cell.position
	var active=i==f.cursor
	var hover=cell.has_point(g.ui.pointer)
	var qty=g.bag[a.id]
	var bg=GOLD if active else "ffebbd" if hover else "e2eedf" if qty else LINEN
	r(p.x,p.y,90,21,bg)
	if active:r(p.x,p.y,2,21,RUST)
	scenery(a.sheet,a.icon,p.x+12,p.y+18)
	fit(a.name.trim_prefix("卷·"),p.x+23,p.y+14,43,9,INK)
	if f.books():
		var el=db.d.skills[a.value].element
		chip(el,p.x+69,p.y+3,16,type_color(el),INK,8)
		if qty:star(p.x+64,p.y+6,TEAL)
	elif qty:right(str(qty),p.x+86,p.y+14,8,TEAL)
	else:right("·",p.x+83,p.y+14,9,MUTED)

func info(a):
	r(301,39,164,95,LINEN)
	r(301,39,164,22,INK)
	scenery(a.sheet,a.icon,314,57)
	fit(a.name,328,54,86,10,GOLD)
	fit("×%d"%(g.bag[a.id]+g.reserve.get(a.id,0)),414,54,46,9,MINT,true)
	var text=g.Inventory.details(g,a)
	if f.books():
		var s=db.d.skills[a.value]
		text="%s · %s   威力 %d   耗能 %d\n%s"%[s.element,"物攻" if s.kind=="物" else "特攻",s.power,s.cost,db.effect_text(s)]
	paragraph(text,306,74,152,12,9)
	var source=""
	var warn=false
	if a.category=="素材":
		var index=a.value-1
		var n=0
		for code in g.work.BEDS:
			if not g.work.remaining(g,index,code):n+=1
		source="可采集 %d / %d 处    每处 ×%d"%[n,g.work.BEDS.length(),db.mail.harvest]
		var gate=g.post.gate(g,db.sources[index].zone)
		if gate:source=gate;warn=true
	elif a.id in db.restricted:source="工坊制作   ·   商店不出售"
	else:
		source="买入 %d 金币   ·   卖出 %d"%[a.price,a.sell]
		if g.badges<a.badges:source="获得 %d 枚徽章后可以购买"%a.badges;warn=true
		elif g.coins<a.price:source="还差 %d 金币才能购买"%(a.price-g.coins);warn=true
	fit(source,307,113,152,9,RUST if warn else TEAL)
	var cost="持有 %d 金币"%g.coins
	if f.books():
		var skill=db.d.skills[a.value]
		cost="当前伙伴可学习" if not g.Inventory.reason(g,a.id,g.member,false) else "在背包按 T 可找适用伙伴"
		if not db.book_ok(g.units[g.member],skill.id):cost=skill.element+"属性伙伴可学   ·   入包后按 T"
	fit(cost,307,127,152,9,MUTED)
	var related=f.related.size()
	if related:
		var link=db.d.recipes[f.related[f.match_index]]
		var product=db.d.items[link.item]
		var detail=""
		if link.item==a.id:detail="配方  "+db.d.items[link.first].name+" · "+db.d.items[link.second].name
		else:detail="用于  "+product.name
		if related>1:detail+="   R %d/%d"%[f.match_index+1,related]
		button(Layout.FIND_RELATED,detail,false)
	else:fit("暂无相关配方",310,154,146,9,MUTED)
	for i in 4:
		var caption=["H 背包","B 商店","C 配方","G 采集"][i]
		button(Layout.find_action(i),caption,false,(i==2 and not related) or (i==3 and a.category!="素材"))
	button(Layout.FIND_OPEN,"E  在"+{"shop":"商店","bag":"背包","workshop":"工坊"}[f.target(g)]+"中查看",true)

func draw():
	r(0,0,480,270,"152c43")
	banner(9,34,462,218,PAPER,"72b89e")
	label("道具速查",16,25,13,GOLD)
	for i in f.GROUPS.size():button(Layout.find_group(i),"%d %s"%[i+1,f.GROUPS[i]],i==f.group)
	chip("Esc 返回",404,13,58,"385c73",PAPER,9)
	var filters=f.filters()
	for i in filters.size():
		var cell=Layout.find_filter(i,f.books())
		button(cell,filters[i],i==f.filter_by)
		if i and f.books():r(cell.position.x,cell.position.y,cell.size.x,2,type_color(filters[i]))
	r(295,39,1,206,"baae8f")
	if not f.entries:
		fit("没有符合条件的道具",240,136,388,12,TEAL,true)
		fit("按 T 更换筛选条件，或点击上面的「全部」。",240,158,390,10,MUTED,true)
	else:
		for i in range(f.first(),mini(f.entries.size(),f.first()+f.PAGE)):row(i)
		info(db.d.items[f.selected()])
		var pages=ceili(float(f.entries.size())/f.PAGE)
		if pages>1:
			chip("‹ 上页",16,230,46,TEAL,PAPER)
			chip("下页 ›",243,230,46,TEAL,PAPER)
		fit("%d / %d 页     共 %d 种"%[1+f.cursor/f.PAGE,pages,f.entries.size()],151,241,174,9,TEAL,true)
	if f.books() and f.entries.size() and f.entries.size()<=f.COLUMNS*2:
		fit("带星标的技能书已在背包中。",18,146,266,10,TEAL)
		fit("按 H 核对学习条件。按 T 可以切换到适用的伙伴。",18,165,267,9,MUTED)
		fit("学会的招式保留在配招页，按 K 选入四个携带位。",18,181,267,9,MUTED)
	var hint="Tab 分类    T 筛选    方向键选择    R 换关联配方    再点选中项查看"
	fit(g.note if g.note else hint,240,265,456,9,GOLD if g.note else PAPER,true)
