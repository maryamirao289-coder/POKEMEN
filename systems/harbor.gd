extends RefCounted
const NAMES=["风铃湾","杂货铺","会馆","潮灯港","回声洞 · 上层","回声洞 · 深层","萤火花庭","月牙沙洲","封存铃库","修灯铺","航海馆","双帆海峡","帆羽岛","雷礁岛"]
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
const HINTS={"S":"出海 / 交付","J":"修灯师","Z":"暖炉休整","G":"灯塔图纸","N":"测绘员","I":"洞穴调查","M":"潮汐表","O":"采集晶砂","P":"采集蓝晶","U":"花庭测标","W":"沙洲测标","Y":"矿车升降机","X":"返回","A":"修灯铺","B":"航海馆","C":"回声洞","D":"下层","L":"雾灯","K":"透镜","1":"引路灯","2":"引路灯","3":"引路灯","H":"调查","b":"补给","a":"旧纸页","r":"石刻"}
var maps=JSON.parse_string(FileAccess.get_file_as_string("res://data/harbor.json"))
var flags=0
var survey=0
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
	if g.ui.busy:return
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
	if room==11:return tile(room,p) not in ["~","A","B","X","F"]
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
	if g.ui.targeted:return tile(g.realm.room,g.ui.target) if g.ui.local<0 else ""
	var room=g.realm.room
	if room in [9,10]:
		if g.pos.y in [8,9] and g.pos.x in range(12,18):return "J" if room==9 else "N"
		if g.pos.y in [9,10,11,12]:
			if g.pos.x in range(6,12):return "Z" if room==9 else "I"
			if g.pos.x in range(18,24):return "G" if room==9 else "M"
	for d in [Vector2i.ZERO,g.face,Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
		var c=tile(room,g.pos+d)
		if room>=11:
			if c in ["A","B","X","F","Q","L"]:return c
			continue
		if c in HINTS or c in ["T","V","F"]:return c
	return ""
func hint(g):
	var c=nearest(g)
	if g.realm.room>=11:return "E  "+{"A":"登帆羽岛","B":"登雷礁岛","X":"返航","F":"钓鱼","Q":"取信","L":"点灯"}.get(c,"探索   /   南侧返航   /   L 航程")
	if c in ["T","V","F"]:return "E  调查微光"
	if c in HINTS:return "E  "+HINTS[c]
	if g.realm.room==3:
		for i in range(4,8):
			if at(i).distance_to(g.pos)<1.5 and (not g.ui.targeted or g.ui.local==i):return "E  "+FOLK[i-4][0]
	return ""
func interact(g):
	var room=g.realm.room
	var c=nearest(g)
	if room>=11 or c=="S":g.sea.interact(g,c);return
	if c in ["","b"] and room==3:
		for i in range(4,8):
			if at(i).distance_to(g.pos)<1.5 and (not g.ui.targeted or g.ui.local==i):
				var a=FOLK[i-4]
				var s=a[2 if g.realm.night() else 1]
				if has(16) and i in [4,6]:s="今早回来的船给我们带了满筐银鱼。杏子终于能把锅还给厨房啦。"
				talk(g,a[0],[s])
				return
	match c:
		"X":
			match room:
				3:go(g,0,5,12)
				9:go(g,3,6,7)
				10:go(g,3,19,7)
				4:go(g,3,25,5)
				5:go(g,4,26,3)
				6:go(g,3,3,7)
				7:go(g,3,24,13)
				8:go(g,5,17,7)
		"A":go(g,9,14,11)
		"B":go(g,10,14,11)
		"J":contract(g,0)
		"N":contract(g,1)
		"I":contract(g,2)
		"O","P","U","W":
			var bit={"O":64,"P":128,"U":256,"W":512}[c]
			if survey & bit:g.msg("已记录。按 L 核对委托进度。")
			else:
				survey|=bit
				g.beep(780)
				g.leave(("采得"+("晶砂" if c=="O" else "蓝晶")+"，带到修灯铺。" if bit<256 else "已拓印测标，带到航海馆。")+"  L 查看进度")
		"Y":
			if survey & 2:go(g,3,25,5)
			else:g.msg("升降机没有照明。完成修灯铺的「矿道重亮」可启用。")
		"Z":
			g.heal()
			g.leave("炉火烘干了衣裳。全队体力已恢复。")
		"G":talk(g,"旧灯塔剖面图",["上层西北、上层东南、深层南侧各有一盏引路灯。灯光汇在深层东北的透镜匣。","铜管边还有一行小字：点亮矿道灯，深层南侧的升降机就能直达港口。"])
		"M":talk(g,"港口潮汐表",["夜里七点至清晨六点，东边短栈桥露出一条沙脊。按 T 可以等到退潮。","西墙白花下藏着花庭入口。回声洞深层的紫光，要等三盏引路灯全亮才会应答。"])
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

const JOBS=[
	["矿道重亮","学徒每天爬两层石阶运灯油。能帮我取两份矿样，给旧升降机配一套长明灯吗？","回声洞上层西壁找晶砂，深层东壁取蓝晶。两处都泛着金光。","灯罩透亮了！深层南边的升降机可以直达洞口了。",65,0,3],
	["两岸的刻度","旧潮图差了一寸，船底就会擦上暗礁。请去两岸拓印测标。","去萤火花庭东南和月牙沙洲西侧，找红白测标。航海馆右桌有潮汐表。","两处零点已经对齐。这张图能帮渔船安全穿过浅滩。",90,3,2],
	["听见石头唱歌","钟声会从矿道里追着人跑。我想看看，究竟是哪两种精灵在应和？","收服任意两种洞穴精灵。上层有晶砂鼹和铜铃蝠，深层有铜铃蝠和石鳃螈。","原来是它们在隔着岩壁对答！调查册上已经写好你的名字。",75,2,4]]
func progress(g,i):
	if i==2:
		var species=[]
		for u in g.units:
			if u.id in [108,109,110] and u.id not in species:species.append(u.id)
		return mini(2,species.size())
	var bit=64 if i==0 else 256
	return int((survey&bit)!=0)+int((survey&(bit*2))!=0)
func summary(g,i):
	var bit=1<<(i*2)
	var place=["修灯铺柜台","航海馆柜台","航海馆左桌"][i]
	var status="已完成" if survey&(bit*2) else "可交付" if progress(g,i)==2 else "进行中" if survey&bit else "可接取"
	return "%s · %s  %d/2  %s"%[place,JOBS[i][0],progress(g,i),status]
func contract(g,i):
	var bit=1<<(i*2)
	var job=JOBS[i]
	if survey&(bit*2):
		talk(g,job[0]+" · 已完成",[job[3]])
	elif progress(g,i)==2:
		survey|=bit*3
		g.coins+=job[4]
		g.bag[job[5]]+=job[6]
		talk(g,job[0]+" · 完成",[job[3],"获得 %d 金币、%s ×%d。"%[job[4],g.db.d.items[job[5]].name,job[6]]])
	else:
		survey|=bit
		talk(g,summary(g,i),[job[1],job[2]])
func cave_step(g):
	var room=g.realm.room
	if room not in [4,5] or g.story.quiet or tile(room,g.pos)!=".":return
	if nearest(g)!="":return
	g.steps+=1
	if g.steps<=4:return
	if g.steps<18 and randi_range(1,100)>(12 if room==4 else 16):return
	g.steps=0
	var row=g.db.weighted(g.db.caves[room])
	g.encounter(row.species,randi_range(row.low,row.high))
