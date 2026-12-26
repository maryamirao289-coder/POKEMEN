extends "res://tests/harness.gd"
func go():
	boot()
	key(KEY_ENTER)
	clear_text()
	var inv=g.Inventory
	var capacity=g.db.economy.inventory_limit
	var item=0
	g.bag[item]=capacity-1
	var note=g.Progress.deliver(g,{"item":item,"amount":4,"xp":0,"coins":10})
	assert("寄存" in note and g.bag[item]==capacity and g.reserve[item]==3)
	assert(g.Saves.snapshot(g).bag[item]==capacity+3)
	assert(g.save_game())
	var read=g.Saves.read(g,file)
	assert(read and read.bag[item]==capacity+3)
	g.Saves.restore(g,read)
	assert(g.reserve[item]==3 and g.bag[item]==capacity)
	var u=g.lead()
	u.hp-=7
	assert(inv.apply(g,item,0))
	assert(g.reserve[item]==2 and g.bag[item]==capacity)
	g.choice=item
	var money=g.coins
	assert("已出售" in inv.trade(g,true,3))
	assert(not g.reserve and g.bag[item]==capacity-1)
	assert(g.coins==money+3*g.db.d.items[item].sell)
	assert("库存已满" in inv.trade(g,false,2))
	assert(g.bag[item]==capacity-1)
	for gear in [4,5]:
		g.bag[gear]=capacity
	u.gear=4
	assert(inv.apply(g,5,0))
	assert(g.reserve[4]==1 and u.gear==5)
	assert(g.bag[5]==capacity-1 and inv.remove(g,0)=="已卸下 月石坠")
	assert(inv.apply(g,4,0))
	assert(not g.reserve and g.bag[4]==capacity)
	assert("寄存" in inv.remove(g,0))
	var total=inv.totals(g)
	assert(not inv.spend(g,0,0) and not inv.spend(g,4,capacity+1))
	assert(total==inv.totals(g))
	g.menu("bag")
	g.panels.move_to(g,4)
	await shot("reserve")
	key(KEY_ESCAPE)
	g.ui.reset(g)
	assert(not g.reserve and g.bag==g.db.initial_bag())
	g.free()
	print("PASS RESERVE gift, migration, auto-refill, sale, full bag, gear swaps and new game")
	quit()
