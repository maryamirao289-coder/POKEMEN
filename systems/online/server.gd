extends RefCounted
const Wire=preload("res://systems/online/wire.gd")
const Hub=preload("res://systems/online/hub.gd")
var tcp=TCPServer.new()
var clients=[]
var owners={}
var hub
var net
var port=0

func launch(db):
	if DisplayServer.get_name()!="headless":
		printerr("Dedicated PvP requires --headless")
		return false
	var proxy=OS.get_environment("WINDBELL_BEHIND_PROXY")=="1"
	var data=OS.get_environment("WINDBELL_RANK_DIR")
	if not data:data=ProjectSettings.globalize_path("user://ladder")
	if not data.is_absolute_path():
		printerr("WINDBELL_RANK_DIR requires an absolute directory")
		return false
	if DirAccess.make_dir_recursive_absolute(data)!=OK:print("Cannot create ladder directory.")
	var file=data.path_join("season-%d.jsonl"%db.d.ladder_rules[0].season)
	if not start(db,db.d.relay[0].port,file,proxy):
		printerr("Arena port unavailable.")
		return false
	Engine.max_fps=30
	print("Windbell arena ready on ",port," (",("private proxy" if proxy else "loopback"),"), season ",hub.ladder.cfg.season)
	return true

func start(db,number,file="",proxy=false):
	hub=Hub.new(db)
	net=hub.cfg
	# Only a private container network is exposed to the TLS reverse proxy.
	if tcp.listen(number,"0.0.0.0" if proxy else "127.0.0.1")!=OK:return false
	if not hub.ladder.start(file):
		print("Ranked play paused. Check permissions and restore a complete season ledger before restarting.")
	port=tcp.get_local_port()
	return true

func stop():
	tcp.stop()
	for c in clients:
		c.socket.close(1001,"maintenance")
		c.stream.disconnect_from_host()
	clients.clear()
	owners.clear()

func accept_connections(now):
	for i in 8:
		if not tcp.is_connection_available():break
		var stream=tcp.take_connection()
		if not stream:continue
		if clients.size()>=net.max_clients:
			stream.disconnect_from_host()
			continue
		stream.set_no_delay(true)
		var ws=WebSocketPeer.new()
		ws.inbound_buffer_size=4096
		ws.outbound_buffer_size=Wire.MAX_REPLY*3
		ws.max_queued_packets=net.burst
		ws.supported_protocols=PackedStringArray(["windbell20"])
		if ws.accept_stream(stream)!=OK:
			stream.disconnect_from_host()
			continue
		clients.append({"socket":ws,"stream":stream,"key":"","start":now,"last":now,"refill":now,"budget":float(net.burst),"closing":false})

func disconnect_client(c,code,reason):
	if c.closing:return
	c.closing=true
	c.start=Time.get_ticks_msec()
	c.socket.close(code,reason)

func remove(c,now):
	if c.key and owners.get(c.key)==c:
		owners.erase(c.key)
		hub.disconnect_user(c.key,now)
	c.stream.disconnect_from_host()
	clients.erase(c)

func handle(c,parts,now):
	if not c.key:
		if parts.size()!=5 or parts[0]!="hello" or not Wire.hex(parts[3],64):
			disconnect_client(c,4000,"invalid")
			return
		var args=Wire.numbers([parts[1],parts[2],parts[4]])
		if not args or args[0]!=net.protocol or args[1]!=hub.version:
			disconnect_client(c,4001,"version")
			return
		if args[2]<1 or args[2]>hub.db.dex.size():
			disconnect_client(c,4000,"portrait")
			return
		c.key=parts[3].sha256_text()
		# A new socket holding the same credential can replace a half-open one.
		# Transitioning the old one to CLOSED must not evict the new owner.
		if c.key in owners:disconnect_client(owners[c.key],4002,"replaced")
		owners[c.key]=c
		hub.connect_user(c.key,args[2],now)
	elif parts==["ping"]:
		hub.reply(c.key,{"op":"pong","counts":hub.totals(),"cooldown":hub.wait_for_rematch(c.key)})
	else:hub.request(c.key,parts,now)

func poll_client(c,now):
	var ws=c.socket
	ws.poll()
	var state=ws.get_ready_state()
	if state==WebSocketPeer.STATE_CLOSED or c.closing and now-c.start>=1000:
		remove(c,now)
		return
	if c.closing:return
	if not c.key and now-c.start>net.hello*1000 or now-c.last>net.lost*1000:
		remove(c,now)
		return
	if state!=WebSocketPeer.STATE_OPEN:return
	if ws.get_selected_protocol()!="windbell20":
		disconnect_client(c,4001,"protocol")
		return
	c.budget=minf(net.burst,c.budget+(now-c.refill)*net.rate/1000.0)
	c.refill=now
	for i in mini(8,ws.get_available_packet_count()):
		c.budget-=1.0
		if c.budget<0:
			disconnect_client(c,4003,"slow down")
			return
		var parts=Wire.parts(ws.get_packet())
		if not ws.was_string_packet() or not parts:
			disconnect_client(c,4000,"message")
			return
		c.last=now
		handle(c,parts,now)
		if c.closing:return

func poll():
	var now=Time.get_ticks_msec()
	accept_connections(now)
	for c in clients.duplicate():poll_client(c,now)
	hub.tick(now)
	for pair in hub.replies:
		var c=owners.get(pair[0])
		if not c or c.closing:continue
		var line=JSON.stringify(pair[1])
		if line.length()>Wire.MAX_REPLY or c.socket.send_text(line)!=OK:
			disconnect_client(c,4004,"backlog")
	hub.replies.clear()
