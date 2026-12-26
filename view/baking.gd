extends RefCounted
# A worker owns its own Images and immutable copies of the map data. Texture
# uploads and scene access stay on the main thread. Closing joins the worker.
var lock=Mutex.new()
var task=-1
var output=[]
var stop=false
var jobs=[]

func start(g):
	var ids=[0,1,2,7,6,-3,-4,-5,-11,-12,-13,-6,-7,-8,3,4,5,8,9,10,11,12,13]
	ids.append_array(range(g.db.mail.origin,g.db.d.zones.size()))
	for n in ids:
		var script=g.canvas.overworld.Ground if n>=0 else g.canvas.port_view.source(-n)
		var grid=g.realm.ground_map[n] if n>=0 else g.port.maps[str(-n)]
		var palette=g.db.d.biomes[n] if n>=0 else g.db.d.harbor[-n]
		jobs.append([n,script,grid.duplicate(),palette.duplicate()])
	task=WorkerThreadPool.add_task(bake,false,"Windbell maps")

func bake():
	for item in jobs:
		lock.lock()
		var done=stop
		lock.unlock()
		if done:return
		var data=item[1].new()
		data.setup(item[2],item[3])
		var pic=data.build()
		data.img=null
		lock.lock()
		output.append([item[0],data,pic])
		lock.unlock()

func pump(canvas):
	lock.lock()
	var row=output.pop_front()
	lock.unlock()
	if row:
		var view=canvas.overworld if row[0]>=0 else canvas.port_view
		var id=absi(row[0])
		# A fishway or a loaded slot may change terrain during the worker pass.
		if row[0]>=0 and row[1].grid!=canvas.g.realm.ground_map[id]:return true
		if id not in view.areas:
			view.textures[id]=ImageTexture.create_from_image(row[2])
			view.areas[id]=row[1]
		return true
	if task>=0 and WorkerThreadPool.is_task_completed(task):join()
	if task>=0:return true
	return not output.is_empty()

func join():
	if task<0:return
	lock.lock()
	stop=true
	lock.unlock()
	WorkerThreadPool.wait_for_task_completion(task)
	task=-1
	jobs=[]
