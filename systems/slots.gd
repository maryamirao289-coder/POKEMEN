extends RefCounted
var rows=[]
var origin=""
var pending=""
var old_files=false
var sources=[]
var page=0
var show_legacy=false
var original_choice=0

func path(g,i=-1):
	return sources[page].files[g.choice if i<0 else i]

func page_files(g,base):
	var files=[]
	for i in g.db.d.navigation[0].slots:files.append(base+".slot"+str(i+1))
	return files

func has_any(g,files):
	return files.any(func(file):return g.Saves.available(file))

func open(g):
	origin=g.mode
	original_choice=g.choice
	g.menu("slots")
	g.choice=0
	pending=""
	sources=[{"name":"航行记录","kind":"slot","files":page_files(g,g.path)}]
	var pages=g.Saves.history_pages(g).map(func(a):return a.path)
	if has_any(g,pages):sources.append({"name":"近期留档","kind":"checkpoint","files":pages})
	var snapshots=[g.path+".bak"]
	var labels=["上次备份"]
	for old in g.Saves.previous_files(g.path):
		if g.Saves.available(old):
			snapshots.append(old)
			labels.append(edition(old)+" 自动")
	var count=g.db.d.navigation[0].slots
	if has_any(g,snapshots):
		for n in range(0,snapshots.size(),count):
			var suffix="    %d"%(1+n/count) if snapshots.size()>count else ""
			sources.append({"name":"自动档回看"+suffix,"kind":"auto","files":snapshots.slice(n,n+count),"labels":labels.slice(n,n+count)})
	var legacy_page=0
	for old in g.Saves.previous_files(g.path):
		var files=page_files(g,old)
		if has_any(g,files):
			if not legacy_page:legacy_page=sources.size()
			var version=edition(old)
			sources.append({"name":version+" 旧版只读","kind":"legacy","files":files})
	old_files=sources.size()>1
	page=legacy_page if not g.Saves.available(g.path) else 0
	refresh(g)

func edition(file):
	var v=file.get_file().get_basename().trim_prefix("windbell")
	return v.left(1)+"."+v.substr(1)

func source_title():return sources[page].name
func source_kind():return sources[page].kind
func help():
	match source_kind():
		"checkpoint":return "新游戏和读档前会保留原进度。这里只列最近 %d 次，最新在前。"%rows.size()
		"auto":return "自动档副本和旧版自动档仅供读取。原文件会保留。"
		"legacy":return "旧版槽位仅供读取。进入游戏后按 F6 可另存到新版槽位。"
	return "手动档独立保留。读档前会保留当前进度。"
func can_delete():
	return source_kind() in ["slot","checkpoint"]

func refresh(g):
	show_legacy=source_kind() in ["legacy","auto"]
	rows=[]
	for i in sources[page].files.size():
		var file=path(g,i)
		var result=g.Saves.card(g,file)
		var a=result[0]
		var row={"valid":a!=null,"exists":g.Saves.available(file),"backup":not result[1].is_empty()}
		if a!=null:
			row.name=g.port.NAMES[a.realm.room] if a.realm.room else g.db.d.zones[a.zone].name
			row.lead=a.lead
			row.detail="同行 Lv.%d     伙伴 %d     金币 %d     徽章 %d"%[row.lead.lv,a.count,a.coins,a.badges]
			var timestamp=a.get("saved_at",0)
			row.time="第 %d 天   %s"%[a.realm.day,g.realm.format_time(a.realm.minutes)]
			if timestamp>0 and timestamp<32503680000:
				var local=timestamp+int(Time.get_time_zone_from_system().bias)*60
				row.time=Time.get_datetime_string_from_unix_time(local,true).left(16)
		if source_kind()=="auto":row.source=sources[page].labels[i]
		rows.append(row)

func can_save(g):return origin=="map" and source_kind()=="slot" and g.units.size()>0

func manage(g,k,ok,y):
	if k==KEY_ESCAPE:
		if pending!="":pending="";g.note=""
		else:
			g.mode=origin
			g.timer=0
			g.choice=original_choice
			g.note=""
		return
	if pending=="":
		if k in [KEY_V,KEY_TAB,KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D] and old_files:
			page=wrapi(page+(-1 if k in [KEY_LEFT,KEY_A] else 1),0,sources.size())
			g.choice=0
			g.note=""
			refresh(g)
			return
		g.choice=wrapi(g.choice+y,0,rows.size())
		if y:g.note=""
		var row=rows[g.choice]
		if k==KEY_F5:
			if can_save(g):pending="覆盖" if row.exists else "保存"
			else:g.note="请在地图中按 F6 保存到新版槽位"
		elif k==KEY_DELETE:
			if row.exists and can_delete():pending="删除"
			else:g.note="该页存档仅供读取" if show_legacy else "该槽位为空"
		elif ok or k==KEY_F9:
			if row.valid:pending="恢复备份" if row.backup else "读取"
			else:g.note="存档和备份均不可用" if row.exists else "该槽位为空"
		return
	if not ok:return
	var file=path(g)
	if pending=="删除":
		var success=true
		for ext in [".bak.tmp",".tmp",".bak",""]:
			if FileAccess.file_exists(file+ext) and DirAccess.remove_absolute(ProjectSettings.globalize_path(file+ext))!=OK:
				success=false
				break
		g.trusted.erase(ProjectSettings.globalize_path(file))
		for ext in [".bak.tmp",".tmp",".bak",""]:g.save_cards.erase(ProjectSettings.globalize_path(file+ext))
		refresh(g)
		g.note="此记录已删除，自动档不受影响" if success else "删除失败，原槽位已重新检查"
	elif pending in ["保存","覆盖"]:
		var ok_save=g.Saves.write(g,file,g.Saves.snapshot(g))
		refresh(g)
		if ok_save and rows[g.choice].valid:g.audio.cue(g,"save")
		g.note="已保存到槽位 %d"%(g.choice+1) if ok_save and rows[g.choice].valid else "保存失败，请检查磁盘空间和权限"
	else:
		var data=g.Saves.recover(g,file)
		if data[0]==null:
			g.note="读取失败，当前进度未变更"
			refresh(g)
		elif not g.Saves.checkpoint(g):
			g.note="无法留存当前进度，读取已取消。"
		elif g.Saves.publish_loaded(g,data[0]):
			g.Saves.restore(g,data[0])
			g.save_error=false
			g.recovery=""
			g.msg("已恢复备份" if data[1] else "已读取 · "+source_title())
		else:g.note="无法替换自动档，当前进度未变更"
	pending=""

func mouse(g,p):
	if Rect2(388,12,65,24).has_point(p):return KEY_ESCAPE
	if pending!="":
		if Rect2(165,215,150,30).has_point(p):return KEY_ENTER
		if Rect2(325,215,78,30).has_point(p):return KEY_ESCAPE
		return 0
	if old_files and Rect2(330,35,118,20).has_point(p):return KEY_V
	for i in rows.size():
		if Rect2(40,60+i*40,400,36).has_point(p):g.choice=i;g.note="";return 0
	for i in 3:
		if Rect2(44+i*132,210,124,32).has_point(p):return [KEY_F5,KEY_F9,KEY_DELETE][i]
	return 0
