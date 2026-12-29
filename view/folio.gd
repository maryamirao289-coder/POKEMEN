extends "res://view/painter.gd"
const Layout=preload("res://view/layout.gd")
const TEAL="286869"
const SLATE="506172"
const RUST="a84236"

# Reuse the same panorama the player will see on a wild encounter.
var backdrops={}
func habitat_art(node):
	if not backdrops.has(node):
		var path=view.landscape_battle.scenery_path(node)
		if not ResourceLoader.exists(path):return
		backdrops[node]=load(path)
	view.draw_texture_rect(backdrops[node],Rect2(24,45,204,75),false)
	r(24,45,204,75,"ffecc226")
	r(24,95,204,25,"fff1c960")

func draw(panel):
	if g.panels.pending=="index":picker(panel);return
	var db=g.db
	var m=g.panels
	var f=db.dex[g.choice]
	var a=db.d.spirits[f.family]
	var link=m.habitat(g)
	banner(12,9,456,250,PAPER,"88c0b4")
	r(15,12,450,26,INK)
	chip("野外手记",23,18,56,GOLD,INK,9)
	fit("#%03d    %s     %s     %s"%[f.id,f.name,db.types(f.family),g.records.status(f.id)],89,30,267,12,PAPER)
	right("家族 %d / %d"%[f.family+1,db.d.spirits.size()],453,29,9,MINT)
	r(23,44,206,77,"477686")
	habitat_art(link.node)
	if a.evolve:
		for i in 2:
			var x=72+i*106
			oval(x,110,29,6,"34435278")
			thumbnail(a.id,x,82,0.84,bool(i))
			var n=db.form_start[a.id]+i
			chip("#%03d  "%n+db.dex[n-1].name,x-46,122,92,GOLD if n==f.id else "d7e6dc",INK,9)
		chip("Lv.%d →"%a.evolve,105,85,41,INK,PAPER)
	else:
		oval(126,110,33,6,"34435278")
		thumbnail(a.id,126,82,0.94)
		chip("单一形态    ·    "+("神兽试炼" if db.legendary(a.id) else "珍稀异闻"),24,122,204,"d7e6dc",INK,9)
	paragraph(db.notes[a.id],25,151,203,13,9)
	r(23,184,206,35,"dbe9d9")
	var subtitle=""
	if link.has("tower"):
		subtitle="钟塔 %d 层    Lv.%d–%d   ·   %d%%"%[link.tower+1,link.low,link.high,link.weight]
	elif link.has("omen"):
		var o=db.d.omens[link.omen]
		subtitle="%s    %s    Lv.%d"%[o.name,o.condition,o.level]
	elif link.has("watch"):
		subtitle="望镜 · %s · Lv.%d    %s"%[db.d.slopes[link.watch].condition,link.low,"山友已完成" if g.monsoon.jobs[link.watch]==3 else "先完成山友委托"]
	elif link.has("fossil"):
		var side=db.d.relics[link.fossil]
		subtitle="复原    %s · %s    Lv.%d"%[side.landmark,side.condition,side.level]
	elif link.has("water"):
		subtitle="%s河钓    Lv.%d–%d    %s"%[link.water,link.low,link.high,"钓台已开放" if g.river.open(link.node-db.river.origin) else "需接通鱼梯"]
	else:
		var where="海钓" if link.node<=-11 else "洞穴" if link.node<0 else "草丛"
		var weight=link.weight if link.node<0 else db.share(g,link.node,a.id)
		subtitle="%s    Lv.%d–%d    遭遇占比 %d%%"%[where,link.low,link.high,weight]
	label(db.d.clockfloors[link.tower].name if link.has("tower") else g.guide.place(g,link.node),29,198,10,TEAL)
	var spots=db.habitats[a.id]
	if a.evolve and not f.advanced and link.low>=a.evolve:
		right("幼态可育幼",223,197,8,RUST)
	else:right("%d / %d"%[spots.find(link)+1,spots.size()],223,197,9,SLATE)
	fit(subtitle,29,212,194,9)
	r(234,43,1,177,"b9c9b4")
	matchup(db,a)
	var books=m.folio.books(db,a.id)
	var current=m.folio.volume
	for i in books.size():
		var b=db.d.items[books[i]]
		var skill=db.d.skills[b.value]
		var box_rect=Layout.folio_book(i)
		var x=box_rect.position.x
		var y=box_rect.position.y
		var hover=box_rect.has_point(g.ui.pointer)
		r(x,y,105,box_rect.size.y,GOLD if i==current else "c2e7cb" if hover else "dbe7d9" if i%4 in [0,1] else "ede8cf")
		chip(skill.element,x+2,y,13,type_color(skill.element))
		fit(skill.name,x+19,y+11,48,9)
		var source="工坊" if b.id in db.restricted else "商店"
		right("×%d"%mini(999,g.bag[b.id]) if g.bag[b.id] else source,x+100,y+11,8,TEAL)
	if books:
		var item=books[current]
		var skill=db.d.skills[db.d.items[item].value]
		var level=g.Inventory.natural_level(db,{"id":f.family},skill.id)
		if books.size()<=8:
			fit("技能书可教给同属性的伙伴",243,153,206,9,SLATE)
			fit("进入来源按 V 试配，最多携带四招",243,168,206,9,SLATE)
		fit("Lv.%d 自学"%level if level else "书本限定",301,79,57,8,RUST)
		fit("%s攻  %d威  %d%%命中  %d能"%[skill.kind,skill.power,skill.accuracy,skill.cost],243,201,134,9,TEAL)
		fit(db.effect_text(skill),243,215,136,8)
		panel.btn(Layout.FOLIO_OPEN,"E","背包" if g.bag[item] else "工坊" if item in db.restricted else "商店",GOLD)
	var actions=[["←","上家族"],["→","下家族"],["N","换地点" if spots.size()>1 else "单地点"],["G","复原" if link.has("fossil") else "异闻" if link.has("omen") else "导航"],["L","招式"],["Esc","关闭"]]
	for i in actions.size():
		panel.btn(Layout.folio_key(i),actions[i][0],actions[i][1],GOLD if i==3 else "b4dfce" if i!=2 or spots.size()>1 else "d5dfcf")
	if g.note:
		r(24,186,204,32,INK)
		fit(g.note,126,205,195,9,GOLD,true)

func matchup(db,a):
	var weak=[]
	var resistant=[]
	for element in view.PALETTE:
		var factor=db.factor(element,a)
		if factor>1.0:weak.append(element)
		elif factor<1.0:resistant.append(element)
	for i in 2:
		var x=243+i*106
		var types=weak if not i else resistant
		label("弱点" if not i else "抵抗",x,58,9,RUST if not i else TEAL)
		for j in types.size():
			chip(types[j],x+22+16*j,47,14,type_color(types[j]))
		if not types:label("无",x+24,58,9,SLATE)
	label("可学技能书",243,79,10,TEAL)
	right("↑ ↓ 选择    E 来源",452,78,8,SLATE)

func picker(panel):
	var digits=g.panels.folio.digits
	var n=int(digits)
	var valid=n>0 and n<=g.db.dex.size()
	banner(147,26,186,215,PAPER,MINT)
	r(150,29,180,23,INK)
	label("编号查找",161,45,11,PAPER)
	chip("Esc 关",280,34,41,"416077",PAPER)
	r(161,58,108,24,"d9e4d8")
	label("# "+str(digits).rpad(str(g.db.dex.size()).length(),"_"),172,76,14)
	panel.btn(Layout.INDEX_CLEAR,"","清空","abcdbf")
	var tip="输入 1 至 %d 的编号"%g.db.dex.size()
	if g.note:tip=g.note
	elif digits:
		if valid:
			var f=g.db.dex[n-1]
			tip=f.name+"    "+g.db.types(f.family)+"    "+g.records.status(n)
		else:tip="编号超出范围" if n else "请继续输入"
	fit(tip,240,102,159,10,TEAL if valid or not digits else RUST,true)
	for i in 12:
		var s=["1","2","3","4","5","6","7","8","9","退格","0","确认"][i]
		panel.btn(Layout.numpad(i),"",s,GOLD if i==11 else "a9cbbe" if i==9 else "dbe8d5")
