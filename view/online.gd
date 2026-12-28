extends "res://view/league_paint.gd"
const Wire=preload("res://systems/online/wire.gd")
var n:
	get:return s.net
var cfg:
	get:return db.d.ladder_rules[0]

func host_name():
	return n.address.trim_prefix("wss://").trim_prefix("ws://").trim_suffix("/arena")

func screen():
	backdrop(55 if s.page in ["web_board","web_end","web_history"] else 53)
	match s.page:
		"web_gate":gate()
		"web_hosts":sites()
		"web_hall":hall()
		"web_sign","web_join","web_code","web_queue","web_wait":info()
		"web_board":ranks()
		"web_history":career()
		"web_ban":veto()
		"web_end":ending()
		"web_info":help()
	for b in Menu.list(s,true):
		var key=b[1]
		if key=="hostfield" or key=="codefield":
			var host=key=="hostfield"
			var value=n.address if host else n.code
			var rect=b[0]
			var on=s.focus==key
			banner(rect.position.x,rect.position.y,rect.size.x,rect.size.y,"0d1a31",GOLD if on else "6086a6")
			var text=value+("▏" if on and s.typing else "")
			if not value:text="输入域名或粘贴完整邀请" if host else "6 位房间码"
			fit(text,rect.get_center().x,rect.get_center().y+(4 if host else 5),rect.size.x-14,10 if host else 15,LIGHT if not value else PALE,true)
		elif s.page=="web_hall" and key=="career":continue
		elif key.begins_with("season"):season_row(b)
		elif key.begins_with("address"):site_row(b)
		elif s.page=="web_hall" and key not in ["back","refresh"]:option(b)
		elif key.begins_with("ban"):ban_card(b)
		else:plain(b[0],key,b[2],key in ["signin","enter_code","copy_invite","rematch","voted"])

func gate():
	head("公网竞技  /  连接","自建服务器   ·   Ctrl + V 粘贴")
	banner(21,39,438,216,BG,"5d91ab")
	scenery(87,8,50,74)
	label("比赛服务器",71,63,13,PALE)
	right("公网使用 wss 加密连接",352,64,9,MINT)
	var id=n.identity.avatar
	mon({"form":id},59,131,0.54)
	fit(db.dex[id-1].name+"    #"+str(id),178,135,120,10,LIGHT)
	r(35,153,410,1,"365475")
	if n.problem:fit(n.problem,240,173,395,10,"ff9976",true)
	elif n.address.length()>42:
		var heading="房间 "+n.code+"   ·   " if n.invited else ""
		fit(heading+"连接前请核对完整地址",240,164,400,9,GOLD,true)
		for i in ceili(n.address.length()/43.0):fit(n.address.substr(i*43,43),240,176+i*10,397,9,PALE,true)
		return
	elif n.invited:fit("将加入房间   "+n.code+"    ·    请先确认邀请中的服务器地址",240,173,402,10,GOLD,true)
	elif n.address.begins_with("ws://"):
		fit("已选本机%s号席。运行「本机开服」后，两个窗口请选不同席位。"%("二" if n.secondary else "一"),240,173,402,10,GOLD,true)
	else:fit("两位玩家连接同一台服务器，即可使用房间码或排位匹配。",240,173,402,10,PALE,true)
	fit("本机自动记住各服身份。积分由服务器保存，只连接你信任的服务器。",240,192,404,9,DIM,true)

func sites():
	head("已存地址  /  "+("本机二号" if n.secondary else "主身份"),"1–5  选择     ·     滚轮或 PgUp / PgDn 翻页")
	if not n.sites:
		banner(40,65,400,129,BG,MID)
		scenery(87,8,240,105)
		label("这个席位还没有存过地址",240,130,13,PALE,true)
		fit("回到连接页，粘贴好友的完整邀请，或输入服务器域名。" if not n.secondary else "运行「本机开服」，再回到连接页选择本机二号。",240,156,355,10,LIGHT,true)
	else:
		label("连接方式",30,47,9,LIGHT)
		label("服务器",105,47,9,LIGHT)
		right("本服选手编号",453,47,9,LIGHT)
		var total=ceili(n.sites.size()/float(n.PAGE_ROWS))
		label("共 %d 个地址    ·    %d / %d"%[n.sites.size(),s.tab+1,total],222,249,10,LIGHT,true)
	fit("选中地址后仍需确认连接。地址只保存在这台电脑上。",240,220,439,9,MINT,true)

func site_row(b):
	var index=int(b[1].substr(7))
	var url=n.sites[index]
	var y=b[0].position.y
	var on=s.focus==b[1]
	var local=url.begins_with("ws://")
	var host=url.trim_prefix("wss://").trim_prefix("ws://").trim_suffix("/arena")
	if host.length()>40:host=host.left(15)+"…"+host.right(22)
	banner(16,y,448,28,GOLD if on else BUTTON,"ffedac" if on else "4c7591")
	chip(str(index%n.PAGE_ROWS+1),22,y+7,14,BG,PALE,9)
	chip("本机" if local else "WSS",40,y+7,33,"376786" if local else "216457",PALE,9)
	if url==n.identity.last:label("★",86,y+18,10,INK if on else GOLD,true)
	fit(host,105,y+18,251,10,INK if on else PALE)
	right("#"+n.identity.accounts[url].sha256_text().left(8).to_upper(),453,y+18,10,INK if on else MINT)

func hall():
	var p=n.player
	var tier=Wire.tier(db,p[2])
	var games=Wire.games(p)
	var ping="已连接" if n.client.ping<0 else "%d ms"%n.client.ping
	head(("本机二号   /   S%02d" if n.secondary else "公网大厅   /   S%02d")%n.season,"%d 人在线      %s     ·     %s"%[n.counts[0],ping,host_name()])
	banner(14,44,159,176,"142a46",GOLD if s.focus=="career" else "709ab5")
	art(55,17,47,153,55)
	r(17,47,153,55,"101e4055")
	oval(93,97,32,5,"091736aa")
	mon({"form":p[1]},93,74+roundi(sin(time*2)),0.87)
	chip("#"+p[0].to_upper(),23,54,55,BG,PALE)
	scenery(87,tier.icon if games>=cfg.placements else 11,39,135)
	fit(Wire.division(db,p),57,119,106,10,GOLD)
	label(str(p[2])+"  分",57,135,12,PALE)
	var progress=float(games)/cfg.placements
	if games>=cfg.placements:
		var next=db.d.divisions[tier.id+1].threshold if tier.id+1<db.d.divisions.size() else tier.threshold
		progress=float(p[2]-tier.threshold)/maxi(1,next-tier.threshold) if next>tier.threshold else 1.0
	meter(25,144,137,4,progress,"0c1c32",MINT)
	fit("%d 胜    %d 负    %d 平"%p.slice(3,6),94,166,139,10,LIGHT,true)
	fit("连胜 %d    ·    最长 %d"%[p[6],p[7]],94,184,137,9,MINT,true)
	chip("我的赛季    ›",24,195,139,GOLD if s.focus=="career" else "264963",INK if s.focus=="career" else LIGHT,9)
	fit("好友房不影响排名    ·    第 %d 场排位后定段"%cfg.placements if n.ranked else "排位维护中   ·   好友房与快速对战可用",254,246,245,9,LIGHT if n.ranked else GOLD,true)

func option(b):
	var x=b[0].position.x
	var y=b[0].position.y
	var key=b[1]
	var on=key==s.focus
	var icon={"ranked":5,"casual":9,"friend":10,"join_code":8,"board":6,"web_help":12}[key]
	var detail={"ranked":"禁选  ·  六选三" if n.ranked else "服务器维护中","casual":"三对三  ·  不计分","friend":"自定赛制与天气","join_code":"与好友同服对战","board":"查看本服前 %d 名"%cfg.board,"web_help":"计时、重连与积分"}[key]
	banner(x,y,138,50,GOLD if on else "205367" if key=="ranked" else "203956","ffeeb0" if on else "5d8aa8")
	scenery(87,icon,x+21,y+36)
	fit(b[2],x+41,y+21,88,12,INK if on else PALE)
	fit(detail,x+41,y+37,91,8,"33516a" if on else LIGHT)
	if on:star(x+126,y+11,"c97443")

func info():
	var box_y=44 if s.page!="web_code" else 27
	banner(67,box_y,346,247-box_y if s.page in ["web_code","web_queue"] else 187,BG,"799ab6")
	match s.page:
		"web_sign":
			scenery(87,8,240,97)
			label("正在连接"+"·".repeat(1+int(time*2)%3),240,126,16,GOLD,true)
			fit(host_name(),240,147,310,10,LIGHT,true)
		"web_join":
			label("加入好友房",240,82,15,PALE,true)
			fit("同服输入 6 位房间码，也可以粘贴邀请",240,156,290,10,LIGHT,true)
		"web_code":
			scenery(87,10,152,62)
			label("等待好友加入",249,57,14,PALE,true)
			fit(host_name(),240,81,293,10,LIGHT,true)
			for i in n.model.code.length():
				var x=124+i*39
				banner(x,92,36,40,"213d60","5f84a0")
				label(n.model.code[i],x+18,120,21,GOLD,true)
			fit(rule_text()+("   ·   带禁选" if n.model.veto else ""),240,198,312,9,MINT,true)
			right(n.timing(),395,232,8,DIM)
		"web_queue":
			var duration=int(n.clock)
			scenery(87,11,240,82)
			label("寻找对手   %02d:%02d"%[duration/60,duration%60],240,107,15,GOLD,true)
			for i in s.rosters[0].size():
				mon(s.rosters[0][i],240+(i-(s.rosters[0].size()-1)*0.5)*44,138,0.53)
			var detail="不限积分" if n.kind==Wire.QUICK or duration>=cfg.open_after else "当前分差 ±%d"%Wire.band(cfg,duration)
			fit(n.caption()+"   ·   "+rules.size_text()+"   ·   "+detail,240,179,307,10,PALE,true)
			var queue_note="本队列 %d 人   ·   匹配成功后自动进入比赛"%n.counts[n.kind]
			if n.cooldown>0:queue_note="刚交过手   ·   %d 秒后可再次匹配，期间继续找新对手"%ceili(n.cooldown)
			fit(queue_note,240,197,311,9,GOLD if n.cooldown>0 else LIGHT,true)
		"web_wait":
			var msg={"build":"阵容已锁定","select":"已选定出战顺序","ban":"已锁定禁选","lead":"已选定首发","turn":"等待对方行动"}
			scenery(87,11,240,91)
			label(msg[n.model.phase],240,119,15,PALE,true)
			fit("已提交的选择会保留，双方确认后继续。",240,142,301,10,LIGHT,true)
			label(n.timing(),240,168,12,GOLD,true)

func veto():
	head("禁选一位对手" if s.web() else s.COLORS[s.side]+"禁选","双方同时提交" if s.web() else "各禁一位    /    随后六选三")
	fit("对手阵容   ·   被禁选的伙伴本局无法出战",14,46,332,10,LIGHT)
	var text="1–6 点选，R 确认。禁选结束后双方各自选三位。"
	if s.chosen_ban()>=0:text="本局禁选   "+name_of(s.veto_rivals()[s.chosen_ban()])+"    ·    点其他伙伴可更改"
	fit(text,240,213,425,10,GOLD,true)

func ban_card(b):
	var i=int(b[1].substr(3))
	var x=b[0].position.x
	var y=b[0].position.y
	var mon_info=s.veto_rivals()[i]
	var row=db.dex[mon_info.form-1]
	var on=s.focus==b[1]
	var picked=s.chosen_ban()==i
	banner(x,y,149,61,"70384d" if picked else "345774" if on else MID,GOLD if on else "ec7c68" if picked else "496987")
	mon(mon_info,x+30,y+31,0.67)
	chip(str(i+1),x+3,y+3,14,BG,PALE)
	fit(row.name,x+60,y+22,85,11,PALE)
	fit(db.types(row.family),x+60,y+39,71,9,MINT)
	if picked:chip("禁选",x+106,y+40,36,"c74d4e",PALE)

func ranks():
	head("S%02d  /  赛季排行"%n.season,"满 %d 场进入榜单   ·   按积分、胜场排序"%cfg.placements)
	for cell in [[23,"名次"],[91,"选手"],[182,"段位"],[245,"积分"],[308,"胜 / 负 / 平"],[410,"最高连胜"]]:
		label(cell[1],cell[0],46,9,DIM)
	if not n.board:
		banner(71,74,338,134,BG,"557b94")
		scenery(87,5,240,126)
		label("等待首批定段选手",240,151,14,GOLD,true)
		fit("本服完成 %d 场排位后定段，好友房和快速对战不计入。"%cfg.placements,240,177,313,9,LIGHT,true)
	for i in mini(6,n.board.size()-s.tab*6):
		var index=s.tab*6+i
		var row=n.board[index]
		var y=52+i*29
		var mine=row[0]==n.player[0]
		r(13,y,454,27,"206056" if mine else "203958" if i%2 else "182d48")
		label(str(index+1),34,y+18,11,GOLD if index<3 else PALE,true)
		mon({"form":row[1]},72,y+13,0.37)
		label("#"+row[0].to_upper(),91,y+17,9,PALE)
		var tier=Wire.tier(db,row[2])
		scenery(87,tier.icon,175,y+26)
		label(tier.name,193,y+17,9,MINT)
		label(str(row[2]),245,y+17,10,GOLD)
		fit("%d / %d / %d"%row.slice(3,6),335,y+17,115,9,PALE,true)
		label(str(row[7]),431,y+17,10,PALE,true)
	if n.board.size()>6:label("%d / %d"%[s.tab+1,ceili(n.board.size()/6.0)],297,251,10,LIGHT,true)

func career():
	var p=n.player
	var place="尚未定段" if not n.standing[0] else "第 %d 名  /  %d 人"%n.standing
	head("我的赛季  /  S%02d"%n.season,"#"+p[0].to_upper()+"    ·    "+place)
	banner(13,35,454,55,BG,"426788")
	scenery(87,Wire.tier(db,p[2]).icon if n.standing[0] else 11,37,73)
	fit("%d 分"%p[2],58,56,76,13,GOLD)
	fit(Wire.division(db,p),58,75,87,9,PALE)
	fit("最高   %d"%p[8],144,56,81,9,LIGHT)
	fit("连胜   %d"%p[6],144,75,81,9,MINT)
	if n.recent:
		var points=n.recent.map(func(row):return row[6])
		points.append(n.recent.back()[6]-n.recent.back()[5])
		points.reverse()
		var low=points.min()
		var gap=maxi(1,points.max()-low)
		var last
		for i in points.size():
			var x=228+roundi(220.0*i/(points.size()-1))
			var y=60 if gap==1 and points.min()==points.max() else 75-roundi(27.0*(points[i]-low)/gap)
			if i:view.draw_line(last,Vector2(x,y),Color(MINT),2,false)
			last=Vector2(x,y)
			r(x-2,y-2,5,5,GOLD if i==points.size()-1 else PALE)
	else:fit("完成排位后这里会显示积分走势",337,66,221,10,DIM,true)
	for cell in [[24,"对手"],[120,"结果"],[170,"赛况"],[251,"回合"],[307,"变动"],[365,"积分"],[422,"回放"]]:
		label(cell[1],cell[0],103,9,LIGHT)
	if not n.recent:
		label("还没有本赛季的排位记录" if n.ranked else "本服排位维护中",240,162,13,PALE,true)
		label("好友房、快速对战与离线演练不计入本页",240,187,10,LIGHT,true)
	if n.recent.size()>n.PAGE_ROWS:
		label("%d / %d"%[s.tab+1,ceili(n.recent.size()/float(n.PAGE_ROWS))],244,251,10,LIGHT,true)
	elif n.recent:fit("选择带回放的场次可以换边复盘",323,251,266,9,DIM,true)

func season_row(b):
	var i=int(b[1].substr(6))
	var y=b[0].position.y
	var item=n.recent[i]
	var color=[MINT,"fd9e84",LIGHT][item[3]]
	var replay=n.tape_for(s,i)>=0
	r(13,y,454,22,"31547b" if b[1]==s.focus else "1a3653" if i%2 else "182b45")
	if b[1]==s.focus:r(13,y,3,22,GOLD)
	mon({"form":item[2]},34,y+11,0.27)
	label("#"+item[1].to_upper(),49,y+15,9,PALE)
	label(["胜","负","平"][item[3]],130,y+15,10,color,true)
	label(Wire.REASONS[item[4]],159,y+15,9,LIGHT)
	label(str(item[7]),262,y+15,10,PALE,true)
	label("%+d"%item[5],316,y+15,10,color,true)
	label(str(item[6]),375,y+15,10,GOLD,true)
	label("回看" if replay else "—",432,y+15,9,MINT if replay else DIM,true)

func ending():
	var state=n.model
	var won=state.winner==n.side
	var title="本场取消" if state.reason>=4 else "双方战平" if state.winner==2 else "胜利" if won else "惜败"
	banner(34,24,412,185,BG,"c99a65")
	label(n.caption()+"   /   "+Wire.REASONS[state.reason],240,45,10,LIGHT,true)
	label(title,240,74,19,GOLD if won else PALE,true)
	for i in state.profiles.size():
		var p=state.profiles[i]
		var x=108+i*264
		mon({"form":p[1]},x,99,0.88)
		fit(("#"+p[0].to_upper())+("  我" if i==n.side else ""),x,147,119,10,SIDES[i],true)
		label(str(state.score[i]),181+118*i,117,22,PALE,true)
	label("VS",240,114,12,DIM,true)
	fit("共 %d 回合   ·   %d 局完赛"%[state.turns,state.rounds],240,145,140,9,LIGHT,true)
	var score_info="好友对战  ·  不影响排位积分" if n.kind==Wire.FRIEND else "快速对战  ·  不计分"
	if state.rated:
		score_info="%s     %d  →  %d    (%+d)"%[Wire.division(db,n.player),n.player[2]-state.delta,n.player[2],state.delta]
	elif n.kind==Wire.RANKED:score_info="本场未计分"
	fit(score_info,240,173,343,12,MINT,true)
	var hint="可在「我的战绩」中回放" if state.reason==0 else "未完赛的对局没有回放"
	if s.locked and state.rematch:hint="已请求再战，等待对方确认"
	fit(hint,240,194,350,9,DIM,true)

func help():
	head("公网赛制","S%02d    /    设备身份按服务器独立保存"%n.season)
	banner(14,36,452,186,BG,"47688d")
	var text=[
		["好友","创建后将邀请发给朋友。对方在连接页粘贴，或同服输入房间码。"],
		["快速","双方各带三位，均衡单局。好友房与快速对战都不改积分。"],
		["排位","均衡赛，六选三。先互禁一位，按顺序选三位，第一位首发。"],
		["定段","初始 %d 分，完成 %d 场定段。战胜强手获得更多积分。"%[cfg.rating,cfg.placements]],
		["计时","禁选和选将各 %d 秒，每次行动 %d 秒。单方超时或认输判负。"%[n.client.net.select_time,n.client.net.turn_time]],
		["重连","断线后自动重连，重开游戏再连同服也能续战。每场累计 %d 秒。"%n.client.net.grace],
		["响铃","按 K 在补能、净化、换人护盾中选一项，全队每局共用 %d 次。"%db.d.cadence[0].uses]]
	for i in text.size():
		chip(text[i][0],24,47+i*24,37,MID,GOLD)
		fit(text[i][1],71,58+i*24,385,9,LIGHT)

func overlay():
	if n.reconnecting:
		r(0,0,480,270,"101a32dc")
		banner(65,68,350,134,BG,GOLD)
		label("连接中断  ·  正在重连",240,98,15,GOLD,true)
		var now=Time.get_ticks_msec()
		var waiting=maxi(0,ceili((n.client.next_retry-now)/1000.0))
		var detail="正在尝试连接原服务器" if n.client.socket or not waiting else "%d 秒后自动重试"%waiting
		var reason="已保留本机身份，正在恢复连接。"
		if s.page=="web_queue":reason="若排队中断，需要重新匹配。原阵容会保留。"
		elif n.snapshot and n.model.phase!="end":
			var left=maxi(0,n.model.credit[n.side]-(now-n.interrupted_at)/1000)
			detail+="    ·    断线保护预计剩余 %d 秒"%left
			reason="服务器会保留已锁定的选择与回合。"
		fit(detail,240,123,319,10,GOLD,true)
		fit(reason,240,147,319,9,LIGHT,true)
		fit("Esc 或右键返回连接页   ·   请用原身份重连",240,181,322,9,DIM,true)
	elif n.sent and Time.get_ticks_msec()-n.sent_at>300:
		banner(142,116,196,36,BG,GOLD)
		label("已提交  ·  等待服务器确认",240,138,11,GOLD,true)
	elif n.snapshot and n.model.phase not in ["end","invite"] and s.page!="web_wait":
		var warning=n.model.away[1-n.side] or n.clock<10
		var text=n.timing()
		var color="a13f43" if warning else BG
		if s.page in ["act","replay"]:
			chip(text,199,68,82,color,PALE if warning else GOLD,9)
		else:chip(text,391,7,81,color,PALE if warning else GOLD,9)

func signal_picker():
	backdrop(rules.arena().backdrop)
	head("战术响铃","每队每局 %d 次    /    剩余 %d"%[db.d.cadence[0].uses,s.fight.charges[s.side]])
	fit("先选择响铃，再选招式或替换伙伴。锁定行动后才消耗。",18,48,443,10,LIGHT)
	var texts=["不消耗响铃，正常选择招式。","出招前获得 %d 能，可提前使用高耗招式。"%db.d.cadence[0].energy,"出招前解除自身异常，再正常行动。","主动换人时，接替者获得一层护盾。"]
	for b in Menu.list(s,true):
		if b[1]=="back":plain(b[0],b[1],b[2]);continue
		var i=int(b[1].substr(6))
		var pos=b[0].position
		var on=s.focus==b[1]
		var legal=s.signal_ok(i)
		banner(pos.x,pos.y,221,69,"305672" if on else MID if legal else BG,GOLD if on else "456585")
		scenery(87,12+i,pos.x+23,pos.y+47)
		label(str(i+1)+"   "+s.Match.SIGNALS[i],pos.x+46,pos.y+21,11,GOLD if legal else DIM)
		if not legal:right("不可用",pos.x+209,pos.y+21,8,DIM)
		paragraph(texts[i],pos.x+47,pos.y+39,166,14,9,LIGHT if legal else DIM)
	fit("数字键 1–4 选择  ·  Esc 返回   ·   两边同时结算响铃",279,246,339,9,LIGHT,true)
