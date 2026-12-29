extends "res://view/painter.gd"
const TEAL="226861"
const SLATE="425867"
const TAN="e5e1ca"
const GREEN="13826c"
const RUST="973f35"

func pad(rect,text,fill="325571",tone=PAPER,size=9):
	var p=rect.position
	var w=rect.size.x
	var h=rect.size.y
	if rect.has_point(g.ui.pointer):fill="ffde8a";tone=INK
	r(p.x+1,p.y,w-2,h,fill)
	r(p.x,p.y+1,w,h-2,fill)
	fit(text,p.x+w/2,p.y+h/2+3,w-4,size,tone,true)

func draw():
	var a=g.panels.album
	var db=g.db
	r(0,0,480,270,"183146")
	label("家族图册",10,22,13,GOLD)
	fit("结缘 %d    集齐 %d    共 %d 个家族"%[a.families,a.complete,db.d.spirits.size()],88,21,242,10,PAPER)
	pad(a.RESET,"退格 重置",TEAL)
	pad(a.CLOSE,"Esc 返回")
	for j in 3:
		label(["Tab 地区","F  属性","C  收集"][j],10,45+21*j,9,MINT)
	for j in a.REGIONS.size():
		pad(a.category(j),a.REGIONS[j],GOLD if a.area==j else "30526a",INK if a.area==j else PAPER)
	for j in a.types.size():
		var cell=a.affinity(j)
		var bg="30526a" if not j else type_color(a.types[j])
		if a.element==j:
			r(cell.position.x,cell.position.y,cell.size.x,cell.size.y,PAPER)
			cell=cell.grow(-2)
		pad(cell,a.types[j],bg,INK if j else PAPER)
	for j in a.STATUS.size():
		pad(a.group(j),a.STATUS[j],MINT if a.status==j else "30526a",INK if a.status==j else PAPER)
	if not a.entries:
		label("没有符合全部条件的伙伴",240,148,13,PAPER,true)
		label("试试其他地区、属性或收集进度。退格键可重置筛选。",240,173,10,MINT,true)
		return
	for j in a.PAGE:
		var rect=a.tile(j)
		var pos=rect.position
		var k=a.first()+j
		if k>=a.entries.size():
			r(pos.x,pos.y,46,33,"1f3c50")
			continue
		var id=a.entries[k]
		var s=db.d.spirits[id]
		var current=k==a.cursor
		var bg=GOLD if current else MINT if rect.has_point(g.ui.pointer) else "d9e5d9" if j/a.COLS%2 else "f6ecd5"
		r(pos.x+1,pos.y,44,33,bg)
		r(pos.x,pos.y+1,46,31,bg)
		var evo=a.advanced if current else a.progress(s)==3
		thumbnail(id,pos.x+21,pos.y+13,0.39,evo)
		for stage in (2 if s.evolve else 1):
			var y=pos.y+4+stage*7
			r(pos.x+38,y,5,5,GREEN if a.owned[id]&(1<<stage) else "918b7b")
			if not (a.owned[id]&(1<<stage)):r(pos.x+39,y+1,3,3,bg)
		if current:r(pos.x+12,pos.y+31,22,2,"a96b28")
	pad(a.PREV,"‹ 上页")
	pad(a.NEXT,"下页 ›")
	fit("%d 个家族    %d / %d 页"%[a.entries.size(),a.cursor/a.PAGE+1,a.pages()],151,248,190,9,GOLD,true)
	fit("方向键选择   滚轮翻页   绿格为已收录",151,260,190,8,MINT,true)
	preview(a)
	if g.note:
		r(6,235,292,30,"173247")
		fit(g.note,152,254,283,9,GOLD,true)

func preview(a):
	var db=g.db
	var id=a.selected()
	var s=db.d.spirits[id]
	var count=2 if s.evolve else 1
	pad(a.FLIP,"T  切换形态" if s.evolve else "单一形态",TEAL)
	fit(db.types(id)+("  Lv.%d进化"%s.evolve if s.evolve else ""),430,109,82,9,PAPER,true)
	for j in count:
		var card=a.portrait(j,count)
		var x=card.get_center().x
		var y=card.position.y
		var number=db.form_start[id]+j
		var have=number in g.records.bonded
		var selected=j==int(a.advanced)
		var bg=GOLD if selected else MINT if card.has_point(g.ui.pointer) else TAN
		r(card.position.x,y,card.size.x,card.size.y,bg)
		r(card.position.x+2,y+2,card.size.x-4,card.size.y-4,PAPER if selected else "e0eae0")
		thumbnail(id,x,y+20,0.55,j>0)
		fit("#%04d"%number,x,y+50,79,8,SLATE,true)
		fit(db.dex[number-1].name,x,y+62,78,10,INK,true)
		fit("已收录" if have else "见过" if number in g.records.seen else "未发现",x,y+73,79,8,TEAL if have else RUST,true)
	var h=a.habitat()
	var place="钟塔 %d 层"%(h.tower+1) if h.has("tower") else g.guide.place(g,h.node)
	if h.has("watch"):place+=" · "+"望镜 · "+db.d.slopes[h.watch].condition
	elif h.has("fossil"):place+=" · 复原"
	elif h.has("water"):place+=" · "+h.water+"钓"
	elif h.has("omen"):place+=" · "+db.d.omens[h.omen].condition
	elif h.node<=-11:place+=" · 海钓"
	if a.links.size()>1:place="N  "+place+"  %d/%d"%[a.route+1,a.links.size()]
	pad(a.PLACE,place,"285365",MINT)
	pad(a.DETAIL,"E  详情",MINT,INK)
	pad(a.NOTES,"R  手记",MINT,INK)
	pad(a.GO,"G  查看异闻" if h.has("omen") else "G  前往栖息地",GOLD,INK)
