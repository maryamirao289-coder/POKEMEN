extends RefCounted
# Transport only. Calls while the socket is offline are never buffered: the
# authoritative snapshot decides which action (if any) is still needed.
const Wire=preload("res://systems/online/wire.gd")
var net
var url=""
var credential=""
var version=0
var portrait=1
var socket
var tls
var enabled=false
var hello=false
var online=false
var packets=[]
var last=0
var pulse=0
var attempt=0
var next_retry=0
var retries=0
var outage=0
var known=false
var ping=-1
var error=""

func _init(catalog):
	net=catalog.d.relay[0]

func begin(address,key,build,avatar,certificate=null):
	close()
	error=""
	url=Wire.endpoint(address)
	if not url or not Wire.hex(key,64):error="请检查服务器域名";return false
	version=build
	credential=key
	portrait=avatar
	# A certificate override is supplied only by local integration tests.
	# No user text, invitation or network packet can set a trust override.
	tls=certificate
	enabled=true
	known=false
	outage=0
	retries=0
	ping=-1
	connect_socket(Time.get_ticks_msec())
	return enabled

func connect_socket(now):
	socket=WebSocketPeer.new()
	socket.supported_protocols=PackedStringArray(["windbell20"])
	socket.inbound_buffer_size=Wire.MAX_REPLY*4
	socket.outbound_buffer_size=4096
	socket.max_queued_packets=net.burst
	hello=false
	online=false
	attempt=now
	last=now
	if socket.connect_to_url(url,tls)!=OK:retry(now)

func drop():
	online=false
	hello=false
	if socket:socket.close()
	socket=null

func close():
	drop()
	enabled=false
	credential=""
	packets.clear()

func fail(message):
	close()
	error=message

func retry(now):
	drop()
	if not known:
		fail("连接失败，请确认服务器已启动、地址及证书有效")
		return
	if not outage:outage=now
	if now-outage>(net.grace+net.lost)*1000:
		fail("暂时无法恢复连接，可重新登录查询赛果")
		return
	retries+=1
	next_retry=now+net.retry*1000

func write(parts):
	if not socket or socket.get_ready_state()!=WebSocketPeer.STATE_OPEN:return false
	var line=" ".join(parts)
	if line.length()>Wire.MAX_REQUEST:return false
	if socket.send_text(line)!=OK:
		retry(Time.get_ticks_msec())
		return false
	return true

func send(parts):
	return online and write(parts)

func poll():
	if not enabled:return
	var now=Time.get_ticks_msec()
	if not socket:
		if now>=next_retry:connect_socket(now)
		return
	socket.poll()
	var state=socket.get_ready_state()
	if state==WebSocketPeer.STATE_CLOSED:
		var code=socket.get_close_code()
		match code:
			4000:fail("连接资料不完整")
			4001:fail("服务器的版本或数据不同，请双方更新")
			4002:fail("此身份已在另一窗口登录")
			4003:fail("操作过快，请稍后重试")
			_:retry(now)
		return
	if now-last>=net.lost*1000 or not online and now-attempt>=net.hello*1000:retry(now);return
	if state!=WebSocketPeer.STATE_OPEN:return
	if not hello:
		if socket.get_selected_protocol()!="windbell20":fail("服务器未提供对应版本的竞技场");return
		hello=write(["hello",net.protocol,version,credential,portrait])
		if not hello:return
		pulse=now
	while socket.get_available_packet_count():
		var packet=Wire.decode(socket.get_packet())
		if not socket.was_string_packet() or not packet.has("op") or packets.size()>=net.burst:
			fail("服务器返回了无法识别的数据")
			return
		last=now
		if not online:
			if packet.op!="hello":fail("服务器握手未完成");return
			online=true
			known=true
			retries=0
			outage=0
		if packet.op=="pong":ping=maxi(0,now-pulse)
		packets.append(packet)
	if online and now-pulse>=net.ping*1000:
		pulse=now
		write(["ping"])
