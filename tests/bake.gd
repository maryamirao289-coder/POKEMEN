extends "res://tests/harness.gd"
const Port=preload("res://view/harbors.gd")

func go():
	boot()
	key(KEY_ENTER)
	clear_text()
	var total=0
	var samples=0
	var checked=0
	for id in [3,4,5,6,7,8,11,12,13]:
		var grid=g.port.maps[str(id)]
		var cls=Port.Marina if id in [3,6] else Port.Cavern if id in [4,5,8] else Port.Coast
		seed(101)
		var expected=randi()
		seed(101)
		var start=Time.get_ticks_usec()
		var data=cls.new()
		data.setup(grid,g.db.d.harbor[id])
		var pic=data.build()
		var elapsed=Time.get_ticks_usec()-start
		total+=elapsed
		assert(randi()==expected,"Map changed gameplay random sequence")
		assert(pic.get_width()==480 and pic.get_height()>=272+data.PAD)
		assert(data.features.size()>0)
		for marker in data.features:
			var p=Vector2i(marker[1]/16,marker[2]/16)
			assert(g.port.tile(id,p)==marker[0])
			checked+=1
		var copy=cls.new()
		copy.setup(grid,g.db.d.harbor[id])
		assert(pic.get_data()==copy.build().get_data())
		if id in [7,11,12,13]:
			for y in 17:
				for x in 30:
					var ch=grid[y][x]
					var dry=ch=="f" if id==11 else ch not in ["~","=","X"]
					assert(bool(data.dry[Vector2i(x,y)])==dry)
					samples+=1
		print("Room ",id," ",elapsed/1000.0,"ms")
	var worker=preload("res://view/baking.gd").new()
	worker.start(g)
	WorkerThreadPool.wait_for_task_completion(worker.task)
	worker.task=-1
	assert(worker.output.size()==g.db.d.zones.size()+9)
	worker=preload("res://view/baking.gd").new()
	worker.start(g)
	worker.join()
	assert(worker.task==-1)
	g.free()
	await create_timer(0.3).timeout
	print("PASS BAKE ",samples," coastline cells, ",checked," landmarks, deterministic textures ",total/1000.0,"ms")
	quit()
