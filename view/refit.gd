extends "res://view/painter.gd"
const TEAL="1e7167"
const RUST="a33d3e"
const SLATE="4a6170"
const MIST="e0ebdc"
const LINEN="ede8d6"

func button(area,title,on=false):
	var active=area.has_point(g.ui.pointer) or on
	var fill=GOLD if active else "35586b"
	banner(area.position.x,area.position.y,area.size.x,area.size.y,fill,"9d793c" if active else "759598")
	fit(title,area.get_center().x,area.get_center().y+4,area.size.x-5,9,INK if active else PAPER,true)

func odds(m):
	if not m.power:return ["变化",SLATE]
	var ratio=g.db.factor(m.element,g.prep.target)
	return ["×%.2f"%ratio,TEAL if ratio>1 else RUST if ratio<1 else SLATE]

func move_line(move,x,y,w,active=false):
	var tag=odds(move)
	chip(move.element,x,y+2,16,type_color(move.element))
	fit(move.name,x+20,y+12,w-85,9,INK)
	right(str(move.cost)+"能",x+w-40,y+12,8,INK if active else SLATE)
	right(tag[0],x+w-3,y+12,9,tag[1])

func draw():
	var book=g.prep
	var page=book.refit
	var db=g.db
	var u=g.units[page.member]
	var equipment=page.tab==page.GEAR
	var books=page.tab==page.MANUALS
	r(0,0,480,270,"152f45")
	label("战前整备",14,23,14,GOLD)
	fit("对手  "+db.title(book.target)+"  Lv.%d"%book.level,91,22,146,10,PAPER)
	fit("弱点  "+book.weakness,242,22,149,9,MINT)
	button(g.Layout.PREP_CLOSE,"Esc  返回")
	banner(9,33,201,190,PAPER,"6ca89d")
	banner(216,33,254,190,PAPER,"6ca89d")
	for j in 3:button(page.category(j),["配招","技能书","装备"][j],page.tab==j)
	var element=db.d.spirits[u.id].primary
	oval(40,87,23,21,Color(type_color(element)).lerp(Color(PAPER),0.42))
	thumbnail(u.id,40,86,0.62,db.evolved(u))
	fit(db.title(u)+"   Lv.%d"%db.battle_level(u),68,77,134,11,INK)
	fit(db.types(u.id)+"   HP %d / %d"%[u.hp,db.stat(u,0)],68,91,134,9,SLATE)
	fit("装备  "+(db.d.items[u.gear].name if u.gear>=0 else "无"),68,106,134,9,TEAL)
	var displayed=page.proposal if page.proposal else u.moves
	for j in 4:
		var rect=page.position(j)
		var y=rect.position.y
		var selected=j==page.slot and not equipment and not page.proposal
		r(14,y,191,20,GOLD if selected else MINT if page.proposal else MIST if j%2 else LINEN)
		label(str(j+1),18,y+13,9,INK if selected else SLATE)
		move_line(db.d.skills[displayed[j]],30,y+1,174,selected)
	fit("推荐预览 · 绿色为待应用配招" if page.proposal else "当前装备和配招" if equipment else "← → / 1–4 选择替换位置",109,216,188,9,TEAL,true)
	if page.plan:
		draw_counter(page,db,u)
		actions(page,"应用四招",books)
		return
	var title="可用装备" if equipment else "可学的技能书" if books else "已学招式"
	fit(title+"  %d"%page.rows.size(),225,51,136,10,TEAL)
	button(page.PREVIOUS,"◀")
	fit("%d/%d"%[page.page()+1,page.pages()],414,51,41,9,INK,true)
	button(page.NEXT,"▶")
	for j in page.PAGE:
		var at=page.page()*page.PAGE+j
		var area=page.cell(j)
		var y=area.position.y
		var active=at==page.cursor and not page.proposal
		r(222,y,240,18,GOLD if active else MIST if area.has_point(g.ui.pointer) else LINEN if j%2 else "f6edd8")
		if at>=page.rows.size():continue
		var id=page.rows[at]
		if equipment:
			if id<0:
				label("卸下 "+db.d.items[u.gear].name,227,y+12,9,RUST)
				continue
			var a=db.d.items[id]
			label(a.name,227,y+12,9,INK)
			fit(a.effect,320,y+12,102,9,TEAL)
			right("×%d"%g.bag[id],458,y+12,9,SLATE)
		else:
			var move=db.d.skills[page.mid(g,id)]
			var held="×%d"%g.bag[id] if books else "第%d格"%(u.moves.find(id)+1) if id in u.moves else ""
			move_line(move,226,y,197,active)
			right(held,458,y+12,8,SLATE)
	r(222,174,240,1,"b1bfae")
	var detail=""
	var info=""
	var action="装入第 %d 格"%(page.slot+1)
	if page.proposal:
		detail="推荐保留一招零消耗攻击，兼顾输出和变化。"
		info="左侧可预览整组。不会消耗技能书。"
		action="应用四招"
	elif not page.rows:
		detail="背包没有可用装备。" if equipment else "背包里没有该伙伴可学的新技能书。"
		info="可在商店、工坊或委托奖励中获取。"
		action="暂无可用"
	elif equipment:
		var id=page.item()
		detail=view.notebooks.gear_changes(u,id)
		info=g.Inventory.effect_details(g,db.d.items[id]) if id>=0 else "卸下的装备会放回背包。"
		action="穿戴装备" if id>=0 else "卸下装备"
	else:
		var move=db.d.skills[page.mid(g,page.item())]
		detail=db.description(move)
		info=db.effect_text(move)
		if not info or info=="无":info="命中后获得能量。" if not move.cost and move.power else "属性倍率不包含本系、天气与临时状态。"
		if books:action="确认消耗 1 本" if page.confirm else "学习并装入"
	fit(detail,226,188,233,9,INK)
	paragraph(info,226,201,233,11,9,TEAL)
	actions(page,action,books)

func draw_counter(page,db,u):
	var plan=page.plan
	label("对策理由",225,51,10,TEAL)
	right("预报  "+(plan.sky if plan.sky else "未知"),457,51,9,SLATE)
	for i in plan.moves.size():
		var m=db.d.skills[plan.moves[i]]
		var y=58+i*33
		r(222,y,243,31,MIST if i%2 else LINEN)
		fit("%d  %s"%[i+1,m.name],227,y+12,99,9,INK)
		fit(plan.labels[i],336,y+12,77,9,TEAL)
		right("保留" if m.id in u.moves else "换入",459,y+12,8,SLATE if m.id in u.moves else RUST)
		fit(db.description(m),227,y+26,230,8,SLATE)
	paragraph(plan.goal,225,201,234,11,9,TEAL)

func actions(page,action,books):
	var hint="Tab 换页签   ↑ ↓ 选择   PgUp / PgDn 翻页"
	var extra="调整不会开始战斗。Esc 回到备战手册。"
	if books:extra="确认后消耗 1 本。学会的招式可反复配置。"
	if page.confirm:extra="Esc 取消本次确认。"
	fit(page.notice if page.notice else hint,14,240,207,9,GOLD if page.notice else PAPER)
	fit(extra,14,255,207,9,MINT)
	button(page.RECOMMEND,"R  取消" if page.proposal and not page.plan else "R  通用")
	button(page.COUNTER,"T  取消" if page.plan else "T  对策")
	button(page.ACCEPT,"E  "+action,true)
