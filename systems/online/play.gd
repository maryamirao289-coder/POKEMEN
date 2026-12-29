extends RefCounted
const Wire=preload("res://systems/online/wire.gd")
const Client=preload("res://systems/online/client.gd")
const Identity=preload("res://systems/online/identity.gd")
const Snapshot=preload("res://systems/online/snapshot.gd")
const REJECTIONS={"missing":"房间码无效、已满或房主暂离","expired":"等待超时，可重新加入匹配","illegal":"该指令不符合赛制，请重新选择","queued":"正在匹配，请先取消排队","storage":"赛季暂停，请稍后再试","stale":"房间状态已更新，正在同步"}
var client
var identity
var secondary=false
var standby=[]
var snapshot
var address=""
var sites=[]
var code=""
var player=[]
var board=[]
var recent=[]
var standing=[0,0]
var return_row=-1
const PAGE_ROWS=5
var counts=[0,0,0]
var season=1
var ranked=true
var kind=0
var side=0
var clock=0.0
var away_clock=0.0
var cooldown=0.0
var interrupted_at=0
var veto=true
var expired=false
var sent=false
var sent_at=0
var reconnecting=false
var invited=false
var selected=-1
var restored=false
var favorites={}
var problem=""
var db
var model:
	get:return snapshot.data if snapshot else {}

func _init(catalog,path):
	db=catalog
	identity=Identity.new(db,path)
	client=Client.new(db)
	address=identity.last

func close():
	client.close()
	snapshot=null
	side=0
	sent=false
	reconnecting=false
	invited=false
	restored=false

func gate(s):
	close()
	kind=Wire.FRIEND
	s.kind=s.MODE_WEB
	clear_match(s)
	s.change("web_gate","signin" if address else "hostfield")
	s.typing=not address
	if identity.locked:problem="本机身份文件异常，已保留。请检查备份后重试。"

func clear_match(s):
	if s.review:
		s.rules=s.before_review
		s.review=null
		s.before_review=null
	s.fight=null
	s.selection=null
	s.rosters=[[],[]]
	s.tape=[]
	s.locked=false
	s.remote_ready=false
	s.score=[0,0]
	s.rounds=0
	s.total_turns=0
	s.win_cup=false
	s.side=0
	s.ringing=0
	s.result=-1

# A separate book and credential for two local windows. Only the primary
# identity may sign in to remote servers. Never put a seat flag in an invite.
func use_seat(s,second):
	if secondary==second:return
	if not standby:
		var persistent=identity.path.begins_with("user://")
		standby=[Identity.new(db,"user://windbell_local2_online.json" if persistent else ""),
				s.Book.new(s.rules,"user://windbell_local2_"+s.Book.FILENAME if persistent else "")]
	var previous=[identity,s.book]
	identity=standby[0]
	s.book=standby[1]
	s.book.rules=s.rules
	standby=previous
	secondary=second
	favorites.clear()
	problem="本机身份资料异常，已保留。请检查备份后重试。" if identity.locked else ""

func login(s):
	var url=Wire.endpoint(address)
	if not url:s.status("请输入域名或 wss 地址。本机可点「本机一号」");return
	if secondary and not url.begins_with("ws://"):
		use_seat(s,false)
		s.status("公网使用主身份，已切回。请核对头像后再次连接")
		return
	var key=identity.for_server(url)
	if not key:
		s.status("身份文件无法写入或已被另一窗口修改，请重新进入")
		return
	problem=""
	address=url
	s.change("web_sign","back")
	client.begin(address,key,s.rules.config_id,identity.avatar)

func send(s,parts):
	if sent:return
	if client.send(parts):
		sent=true
		sent_at=Time.get_ticks_msec()
	else:s.status("正在重连，请稍候")

func action(s,values):
	if not snapshot:return
	send(s,[model.phase,model.id,model.rev]+values)

func create(s):
	send(s,["create"]+s.rules.config()+[int(veto and s.rules.preview)])

func ready(s):
	var team=s.rosters[s.side]
	favorites[team.size()]=team.duplicate(true)
	if snapshot:action(s,s.rules.pack_team(team))
	else:send(s,["queue",kind]+s.rules.pack_team(team))

func reuse_squad(s):
	var saved=favorites.get(s.rules.registered(),[])
	if saved and s.rules.valid_team(saved):s.rosters[s.side]=saved.duplicate(true)

func hall(s):
	var signed_in=s.page=="web_sign"
	clear_match(s)
	snapshot=null
	side=0
	clock=0
	sent=false
	expired=false
	s.change("web_hall","ranked")
	if signed_in and identity.single_copy:s.status("身份已保存，但备用文件写入失败。请检查磁盘空间。")

func quick(s,mode):
	kind=mode
	s.rules.configure(Wire.standard(db,kind))
	s.open_builder()
	reuse_squad(s)

func caption():
	return Wire.TITLES[kind]

func timing():
	if not snapshot:return ""
	if model.away[1-side]:return "对手重连 %d秒"%ceili(away_clock)
	return "%d 秒"%ceili(clock)

func cancel(s):
	if snapshot:
		if expired:send(s,["sync"])
		else:send(s,["leave",model.id])
	elif s.page=="web_queue":send(s,["cancel"])
	else:hall(s)

func back(s):
	if s.page=="web_gate":s.home();return true
	if s.page=="web_hosts":s.change("web_gate","saved");return true
	if s.page in ["web_hall","web_sign"]:gate(s);return true
	if s.page=="web_history":s.change("web_board","career");return true
	if s.page in ["web_join","web_board","web_info","config"]:hall(s);return true
	if s.page in ["web_code","web_queue","web_end"]:cancel(s);return true
	if s.page in ["web_ban","web_wait","captain","select","build","act"]:
		s.confirm("leave")
		return true
	return false

func tick(s,dt):
	if not client.enabled and not client.error:return
	client.poll()
	if client.error:
		problem=client.error
		client.error=""
		gate(s)
		return
	if client.known and not client.online:
		if not reconnecting:interrupted_at=Time.get_ticks_msec()
		reconnecting=true
		sent=false
		return
	if s.page=="web_queue":
		clock+=dt
		cooldown=maxf(0.0,cooldown-dt)
	elif snapshot:
		if model.away.has(true):away_clock=maxf(0.0,away_clock-dt)
		else:clock=maxf(0.0,clock-dt)
	while client.packets:
		var msg=client.packets.pop_front()
		if not receive(s,msg):
			client.fail("服务器消息异常，未采纳本次数据")
			return
	# A server may still answer pings while not processing an order. Recover
	# the seat from a fresh snapshot rather than guessing or resending.
	if sent and Time.get_ticks_msec()-sent_at>client.net.hello*1000:
		client.retry(Time.get_ticks_msec())

func receive(s,msg):
	var op=msg.get("op")
	if op in ["hello","lobby"]:
		if not Wire.valid_profile(db,msg.get("you")):return false
		player=msg.you
	if op in ["lobby","queue","pong"]:
		if not Wire.ints(msg.get("counts"),3):return false
		counts=msg.counts
		var wait=msg.get("cooldown",0)
		if not Wire.ints([wait],1,0,db.d.ladder_rules[0].rematch_wait):return false
		cooldown=wait
	if op=="pong":return true
	# A simultaneous lock, disconnect or departure by our opponent can
	# generate a room update before our own request reaches the server.
	if op not in ["room","expired"]:sent=false
	match op:
		"hello":
			if not Wire.ints([msg.get("season")],1,1,9999):return false
			season=msg.season
			restored=reconnecting
			reconnecting=false
		"reject":
			if not msg.get("reason") is String:return false
			if msg.reason=="stale":send(s,["sync"])
			s.status(REJECTIONS.get(msg.reason,"操作未被接受"))
		"lobby":
			if not msg.get("board") is Array or not msg.get("ranked") is bool:return false
			for row in msg.board:
				if not Wire.valid_profile(db,row):return false
			if msg.board.size()>db.d.ladder_rules[0].board:return false
			if not Wire.ints(msg.get("standing"),2) or msg.standing[0]>msg.standing[1]:return false
			if not Wire.valid_recent(db,msg.get("recent"),player):return false
			standing=msg.standing
			recent=msg.recent
			board=msg.board
			ranked=msg.ranked
			if s.page=="web_board":
				s.tab=mini(s.tab,maxi(0,(board.size()-1)/6))
				if board.size()<=6 and s.focus in ["board_prev","board_next"]:s.focus="refresh"
			if s.page=="web_history":
				s.tab=mini(s.tab,maxi(0,(recent.size()-1)/PAGE_ROWS))
				if not s.Menu.has(s.Menu.list(s),s.focus):s.focus="back"
			if restored and not snapshot and s.page not in ["web_sign","web_queue"]:
				s.status("已重连 · 保留当前选择")
			elif s.page not in ["web_board","web_history"]:
				var old=snapshot!=null
				var queued=s.page=="web_queue"
				hall(s)
				if old and restored:s.status("比赛已结束，请查看积分")
				if queued and restored:s.status("排队已中断，阵容仍在。请选择模式重新匹配")
				if invited:
					invited=false
					s.change("web_join","enter_code")
					send(s,["join",code])
			restored=false
		"queue":
			if msg.get("kind") not in [Wire.QUICK,Wire.RANKED] or not Wire.ints([msg.get("age")],1):return false
			kind=msg.kind
			clock=msg.age
			s.change("web_queue","back")
		"room":
			var incoming=Snapshot.new()
			if not incoming.load_room(db,s.rules.config_id,msg) or not player or msg.profiles[msg.side][0]!=player[0]:return false
			invited=false
			update(s,incoming)
			restored=false
		"expired":
			if snapshot and msg.get("id")==model.id:
				expired=true
				model.rematch=false
				if s.page=="web_end":s.focus="back"
		_:return false
	return true

func update(s,next):
	var m=next.data
	var same=snapshot and model.id==m.id
	var previous=snapshot
	if same and m.rev<model.rev:return
	if not same:clear_match(s)
	snapshot=next
	kind=m.kind
	side=m.side
	s.side=side
	clock=m.left
	away_clock=m.credit[1-side]
	player=m.profiles[side]
	s.remote_ready=m.ready[1-side]
	s.locked=m.ready[side]
	expired=false
	# An opponent's lock or presence update must not erase an unsubmitted
	# build, selection, cursor position, modal or animation on this device.
	if same and previous.data.rev==m.rev and previous.data.ready[side]==m.ready[side]:
		if restored:s.status("已重连 · 回到本场比赛")
		if s.page=="web_end" and not m.rematch:s.focus="back"
		return
	sent=false
	s.rules=next.rules
	s.book.rules=s.rules
	if m.phase=="end":
		s.result=m.winner
		if m.reason<=3:
			var film=[]
			var points=[m.score[side],m.score[1-side]]
			if m.reason==0:
				var entry=[2,0,s.rules.size,s.rules.format,points[0],points[1],int(s.rules.preview)]
				if s.Review.new(db).decode(s.book,m.tape,entry):film=m.tape
			s.book.record(5 if kind==Wire.RANKED else 4,2 if m.winner==2 else int(m.winner!=side),points,-1,film,m.id)
	if next.duel:
		s.fight=next.duel
		s.rosters=next.teams
		s.total_turns=m.turns
		var fresh=same and previous.match_round==next.match_round and next.events==previous.events+1
		if fresh and not restored and (m.phase!="end" or m.reason==0):
			s.frame=0
			s.elapsed=0.0
			s.change("replay","skip")
			return
	present(s)

func present(s):
	var m=model
	s.score=m.score
	s.rounds=m.rounds
	s.side=side
	s.ringing=0
	s.locked=m.ready[side]
	s.remote_ready=m.ready[1-side]
	if m.phase=="end":
		s.change("web_end","rematch" if m.rematch and not s.locked else "back")
		if s.book.notice:s.status(s.book.notice)
		return
	if s.locked:
		s.change("web_wait","leave")
		return
	match m.phase:
		"invite":s.change("web_code","copy_invite")
		"build":
			s.open_builder()
			reuse_squad(s)
			s.remote_ready=m.ready[1-side]
		"ban":
			selected=-1
			s.change("web_ban","ban0")
		"select":
			var preview=[[],[]]
			preview[side]=snapshot.mine
			preview[1-side]=snapshot.others
			s.selection=s.Selection.new(s.rules,preview)
			s.selection.blocked=m.blocked.duplicate()
			s.change("select","pick0")
		"lead":
			s.rosters[side]=snapshot.mine
			s.leads=m.battle[2]
			s.show_leads()
		"turn":s.show_actions()

func paste(s,text):
	if not identity.locked:problem=""
	var entry=Wire.parse_invite(text,db.d.relay[0].code_length)
	if entry:
		if s.page=="web_gate":
			if not entry[0].begins_with("ws://"):use_seat(s,false)
			address=entry[0]
			code=entry[1]
			invited=true
			s.focus="signin"
			s.status("已填入邀请，请核对域名后连接")
		elif entry[0]==address:
			code=entry[1]
			s.focus="enter_code"
		else:s.status("邀请来自另一服务器，请在连接页粘贴")
		return
	if s.page=="web_gate":
		var url=Wire.endpoint(text)
		if not url:s.status("请粘贴域名、wss 地址或完整邀请");return
		if not url.begins_with("ws://"):use_seat(s,false)
		address=url
		invited=false
		s.focus="signin"
	else:
		var raw=text.strip_edges().to_upper()
		if not Wire.valid_code(raw,db.d.relay[0].code_length):s.status("请粘贴 6 位房间码或邀请");return
		code=raw
		s.focus="enter_code"

func type_key(s,e,k,ok):
	if s.page not in ["web_gate","web_join"]:return false
	var field="hostfield" if s.page=="web_gate" else "codefield"
	if e.ctrl_pressed and k==KEY_V:
		s.typing=false
		paste(s,DisplayServer.clipboard_get().strip_edges())
		return true
	if not s.typing and s.focus!=field:return false
	if ok:
		s.typing=false
		s.focus="signin" if s.page=="web_gate" else "enter_code"
		return true
	if k in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_TAB]:return false
	if not identity.locked:problem=""
	if k==KEY_BACKSPACE:
		if field=="hostfield":address=address.left(-1);invited=false
		else:code=code.left(-1)
	elif e.unicode>32 and e.unicode<127 or k in range(KEY_0,KEY_9+1):
		var ch=String.chr(k if k in range(KEY_0,KEY_9+1) else e.unicode)
		if field=="hostfield":
			address=(address+ch).left(172)
			invited=false
		elif ch.to_upper() in Wire.ALPHABET:code=(code+ch.to_upper()).left(db.d.relay[0].code_length)
	s.typing=true
	s.focus=field
	return true

func tape_for(s,index):
	if index<0 or index>=recent.size():return -1
	# The id list contains online games only, while the replay shelf may
	# also hold offline games. Count only online entries when joining them.
	var target=s.book.match_ids.find(recent[index][0])
	if target<0:return -1
	for i in s.book.recent.size():
		if s.book.recent[i][0] not in [4,5]:continue
		if not target:return i if s.book.recent[i][0]==5 and s.book.tapes[i] else -1
		target-=1
	return -1

func career(s,index=-1):
	s.change("web_history","back")
	if index>=0 and index<recent.size():
		s.tab=index/PAGE_ROWS
		s.focus="season"+str(index)

func flip(s,step):
	var total=0
	var rows=PAGE_ROWS
	var prefix=""
	match s.page:
		"web_board":total=board.size();rows=6
		"web_history":total=recent.size();prefix="season"
		"web_hosts":total=sites.size();prefix="address"
		_:return false
	if total>rows:
		s.tab=wrapi(s.tab+step,0,ceili(total/float(rows)))
		if prefix and s.focus.begins_with(prefix):s.focus=prefix+str(s.tab*rows)
	return true

func saved_hosts(s):
	# The two local seats have separate account lists. Reading this menu
	# neither mints an identity nor contacts (or probes) any of the hosts.
	sites=identity.accounts.keys()
	sites.sort()
	if identity.last in sites:
		sites.erase(identity.last)
		sites.push_front(identity.last)
	s.change("web_hosts","address0" if sites else "back")

func fill_host(s,index):
	if index<0 or index>=sites.size():return
	address=sites[index]
	invited=false
	code=""
	if not identity.locked:problem=""
	s.change("web_gate","signin")

func dispatch(s,key,step):
	match key:
		"hostfield","codefield":s.typing=true
		"empty":
			if not identity.locked:problem=""
			if s.page=="web_gate":address="";invited=false;s.focus="hostfield"
			else:code="";s.focus="codefield"
			s.typing=true
		"local_test","local_guest":
			use_seat(s,key=="local_guest")
			if not identity.locked:problem=""
			var local="ws://127.0.0.1:%d/arena"%db.d.relay[0].port
			if not invited or not address.begins_with("ws://"):
				address=local
				invited=false
			s.focus="signin"
		"saved":saved_hosts(s)
		"paste_net":paste(s,DisplayServer.clipboard_get().strip_edges())
		"signin":login(s)
		"avatar":
			s.rules.configure(Wire.standard(db,Wire.QUICK))
			s.filter_type=0
			s.filter_role=0
			s.filter_form=0
			s.query=""
			s.change("portrait","cell0")
			s.items()
			s.tab=(identity.avatar-1)/s.page_size()
			s.focus="cell"+str((identity.avatar-1)%s.page_size())
		"friend":
			kind=Wire.FRIEND
			s.rules.configure(Wire.standard(db,Wire.RANKED))
			s.change("config","start")
		"veto":veto=not veto
		"join_code":
			code=""
			s.change("web_join","codefield")
			s.typing=true
		"enter_code":
			if not Wire.valid_code(code,db.d.relay[0].code_length):s.status("请核对房间码")
			else:send(s,["join",code])
		"copy_invite","copy_code":
			DisplayServer.clipboard_set(Wire.invite(address,model.code) if key=="copy_invite" else model.code)
			s.status("已复制邀请，好友可在连接页粘贴" if key=="copy_invite" else "房间码已复制")
		"ranked":
			if ranked:quick(s,Wire.RANKED)
			else:s.status("本服暂未开放排位")
		"casual":quick(s,Wire.QUICK)
		"board":s.change("web_board","career")
		"career":career(s)
		"recent_prev","recent_next","board_prev","board_next","sites_prev","sites_next":
			flip(s,-1 if key.ends_with("prev") else 1)
		"web_help":s.change("web_info","back")
		"refresh":send(s,["sync"])
		"voted":
			if selected<0:s.status("请先点选一位对手")
			else:action(s,[selected])
		"rematch":
			if not expired and model.rematch and not s.locked:action(s,[])
		_:
			if s.page=="web_hosts" and key.begins_with("address"):fill_host(s,int(key.substr(7)))
			elif s.page=="web_history" and key.begins_with("season"):
				return_row=int(key.substr(6))
				var index=tape_for(s,return_row)
				if index>=0:s.watch(index)
				else:s.status("本机没有这场回放，已保留积分记录")
			elif s.page=="web_ban" and key.begins_with("ban"):selected=int(key.substr(3))
			else:return false
	return true
