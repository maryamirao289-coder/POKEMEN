extends "res://view/painter.gd"
const SIENNA="9a5537"
const BROWN="5d3c43"
const SAND="f5d592"
const WASH="fae7bb"
const GREEN="26736d"
var sand:
	get:return g.sand
var d:
	get:return sand.excavation

func button(rect,text,selected=false):
	var p=rect.position
	var hot=selected or rect.has_point(g.ui.pointer)
	banner(p.x,p.y,rect.size.x,rect.size.y,GOLD if hot else "36516a",PAPER if hot else "7ba1a9")
	fit(text,p.x+rect.size.x/2,p.y+rect.size.y/2+4,rect.size.x-5,10,INK if hot else PAPER,true)

func header(title):
	r(0,0,480,270,"1c263e")
	view.draw_texture_rect(load("res://assets/panoramas/scene-%02d.png"%g.db.d.ruins[g.zone-g.db.sand.origin].backdrop),Rect2(0,0,480,176),false)
	r(0,0,480,270,"18243da6")
	banner(8,6,464,25,"24344d","695967")
	fit(title,22,23,289,12,GOLD)
	fit(g.db.d.zones[g.zone].name+"   ·   旧海调查队",383,22,155,9,PALE,true)

const PALE="ffe5b3"
func dig():
	var n=d.puzzle.width
	var org=d.origin
	var w=d.pitch
	var logic=d.Logic
	header(("深层探方" if d.id>=sand.jobs.size() else "浅层探方")+"  /  "+d.puzzle.name+("   ·   试解" if d.replay else ""))
	banner(9,36,242,225,"eed1a1","aa714b")
	var ptr=d.cursor
	for i in n*2:
		var horizontal=i<n
		var j=i%n
		var row=logic.line(d.board,n,i)
		var runs=d.labels[i]
		var done=logic.runs(row)==runs
		var valid=not logic.fit(d.options[i],row).is_empty()
		var tint="b54232" if not valid else GREEN if done else BROWN
		if horizontal and j==ptr.y:r(14,org.y+j*w,org.x+n*w-14,w,"ffebb1")
		elif not horizontal and j==ptr.x:r(org.x+j*w,41,w,org.y+n*w-41,"ffebb1")
		for k in runs.size():
			var x=org.x-10-(runs.size()-1-k)*12 if horizontal else org.x+j*w+w/2
			var y=org.y+j*w+w/2+4 if horizontal else org.y-6-(runs.size()-1-k)*11
			label(str(runs[k]),x,y,10,tint,true)
	for j in n:
		for i in n:
			var x=org.x+w*i
			var y=org.y+w*j
			var content=d.board[j*n+i]
			var focus=i==ptr.x and j==ptr.y
			var ink=content=="#"
			var side=GREEN if focus and d.preview else "c95629" if focus else SIENNA
			r(x,y,w,w,side)
			var t=2 if focus else 1
			r(x+t,y+t,w-t*2,w-t*2,"214558" if ink else "ffe5b1" if focus else "f7da9d" if (i+j)%2 else "ebc488")
			if ink:
				r(x+4,y+4,w-8,w-8,"2c6171")
				r(x+4,y+3,w-8,1,"458898")
			if content=="x":
				for k in range(-3,4):
					r(x+w/2+k,y+w/2+k,2,2,SIENNA)
					r(x+w/2-k,y+w/2+k,2,2,SIENNA)
			if focus:
				for a in [x+1,x+w-4]:
					for b in [y+1,y+w-4]:r(a,b,3,3,"fff9b0")
				if d.preview:star(x+w/2,y+w/2,GOLD if ink else "27818e")
	banner(258,36,212,226,"25354c","7d8da1")
	label("拓出化石轮廓",272,57,12,GOLD)
	scenery(73,13,443,62)
	paragraph("数字是连续填格的长度。两组之间至少留一格。满足线索时数字变绿，矛盾时变红。",272,77,183,14,9,PAPER)
	label("例    2  1",272,123,9,MINT)
	for i in 5:
		r(331+15*i,112,13,13,"dfbb88")
		if i in [0,1,3]:r(332+15*i,113,11,11,"32788a")
	var instruction="左键或 E 填格，右键或 X 排除。再按同一格擦除，方向键移动。"
	paragraph(d.tip if d.tip else instruction,271,143,184,14,9,GOLD if d.tip else LIGHT)
	button(d.UNDO,"Z  撤销")
	button(d.RESET,"再次确认" if d.reset_confirm else "R  重置",d.reset_confirm)
	button(d.HINT,"F  落笔" if d.preview else "F  提示",not d.preview.is_empty())
	button(d.MARK,"笔刷 · "+("排除" if d.marking else "填格"),d.marking)
	button(d.CLOSE,"Esc  结束试解" if d.replay else "Esc  保存进度并离开")

const LIGHT="bfdded"
func prompt():
	var i=g.zone-g.db.sand.origin
	var side=g.db.d.relics[i]
	var title=""
	var lines=""
	var a=""
	var b=""
	match sand.ask:
		"wait":
			title=side.landmark+"  ·  等待"+side.condition
			lines="这里需要%s才能看清遗存。合适的时机是第 %d 天 %s，等待会推进游戏时间。"%[side.condition,sand.deadline[0],g.realm.format_time(sand.deadline[1])]
			a="等到合适时机"
			b="稍后再来"
		"strata":
			title="选择探方层位"
			lines="浅层拓本已经完成。"+("两幅图案都可试解，重玩保留原有拓本。" if sand.solved(i) else "更深的沙层还藏着一幅图。中途离开也能保留进度。")
			if not sand.solved(i):
				var reward=g.db.d.strata[i+sand.jobs.size()]
				lines+="首次完成可得%s ×%d、同行经验 +%d。"%[g.db.d.items[g.db.d.ruins[i].material].name,reward.samples,reward.xp]
			a="重温浅层"
			b="重温深层" if sand.solved(i) else "继续发掘"
		"ending":
			title="写给慢行者的信  ·  最后的驼铃"
			lines="井边的幼驼向你伸出脖子。杏姑问你，给下一位赶路的孩子留下什么呢？选择将写入手册，两条路的报酬相同。"
			a="把驼铃挂在井边"
			b="让驼队带着信"
	r(0,0,480,270,"10203797")
	banner(66,53,348,154,WASH,"db9858")
	scenery(73,i,98,99)
	fit(title,125,89,262,13,BROWN)
	paragraph(lines,88,119,302,16,10,INK)
	button(sand.LEFT,"1  "+a,sand.option==0)
	button(sand.RIGHT,"2  "+b,sand.option==1)
	button(sand.DISMISS,"Esc   暂时离开")

func reveal():
	var i=sand.revived
	var data=g.db.d.relics[i]
	var row=g.db.d.spirits[data.species]
	header("古代伙伴复原  ·  "+data.subject)
	var t=g.t-sand.reveal_at if g.ui.motion else 2.0
	banner(42,48,396,155,"202e4a","e8bc6b")
	for k in [54,46,41]:
		oval(131,122,k,k,"65e7e523")
	for j in 18:
		var dir=Vector2.from_angle(j*PI/9.0+minf(t,1.0)*2.2)
		var p=Vector2(131,122)+dir*(52+sin(t*2+j)*6)
		if j%3:star(p.x,p.y,MINT if j%2 else GOLD)
	if t<0.4:scenery(73,i,131,140)
	else:
		oval(131,154,33,6,"0d213b")
		view.creature(data.species,131,154-roundi(sin(t*2)*2),4,false,false,maxf(0,1.0-(t-0.4)*2))
	fit(row.name+"   Lv."+str(data.level),202,86,207,17,GOLD)
	fit("%03d   ·   "%g.db.form_start[data.species]+g.db.types(data.species)+"   ·   已加入"+("队伍" if g.units.size()<=g.db.rules.max_party else "仓库"),203,108,219,10,MINT)
	paragraph(g.db.notes[data.species],203,132,212,16,10,PAPER)
	button(sand.REVEAL,"E  继续")
