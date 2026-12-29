extends "res://view/painter.gd"
const World=preload("res://view/tower_world.gd")
const DARK="132539"
const SLATE="4d6672"
const TEAL="216969"
const RUST="a34040"
const TINT=["65d6cb","ffae65","bee681","bcb4ff"]
const NOTES=["低","中","高"]
const BOONS=["未共鸣","首发盾","蓄能","回春"]
const ROUTE=[
	[KEY_N,"N 交谈"],[KEY_Z,"Z 野遇"],[KEY_B,"B 遗物"],[KEY_C,"C 共鸣"],
	[KEY_T,"T 守卫"],[KEY_X,"X 上楼"],[KEY_Q,"Q 队伍"],[KEY_H,"H 背包"],[KEY_K,"K 配招"]
]
var world
var art={}
var tower:
	get:return g.tower

func _init(canvas):
	super(canvas)
	world=World.new(canvas)

# Mouse dispatch and rendering read the same layout, even before the first draw.
func controls():
	var keys={}
	match tower.page:
		"select":
			keys[KEY_ESCAPE]=Rect2(403,6,68,20)
			keys[KEY_A]=Rect2(16,40,36,23)
			keys[KEY_D]=Rect2(169,40,36,23)
			for i in 5:keys[KEY_1+i]=Rect2(222,38+33*i,242,30)
			keys[KEY_E]=Rect2(351,233,112,25)
		"field":
			keys[KEY_ESCAPE]=Rect2(404,4,70,20)
			for i in ROUTE.size():keys[ROUTE[i][0]]=Rect2(5+47*i,246,45,21)
			keys[KEY_E]=Rect2(428,246,48,21)
			keys[KEY_F5]=Rect2(428,230,48,15)
		"message":
			keys[KEY_E]=Rect2(357,226,91,23)
		"fight":
			keys[KEY_Q]=Rect2(44,218,74,25)
			keys[KEY_F]=Rect2(122,218,70,25)
			if tower.cleared(tower.floor_id):keys[KEY_R]=Rect2(196,218,66,25)
			else:
				keys[KEY_Q]=Rect2(44,218,102,25)
				keys[KEY_F]=Rect2(150,218,112,25)
			keys[KEY_ESCAPE]=Rect2(266,218,76,25)
			keys[KEY_E]=Rect2(346,218,90,25)
		"wild":
			for i in 5:keys[KEY_1+i]=Rect2(52+76*i,67,72,103)
			keys[KEY_ESCAPE]=Rect2(225,212,96,24)
			keys[KEY_E]=Rect2(328,212,101,24)
		"tune":
			keys[KEY_ESCAPE]=Rect2(335,48,67,20)
			for i in 3:keys[KEY_1+i]=Rect2(86+i*105,165,97,33)
		"boon","ending":
			if tower.page=="boon":keys[KEY_ESCAPE]=Rect2(344,38,72,21)
			var final=tower.page=="ending"
			for i in (2 if final else 3):
				keys[KEY_1+i]=Rect2(65,(90+57*i) if final else (74+45*i),350,49 if final else 39)
	return keys

func hit(p):
	var keys=controls()
	for code in keys:
		if keys[code].has_point(p):return code
	return 0

func button(rect,caption,bg="375874",fg=PAPER,size=9):
	var p=rect.position
	var s=rect.size
	r(p.x+1,p.y+1,s.x-2,s.y,DARK)
	r(p.x,p.y+1,s.x,s.y-2,bg)
	r(p.x+1,p.y,s.x-2,s.y-2,bg)
	r(p.x+1,p.y,s.x-2,1,Color(bg).lightened(0.2))
	fit(caption,rect.get_center().x,rect.get_center().y+3,s.x-4,size,fg,true)

func spire(x,y,tint):
	# Keep a common landmark across the four views of the old port.
	r(x-11,y-34,23,34,DARK)
	r(x-10,y-33,19,33,"975247")
	r(x-8,y-33,12,33,"da8455")
	r(x-9,y-33,3,33,"f4b76a")
	r(x+4,y-33,2,33,"84423e")
	for i in 6:
		r(x-10+i%2*4,y-2-i*4,4,1,"ab6046")
	r(x-12,y-17,25,3,DARK)
	r(x-12,y-17,24,1,tint)
	for i in [-6,0,6]:
		r(x+i-1,y-12,4,9,DARK)
		r(x+i,y-11,2,7,GOLD)
		r(x+i,y-9,2,2,PAPER)
	r(x-1,y-59,2,20,DARK)
	r(x+1,y-57,9,5,"c75243")
	r(x+8,y-56,5,5,"b93542")
	for j in 16:
		var a=1+roundi(j*0.75)
		r(x-a,y-50+j,a*2+1,1,DARK)
		r(x-a+1,y-50+j,a,1,"2d7884")
		r(x-a+1,y-50+j,1,1,tint)
	r(x-14,y-35,29,3,DARK)
	r(x-13,y-35,27,1,GOLD)
	oval(x,y-25,10,10,DARK)
	oval(x,y-25,9,9,"d48e52")
	oval(x,y-25,7,7,"fff1b4")
	for i in 12:
		var a=Vector2.from_angle(TAU*i/12)*6
		r(x+roundi(a.x),y-25+roundi(a.y),1,1,RUST)
	r(x,y-30,1,6,DARK)
	for j in 4:r(x+j,y-25+j,2,1,DARK)
	star(x,y-60,GOLD)

func draw():
	var keys=controls()
	if tower.page=="select":
		draw_select(keys)
		return
	if tower.tiles:world.draw()
	else:r(0,0,480,270,DARK)
	if tower.page=="field":
		field(keys)
		return
	r(0,0,480,270,"1020389c")
	match tower.page:
		"message":message(keys)
		"fight":duel(keys)
		"wild":wild(keys)
		"tune":tune(keys)
		"boon","ending":choices(keys)

func draw_select(keys):
	var floors=g.db.d.clockfloors
	var chosen=floors[tower.cursor]
	var c=g.db.d.clockchapters[chosen.chapter]
	var tint=TINT[c.id]
	var lock=tower.gate(g,chosen.id)
	r(0,0,480,270,DARK)
	r(0,29,480,196,"21415a")
	label("回声钟塔",15,21,15,GOLD)
	fit("已通过  %d / %d  层"%[tower.best,floors.size()],112,19,108,10,PAPER)
	for s in floors:
		var x=225+s.id*8
		r(x,10,6,10,TINT[s.chapter] if tower.cleared(s.id) else "45627a")
		if s.id==tower.cursor:r(x,22,6,2,GOLD)
	button(keys[KEY_ESCAPE],"Esc 返回")
	banner(9,34,204,185,INK,tint)
	button(keys[KEY_A],"A ‹")
	button(keys[KEY_D],"› D")
	label(c.name,110,55,13,tint,true)
	if not art.has(c.scene):art[c.scene]=load("res://assets/panoramas/scene-%02d.png"%c.scene)
	view.draw_texture_rect(art[c.scene],Rect2(16,68,189,70),false)
	spire(169,138,tint)
	r(16,138,189,2,tint)
	chip("第 %d 章"%(c.id+1),20,72,43,DARK,tint,9)
	var finished=tower.cleared((c.id+1)*5-1)
	paragraph(c.ending if finished else c.intro,21,156,181,14,10,PAPER)
	var count=0
	var tuned=0
	for i in 5:
		var f=floors[c.id*5+i]
		var row=keys[KEY_1+i]
		var y=row.position.y
		var selected=f.id==tower.cursor
		var locked=tower.gate(g,f.id)!=""
		var got=tower.cleared(f.id)
		var bg=GOLD if selected else "b3c8c9" if locked else PAPER
		button(row,"",bg)
		chip("%02dF"%(f.id+1),227,y+7,30,INK if selected or not locked else SLATE,PAPER)
		fit(f.name,264,y+18,65,10,INK)
		fit(f.weather,339,y+18,20,9,SLATE,true)
		fit("Lv.%d"%f.level,352,y+18,38,9,INK)
		var state="进阶胜" if tower.elite(f.id) else "已过" if got else "未开" if locked else "可挑战"
		chip(state,407,y+7,50,TEAL if got else SLATE if locked else RUST,PAPER,9)
		if tower.found(f.id):count+=1
		if tower.tuned(f.id):tuned+=1
		if selected:r(220,y+4,3,row.size.y-8,GOLD)
	fit("遗物 %d/5    共鸣 %d/5"%[count,tuned],225,216,132,9,MINT)
	right("值守  "+chosen.npc,463,216,9,PAPER)
	var tip=tower.notice if tower.notice else lock
	if not tip:tip="建议 Lv.%d   ·   %s   ·   %s"%[chosen.level,chosen.weather,"可再次登塔" if tower.cleared(chosen.id) else "未完成"]
	fit(tip,17,241,326,10,"ffca8d" if lock else MINT)
	fit("A / D 翻章     W / S 选层     1 – 5 直选",17,258,320,9,FADED)
	button(keys[KEY_E],"E  进入本层" if not lock else "E  查看条件",GOLD if not lock else "48667e",INK if not lock else PAPER,10)

func field(keys):
	var f=tower.row(g)
	var tally=g.party().filter(func(u):return u.hp>0).size()
	var cleared=tower.cleared(f.id)
	r(0,0,480,29,DARK)
	r(0,28,480,1,TINT[f.chapter])
	chip("%02dF"%(f.id+1),5,7,31,TINT[f.chapter],INK,9)
	fit(f.name,42,18,78,11,PAPER)
	fit(f.weather,125,18,21,10,MINT)
	fit("可战 %d/%d"%[tally,g.party().size()],148,18,58,9,PAPER)
	fit(BOONS[tower.boon],212,18,52,9,GOLD)
	fit("守卫已过" if cleared else "守卫 Lv.%d"%f.level,270,18,75,9,MINT if cleared else PAPER)
	fit("已取遗物" if tower.found(f.id) else "遗物未取",350,18,51,9,FADED)
	button(keys[KEY_ESCAPE],"Esc 停步" if tower.path else "Esc 选层")
	r(0,230,480,40,DARK)
	var next=KEY_X if cleared else KEY_T if tower.talked(f.id) else KEY_N
	var last=f.id==g.db.d.clockfloors.size()-1
	var step="X 上楼或继续探索" if cleared else "T 挑战守卫，或先 B 取遗物、C 共鸣" if next==KEY_T else "N 找"+f.npc+"交谈"
	if cleared and last:step="X 重温结局" if tower.ending else "X 前往塔顶，选择最后一拍"
	var hint="方向键移动   ·   点击地图寻路   ·   "+step
	fit(tower.notice if tower.notice else hint,7,241,417,9,GOLD if tower.notice else PAPER)
	button(keys[KEY_F5],"F5 存档","2a4a64",MINT,8)
	for pair in ROUTE:
		var code=pair[0]
		var caption="X 塔顶" if code==KEY_X and last else pair[1]
		button(keys[code],caption,MINT if code==next else "375874",INK if code==next else PAPER)
	button(keys[KEY_E],"E 互动",GOLD,INK)

func message(keys):
	var wrapped_text=lines(tower.text,411,11)
	var y=198-15*maxi(2,wrapped_text.size())
	banner(18,y-28,444,283-y,PAPER,TINT[tower.row(g).chapter])
	r(21,y-25,438,24,INK)
	fit(tower.title,33,y-8,402,12,GOLD)
	for i in wrapped_text.size():fit(wrapped_text[i],34,y+17+i*15,411,11,INK)
	fit(tower.notice,34,241,311,9,SLATE)
	button(keys[KEY_E],"E  继续",TEAL,PAPER,10)

func portrait(id,level,x,y,w,h):
	var s=g.db.d.spirits[id]
	var adult=s.evolve>0 and level>=s.evolve
	var tint=Color(type_color(s.primary))
	r(x,y,w,h,tint.lerp(Color(PAPER),0.79))
	r(x,y,w,3,tint)
	oval(x+w/2,y+38,19,4,"28455731")
	thumbnail(id,x+w/2,y+23,0.48,adult)
	fit(s.evolved if adult else s.name,x+w/2,y+53,w-3,9,INK,true)
	fit(g.db.types(id),x+w/2,y+66,w-3,8,TEAL,true)

func duel(keys):
	var f=tower.row(g)
	var cfg=g.db.d.clockrules[0]
	var opponents=str(f.roster).split("|")
	var lv=tower.level(g)
	var rematch=tower.cleared(f.id)
	banner(29,12,422,246,PAPER,TINT[f.chapter])
	r(32,15,416,32,INK)
	fit("%02dF  %s · %s"%[f.id+1,f.name,"进阶守卫" if tower.hard else "守卫挑战"],45,36,235,12,GOLD)
	right("%s    Lv.%d    %d 只"%[f.weather,lv,opponents.size()],433,36,10,PAPER)
	for i in opponents.size():
		portrait(int(opponents[i]),lv,240-33*opponents.size()+66*i+1,54,64,72)
	var charges=cfg.elite_supplies if tower.hard else cfg.supplies
	r(44,132,392,25,"dce7dc")
	fit("共鸣   "+BOONS[tower.boon],54,149,120,10,TEAL)
	fit("补给上限  %d 次"%charges,181,149,113,10,INK)
	right("出战上限  Lv.%d"%g.db.command_limit,426,149,9,SLATE)
	var reward="首胜   %d 金币   ·   %d 经验   ·   %s ×%d"%[f.coins,f.xp,g.db.d.items[f.item].name,f.amount]
	if rematch:reward="本层首胜奖励已领取  ·  "+("已通过进阶" if tower.elite(f.id) else "可挑战进阶守卫")
	fit(reward,47,177,386,10,INK)
	fit(tower.notice if tower.notice else "F 查看克制关系、配招和装备。对手按图示顺序上场。",47,200,387,9,RUST if tower.notice else SLATE)
	button(keys[KEY_Q],"Q 队伍")
	button(keys[KEY_F],"F 备战",MINT,INK)
	if rematch:button(keys[KEY_R],"R 原级" if tower.hard else "R 进阶")
	button(keys[KEY_ESCAPE],"Esc 返回")
	button(keys[KEY_E],"E  挑战",GOLD,INK,10)

func wild(keys):
	var f=tower.row(g)
	var pool=g.db.clock_pool[f.id]
	banner(34,22,412,228,PAPER,TINT[f.chapter])
	r(37,25,406,32,INK)
	fit("野遇   ·   %02dF  %s"%[f.id+1,f.name],52,46,260,13,GOLD)
	right("本层分布   "+f.weather,426,46,10,PAPER)
	for i in pool.size():
		var e=pool[i]
		var x=keys[KEY_1+i].position.x
		if tower.sighting==i:r(x-2,65,76,107,TEAL)
		portrait(e.species,e.low,x,67,72,103)
		keycap(str(i+1),x+2,82,12)
		if e.low<g.db.d.spirits[e.species].evolve and e.high>=g.db.d.spirits[e.species].evolve:
			fit("双形态",x+53,80,33,8,RUST,true)
		fit("Lv.%d–%d"%[e.low,e.high],x+36,149,70,9,SLATE,true)
		fit("%d%%"%e.weight,x+36,164,70,10,RUST if e.weight<10 else TEAL,true)
	var lore="点击伙伴或按 1–5 读见闻。图示为最低等级形态。"
	if tower.sighting>=0:lore=pool[tower.sighting].lore
	fit(tower.notice if tower.notice else lore,52,194,376,10,INK)
	fit("按比例随机遇见一只，收服后受驾驭上限限制。",50,228,163,9,SLATE)
	button(keys[KEY_ESCAPE],"Esc 返回")
	button(keys[KEY_E],"E  搜寻",MINT,INK,10)

func tune(keys):
	var f=tower.row(g)
	var tune_code=str(f.pattern)
	var entered=str(tower.melody)
	banner(65,38,350,192,PAPER,TINT[f.chapter])
	r(68,41,344,32,INK)
	label("共鸣台   ·   "+f.name,83,62,12,GOLD)
	button(keys[KEY_ESCAPE],"Esc 返回")
	label("照着钟谱，从左往右敲响三音",240,92,10,SLATE,true)
	for k in tune_code.length():
		var x=132+k*74
		var tone=int(tune_code[k])-1
		var filled=k<entered.length()
		var pressed=filled and entered[k]==tune_code[k]
		var bg=MINT if pressed else "ffa67f" if filled else GOLD if entered.length()==k else "d9ded3"
		chip(NOTES[tone]+"   "+tune_code[k],x,105,68,bg,INK,10)
		if filled:label(NOTES[int(entered[k])-1],x+34,142,12,TEAL if pressed else RUST,true)
		else:r(x+22,139,24,2,"98a89f")
	for i in 3:button(keys[KEY_1+i],"%d    %s音"%[i+1,NOTES[i]],["76cedb",MINT,GOLD][i],INK,11)
	fit(tower.notice if tower.notice else "点击音符或按数字键，成功后可挑选本层加护。",240,217,327,9,SLATE,true)

func choices(keys):
	var final=tower.page=="ending"
	var cfg=g.db.d.clockrules[0]
	banner(48,27,384,216,PAPER,TINT[tower.row(g).chapter])
	r(51,30,378,35,INK)
	label("选择最后一拍" if final else "选择本层加护",66,52,13,GOLD)
	if not final:button(keys[KEY_ESCAPE],"Esc 返回")
	var choices_list=[
		["首发护盾","守卫战开始时，首发伙伴获得护盾。"],
		["全队蓄能","守卫战开始时，全队额外获得 %d 点能量。"%cfg.charges],
		["战后回春","守卫战获胜，存活伙伴回复 %d%% 体力。"%cfg.restore]
	]
	if final:
		choices_list=[
			["船先入港","点亮进港灯，以长钟引导船队避开浅礁。"],
			["鲸先过湾","吹响短哨，让幼鲸先游过狭窄的航道。"]
		]
	for i in choices_list.size():
		var rect=keys[KEY_1+i]
		var y=rect.get_center().y
		var selected=not final and tower.boon==i+1
		button(rect,"",MINT if selected else "dceadf" if i%2==0 else "f5e3bc")
		keycap(str(i+1),75,y+4,17)
		fit(choices_list[i][0],100,y+4,66,11,INK)
		fit(choices_list[i][1],167,y+3,240,9,TEAL)
	var hint="选择会永久写入这份存档。按 1 或 2 确认。" if final else "只在本层守卫战生效，可回到共鸣台改选。"
	fit(tower.notice if tower.notice else hint,240,227,345,10,RUST if final else SLATE,true)
