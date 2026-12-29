extends "res://view/painter.gd"
const TEAL="216a6e"
const RUST="9e4145"
const LINEN="f1ebd8"
const SLATE="54697b"

func draw():
	var book=g.myths
	var n=book.order.size()
	r(0,0,480,270,"172c46")
	for j in 73:
		var x=13+j*97%477
		var y=4+j*57%268
		if j%6==0:star(x,y,"638499")
		else:r(x,y,1,1,PAPER)
	banner(10,33,460,228,PAPER,"60a998")
	label("异闻录",19,22,14,GOLD)
	chip("Tab   "+book.FILTERS[book.tab],104,10,104,MINT,INK,9)
	chip("‹ 上页",216,10,45,"416174",PAPER)
	chip("下页 ›",352,10,45,"416174",PAPER)
	fit("%d / %d"%[book.order.find(g.choice)+1,n],306,21,84,10,PAPER,true)
	chip("Esc 返回",404,10,61,"416174",PAPER)
	if n==0:
		label("暂无符合条件的异闻",240,115,13,INK,true)
		label("按 Tab 调整筛选。先唤醒当地遗迹，再留意时段与天气。",240,145,10,TEAL,true)
		return
	var base=book.start_row(g)
	for i in mini(book.ROWS,n-base):
		var a=g.db.d.omens[book.order[base+i]]
		var y=42+i*20
		var legend=g.db.legendary(a.species)
		var selected=g.choice==a.id
		var gate=g.gate(a)
		var seen=gate=="已结缘"
		r(19,y,179,20,GOLD if selected else LINEN if i%2 else "e0ecdc")
		chip("神兽" if legend else "珍稀",23,y+3,28,"654a88" if legend else TEAL,PAPER)
		if a.id==g.omen:r(19,y+2,3,16,RUST)
		fit(g.db.d.spirits[a.species].name,57,y+14,88,10)
		right("已结缘" if seen else "现身" if gate=="可以赴约" else a.condition,191,y+14,9,TEAL if seen else RUST if gate=="可以赴约" else SLATE)
	r(204,42,1,179,"c4cfb8")
	var hint=card(g.db.d.omens[g.choice])
	r(15,227,450,29,INK)
	fit(g.note if g.note else hint,189,245,329,9,GOLD if g.note else PAPER,true)
	chip("F   查看备战",363,234,90,MINT,INK,9)

func card(o):
	var a=g.db.d.spirits[o.species]
	var status=g.gate(o)
	var known=status=="已结缘"
	var ready=status=="可以赴约"
	var time=g.myths.forecast(g,o)
	var sky=g.realm.weather(o.zone)
	oval(253,96,39,37,Color(type_color(a.primary)).lerp(Color(PAPER),0.60))
	oval(253,125,27,4,Color(type_color(a.primary)).lerp(Color(INK),0.25))
	thumbnail(o.species,253,95,1.0)
	fit(a.name,302,57,78,11)
	var tag="R 切磋" if known and g.db.legendary(o.species) else "已结缘" if known else "R 取消" if g.omen==o.id else "R 标记"
	chip(tag,383,44,67,TEAL if known else INK,PAPER)
	var level=g.Progress.trial_level(g,o)
	var label="Lv.%d"%level+(" 同步" if level>o.level else "")
	fit(label+"   "+g.db.types(a.id),302,75,148,10)
	fit(g.db.d.zones[o.zone].name+"  ·  "+o.name,302,90,150,9,SLATE)
	fit("第 %d 天  %s  %s"%[g.realm.day,g.realm.clock_text(),sky],302,105,150,9,SLATE)
	fit(o.condition+"   /   "+time,302,120,150,9,TEAL)
	fit(status,302,134,150,9,TEAL if ready or known else RUST)
	paragraph(o.ending if known else o.intro,215,150,237,13,9)
	if not known:
		var hint=g.witness(o)+"   ·   "+("试炼胜出后结缘" if g.db.legendary(a.id) else "战斗中使用收服球")
		fit(hint,215,182,238,9,TEAL)
	var can_wait=status.begins_with("等待")
	r(212,190,91,30,"9bdbca" if can_wait else "e4dbc4")
	fit("T  等至 "+time if can_wait else "时段已到" if ready else o.condition,257,209,85,9,INK if can_wait else SLATE,true)
	r(309,190,145,30,GOLD)
	var action="查看图鉴" if known else "继续主线" if g.myths.needs_story(g,o) else "前往当地遗迹" if o.zone not in g.story.bells else "寻找见证人" if ready else "前往会合点"
	fit("E   "+action,381,209,137,10,INK,true)
	var keys=["↑ ↓ 选择"]
	if can_wait:keys.append("T 等候")
	if not known or g.db.legendary(o.species):keys.append(tag)
	keys.append("E "+action)
	return "    ".join(keys)

func prepare():
	var book=g.prep
	if book.refit.visible:
		view.adjust.draw()
		return
	var target=book.target
	var db=g.db
	var title=db.title(target)
	var challenge=book.challenge
	r(0,0,480,270,"152f45")
	label("备战手册",14,23,14,GOLD)
	fit(book.kind+"   /   "+(challenge.name if challenge!=null else g.realm.TRAINERS[book.trainer].npc if book.trainer>=0 else title),85,22,169,11,MINT)
	if book.group.size()>1:
		chip("←",265,11,32,"365770",PAPER,10)
		fit("%d / %d"%[book.opponent+1,book.group.size()],325,22,47,10,PAPER,true)
		chip("→",354,11,32,"365770",PAPER,10)
	chip("Esc 返回",398,11,68,"365770",PAPER,9)
	banner(10,34,187,187,PAPER,"6ca89d")
	banner(200,34,270,187,PAPER,"6ca89d")
	var color=type_color(db.d.spirits[target.id].primary)
	oval(50,69,31,28,Color(color).lerp(Color(PAPER),0.51))
	thumbnail(target.id,50,68,0.78,db.evolved(target))
	fit(title,85,53,103,12,INK)
	fit("Lv.%d   %s"%[target.lv,db.types(target.id)],85,68,106,9,TEAL)
	fit("弱点  "+book.weakness,85,82,106,9,RUST)
	var exact=target.boss
	r(18,95,171,14,"264860")
	fit("对方招式" if exact else "参考招式",22,105,77,8,PAPER)
	right("起始能量 %d"%target.energy,185,105,8,MINT)
	for j in book.shown.size():
		var m=book.shown[j]
		var y=111+14*j
		if j%2:r(18,y,171,14,LINEN)
		chip(m.element,19,y,16,type_color(m.element),INK)
		fit(m.name,39,y+10,68,9,INK)
		right(("%d 威"%m.power if m.power else "变化")+"   %d 能"%m.cost,185,y+10,8,SLATE)
	var desc=book.ability
	if challenge!=null:
		desc+="体力≤%d%% 觉醒，结盾、满能、强攻。"%db.d.campaign[0].rage
	elif book.kind=="收服":desc+="出手招式以实际遭遇为准。"
	paragraph(desc,19,181,169,12,9,TEAL)
	fit("同行可战  %d / %d"%[book.ready_count,db.rules.max_party],209,49,87,10,TEAL)
	fit("建议 Lv.%d"%book.level,302,49,79,10,INK)
	right("属性倍率参考",458,49,9,SLATE)
	label("伙伴",231,61,8,SLATE)
	label("我方优势招式",328,61,8,SLATE)
	right("受击倍率",458,61,8,SLATE)
	for i in db.rules.max_party:
		var rect=g.Layout.prep_slot(i)
		var y=rect.position.y
		if i>=book.lineup.size():
			r(207,y,252,24,"ede8d9")
			fit("空位",333,y+16,62,9,"897e68",true)
			continue
		var selected=book.selected==i
		var row=book.lineup[i]
		var u=g.units[i]
		r(207,y,252,24,GOLD if selected else "e0ecdc" if u.hp else "edd9ce")
		if i==g.active:r(207,y+1,3,22,TEAL)
		thumbnail(u.id,221,y+12,0.32,db.evolved(u))
		fit(row.name,234,y+10,63,9)
		if i==g.active:chip("首发",290,y+2,24,TEAL,PAPER,8)
		fit("Lv.%d   "%db.battle_level(u)+("%d / %d"%[u.hp,db.stat(u,0)] if u.hp else "倒下"),234,y+21,88,8,SLATE if u.hp else RUST)
		if row.best!=null:
			fit(row.best.name,320,y+10,87,9)
			fit("%s   ×%.2f"%[row.best.element,row.factor],320,y+21,88,8,TEAL if row.factor>1 else RUST if row.factor<1 else SLATE)
		right("×%.2f"%row.incoming,455,y+15,9,RUST if row.incoming>1 else TEAL)
	fit(book.note if book.note else book.tip,15,238,316,10,GOLD if book.note else PAPER)
	fit(book.key_item+"  ·  ↑ ↓ 选人",15,256,210,9,MINT)
	chip("K 配招  H 装备",233,246,93,GOLD if g.Layout.PREP_REFIT.has_point(g.ui.pointer) else MINT,INK,9)
	chip("确认   设为首发",340,235,119,GOLD,INK,10)
