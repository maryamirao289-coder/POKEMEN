extends RefCounted
# Shared hit regions for keyboard, pointer, and drawing. Buttons that are
# currently unavailable aren't part of the focus graph.
static func button(out,key,label,x,y,w,h=21):
	out.append([Rect2(x,y,w,h),key,label])

static func list(s,underlay=false):
	var out=[]
	if s.modal and not underlay:
		button(out,"no","取消",144,154,90,24)
		button(out,"yes","锁定指令" if s.modal=="order" else "确认",246,154,90,24)
		return out
	match s.page:
		"home":
			for i in 6:
				button(out,["local","solo","host","join","tour","records"][i],["同机双人","自由练习","建立房间","加入房间","巡回杯赛","我的战绩"][i],32+i%2*213,70+i/2*48,203,43)
			button(out,"back","Esc  返回标题",31,224,112)
			button(out,"help","赛制与操作",337,224,112)
		"config":
			var keys=["size","format","series","draft","sky","stadium"]
			if s.kind==s.MODE_SOLO:keys.append_array(["level"] if s.draft() else ["level","rival"])
			if s.kind==s.MODE_CUP:keys=["size","cup"]
			for i in keys.size():button(out,keys[i],"",18,41+23*i,221,21)
			button(out,"back","返回",18,235,77,23)
			button(out,"start","建立房间" if s.kind==s.MODE_HOST else "开始配队",99,235,140,23)
		"join":
			button(out,"ip",s.address,100,96,204,27)
			button(out,"paste","粘贴",307,96,38,27)
			button(out,"clear","清空",347,96,38,27)
			button(out,"back","取消",100,164,113,24)
			button(out,"connect","连接房主",220,164,165,24)
		"room","error","waiting","sync":
			button(out,"back" if s.page in ["room","error"] else "leave","取消" if s.page!="error" else "返回大厅",178,189,124,24)
		"cover":button(out,"uncover","我已接手  ·  Enter",146,173,188,27)
		"build":
			for i in s.rules.registered():button(out,"squad"+str(i),"",10,35+i*29,149,27)
			for i in 4:button(out,"move"+str(i),"",171+i%2*150,111+i/2*33,148,31)
			button(out,"species","更换精灵",171,81,84,23)
			button(out,"gear","",258,81,119,23)
			button(out,"lead","移到队首" if s.rules.preview else "设为首发",380,81,88,23)
			button(out,"suggest","推荐四招",171,178,97)
			button(out,"random","随机全队",271,178,97)
			if not s.draft():button(out,"presets","预设阵容",371,178,97)
			button(out,"leave","离开",10,228,48,25)
			button(out,"save","保存阵容",62,228,75,25)
			button(out,"load","载入阵容",141,228,75,25)
			button(out,"analysis","T  攻防分析",220,228,86,25)
			button(out,"ready","R  锁定阵容",313,225,156,29)
		"select":
			for i in s.rules.registered():button(out,"pick"+str(i),"",11+i%3*154,109+i/3*43,150,40)
			button(out,"back","返回" if s.fight else "离开",11,232,65,26)
			button(out,"clear_party","重选",80,232,62,26)
			button(out,"deploy","R 锁定出战",326,232,141,26)
		"analysis":
			for i in s.scouting.size():button(out,"element"+str(i),"",10+i%4*116,45+i/4*29,112,27)
			for i in s.rules.registered():button(out,"squad"+str(i),"",10+i%2*232,151+i/2*28,228,26)
			button(out,"back","返回配队",10,240,82,23)
		"species","moves","gear","slots","presets","team","history","records","switch","captain":
			pages(s,out)
		"act":
			for i in 4:button(out,"move"+str(i),"",8+i%2*154,163+i/2*36,151,34)
			button(out,"switch","Q  替换",319,163,76,33)
			button(out,"team","双方阵容",397,163,76,33)
			button(out,"log","L  战报",319,199,76,33)
			button(out,"leave","退出比赛",397,199,76,33)
		"replay":button(out,"skip","跳过  Space",374,225,94,25)
		"film":
			button(out,"back","返回",8,235,49,25)
			button(out,"stepback","← 上一步",61,235,69,25)
			button(out,"play","暂停" if s.review.playing else "重播" if s.review.last() else "播放",134,235,64,25)
			button(out,"stepnext","下一步 →",202,235,69,25)
			button(out,"faster","F  ×"+str(s.review.percent()/100.0),275,235,59,25)
			button(out,"jump","下一局" if s.review.starts.size()>1 else "回开头",338,235,59,25)
			button(out,"flip","Tab 换边",401,235,71,25)
		"end","break":
			button(out,"back" if s.page=="end" else "leave","返回大厅",33,215,102,24)
			button(out,"log","回看战报",143,215,86,24)
			var label="下一局" if s.page=="break" else "再战一场"
			if s.online():label="对方离线 · 返回" if not s.link.online else ("等待确认" if s.locked else "对方已准备" if s.remote_ready else label)
			elif s.kind==s.MODE_CUP and s.page=="end":label="前往下一轮" if s.result==0 and not s.win_cup else "重新挑战"
			button(out,"again",label,291,212,158,29)
		"help":button(out,"back","返回大厅",171,232,138,24)
	return out

static func pages(s,out):
	if s.page=="species":
		button(out,"search","",9,33,126)
		button(out,"type",s.TYPES[s.filter_type],138,33,73)
		button(out,"role",s.ROLES[s.filter_role],214,33,73)
		button(out,"form",s.FORMS[s.filter_form],290,33,81)
		button(out,"reset","重置筛选",374,33,97)
	if s.page=="records":
		for i in mini(s.options.size()-s.tab*s.page_size(),s.page_size()):
			button(out,"cell"+str(i),"",12,140+i*18,455,17)
	if s.page in ["species","moves","gear","slots","presets","switch","captain"]:
		var count=mini(s.options.size()-s.tab*s.page_size(),s.page_size())
		for i in count:
			var key="cell"+str(i)
			match s.page:
				"species":button(out,key,"",9+i%4*116,60+i/4*48,114,46)
				"moves":button(out,key,"",10+i%2*232,40+i/2*32,229,30)
				"gear":button(out,key,"",10+i%3*155,43+i/3*43,152,41)
				"slots","presets","switch","captain":button(out,key,"",10+i%2*232,44+i/2*58,228,55)
	button(out,"back","退出比赛" if s.page=="switch" and s.fight.replace() else "Esc  返回",10,238,83,23)
	if s.pages()>1:
		button(out,"prev","<  上一页",283,238,88,23)
		button(out,"next","下一页  >",375,238,94,23)
	if s.page=="slots":
		var pos=s.item_index(s.focus)
		if pos>=0:s.ticket_slot=pos
		button(out,"delete","删除 %02d"%(s.ticket_slot+1),98,238,72,23)
		button(out,"share","复制队码" if s.saving else "粘贴队码",174,238,88,23)

static func hit(buttons,point):
	for button_data in buttons:
		if button_data[0].has_point(point):return button_data[1]
	return ""

static func has(buttons,key):
	return buttons.any(func(b):return b[1]==key)

static func neighbor(buttons,key,dir):
	var current=buttons.filter(func(b):return b[1]==key)
	if not current:return buttons[0][1]
	var origin=current[0][0].get_center()
	var top=INF
	var selection=key
	for candidate in buttons:
		if candidate[1]==key:continue
		var delta=candidate[0].get_center()-origin
		var forward=delta.dot(dir)
		if forward<=0:continue
		var side=absf(delta.cross(dir))
		var price=forward+side*2.4+side*side/forward
		if price<top:
			selection=candidate[1]
			top=price
	return selection
