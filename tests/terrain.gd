extends "res://tests/harness.gd"
const Ground=preload("res://view/terrain.gd")
func go():
	boot()
	var total=0
	var shapes=0
	for z in g.db.d.zones.size():
		var land=Ground.new()
		var start=Time.get_ticks_usec()
		seed(18228+z)
		var gameplay_roll=randi()
		seed(18228+z)
		land.south=z-g.db.monsoon.origin
		land.setup(g.realm.ground_map[z],g.db.d.biomes[z])
		var im=land.build()
		var us=Time.get_ticks_usec()-start
		assert(randi()==gameplay_roll,"Terrain affected encounter RNG for "+str(z))
		var replica=Ground.new()
		replica.south=z-g.db.monsoon.origin
		replica.setup(g.realm.ground_map[z],g.db.d.biomes[z])
		assert(replica.build().get_data()==im.get_data(),"Unstable terrain in "+str(z))
		assert(im and im.get_size()==Vector2i(480,272))
		total+=us
		assert(land.blades.size()>0)
		shapes+=land.blades.size()
		if z>=2:
			var expected=5 if z in [g.db.rail.entry,g.db.sand.entry,g.db.tour.entry,g.db.monsoon.entry] else 3 if z>=g.db.sand.origin else 2 if z>=g.db.river.origin else 3 if z>=g.db.rail.origin else 4
			assert(land.landmarks.size()==expected,str([z,land.landmarks]))
		for portal in g.realm.routes[z]:
			assert(g.realm.ground(z,portal) in ["p","="])
		print(z," ",us/1000.0,"ms")
	g.free()
	print("PASS TERRAIN ",shapes," grass tiles in ",total/1000.0,"ms")
	quit()
