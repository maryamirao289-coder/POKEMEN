extends "res://view/painter.gd"
const Layout=preload("res://view/layout.gd")
var time:
	get:return g.t if g.ui.motion else 0.0

func cloud(x,y,size):
	var white="fff7d6"
	var shadow="f9dfc2"
	for segment in [[-12,0,14,4],[2,-5,13,10],[13,-3,11,7],[23,0,12,4]]:
		var px=x+int(segment[0]*size)
		var py=y+int(segment[1]*size)
		var a=maxi(1,roundi(segment[2]*size))
		var b=maxi(1,roundi(segment[3]*size))
		oval(px,py,a,b,shadow)
		oval(px-1,py-2,a,maxi(1,b-1),white)
	r(x-25*size,y,55*size,2,white)
	r(x+29*size,y,16*size,1,white)
	r(x-36*size,y+2,14*size,1,white)

func coast():
	# Multiplane sky, terraced hills and shallow water. All coordinates snap
	# to integer pixels so the horizon and its reflection stay in phase.
	for i in 47:
		var f=i/46.0
		var sky=Color("249cad").lerp(Color("7cd6d2"),f*1.7) if f<0.58 else Color("7cd6d2").lerp(Color("ffe7ad"),(f-0.58)/0.42)
		r(0,i*3,480,3,sky)
	oval(47,108,32,32,"fff6d033")
	oval(47,108,25,25,"ffecb1")
	oval(47,108,22,22,"fffbce")
	for i in 9:
		var x=fposmod(i*148+time*(2+i%3),650)-66
		var y=20+i*47%95
		cloud(x,y,[0.68,1.0,1.35][i%3])
	for i in 24:
		var y=107+i*17%29
		r(i*61%480,y,11+i%5*6,1,"ffedbd")
	for i in 161:
		var x=i*3
		var y=roundi(119+sin(i*0.24)*6+sin(i*0.085)*9+sin(i*0.73)*1.3)
		r(x,y,3,145-y,"79bcb2")
		y=roundi(126+sin(i*0.19+1)*6+sin(i*0.11-1)*4)
		r(x,y,3,145-y,"499ba2")
		if i%3:r(x,y+2,2,2,"68b8a7")
	for i in 8:
		var x=fposmod(105+i*19+time*(3+i%2),530)-22
		var y=91+i*13%24+roundi(sin(i+time*0.92)*2.0)
		var h=roundi(sin(time*4+i))
		r(x-3,y+h-1,2,1,"397286")
		r(x+1,y+h-1,2,1,"397286")
		r(x-1,y,2,1,"397286")
	for i in 45:
		r(0,139+i*3,480,3,Color("2b86a2").lerp(Color("2fc1ba"),i/44.0))
	r(0,139,480,2,"87d7cb")
	for i in 195:
		var y=i*89%124+142
		var x=fposmod(i*97+time*(1+i%4),502)-19
		r(x,y,3+roundi((sin(time+i)*0.5+0.5)*10),1,"85e0cf" if i%3 else "266f96")
	for i in 24:
		var w=8+roundi(sin(time*2+i)*6)+i%4*3
		r(44-w/2+roundi(sin(time+i*12)*9),142+i*2,w,1,"ffeda1" if i%3 else "ffb770")
	for i in 22:
		if sin(i*33+time*2)>0.5:star(3+i*53%459,145+i*73%42,"ffeeb2")

func pine(x,y,h):
	r(x-1,y-h,2,h,"384b55")
	for i in 3:
		var a=roundi(h*0.23)+i
		for j in a:
			r(x-j,y-h+i*int(h*0.22)+j,2*j+1,2,["387d76","2b6a65","245664"][i])
			if j%2==0:r(x-j,y-h+i*int(h*0.22)+j,j+1,1,"75a765")

func lighthouse(x,y):
	# The same painted tower appears on the bay chart and on the title shore.
	oval(x+5,y+5,63,4,"236385")
	oval(x+5,y+2,58,6,"246479")
	for i in 16:
		var h=3+(i*19)%5
		r(x-42+i*6,y-h,7,h+3,["4c6071","485271","68737c"][i%3])
		r(x-42+i*6,y-h-1,8,3,"6e9b62")
		r(x-42+i*6,y-h-2,8,1,"dbcf80")
	for i in [-34,-27,-16,16,29,37,42]:
		pine(x+i,y-5,12+posmod(i*17,9))
	for i in range(10):
		var w=7+i/2
		r(x-w-1,y-45+i*4,w*2+3,5,"673e4d")
		r(x-w,y-45+i*4,w*2+1,4,"ed6043" if i in [2,3,7,8] else "fff4ca")
		r(x+2,y-45+i*4,w-1,4,"aa3a41" if i in [2,3,7,8] else "c69373")
		r(x-w+1,y-45+i*4,2,4,"ffbc69" if i in [2,3,7,8] else "fffde0")
	for i in 3:
		r(x-3,y-41+i*12,4,6,"9b5e50")
		r(x-2,y-40+i*12,3,4,"375869")
	r(x-3,y-12,6,7,"693b4b")
	r(x-2,y-11,3,6,"bd644c")
	r(x-13,y-48,27,3,"483849")
	r(x-12,y-48,24,1,"c98650")
	for i in 7:r(x-12+i*4,y-51,1,4,"584052")
	r(x-12,y-52,25,1,"63434d")
	r(x-7,y-58,15,10,"573b53")
	r(x-5,y-57,11,8,"ffc860")
	r(x-1,y-57,2,9,"b05a4e")
	r(x-4,y-55,2,5,"fffad8")
	for i in 8:
		r(x-i-1,y-66+i,i*2+3,1,"a93c42")
		r(x-i,y-66+i,i+1,1,"fa6e47")
	r(x-10,y-59,21,2,"673b49")
	r(x-1,y-73,2,8,"583f4f")
	r(x+1,y-73,8,3,"ef5845")
	r(x+5,y-72+roundi(sin(time*3)),6,2,"ff7856")
	if cos(time*1.8)>0.12:
		for size in [8,5,3]:oval(x-4,y-53,size,size,"ffe49b37")
		star(x-4,y-53,"ffffd1")
	for i in 14:
		r(x-38+i*6,y+4+i*7%4,2+i%4,1,"93e2c9")

func sail(x,y):
	y+=roundi(sin(time*1.7+x)*1.4)
	oval(x,y+4,12,2,"29617a")
	r(x-1,y-20,1,22,"415564")
	r(x,y-20,6,2,"e85849")
	for i in 14:
		r(x+1,y-16+i,1+i/2,1,"fff8d2" if i<10 else "f47550")
		r(x-2-i/2,y-15+i,1+i/2,1,"fff0ad")
	for j in 4:r(x-11+j,y+j,22-j*2,1,["ffd984","b84c40","7b4143","4d3344"][j])
	for i in 4:r(x-9+i*5,y+6+i%2*2,4,1,"89e3d1")

func meadow():
	for i in 161:
		var y=roundi(194+4*sin(i*0.23)+3*sin(i*0.42)+clampf(i-66,0,26)*0.68)
		r(i*3,y,3,272-y,"316e5d")
		r(i*3,y+2,3,270-y,"71aa59")
		r(i*3,y+3,3,264-y,"bcd765")
		r(i*3,y+11,3,262-y,"92c759")
	for i in 356:
		var x=i*83%480
		var y=213+i*37%55
		r(x,y,1+i%4,1,["73b557","c4db62","b9df72","7dbe46"][i%4])
	for i in range(81):
		var x=i*6
		var y=255+roundi(9*sin(i*0.3))-maxi(0,6-mini(i,80-i))*4
		oval(x,y,7,10,"428e57")
		oval(x+2,y+4,8,9,"326c55")
		r(x-3,y-9,6,2,"8dc058")
		r(x-3,y-6,2,2,"bada62")
		r(x,y+6,7,39,"275957")
	for i in 28:
		var x=i*23%235
		var y=230+i*7%24
		if x>207:y+=6
		var d=roundi(sin(time*2+i*7))
		r(x,y-3,1,6,"448d51")
		r(x+1,y-1,3,1,"589747")
		r(x+d-2,y-4,5,2,["fff4b6","fd8171","ffe084"][i%3])
		r(x+d-1,y-5,3,4,["fff4b6","ffc1a0","ffd540"][i%3])
		r(x+d,y-4,1,1,"e88845")
	companions(false)

func companions(river):
	for i in 3:
		var x=43+i*73
		var y=(243 if river else 218)+i%2*6
		oval(x,y,25,5,"36674080" if river else "69a551")
		oval(x,y,19,3,"2549589a" if river else "477c50")
		view.creature(g.starters[i],x,y+roundi(sin(time*1.8+i*2)*2),4)
	for i in 12:
		var x=fmod(time*(4+i%4)+i*73,230)
		var y=179+sin(i+time*1.5)*9+i*31%52
		if cos(time*3+i)>0.34:r(x,y,2,2,"fffeca")

func logo():
	for y in [-2,0,2]:
		for x in [-2,0,2]:
			label("星 灵 物 语",122+x,48+y,30,"1b3e55",true)
	label("星 灵 物 语",122,49,30,"d0834a",true)
	label("星 灵 物 语",122,46,30,"fff4bc",true)
	for pos in [[30,19],[212,37],[53,57],[188,16]]:
		var x=pos[0]
		var y=pos[1]+roundi(sin(time*1.8+x)*2)
		r(x-3,y-1,7,3,"236173")
		r(x-1,y-3,3,7,"236173")
		star(x,y,"ffc955")
	for i in 10:
		r(44+i/2,64+i,156-i,1,"ee7954" if i<7 else "c85442")
	banner(60,58,124,22,"204960","e0ac55")
	label("洄  声  水  道",122,73,11,"ffefbd",true)
	for x in [71,172]:star(x,69,"ffcc53")

func knot(x,y):
	r(x-5,y-1,11,3,"c08754")
	r(x-1,y-5,3,11,"c08754")
	r(x-3,y-3,7,7,"ffe291")
	r(x-1,y-1,3,3,"d87549")

func menu():
	banner(246,61,218,192,"152942","e8b873")
	r(251,66,208,1,"48627e")
	knot(252,67)
	knot(457,67)
	if not g.units.is_empty():
		var place=g.guide.place(g,g.guide.node(g))
		fit("%s    %s Lv.%d    %s"%[place,g.db.title(g.lead()),g.lead().lv,g.records.clock_text()],355,80,190,9,"bce8e0",true)
	else:label("风铃湾    ·    一段新的旅程",355,80,9,"cce6ea",true)
	var names=["继续游戏","新游戏","读取存档","设置","星铃竞技场"]
	if g.ui.confirm:names[1]="确认新游戏"
	for i in 5:
		var rect=Layout.title(i)
		var x=rect.position.x
		var y=rect.position.y
		var sel=g.choice==i
		var disabled=i==0 and g.units.is_empty()
		var bg=("ffbd6a" if g.ui.confirm else "ffda82") if sel else "2b4059" if disabled else "783e58" if i==4 else "305470"
		banner(x,y,190,26,bg,"fff1b6" if sel else "e69869" if i==4 else "53788e")
		if sel:
			var pulse=roundi(sin(time*5))
			for j in 5:r(x+11+j+pulse,y+8+j,1,10-j*2,INK)
			star(x+175,y+12,"e88e3e")
		if i==4:
			keycap("P",x+24,y+16,14)
			if not sel:chip("PvP",x+147,y+6,27,"f9c373",INK)
		label(names[i],355,y+17,11,INK if sel else "92aeba" if disabled else "fff5dc",true)
	var foot="↑ ↓ 选择    Enter 确认    F11 全屏"
	if g.choice==4:foot="自由配队  ·  同机双人  ·  局域网"
	if g.note:foot=g.note
	fit(foot,355,244,202,9,"ffab85" if g.ui.confirm else "c4e3dc",true)

func options():
	banner(240,11,224,248,"1a344a","7eb4af")
	label("游戏设置",352,34,14,GOLD,true)
	tile_button(Layout.AUDIO_BUTTON,"R 音量与唱片架" if not g.audio.output_issue else "R 音频 · "+g.audio.output_issue)
	tile_button(Layout.STYLE_BUTTON,"C 切换 · "+g.ui.THEMES[(g.ui.theme+1)%g.ui.THEMES.size()])
	var names=["背景音乐","战斗演出","操作音效","动态效果","近处路牌","窗口显示","返回"]
	var values=["关" if g.realm.muted else "开",str(g.ui.battle_speed).trim_suffix(".0")+" 倍","开" if g.ui.effects else "关","标准" if g.ui.motion else "减弱","开" if g.ui.markers else "关","全屏" if g.ui.full else "窗口","Esc"]
	for i in names.size():
		var rect=Layout.option(i)
		var x=rect.position.x
		var y=rect.position.y
		var sel=i==g.choice
		if sel:box(x,y,204,24,GOLD)
		else:r(x+3,y+1,198,22,"2e5066")
		label(names[i],x+12,y+16,10,INK if sel else PAPER)
		right(values[i],x+190,y+16,10,INK if sel else MINT)
	var hint="T  保存并回到标题" if g.ui.origin=="map" else "Esc  返回标题"
	fit(g.note if g.note else hint,352,247,196,9,GOLD if g.note else PAPER,true)

const BAY=preload("res://assets/panoramas/scene-27.png")
const VALLEY=preload("res://assets/panoramas/title-monsoon.png")
const AURORA=preload("res://assets/panoramas/title-aurora.png")
const DESERT=preload("res://assets/panoramas/title-sand.png")
const MILL=preload("res://assets/panoramas/title-river.png")

# The wheel has an oval side profile. Clip its spokes to the inner rim and
# the fixed stone support, so the moving water stays in front of the mill.
func watermill():
	view.draw_texture(MILL,Vector2.ZERO)
	var phase=time*0.58
	for dy in range(-24,23):
		var dx=roundi(17*sqrt(1.0-dy*dy/625.0))
		var y=167+dy
		if y<173:r(109-dx,y,dx*2+1,1,"492736")
		else:
			if dx>8:r(109-dx,y,dx-8,1,"492736")
			if dx>14:r(123,y,dx-14,1,"492736")
	for spoke in 10:
		var a=spoke*TAU/10-phase
		var dir=Vector2(0.68*cos(a),sin(a))
		for layer in 2:
			for d in range(3,26):
				var x=109+roundi(d*dir.x)
				var y=167+roundi(d*dir.y)
				if y>=172 and x>=100 and x<=122:continue
				if not layer:r(x-1,y-1,3,3,"884128")
				else:r(x,y-1,1,2,"ef9e43")
	oval(110,167,6,6,"69311f")
	oval(111,166,5,5,"e48232")
	oval(112,165,4,4,"ffbc52")
	r(112,164,3,4,"814430")
	r(113,165,2,2,"e4813c")
	for i in 16:
		var y=posmod(i*41+int(time*57),57)+137
		var x=81+maxi(0,151-y)*2/3+i%6
		r(x,y,1,3,"d9ffff" if i%2 else "70e4ef")
	for i in 9:
		var t=fposmod(i*0.41+time*1.83,1.0)
		r(82+roundi((i-4)*t*3),194-roundi(sin(t*PI)*(i%4+3)),2,2,"fbffff")
	for i in 26:
		var x=94+i*37%146+roundi(sin(time+i)*3)
		var y=193+i*11%32
		if sin(time*2+i*21)>0.16:r(x,y,4+i%5,1,"fffac3aa" if x in range(171,196) else "c2fff59a")
		if sin(time*3+i*11)>0.89:star(x,y,"ffed99" if i%2 else "ddffff")
	for i in 11:
		var age=fposmod(time*0.14+i*0.17,1.0)
		var x=roundi(17+i*43%227+age*66+5*sin(i+time*1.8))
		var y=roundi(70+age*147+i%4*8)
		if y<93 and x>65:continue
		r(x,y,2,1,"f76891")
		r(x+int(sin(i+time*3)>0),y-1,2,1,"ffd2dd")

func dawn():
	# Face the village towards the starters. The menu occupies the open bay.
	view.draw_texture_rect(BAY,Rect2(-13,-4,-693,275),false)
	for i in 3:
		var x=144+roundi(fposmod(time*3+i*9,93))
		var y=97+roundi(3*sin(time*0.7+i*3))+i*4
		var f=roundi(1.6*sin(time*4.5+i*2.1))
		r(x-2,y,4,1,"653e60")
		r(x-4,y+f,2,1,"653e60")
		r(x+2,y+f,2,1,"653e60")
		if absi(f)==2:r(x-3,y+f/2,6,1,"653e60")

const DIAL=["背景音乐","操作音效","环境音"]
var cover_id=-1
var cover
func tile_button(rect,text_value,active=false):
	var hover=rect.has_point(g.ui.pointer)
	var bg=GOLD if active or hover else "30596c"
	var color=INK if active or hover else PAPER
	banner(rect.position.x,rect.position.y,rect.size.x,rect.size.y,bg,"ffe68d" if active or hover else "478996")
	fit(text_value,rect.get_center().x,rect.get_center().y+3,rect.size.x-5,9,color,true)

# A few animated clusters sit on the cascade, warm lanterns and water.
# The title can also sit behind the options and starting partner cards.
func bamboo_morning():
	view.draw_texture(VALLEY,Vector2.ZERO)
	for i in 21:
		var phase=fposmod(i*0.31+time*(0.64+0.07*(i%4)),1.0)
		var x=roundi(129+(i*7)%14+8*phase)
		var y=76+roundi(phase*53)
		r(x,y,1,2+i%4,"e1ffff9c")
		if i%4==0:r(x+1,y+2,1,1,"f8ffffac")
	for i in 26:
		var x=158+(i*31)%75+roundi(2*sin(time*1.3+i))
		var y=178+(i*7)%10
		if x>222:y+=14
		if sin(time*2.4+i)>0.1:r(x,y,3+i%5,1,"ffefaccc" if i%2 else "cbffffac")
	for point in [Vector2(52,128),Vector2(93,134)]:
		var glow=sin(time*1.5+point.x)
		oval(point.x,point.y,12+roundi(2*glow),12,"ffba5818")
		if glow>0:star(point.x-1,point.y-1,"fff3b7")
	for i in 14:
		var k=time*(0.046+0.008*(i%5))+i*0.372
		var t=fposmod(k,1)
		var x=roundi(-35+(i*83)%242+98*t+13*sin(t*17+i))
		var y=roundi(-7+t*213+4*sin(t*24+i))
		var side=1 if cos(k*31)>0 else -1
		r(x,y,3,1,"517849")
		r(x+side,y-1,3,1,"c5db58" if i%3 else "f3a54c")
		r(x+2*side,y-2,2,1,"f8e185")
	if g.mode!="title":return
	for d in [Vector2(-2,0),Vector2(2,0),Vector2(0,-2),Vector2(0,2)]:
		label("星 灵 物 语",355+d.x,35+d.y,29,"133a46",true)
	label("星 灵 物 语",355,37,29,"ad5b38",true)
	label("星 灵 物 语",355,34,29,"fff5bf",true)
	banner(289,41,132,18,"133e43","ffcb7e")
	label("南  麓  织  雨  谷",355,54,10,GOLD,true)
	for x in [299,411]:star(x,50,GOLD)
	for i in 3:
		var x=48+i*74
		var y=241+i%2*11
		var rise=roundi(3*maxf(0,sin(3.1*time+i*2))) if g.ui.motion else 0
		oval(x,y,21-rise,4,"542f3690")
		view.creature([589,581,620][i],x,y-rise,4)

func title_background():
	if g.ui.theme==g.ui.TitleScene.MONSOON:
		bamboo_morning()
		return
	if g.ui.theme in [g.ui.TitleScene.SAND,g.ui.TitleScene.AURORA]:
		var polar=g.ui.theme==g.ui.TitleScene.AURORA
		view.draw_texture(AURORA if polar else DESERT,Vector2.ZERO)
		if polar:
			for i in 42:
				var x=fposmod(i*169+time*7+sin(i+time)*3,480)
				var y=fposmod(i*47+time*(6+i%7),272)
				r(x,y,1+i%2,1,"eeffffae")
				if i%7==0 and sin(time+i)>0.3:star(x,y,"bbfaff")
		for i in 13:
			var x=44+i*17%174
			var y=(187 if polar else 193)+(i*23)%25
			if sin(time*2.2+i*5)>0:r(x,y,4+i%4,1,"ffee99")
			if cos(time*1.2+i*5)>0.35:star(7+(i*137)%232,5+i*13%35,"ffefc8")
		if g.mode=="title":
			for shift in [Vector2(-2,0),Vector2(2,0),Vector2(0,-2),Vector2(0,2)]:
				label("星 灵 物 语",355+shift.x,35+shift.y,29,"102646",true)
			label("星 灵 物 语",355,37,29,"337e94" if polar else "c96540",true)
			label("星 灵 物 语",355,34,29,"fff4b7",true)
			banner(291,41,128,18,"203759","ffcb7e")
			label("极  光  巡  演" if polar else "逐  星  沙  海",355,54,10,GOLD,true)
			for x in [301,408]:star(x,50,GOLD)
			for i in 3:
				var px=62+i*69
				var py=244+i%2*11
				oval(px,py,25,4,"65384d77")
				view.creature(([409,449,440] if polar else [341,408,397])[i],px,py+roundi(sin(time*1.7+i*2)*2),4)
		return
	if g.ui.theme==g.ui.TitleScene.RIVER:
		watermill()
		return
	if g.ui.theme==g.ui.TitleScene.DAWN:
		dawn()
		return
	coast()
	lighthouse(46,155)
	sail(174,160)
	sail(322,171)
	sail(439,151)

func minutes(l):
	return "%02d:%02d"%[int(l)/60,int(l)%60]

func records():
	var panel=g.ui.listening
	var a=g.audio
	var cfg=a.mix
	var song=a.scores[panel.disc]
	r(0,0,480,270,"18334b88")
	banner(13,7,454,254,"15344b","79ccc3")
	r(233,42,1,192,"446179")
	chip("R",26,16,17,GOLD,INK,9)
	label("海风唱片架",50,29,14,PAPER)
	var audible=not g.realm.muted and a.channel(g,0)>0.0 and not a.output_issue
	var status="音乐已关闭" if not audible else a.driver+" · "+a.scores[a.last_bgm if a.last_bgm>=0 else a.choose(g)].name
	fit(a.output_issue if a.output_issue else status,222,28,137,9,GOLD if a.output_issue else MINT,true)
	tile_button(panel.RECONNECT,"F5 检查输出" if a.output_issue=="无声驱动" else "F5 重连音频")
	tile_button(Layout.LISTEN_CLOSE,"Esc 返回")
	if cover_id!=song.cover:
		cover_id=song.cover
		cover=load("res://assets/panoramas/scene-%02d.png"%cover_id)
	r(28,46,191,61,"82bdb6")
	if cover:view.draw_texture_rect(cover,Rect2(29,47,189,59),false)
	r(29,47,189,59,"12344724")
	var playing=a.last_bgm==panel.disc and audible and a.length>0
	disc_art(59,76,playing)
	chip("%02d / %02d"%[song.id+1,a.scores.size()],167,51,46,"163049",PAPER,8)
	if playing and a.length>0:
		r(29,104,189,2,INK)
		r(29,104,roundi(189.0*a.position/a.length),2,GOLD)
		chip(minutes(a.position)+" / "+minutes(a.length),140,86,73,INK,PAPER,8)
	fit(song.name,29,122,132,12,GOLD)
	right("%d BPM"%song.bpm,217,121,9,MINT)
	fit(song.text+"   ·   "+str(song.meter)+"/4 拍",29,136,190,9,FADED)
	for i in DIAL.size():
		var rect=Layout.slider(i)
		var y=rect.position.y
		var sel=panel.focus==i+1
		var level=panel.level(g,i)
		r(28,y,191,20,"366779" if sel or rect.has_point(g.ui.pointer) else "22475b")
		if sel:r(28,y,3,20,GOLD)
		label(DIAL[i],35,y+14,9,PAPER if level else FADED)
		r(89,y+9,98,3,"102b44")
		var x=roundi(98.0*level/cfg.levels)
		r(89,y+9,x,3,MINT)
		r(86+x,y+5,6,11,GOLD if sel else PAPER)
		right(str(level) if level else "关",211,y+14,9,GOLD if level else FADED)
	tile_button(Layout.LISTEN_AUTO,"P 随场景",a.preview<0)
	tile_button(Layout.LISTEN_RESET,"Home 恢复音量")
	for i in mini(Layout.LISTEN_PAGE,a.scores.size()-panel.first):
		var row=a.scores[i+panel.first]
		var on=row.id==a.last_bgm and audible and a.length>0
		var pos=Layout.disc(i)
		var y=pos.position.y
		var selected=row.id==panel.disc
		var color=INK if selected else MINT if on else PAPER
		r(250,y,202,21,GOLD if selected else "3f7285" if pos.has_point(g.ui.pointer) else "20485f")
		if selected and panel.focus==0:r(250,y,3,21,"fff5b0")
		label("%02d"%(row.id+1),258,y+14,9,INK if selected else FADED)
		fit(row.name,282,y+14,139,10,color)
		if on:
			for b in 4:
				var h=7+roundi(4*sin(time*row.bpm/13.0+2*b))
				r(431+b*4,y+16-h,2,h,color)
	tile_button(Layout.LISTEN_PREV,"←")
	tile_button(Layout.LISTEN_NEXT,"→")
	label("%d  /  %d"%[1+panel.first/Layout.LISTEN_PAGE,ceili(float(a.scores.size())/Layout.LISTEN_PAGE)],351,229,10,PAPER,true)
	var tip="↑↓ 选曲    ← → 翻页    Enter 试听    Tab 调音量" if panel.focus==0 else "↑↓ 切换    ← → 音量    Enter 静音 / 恢复    Tab 切换"
	var info=a.output_hint()
	fit(info if info else tip,240,251,415,9,GOLD if info else MINT,true)

func disc_art(x,y,playing):
	oval(x+1,y+2,24,24,"18334780")
	for rad in range(24,6,-2):
		oval(x,y,rad,rad,"243c56")
		oval(x,y,rad-1,rad-1,"15273b")
	for i in 24:
		var angle=TAU*i/24.0+time*1.9*int(playing)
		if i%12 in [3,4,5]:
			for d in range(9,22,2):
				r(x+roundi(cos(angle)*d),y+roundi(sin(angle)*d),2,1,"678094")
	oval(x,y,8,8,GOLD)
	oval(x,y,6,6,"eb7753")
	oval(x,y,2,2,PAPER)

func draw():
	title_background()
	if g.mode=="options" and g.ui.listening.showing:
		records()
		return
	if g.ui.theme==g.ui.TitleScene.RIVER:
		if g.mode=="title":companions(true)
	elif g.ui.theme not in [g.ui.TitleScene.SAND,g.ui.TitleScene.AURORA,g.ui.TitleScene.MONSOON]:meadow()
	if g.ui.theme not in [g.ui.TitleScene.SAND,g.ui.TitleScene.AURORA,g.ui.TitleScene.MONSOON]:logo()
	if g.mode=="title":menu()
	else:options()
	if g.mode=="title":chip("v"+str(ProjectSettings.get_setting("application/config/version")),6,252,48,"1d3f56","d1efdf",8)

func pick():
	title_background()
	r(0,0,480,270,"17486b65")
	for i in 5:
		var x=[0,1,-1,0,0][i]
		var y=[2,0,0,-1,0][i]
		label("选择第一位伙伴",240+x,35+y,20,INK if i<4 else PAPER,true)
	chip("风铃湾   ·   初始等级 %d"%g.db.training.starter,177,41,126,INK,PAPER,9)
	chip("F6 存档",9,10,55,INK,PAPER,9)
	chip("Esc 返回",416,10,54,INK,PAPER,9)
	for i in 3:
		var x=104+i*136
		var selected=i==g.choice
		var y=69 if selected else 78
		var row=g.db.d.starters[i]
		var s=g.db.d.spirits[row.species]
		var c=type_color(s.primary)
		if selected:banner(x-64,y-4,128,156,GOLD,"fff3be")
		banner(x-60,y,120,148,"fff4d8" if selected else "e3ecdc","ffffff")
		oval(x,y+48,40,37,Color(c).lerp(Color("fffecc"),0.52))
		oval(x,y+76,24,4,Color(c).darkened(0.29))
		view.creature(row.species,x,y+76+roundi(sin(time*2+i)*int(selected)),4)
		if selected:
			star(x-39,y+24,"f2a445")
			star(x+37,y+62,"ec9750")
		label(s.name,x,y+99,13,INK,true)
		chip(g.db.types(s.id),x-43,y+105,34,INK,PAPER)
		label(row.role,x+18,y+116,9,"23545e",true)
		fit(row.text,x,y+136,109,8,"3e6567",true)
	banner(52,232,376,30)
	fit(g.db.d.starters[g.choice].intro,65,251,202,9,GOLD)
	right("← → 选择   Enter / 点击确认",418,251,9,PAPER)
