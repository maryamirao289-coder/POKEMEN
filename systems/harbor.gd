extends RefCounted
const NAMES=["风铃湾","杂货铺","会馆","潮灯港","回声洞 · 上层","回声洞 · 深层","萤火花庭","月牙沙洲","封存铃库"]
const ENTRY=Vector2i(5,13)
const PATHS=[
	[[4,8],[3,8],[3,7],[4,7]],
	[[17,8],[18,8],[18,7],[17,7]],
	[[9,12],[9,11],[9,12],[9,13]],
	[[24,11],[23,11],[22,11],[23,11]],
	[[7,8],[8,8],[9,8],[10,8],[9,8],[8,8]],
	[[20,8],[21,8],[22,8],[21,8]],
	[[12,11],[12,12],[12,11],[13,11]],
	[[4,8],[5,8],[5,7],[4,7]]]
const SHIRTS=["e45d54","457ea4","db80a7","439475","4e9079","457ea4","db80a7","e45d54"]
const FOLK=[
	["修灯匠 · 迟砚","风暴冲走了雾灯的透镜。东北洞里有三盏引路灯，点亮它们就能取回备用透镜。","海上有船在等。你看，南堤尽头只剩一个空灯架。"],
	["领航员 · 柳川","白天潮高，东边的短栈桥只能停船。","退潮了！去东栈桥尽头找蓝色贝壳，能踩着沙脊去月牙沙洲。"],
	["学徒 · 杏子","师父总说，灯给船看，铃给雾里的船听。要是两样都坏了呢？","昨晚我敲了一夜的锅。船长说，隔着两里海都听得见。"],
	["花农 · 榆婆婆","顺着西墙找一簇白花，扒开藤蔓就能看见花庭。","那些绿光是萤火虫。别举灯，它们自己就能照亮路。"]]
const HINTS={"X":"返回","A":"修灯铺","B":"航海馆","C":"回声洞","D":"下层","L":"雾灯","K":"透镜","1":"引路灯","2":"引路灯","3":"引路灯","H":"调查","b":"补给","a":"旧纸页","r":"石刻"}
var maps=JSON.parse_string(FileAccess.get_file_as_string("res://data/harbor.json"))
var flags=0
var index=[0,0,0,0,0,0,0,0]
var cooldown=[2.1,1.1,2.7,1.6,1.0,1.8,2.9,1.5]
var slide=[0.,0.,0.,0.,0.,0.,0.,0.]
func at(i,delta=0):
	var route=PATHS[i]
	var v=route[posmod(index[i]+delta,route.size())]
	return Vector2i(v[0],v[1])
func feet(i):
	return Vector2(at(i)).lerp(Vector2(at(i,-1)),slide[i]/0.32)*16+Vector2(8,15)
func tick(g,dt):
	if g.mode!="map" or g.zone!=0 or g.realm.room not in [0,3]:return
	var start=4 if g.realm.room==3 else 0
	for i in range(start,start+4):
		slide[i]=maxf(0,slide[i]-dt)
		cooldown[i]-=dt
		if cooldown[i]>0:continue
		cooldown[i]=1.3+0.23*(i%4)
		if g.pos.distance_to(at(i))<=1.5 or g.pos.distance_to(at(i,1))<=1.1:continue
		index[i]=(index[i]+1)%PATHS[i].size()
		slide[i]=0.32
func settle(g):
	if g.zone!=0 or g.realm.room not in [0,3]:return
	var start=4 if g.realm.room else 0
	for i in range(start,start+4):
		if at(i)==g.pos:index[i]=(index[i]+1)%PATHS[i].size()
func tile(room,p):
	if not Rect2i(0,0,30,17).has_point(p):return "#"
	return maps[str(room)][p.y][p.x]
func wall(room,p):
	return tile(room,p) in ["#","~","s","h","f","A","B","C"]
func blocked(room,p):
	if room==3:
		for i in range(4,8):
			if p==at(i):return true
	return wall(room,p)
func go(g,id,x,y):
	g.realm.room=id
	g.pos=Vector2i(x,y)
	g.steps=0
	g.leave(NAMES[id]+"   ·   E 调查或进出   /   L 手记")
func has(bit):return (flags & bit)!=0
func count_lights():return int(has(1))+int(has(2))+int(has(4))
func goal():
	if has(16):return "雾灯重燃  ·  秘境 %d/3"%(int(has(32))+int(has(64))+int(has(128)))
	if has(8):return "将透镜装回港口南堤的雾灯"
	if count_lights()==3:return "去深层东北角取透镜"
	return "回声洞  ·  点亮引路灯 %d/3"%count_lights()
func talk(g,title,lines):
	g.save_game()
	g.story.talk(g,title,lines)
func nearest(g):
	var room=g.realm.room
	for d in [Vector2i.ZERO,g.face,Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
		var c=tile(room,g.pos+d)
		if c in HINTS or c in ["T","V","F"]:return c
	return ""
func hint(g):
	var c=nearest(g)
	if c in ["T","V","F"]:return "E  调查微光"
	if c in HINTS:return "E  "+HINTS[c]
	if g.realm.room==3:
		for i in range(4,8):
			if at(i).distance_to(g.pos)<1.5:return "E  "+FOLK[i-4][0]
	return ""
func interact(g):
	var room=g.realm.room
	var c=nearest(g)
	if c in ["","b"] and room==3:
		for i in range(4,8):
			if at(i).distance_to(g.pos)<1.5:
				var a=FOLK[i-4]
				var s=a[2 if g.realm.night() else 1]
				if has(16) and i in [4,6]:s="今早回来的船给我们带了满筐银鱼。杏子终于能把锅还给厨房啦。"
				talk(g,a[0],[s])
				return
	match c:
		"X":
			match room:
				3:go(g,0,5,12)
				4:go(g,3,25,5)
				5:go(g,4,26,3)
				6:go(g,3,3,7)
				7:go(g,3,24,13)
				8:go(g,5,17,7)
		"A":
			g.heal()
			talk(g,"修灯铺 · 迟砚的工作台",["暖炉烘干了你和伙伴们的衣服。全队恢复体力。","桌上的图纸画着三盏灯。上层西北、上层东南、深层南侧。三束光会打开深层东北的镜匣。"])
		"B":talk(g,"航海馆 · 值班记录",["风暴夜，主灯熄灭。五艘渔船听见有人在敲锅，循声进了港。","附记：听不清铃声时，找西墙的白花、夜里的东栈桥，还有深层石柱间的一点紫光。"])
		"C":go(g,4,14,14)
		"D":go(g,5,2,2)
		"F":go(g,6,14,13)
		"T":
			if g.realm.night():go(g,7,14,13)
			else:g.msg("海水淹没了沙脊。夜里退潮再来。按 T 等到晚上。")
		"V":
			if count_lights()==3:go(g,8,14,13)
			else:g.msg("石缝里有风。三盏灯全部亮起时再来。")
		"1","2","3":
			var bit=1<<(int(c)-1)
			if has(bit):g.msg("灯火平稳。"+goal())
			else:
				flags|=bit
				g.beep(330+int(c)*110)
				talk(g,"引路灯  %d / 3"%count_lights(),[["蓝焰照亮了石壁上的小船。船帆上写着杏子的名字。","一声回响从脚底传来。原来洞底的铜管一直通向海面。","灯罩上刻着一行字。给看不见星星的人，留一颗地上的星。"][int(c)-1],goal()])
		"K":
			if has(8):g.msg("镜匣已空。"+goal())
			elif count_lights()<3:g.msg("镜匣仍被锁住。"+goal())
			else:
				flags|=8
				talk(g,"旧镜匣",["三道光汇在锁眼上。你用旧帆布包好透镜，布角绣着迟砚和杏子的名字。","把透镜带到潮灯港正南方的长堤尽头。按 M 回风铃湾可抄近路。"])
		"L":
			if has(16):g.msg("雾灯转过海面，远处传来三声船笛。")
			elif not has(8):talk(g,"空灯架",["空荡荡的铜环在风里打转。修灯铺的图纸上记着备用透镜的下落。"])
			else:
				flags|=16
				g.bag[5]+=1
				g.coins+=100
				talk(g,"支线终章 · 给雾里的船",["光柱掠过海面。港外先是响了一声船笛，接着是两声、三声。","杏子把锅藏到身后。迟砚笑着说，今晚就用它给大家煮鱼汤吧。","获得月石坠和 100 金币。港口雾灯将一直为归船亮着。"])
		"H":
			var bit=1<<(room-1)
			if has(bit):g.msg("已经留下足迹。"+goal())
			else:
				flags|=bit
				g.bag[[0,3,6][room-6]]+=[4,3,1][room-6]
				talk(g,NAMES[room],[[ "萤火虫围着一株老树，树洞里有榆婆婆留下的回春果 ×4。","沙上的脚印连成一弯月牙。你在漂流瓶旁找到琥珀铃 ×3。","百年前的守灯人用铃绳编了一件护甲。获得藤编甲。"][room-6]])
		"b":
			if room==3:g.msg("港务处的货箱。木牌上写着「小心轻放」。")
			elif has(256):g.msg("空箱子。")
			else:
				flags|=256
				g.bag[1]+=2
				g.leave("找到净露 ×2。")
		"a":talk(g,"潮湿的纸页",["杏子，别担心。听见三声船笛，就知道我平安回来了。","署名已被海水洇开。角落里画着一艘三角帆的小船。"])
		"r":
			if room==4:talk(g,"旧矿工的刻痕",["上层西北和东南各有一盏灯。去东北角找下行石阶。"])
			elif g.pos.y>10:talk(g,"倒下的石碑",["拐回中间的隧道，沿东壁向南绕。第三盏灯藏在最南边那条路的北侧。"])
			else:talk(g,"石壁上的航记",["东北角有镜匣。三盏灯亮后，留意镜匣西南方的紫光，那里曾经存放过一百零八枚铜铃。"])
		_:g.msg("靠近发光处、人物或出入口按 E。"+goal())
