extends RefCounted
var flags=0
var until=0.0
var window=0.0
var feedback=""
var baited=false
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
					g.guide.payout(g,[g.guide.MAIN,g.guide.MAIL,g.guide.FISH][i])
					g.port.talk(g,["终章 · 归航的第三声","漂流邮袋","海洋名册"][i],[["两座岛灯依次亮起，星龙送回的幼崽第一次跟着父母飞过海峡。守塔人终于放下了望远镜。","两封家书，一封写着平安，一封夹着晒干的海花。杏子跑去敲响报信钟。","一只借风，一只蓄电。领航员把两种鱼的迁游路线添进了潮图。"][i],"获得 %d 金币、%s ×%d、同行经验 +%d。再按 E 办理委托或出海。"%[job.coin,g.db.d.items[job.item].name,job.amount,job.xp]])
					if i==0:g.story.lines.append("柳川把一支寻踪笛递给你。在图鉴按 T 标记草丛伙伴，在它原来的栖息地，遇敌后该家族的占比将提高到 %d%%。按 M 查看。"%g.db.d.survey[0].share)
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
			feedback=""
			g.mode="cast"
			g.moving=false
		_:g.msg("靠近标记按 E。南侧出口返航。")
func inland(g):return not g.realm.room and g.zone>=g.db.river.origin and g.zone<g.db.sand.origin
func fishery(g):
	return g.db.d.fisheries[g.zone-g.db.river.origin] if inland(g) else g.db.d.ocean[g.realm.room-11]
func fish_id(g):
	var row=fishery(g)
	if inland(g):return row.moon if g.realm.night() else row.sun
	return row.species
func advanced(g,id,row):
	var lv=g.db.d.spirits[id].evolve
	return lv>0 and row.low>=lv
func catch_name(g,id,row):
	var family=g.db.d.spirits[id]
	if advanced(g,id,row):return family.evolved
	if family.evolve>0 and row.high>=family.evolve:return family.name+" / "+family.evolved
	return family.name
func retry(g,early=false):
	feedback="提竿太早了。等浮漂下沉，看到感叹号再收竿。" if early else "鱼脱钩了。下次请在金色进度条走完前收竿。"
	g.mode="cast"
	g.audio.cue(g,"back")
func fish(g,k,ok):
	if k==KEY_ESCAPE:
		g.guide.stop()
		g.leave("收起鱼竿")
		return
	var row=fishery(g)
	if g.mode=="cast":
		if not ok and k!=KEY_B:return
		var bait=g.db.d.navigation[0].bait
		feedback=""
		baited=k==KEY_B
		window=row.bite_ms
		if baited:
			if not g.Inventory.spend(g,bait,1):
				feedback=g.db.d.items[bait].name+"用完了。可以按 E 免费抛竿，或返回后按 B 补给。"
				return
			window+=g.db.d.items[bait].value
			g.save_game()
		until=g.t+row.wait_ms/1000.0
		g.mode="fish"
		g.audio.cue(g,"ping")
	elif ok:
		if g.t<until:retry(g,true)
		elif g.t>until+window/1000.0:retry(g)
		else:
			g.records.fishing+=1
			if inland(g):g.river.fishing[g.zone-g.db.river.origin]|=2 if g.realm.night() else 1
			g.encounter(fish_id(g),randi_range(row.low,row.high))
func journal(g):
	return "双岛灯 %d/2（星龙后交付），家书 %d/2，收服帆尾鱼与闪刺豚。潮灯港东侧登船处交付。"%[int(bool(flags&1))+int(bool(flags&2)),int(bool(flags&4))+int(bool(flags&8))]
func mouse(g,e):
	var p=e.position
	if g.mode in ["cast","fish"] and g.Layout.FISH_CLOSE.has_point(p):return KEY_ESCAPE
	if g.mode=="cast":
		if g.Layout.BAIT_PAID.has_point(p):return KEY_B
		if g.Layout.BAIT_FREE.has_point(p):return KEY_ENTER
		return 0
	return KEY_ENTER if g.mode in ["map","dialog","fish","result"] else 0
