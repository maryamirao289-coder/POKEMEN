extends RefCounted
# One opponent over local IPv4. Newline-delimited ASCII integers only.
# No paths, strings, node names, deserialized objects or save payloads.
const HELLO=0
const RULES=1
const TEAM=2
const PICK=3
const RESULT=4
const AGAIN=5
const LATER=6
const PING=7
const CHECK=8
const SELECT=9
const MAX_LINE=480
const MAX_QUEUE=12
const MAX_VALUE=999999999
var server
var peer
var listening=false
var online=false
var host=false
var buffer=""
var packets=[]
var error=""
var elapsed=0.0
var pulse=0.0
var port=0
var timeout=0.0

static func local_address(address):
	if not address is String or address.length()>15:return false
	var parts=address.split(".")
	if parts.size()!=4:return false
	for part in parts:
		if not part.is_valid_int() or str(int(part))!=part or int(part)<0 or int(part)>255:return false
	var x=int(parts[0])
	var y=int(parts[1])
	return x in [10,127] or (x==192 and y==168) or (x==172 and y>=16 and y<=31) or (x==169 and y==254)

static func addresses():
	var hosts=[]
	for address in IP.get_local_addresses():
		if local_address(address) and not address.begins_with("127.") and address not in hosts:hosts.append(address)
	return hosts

func close():
	if server:server.stop()
	if peer:peer.disconnect_from_host()
	server=null
	peer=null
	listening=false
	online=false
	packets.clear()
	buffer=""
	elapsed=0.0
	pulse=0.0

func failed(line):
	close()
	error=line
	return false

func start(address,number,limit):
	close()
	host=address==""
	error=""
	port=number
	timeout=limit
	if host:
		server=TCPServer.new()
		if server.listen(port,"127.0.0.1" if port==0 else "0.0.0.0")!=OK:return failed("端口被占用，请先关闭其他房间")
	else:
		if not local_address(address):return failed("请填写房主的局域网 IPv4 地址")
		peer=StreamPeerTCP.new()
		if peer.connect_to_host(address,port)!=OK:return failed("连接失败，请检查房主地址")
	listening=true
	return true

func send(values):
	if not online or not peer:return false
	var raw=(",".join(values)+"\n").to_ascii_buffer()
	if raw.size()>MAX_LINE:return failed("对战数据超出长度限制")
	var sent=peer.put_partial_data(raw)
	if sent[0]!=OK or sent[1]!=raw.size():return failed("发送失败，请检查连接")
	pulse=0.0
	return true

func receive(line):
	var parts=line.split(",")
	if not parts or parts.size()>44:return failed("对战消息格式不符")
	var values=[]
	for token in parts:
		if token.length()>10 or not token.is_valid_int():return failed("对战指令格式不符")
		var value=int(token)
		if str(value)!=token or value< -1 or value>MAX_VALUE:return failed("对战参数越界")
		values.append(value)
	elapsed=0.0
	if values==[PING]:return true
	if packets.size()>=MAX_QUEUE:return failed("对战指令过多")
	packets.append(values)
	return true

func poll(dt):
	if not listening:return
	if server and server.is_connection_available():
		var next=server.take_connection()
		if not local_address(next.get_connected_host()):next.disconnect_from_host();return
		peer=next
		server.stop()
		server=null
	if not peer:return
	elapsed+=dt
	pulse+=dt
	peer.poll()
	var status=peer.get_status()
	if elapsed>=timeout:failed("连接超时，请确认处于同一局域网");return
	if status==StreamPeerTCP.STATUS_CONNECTING:return
	if status!=StreamPeerTCP.STATUS_CONNECTED:failed("对方已离线，比赛中止");return
	if not online:
		online=true
		peer.set_no_delay(true)
	var length=peer.get_available_bytes()
	if length>0:
		if length>MAX_QUEUE*MAX_LINE:failed("对战消息过长");return
		var result=peer.get_partial_data(length)
		if result[0]!=OK:failed("未能读取对战指令");return
		for byte in result[1]:
			if byte==10:
				if not receive(buffer):return
				buffer=""
			elif buffer.length()>=MAX_LINE or (byte not in [44,45] and (byte<48 or byte>57)):
				failed("对战消息无法识别")
				return
			else:buffer+=String.chr(byte)
	if pulse>=timeout/4.0:send([PING])
