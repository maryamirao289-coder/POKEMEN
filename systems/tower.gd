extends RefCounted
# A trip leaves the outdoor location intact. Save the last landing separately,
# so a title reload, crash or change of slot can never strand the player here.
const MARKS={KEY_N:"N",KEY_B:"B",KEY_Z:"W",KEY_C:"A",KEY_T:"T",KEY_X:"X"}
const ECHOES=[
	"祝婆把那张没寄出的信挂在闸边。信里只有一句，平安到了，也记得听听身后。",
	"明炉把旧铜齿嵌进蜡筒。再转一次，十年前码头上送行的声音清清楚楚。",
	"柚枝把五株老树的根接在一起。井底传来的幼鲸声，已经变成一声浑厚的回答。",
	"阿澄翻到最后一页，才发现回程的船票背面，画着两头鲸。一大一小，朝着故乡。"]
const FINALE=[
	"阿澄点亮进港灯，钟声引着船队驶过浅滩。最后一艘船压低了汽笛。等那一拍过去，鲸群才穿过海峡。此后，每位领航员都随身带着一张留有空拍的海图。",
	"你吹响短哨，船队在海湾外熄灯等候。鲸群带着幼鲸先游过海峡，绕着浮标转了一圈。港口从此多了一条规矩，每到洄游季，要给海留一盏暗灯。"]
var best=0
var memories=0
var visits=0
var advanced=0
var gifts=0
var choices=[]
var ending=0
var last=-1
var spot=Vector2i.ZERO
var floor_id=0
var cursor=0
var boon=0
var page="select"
var notice=""
var title=""
var text=""
var melody=""
var sighting=-1
var after="field"
var hard=false
var tiles=[]
var pos=Vector2i.ZERO
var face=Vector2i.DOWN
var moving=false
var path=[]
var saved_face=Vector2i.DOWN
var fight=""
var wave=0
var order=[]
var via_book=false
var menu_return=false
var auto_wild=false
var wait_release=false

func row(g):return g.db.d.clockfloors[floor_id]
func chapter(g):return g.db.d.clockchapters[row(g).chapter]
func rules(g):return g.db.d.clockrules[0]
func cleared(id):return id<best
func found(id):return (memories&(1<<id))!=0
func talked(id):return (visits&(1<<id))!=0
func tuned(id):return id<choices.size() and choices[id]!=0
func elite(id):return (advanced&(1<<id))!=0
func level(g):
	var base=row(g).level
	if not hard:return base
	return mini(g.db.d.growth.size(),maxi(g.Progress.best_level(g),base)+rules(g).hard_bonus)

func gate(g,id):
	if id<0 or id>=g.db.d.clockfloors.size():return "已登顶"
	var entry=g.db.d.clockchapters[g.db.d.clockfloors[id].chapter]
	if g.badges<entry.badges:return "先取得%d枚徽章"%entry.badges
	if entry.star and not g.story.finished:return "先击败流火星龙"
	if g.db.command_limit<entry.limit_lv:return "驾驭上限需达到 Lv.%d"%entry.limit_lv
	if id>best:return "先通过第 %d 层"%(best+1)
	return ""

func serialize():
	return {"best":best,"memories":memories,"visits":visits,"advanced":advanced,"gifts":gifts,"choices":choices.duplicate(),"ending":ending,"last":last+1,"x":spot.x,"y":spot.y}

func valid(db,data):
	if not data.has("tower"):return true
	var a=data.tower
	if not a is Dictionary:return false
	for k in ["best","memories","visits","advanced","gifts","ending","last","x","y"]:
		if not a.get(k) is int or a[k]<0:return false
	var n=db.d.clockfloors.size()
	if a.best>n or a.last>mini(n,a.best+1) or a.gifts>=(1<<db.d.clockchapters.size()):return false
	if a.ending>2 or (a.ending and a.best<n):return false
	if a.advanced>=(1<<a.best) or a.visits>=(1<<mini(n,a.best+1)) or a.memories>=(1<<mini(n,a.best+1)):return false
	if not a.get("choices") is Array or a.choices.size()>n:return false
	if a.last:
		var grid=db.d.clockmaps[a.last-1].grid.split("|")
		if a.y>=grid.size() or a.x>=grid[a.y].length() or grid[a.y][a.x]=="#":return false
	for f in db.d.clockfloors:
		var mask=1<<f.id
		var section=db.d.clockchapters[f.chapter]
		if a.best>f.id and not a.visits&mask:return false
		if (a.visits&mask or a.memories&mask or a.last==f.id+1) and (data.badges<section.badges or (section.star and not data.get("finished",false))):return false
		var pick=a.choices[f.id] if f.id<a.choices.size() else 0
		if not pick is int or pick<0 or pick>3 or (pick and not (a.memories&mask)):return false
		if a.gifts&(1<<f.chapter) and not pick:return false
	return true

func restore(a):
	best=a.get("best",0)
	memories=a.get("memories",0)
	visits=a.get("visits",0)
	advanced=a.get("advanced",0)
	gifts=a.get("gifts",0)
	ending=a.get("ending",0)
	choices=a.get("choices",[]).duplicate()
	last=a.get("last",0)-1
	spot=Vector2i(a.get("x",0),a.get("y",0))
	menu_return=false
	page="select"
	fight=""
	path=[]
	tiles=[]
	moving=false
	auto_wild=false
	hard=false

func open(g,target=-1):
	g.guide.stop()
	g.ui.cancel()
	g.Progress.sync_command(g)
	saved_face=g.face
	g.mode="tower"
	g.moving=false
	g.note=""
	g.delay=0
	via_book=target>=0
	cursor=target if via_book else mini(best,g.db.d.clockfloors.size()-1)
	if not via_book and cursor>0 and gate(g,cursor):cursor-=1
	choose(g,cursor)
	auto_wild=via_book

func choose(g,id):
	cursor=wrapi(id,0,g.db.d.clockfloors.size())
	floor_id=cursor
	hard=false
	path=[]
	moving=false
	auto_wild=false
	page="select"
	notice=gate(g,cursor)
	if not notice and last==cursor:notice="已记录上次落脚点，确认后继续"
	g.moving=false

func leave(g):
	menu_return=false
	g.face=saved_face
	g.moving=false
	g.ui.wait_release=true
	path=[]
	fight=""
	if via_book:
		g.mode="dex"
		g.note=""
		g.save_game()
	else:g.leave("回声钟塔 · 已通过 %d 层    F 再次出发"%best)

func write(g):
	last=floor_id
	spot=pos
	if not g.save_game():notice="保存失败，请检查磁盘后按 F5 重试"
func show(heading,lines,next="field"):
	page="message"
	title=heading
	text=lines
	after=next
	path=[]
func find(mark):
	for y in tiles.size():
		var x=tiles[y].find(mark)
		if x>=0:return Vector2i(x,y)
	return Vector2i(-1,-1)
func enter(g):
	var reason=gate(g,cursor)
	if reason:notice=reason;return
	if via_book:g.panels.pending="";g.panels.history=[]
	via_book=false
	floor_id=cursor
	tiles=Array(g.db.d.clockmaps[floor_id].grid.split("|"))
	pos=spot if last==cursor else find("S")
	face=Vector2i.UP
	g.face=face
	boon=choices[cursor] if tuned(cursor) else 0
	notice=""
	hard=false
	page="field"
	wait_release=true
	write(g)
	g.audio.cue(g,"hop")
	if auto_wild:
		auto_wild=false
		walk_to(g,find("W"))
	elif not talked(cursor) and cursor%5==0:show(chapter(g).name,chapter(g).intro)

func can_walk(p):
	return p.y>=0 and p.y<tiles.size() and p.x>=0 and p.x<tiles[p.y].length() and tiles[p.y][p.x]!="#"
func walk_to(g,dest):
	path=[]
	if dest==pos:interact(g);return
	if not can_walk(dest):notice="此处无法落脚";return
	var todo=[pos]
	var parent={pos:pos}
	for p in todo:
		if p==dest:break
		for dir in g.realm.DIRS:
			var next=p+dir
			if can_walk(next) and not parent.has(next):
				parent[next]=p
				todo.append(next)
	if not parent.has(dest):notice="没有可走的路";return
	while dest!=pos:
		path.push_front(dest)
		dest=parent[dest]
	notice=""
func step(g,dir):
	face=dir
	g.face=dir
	if not can_walk(pos+dir):return
	pos+=dir
	g.Nursery.walk(g)
	g.moving=true
	moving=true
	notice=""
	g.delay=g.db.d.exploration[0].step_ms/1000.0
func tick(g):
	if g.delay>0:return
	moving=false
	g.moving=false
	if page!="field":return
	if path:
		step(g,path.pop_front()-pos)
		if not path and tiles[pos.y][pos.x]!=".":
			moving=false
			g.moving=false
			interact(g)
		return
	if not g.is_processing_input():return
	for pair in [[KEY_UP,KEY_W,Vector2i.UP],[KEY_DOWN,KEY_S,Vector2i.DOWN],[KEY_LEFT,KEY_A,Vector2i.LEFT],[KEY_RIGHT,KEY_D,Vector2i.RIGHT]]:
		if Input.is_key_pressed(pair[0]) or Input.is_key_pressed(pair[1]):
			if not wait_release:step(g,pair[2])
			return
	wait_release=false

func interact(g):
	var r=row(g)
	var flag=1<<floor_id
	var mark=tiles[pos.y][pos.x]
	path=[]
	notice=""
	match mark:
		"S":write(g);leave(g)
		"N":
			visits|=flag
			show(r.npc,r.script)
			if ending and floor_id==g.db.d.clockfloors.size()-1:show("回港以后",FINALE[ending-1])
			write(g)
		"B":
			memories|=flag
			g.audio.cue(g,"chime")
			show("遗物 · "+r.name,r.clue+"\n铜片记着钟谱  "+r.pattern+"。到共鸣台敲响它。")
			write(g)
		"A":
			if not found(floor_id):show("沉默的铜钟","钟槌旁留着一块空缺。先去寻找本层遗物，读出铜片上的钟谱。");return
			melody=""
			page="boon" if tuned(floor_id) else "tune"
		"W":
			sighting=-1
			page="wild"
		"T":
			if not talked(floor_id):show("守层人的约定","先与"+r.npc+"交谈，听听这一层发生的事。按 N 可以前往。");return
			page="fight"
			hard=cleared(floor_id) and not elite(floor_id)
		"X":
			if not cleared(floor_id):show("门闩还没打开","先与守层人交谈，再击败守卫。按 N 前往交谈，T 前往对战。");return
			var next=floor_id+1
			if next>=g.db.d.clockfloors.size():
				if not ending:page="ending"
				else:show("回声之巅",FINALE[ending-1],"select")
			elif gate(g,next):show("下一章 · "+g.db.d.clockchapters[g.db.d.clockfloors[next].chapter].name,chapter(g).ending+"\n"+gate(g,next)+"，再来开启上行梯。","select")
			else:
				choose(g,next)
				enter(g)
		_:notice="站在标记上按 E，或点击目标自动前往"

func grant_boon(g,pick):
	while choices.size()<=floor_id:choices.append(0)
	choices[floor_id]=pick
	boon=pick
	page="field"
	notice=["","首发获得护盾","全队额外起始能量","胜利后回复在场队员体力"][pick]+" · 守卫战生效"
	var c=row(g).chapter
	if not gifts&(1<<c) and g.db.d.clockfloors.all(func(f):return f.chapter!=c or tuned(f.id)):
		gifts|=1<<c
		var cfg=rules(g)
		g.coins+=cfg.side_coins
		var extra=g.Inventory.receive(g,cfg.side_item,cfg.side_amount)
		show("旧航线手记 · "+chapter(g).name,ECHOES[c]+"\n获得 %d 金币、%s ×%d"%[cfg.side_coins,g.db.d.items[cfg.side_item].name,cfg.side_amount]+extra)
	g.audio.cue(g,"chime")
	write(g)

func guards(g):
	return Array(row(g).roster.split("|")).map(func(s):return int(s))

func begin(g,kind):
	if gate(g,floor_id) or fight:return
	if not g.lead().hp and not g.cycle():
		notice="同行伙伴都已倒下，请先回港休整"
		return
	fight=kind
	page="field"
	wave=0
	path=[]
	write(g)
	if kind=="guard":
		order=guards(g)
		g.encounter(order[0],level(g))
	else:
		var e=g.db.weighted(g.db.clock_pool[floor_id])
		g.encounter(e.species,randi_range(e.low,e.high))

func supplies(g):
	return rules(g).elite_supplies if hard else rules(g).supplies
func supplies_left(g):
	return maxi(0,supplies(g)-g.used_items.values().reduce(func(total,n):return total+n,0))
func start_wave(g):
	var f=row(g)
	g.stage=Vector2i(chapter(g).scene,2 if f.chapter==3 else 0)
	g.climate=f.weather
	g.enemy.sky=f.weather
	for u in g.party():
		u.sky=f.weather
		if wave or fight!="guard":continue
		u.energy=mini(g.db.rules.energy_max,g.db.rules.start+(rules(g).charges if boon==2 else 0))
		if boon==1 and u.uid==g.lead().uid:u.barrier=true
	if fight=="guard":g.note=f.npc+" 派出了 "+g.db.title(g.enemy)+"   %d / %d"%[wave+1,order.size()]

func finish(g,won,caught=false):
	var f=row(g)
	if won and fight=="guard" and wave+1<order.size():
		wave+=1
		g.encounter(order[wave],level(g))
		return
	var result=""
	var next="field"
	var label="钟塔 · "+f.name
	if won:
		g.records.wins+=1
		if fight=="wild":
			if caught:
				var v=g.enemy
				v.uid=g.next_uid
				g.next_uid+=1
				g.db.recruit(v)
				g.units.append(v)
				g.records.catches+=1
				g.records.observe(g,v,true)
				label="结缘 · "+g.db.title(v)
				result="原等级 %d · 出战等级 %d\n%s"%[v.lv,g.db.battle_level(v),"同行已满，伙伴已进入仓库。" if g.units.size()>g.db.rules.max_party else "新伙伴已加入同行队伍。"]
			else:result="野生伙伴回到了栖息地。塔中调查只记录图鉴，守卫首胜才会发放经验。"
		else:
			if boon==3:
				for u in g.party():
					var hp=g.db.stat(u,0)
					if u.hp:u.hp=mini(hp,u.hp+ceili(hp*rules(g).restore/100.0))
			if not cleared(floor_id):
				best+=1
				g.coins+=f.coins
				var extra=g.Inventory.receive(g,f.item,f.amount)
				var changes=g.Progress.grant_xp(g,f.xp)
				result=f.reply+"\n首胜  %d 金币 · %s ×%d · %d 经验"%[f.coins,g.db.d.items[f.item].name,f.amount,f.xp]+extra
				if changes:result+=" · %d 位升级，K 配招"%changes.size()
				if best==g.db.d.clockfloors.size():next="ending"
			elif hard and not elite(floor_id):
				advanced|=1<<floor_id
				result="留下金色钟印，进阶挑战完成。\n本层已领取首胜奖励。"
			else:result="切磋结束。本层首胜已领，继续向上或去别处调查吧。"
	else:
		if g.party().all(func(u):return u.hp<=0):
			g.heal()
			pos=find("S")
			result="守层人把你送回本层入口，同行伙伴已恢复。遗物和通关记录均保留。试试先调响共鸣台。"
		else:result="已离开战斗，未完成的挑战下次从第一位对手开始。"
	for u in g.party():g.db.reset(u)
	g.picker=""
	g.mode="tower"
	g.moving=false
	g.flee_confirm=false
	g.delay=0.16
	g.note=""
	g.inspect_turn=false
	fight=""
	wave=0
	show(label,result,next)
	write(g)

func input(g,e):
	var k=0
	if e is InputEventKey and e.pressed and not e.echo:k=e.keycode
	elif e is InputEventMouseButton and e.pressed:
		match e.button_index:
			MOUSE_BUTTON_RIGHT:k=KEY_ESCAPE
			MOUSE_BUTTON_WHEEL_UP:k=KEY_UP
			MOUSE_BUTTON_WHEEL_DOWN:k=KEY_DOWN
			MOUSE_BUTTON_LEFT:
				var ui=g.canvas.tower_ui
				k=ui.hit(e.position)
				if not k and page=="field":
					var mark=ui.world.mark_at(e.position)
					if mark.x>=0:walk_to(g,mark);return
					for y in tiles.size():
						for x in tiles[y].length():
							var p=Vector2i(x,y)
							if ui.world.cell(p).has_point(e.position):walk_to(g,p);return
	if not k:return
	var ok=k in [KEY_ENTER,KEY_E,KEY_SPACE,KEY_KP_ENTER]
	var digit=k-KEY_0 if k>=KEY_1 and k<=KEY_5 else k-KEY_KP_0 if k>=KEY_KP_1 and k<=KEY_KP_5 else 0
	var x=int(k in [KEY_D,KEY_RIGHT,KEY_PAGEDOWN])-int(k in [KEY_A,KEY_LEFT,KEY_PAGEUP])
	var y=int(k in [KEY_S,KEY_DOWN])-int(k in [KEY_W,KEY_UP])
	if k==KEY_F5:
		if page=="select":g.save_game()
		else:write(g)
		notice="已保存" if not g.save_error else "保存失败"
		return
	if page=="select":
		if k in [KEY_ESCAPE,KEY_F]:leave(g)
		elif digit:choose(g,cursor/5*5+digit-1)
		elif x or y:choose(g,cursor+x*5+y)
		elif ok:enter(g)
		return
	if page=="message":
		if ok or k==KEY_ESCAPE:
			if after=="select":choose(g,floor_id)
			else:page=after
			wait_release=true
		return
	if k==KEY_ESCAPE:
		if path:path=[];return
		if page=="field":
			write(g)
			choose(g,floor_id)
		else:page="field"
		wait_release=true
		return
	if page in ["field","fight"] and k in [KEY_Q,KEY_H,KEY_K]:
		path=[]
		menu_return=true
		g.menu({KEY_Q:"team",KEY_H:"bag",KEY_K:"skills"}[k])
		return
	match page:
		"field":
			if MARKS.has(k):walk_to(g,find(MARKS[k]))
			elif ok:interact(g)
			elif x or y:
				path=[]
				if g.delay<=0:step(g,Vector2i(x,y))
		"fight":
			if k==KEY_F:g.prep.open(g)
			elif k==KEY_R and cleared(floor_id):hard=not hard
			elif ok:begin(g,"guard")
		"wild":
			if digit:sighting=digit-1
			elif x or y:sighting=wrapi(sighting+x+y,0,g.db.clock_pool[floor_id].size()) if sighting>=0 else 0
			elif ok:begin(g,"wild")
		"tune":
			if digit in [1,2,3]:
				melody+=str(digit)
				var cfg=rules(g)
				g.beep([cfg.low_note,cfg.mid_note,cfg.high_note][digit-1])
				if melody.length()==rules(g).notes:
					if melody==row(g).pattern:notice="";page="boon"
					else:melody="";notice="再听一遍，按谱从左到右敲击"
		"boon":
			if digit in [1,2,3]:grant_boon(g,digit)
		"ending":
			if not ending and digit in [1,2]:
				ending=digit
				g.audio.cue(g,"chime")
				show("回声钟塔 · "+["引船灯","鲸回湾"][digit-1],FINALE[digit-1],"select")
				write(g)
