extends "res://view/painter.gd"
const Menu=preload("res://systems/league_menu.gd")
const BG="111f37"
const MID="213958"
const DIM="92b3cb"
const LIGHT="c7e7f5"
const SIDES=["67d6fc","ff9378"]
const BUTTON="2c4767"
const PALE="fff3d8"
var s:
	get:return g.league
var db:
	get:return g.db
var rules:
	get:return s.rules
var time:
	get:return g.t if g.ui.motion else 0.0

func art(index,x,y,w,h):
	var path="res://assets/panoramas/scene-%02d.png"%index
	if not path in g.sprite_cache:g.sprite_cache[path]=load(path)
	view.draw_texture_rect(g.sprite_cache[path],Rect2(x,y,w,h),false)

func backdrop(id=53):
	r(0,0,480,270,BG)
	art(id,0,0,480,176)
	for i in 12:r(0,95+i*7,480,8,Color(BG,0.05+0.08*i))
	r(0,0,480,270,"0c172d8c")
	for i in 19:
		var x=roundi(fposmod(i*99+time*7,480))
		var y=roundi(fposmod(i*13-time*4,267))
		if sin(time*2+i)>0.6:star(x,y,"ffd573")

func head(title,info=""):
	r(0,0,480,29,"111f37")
	r(0,28,480,1,"426183")
	r(0,27,154,2,"dfa957")
	scenery(75,3,16,26)
	label(title,34,19,12,PALE)
	if s.web() and s.net.snapshot:fit(info,302,18,166,9,LIGHT,true)
	else:fit(info,360,18,225,9,LIGHT,true)

func plain(rect,key,caption,positive=false):
	var x=rect.position.x
	var y=rect.position.y
	var w=rect.size.x
	var h=rect.size.y
	var sel=key==s.focus
	banner(x,y,w,h,GOLD if sel else "257668" if positive else BUTTON,"fff2ae" if sel else "6ce0b6" if positive else "527293")
	fit(caption,x+w/2,y+int(h/2)+4,w-8,10,INK if sel else PALE,true)

func mon(row,x,y,scale=0.4):
	var form=db.dex[row.form-1]
	thumbnail(form.family,x,y,scale,form.advanced)

func name_of(row):
	return db.dex[row.form-1].name

func gear_name(id):
	return "空装备" if id<0 else db.d.items[id].name

func item_texture(id,x,y):
	if id<0:
		star(x,y-9,DIM)
		return
	var item=db.d.items[id]
	scenery(item.sheet,item.icon,x,y)

func rule_text():
	return "%s   ·   %s   ·   %s   ·   %s"%[rules.size_text(),rules.CLASSES[rules.format],"三局制" if rules.series==3 else "单局","共享池" if s.draft() else "自由池"]

func weather():
	return (rules.sky()+"  "+db.skies[rules.sky()].element+"招 +%d%%"%(db.skies[rules.sky()].percent-100)) if rules.sky() else "无天气加成"

func status_line(u):
	var traits=[]
	if u.state:traits.append({"灼":"灼伤","眠":"睡眠","毒":"中毒","缓":"迟缓","麻":"麻痹","弱":"虚弱","破":"破防"}.get(u.state,u.state)+str(u.left))
	if u.buff:traits.append(("强攻" if u.buff=="强" else "加速")+str(u.duration))
	if u.barrier:traits.append("盾")
	if u.mark:traits.append(u.mark+"印")
	if u.pass_guard:traits.append("传盾")
	if u.fresh:traits.append("新登场")
	return " ".join(traits)

func hpbar(u,x,y,w):
	var ratio=float(u.hp)/db.stat(u,0)
	meter(x,y,w,5,ratio,"08172b","57e1a1" if ratio>0.45 else "ffd66e" if ratio>0.2 else "ff8669")

func move_card(rect,key,move_number,unit,other=null):
	var pos=rect.position
	var m=db.d.skills[unit.moves[move_number]]
	var on=key==s.focus
	var low=other!=null and not s.fight.legal(s.side,s.ringing*s.Match.RING+move_number)
	if other and s.ringing in [1,2]:
		unit=unit.duplicate()
		if s.ringing==1:unit.energy=mini(db.rules.energy_max,unit.energy+db.d.cadence[0].energy)
		else:unit.state=""
	var ink=INK if on else DIM if low else PALE
	var muted="526675" if on else DIM if low else LIGHT
	var power=g.Combat.damage(db,unit,other,m) if other else 0
	banner(pos.x,pos.y,rect.size.x,rect.size.y,GOLD if on else "1d3046" if low else BUTTON,"fff1ae" if on else "537596")
	r(pos.x+2,pos.y+3,3,rect.size.y-6,type_color(m.element))
	chip(str(move_number+1),pos.x+8,pos.y+4,13,"183149" if on else "13273b",PALE,8)
	fit(m.name,pos.x+25,pos.y+14,76,10,ink)
	right("%d 能"%m.cost,pos.x+rect.size.x-9,pos.y+14,9,ink if on else "ff9870" if low else MINT)
	var suffix="伤 %d"%power if other else "威 %d"%m.power
	fit("%s%s   %s   命中 %d%%   先制%d"%[m.element,m.kind,suffix,m.accuracy,m.priority],pos.x+9,pos.y+rect.size.y-6,rect.size.x-15,8,muted)
