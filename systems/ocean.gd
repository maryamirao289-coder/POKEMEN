extends RefCounted
var flags=0
var until=0.0
var window=0.0
var pending=""
var rows=[]
var origin=""
func interact(g,c):
	var room=g.realm.room
	match c:
		"S":
			for i in 3:
				var job=g.db.d.voyage[i]
				if flags&(16<<i):continue
				if i==0 and not g.story.finished:continue
				var n=0
				if i==2:
					for id in [111,112]:
						if g.units.any(func(u):return u.id==id):n+=1
				else:
					var mask=flags>>(2*i)
					n=int(bool(mask&1))+int(bool(mask&2))
				if n>=job.goal:
					flags|=16<<i
					if i<2:g.guide.payout(g,0 if i==0 else 2)
					else:
						g.coins+=job.coin
						g.bag[job.item]+=job.amount
					g.port.talk(g,["终章 · 归航的第三声","漂流邮袋","海洋名册"][i],[["两座岛灯依次亮起，星龙送回的幼崽第一次跟着父母飞过海峡。守塔人终于放下了望远镜。","两封家书，一封写着平安，一封夹着晒干的海花。杏子跑去敲响报信钟。","一只借风，一只蓄电。领航员把两种鱼的迁游路线添进了潮图。"][i],"获得 %d 金币和%s ×%d。再按 E 可办理其他委托或出海。"%[job.coin,g.db.d.items[job.item].name,job.amount]])
					return
			g.port.go(g,11,14,13)
			g.story.talk(g,"领航员 · 双岛航线",["方向键驾船，靠近西岛或东岛的木牌按 E 登岸。南方船锚处返港。","岛上北灯、东信箱、西钓台各有用处。鱼群旁按 E 抛竿，出现咬钩提示时再按一次。按 L 查看委托。"])
		"A","B":g.port.go(g,12 if c=="A" else 13,14,12)
		"X":
			if room==11:g.port.go(g,3,17,12)
			else:g.port.go(g,11,4 if room==12 else 25,9)
		"Q","L":
			var bit=1<<((2 if c=="Q" else 0)+room-12)
			if flags&bit:g.msg("这里已调查。按 L 查看航程。")
			else:
				flags|=bit
				g.port.talk(g,g.port.NAMES[room],["收好漂流信，带回潮灯港登船处。" if c=="Q" else "铜铃沿着海风传来回应。灯芯上刻着和风铃湾灯塔相同的星纹。" if room==12 else "雷光照亮海峡，远方传来第三声船笛。完成风铃归湾后回码头报信。"])
		"F":
			g.mode="cast"
			g.moving=false
		_:g.msg("靠近标记按 E。南侧出口返航。")
func fish(g,k,ok):
	if k==KEY_ESCAPE:g.leave("收起鱼竿");return
	var row=g.db.d.ocean[g.realm.room-11]
	if g.mode=="cast":
		if not ok and k!=KEY_B:return
		var bait=g.db.d.navigation[0].bait
		if k==KEY_B and not g.bag[bait]:return
		window=row.bite_ms
		if k==KEY_B:
			g.bag[bait]-=1
			window+=g.db.d.items[bait].value
			g.save_game()
		until=g.t+row.wait_ms/1000.0
		g.mode="fish"
	elif ok:
		if g.t<until:g.leave("提竿太早，鱼群散开了。")
		elif g.t>until+window/1000.0:g.leave("鱼儿溜走了。")
		else:g.encounter(row.species,randi_range(row.low,row.high))
func journal(g):
	return "双岛灯 %d/2（星龙后交付），家书 %d/2，收服帆尾鱼与闪刺豚。潮灯港东侧登船处交付。"%[int(bool(flags&1))+int(bool(flags&2)),int(bool(flags&4))+int(bool(flags&8))]
func path(g):return g.path+".slot"+str(g.choice+1)
func slots(g):
	origin=g.mode
	g.menu("slots")
	pending=""
	rows=[]
	for i in g.db.d.navigation[0].slots:
		g.choice=i
		var a=g.Saves.read(g,path(g))
		rows.append("空白" if not FileAccess.file_exists(path(g)) else "损坏" if a==null else "%s    伙伴 %d    金币 %d    徽章 %d"%[g.port.NAMES[a.realm.room] if a.realm.room else g.db.d.zones[a.zone].name,a.units.size(),a.coins,a.badges])
	g.choice=0
func manage(g,k,ok,y):
	if k==KEY_ESCAPE:
		if pending!="":pending=""
		else:g.mode=origin;g.timer=0;g.choice=0;g.note=""
		return
	if pending=="":
		g.choice=wrapi(g.choice+y,0,rows.size())
		if k==KEY_F5 and g.units.size():pending="保存并覆盖"
		elif k==KEY_DELETE and rows[g.choice]!="空白":pending="删除"
		elif (ok or k==KEY_F9) and rows[g.choice] not in ["空白","损坏"]:pending="读取并替换自动档"
		return
	if not ok:return
	var file=path(g)
	if pending=="删除":
		for ext in [".bak",".tmp",""]:
			if FileAccess.file_exists(file+ext) and DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))!=OK:
				g.note="删除失败"
				pending=""
				return
		rows[g.choice]="空白"
		g.note="已删除手动档"
	elif pending=="保存并覆盖":
		var old=g.path
		g.path=file
		g.save_game()
		g.path=old
		if not g.save_error:
			g.mode=origin
			var i=g.choice
			slots(g)
			g.choice=i
			g.note="已保存"
		else:g.note="保存失败"
	else:
		var a=g.Saves.read(g,file)
		if a!=null:
			g.story.after=[]
			g.events=[]
			g.steps=0
			g.moving=false
			g.Saves.restore(g,a)
			g.leave("已读取手动档")
		else:g.note="读取失败"
	pending=""
func mouse(g,e):
	if e.button_index==MOUSE_BUTTON_RIGHT:return KEY_ESCAPE
	if g.mode=="shop" and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		return KEY_UP if e.button_index==MOUSE_BUTTON_WHEEL_UP else KEY_DOWN
	if e.button_index!=MOUSE_BUTTON_LEFT:return 0
	var p=e.position
	if g.mode=="battle":
		for i in 8:
			if Rect2(7+i%4*117,211+i/4*27,114,25).has_point(p):
				g.choice=i
				return KEY_ENTER
		return 0
	if g.mode=="slots":
		if pending!="":return KEY_ENTER if Rect2(165,215,150,30).has_point(p) else 0
		for i in rows.size():
			if Rect2(40,60+i*40,400,36).has_point(p):g.choice=i
		for i in 3:
			if Rect2(44+i*132,210,124,32).has_point(p):return [KEY_F5,KEY_F9,KEY_DELETE][i]
		return 0
	if g.mode=="shop":
		for i in 7:
			if Rect2(21,51+i*24,156,24).has_point(p):g.choice=mini(g.size_of()-1,clampi(g.choice-3,0,g.size_of()-7)+i);return 0
		for i in 3:
			if Rect2(190+i*86,194,82,26).has_point(p):return [KEY_ENTER,KEY_X,KEY_U][i]
		return 0
	if g.mode in ["map","pick"] and p.y<28:return KEY_F6
	if g.mode=="cast" and p.x>240:return KEY_B
	return KEY_ENTER if g.mode in ["map","dialog","cast","fish","result"] else 0
