extends "res://tests/harness.gd"
const Host=preload("res://systems/online/server.gd")
const Client=preload("res://systems/online/client.gd")
const Wire=preload("res://systems/online/wire.gd")
const Identity=preload("res://systems/online/identity.gd")
var db
var host
var peers=[]
var url=""

func wait_op(client,op):
	var until=Time.get_ticks_msec()+3000
	while Time.get_ticks_msec()<until:
		host.poll()
		for peer in peers:peer.poll()
		while client.packets:
			var m=client.packets.pop_front()
			if m.op==op:return m
			assert(m.op in ["hello","pong"] or op=="ignore",str(m))
		if client.error:return {}
		OS.delay_msec(2)
	assert(false,"socket timeout "+op+" "+client.error)
	return {}

func join(key,avatar=1,wrong=false):
	var peer=Client.new(db)
	assert(peer.begin(url,key,host.hub.version+int(wrong),avatar))
	peers.append(peer)
	return peer

func go():
	db=preload("res://systems/catalog.gd").new()
	host=Host.new()
	assert(host.start(db,0))
	url="ws://127.0.0.1:%d/arena"%host.port
	var identity=Identity.new(db,file)
	var alpha=identity.for_server(url)
	assert(alpha and not identity.single_copy)
	var ranking=host.hub.ladder
	var tag=alpha.sha256_text()
	assert(ranking.settle(Wire.token(12),[tag,Wire.token()],[1,2],0,12345))
	var points=ranking.rating(tag)
	assert(points>ranking.cfg.rating)
	assert(FileAccess.get_sha256(file)==FileAccess.get_sha256(file+".bak"))
	var first=FileAccess.open(file,FileAccess.WRITE)
	first.store_string("{")
	first.close()
	identity=Identity.new(db,file)
	assert(identity.backup and identity.for_server(url)==alpha)
	var other=identity.for_server("wss://game.example/arena")
	assert(other and FileAccess.get_sha256(file)==FileAccess.get_sha256(file+".bak"))
	assert(alpha!=other and Identity.new(db,file).for_server(url)==alpha)
	var unchanged=FileAccess.get_sha256(file+".bak")
	assert(Identity.new(db,file).for_server(url)==alpha and FileAccess.get_sha256(file+".bak")==unchanged)
	assert(not identity.for_server(url) and identity.locked)
	var saved=FileAccess.get_file_as_string(file)
	var broken=FileAccess.open(file,FileAccess.WRITE)
	broken.store_string("{")
	broken.close()
	var recovered=Identity.new(db,file)
	assert(recovered.backup and recovered.for_server("wss://game.example/arena")==other)
	var restored=recovered.for_server(url)
	assert(restored==alpha and FileAccess.get_file_as_string(file)==saved)
	var future=FileAccess.open(file,FileAccess.WRITE)
	var payload=JSON.stringify({"version":2,"accounts":{}})
	future.store_string(payload)
	future.close()
	var older=Identity.new(db,file)
	assert(older.locked and not older.for_server(url))
	assert(FileAccess.get_file_as_string(file)==payload)
	var wrong=join(other,1,true)
	wait_op(wrong,"ignore")
	assert("版本" in wrong.error)
	var a=join(restored)
	var b=join(Wire.token(),2)
	var profile=wait_op(a,"lobby").you
	assert(profile.slice(0,4)==[tag.left(8),1,points,1])
	assert(wait_op(b,"lobby").you[1]==2)
	assert(a.send(["create",3,1,0,0,0,0,0,0]))
	var r=wait_op(a,"room")
	assert(r.phase=="invite" and b.send(["join",r.code]))
	assert(wait_op(a,"room").phase=="build")
	assert(wait_op(b,"room").phase=="build")
	var reconnect=join(alpha)
	assert(wait_op(reconnect,"room").phase=="build")
	assert(wait_op(b,"room").phase=="build")
	wait_op(a,"ignore")
	assert("另一窗口" in a.error)
	b.drop()
	b.next_retry=Time.get_ticks_msec()+3000
	assert(wait_op(reconnect,"room").away==[false,true])
	b.next_retry=0
	assert(wait_op(b,"room").away==[false,false])
	assert(wait_op(reconnect,"room").away==[false,false])
	for i in 15:
		host.poll()
		for peer in peers:peer.poll()
		assert(not b.error and not reconnect.error)
		OS.delay_msec(2)
	for peer in peers:peer.close()
	host.stop()
	print("PASS SOCKET real WebSocket server, protocol rejection, duplicate session transfer, new socket recovery, endpoint credentials, first-login backup and rating recovery")
	quit()
