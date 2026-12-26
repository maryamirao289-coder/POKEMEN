extends "res://tests/harness.gd"

func hit(rect):
	var center=rect.get_center()
	click(center.x,center.y)

func go():
	seed(1617)
	boot()
	key(KEY_SPACE)
	clear_text()
	g.coins=15000
	g.badges=2
	g.story.finished=true
	g.sea.flags|=g.db.d.survey[0].flag
	g.post.stamps=g.db.d.isles.size()
	for i in g.bag.size():g.bag[i]=120
	for r in g.db.d.recipes:
		var before=g.bag.duplicate()
		var purse=g.coins
		var result=g.work.make(g,r.id)
		assert(result.begins_with("制成") and g.coins==purse-r.fee)
		for j in g.bag.size():
			var delta=r.amount if j==r.item else -r.cost_a if j==r.first else -r.cost_b if j==r.second else 0
			assert(g.bag[j]-before[j]==delta)
	assert(g.work.made.size()==g.db.d.recipes.size())
	for id in g.db.restricted:
		var count=g.bag[id]
		g.choice=id
		assert(not g.Inventory.trade(g,false).begins_with("已购买") and g.bag[id]==count)
		assert(g.Inventory.trade(g,true).begins_with("已出售") and g.bag[id]==count-1)
	var recipe=g.db.d.recipes[0]
	g.bag[recipe.first]=0
	var pre=g.bag.duplicate()
	var gold=g.coins
	assert(not g.work.make(g,0).begins_with("制成"))
	assert(not g.work.make(g,0,-2).begins_with("制成") and pre==g.bag and gold==g.coins)
	var initial=g.work.harvested
	assert(g.work.harvest(g,0,"a"))
	assert(not g.work.harvest(g,0,"a") and g.work.harvested==initial+1)
	assert(g.work.harvest(g,0,"b"))
	g.records.steps+=g.db.mail.renew_steps
	assert(g.work.harvest(g,0,"a"))
	key(KEY_C)
	assert(g.mode=="workshop")
	hit(g.Layout.INCREMENT)
	assert(g.panels.quantity==2)
	var old=g.bag[recipe.item]
	hit(g.Layout.action(0,3))
	assert(g.bag[recipe.item]==old+2*recipe.amount)
	hit(g.Layout.SECOND_MATERIAL)
	assert(g.mode=="shop" and g.choice==recipe.second)
	key(KEY_ESCAPE)
	assert(g.mode=="workshop" and g.panels.quantity==2)
	key(KEY_ESCAPE)
	key(KEY_H)
	g.panels.move_to(g,36)
	hit(g.Layout.SECONDARY)
	assert(g.mode=="workshop" and g.choice==g.work.key_recipe(g,36))
	key(KEY_C)
	assert(g.mode=="bag" and g.choice==36)
	key(KEY_ESCAPE)
	var rate=g.World.rate(g,0)
	g.story.quiet=true
	assert(g.use_item(87) and not g.story.quiet and g.World.rate(g,0)==rate+g.db.mail.lure_bonus)
	assert(not g.use_item(87))
	g.records.steps+=g.db.d.items[87].value
	assert(g.work.lure(g)==0 and g.World.rate(g,0)==rate)
	g.units.append(g.db.create(148,21,g.next_uid))
	g.next_uid+=1
	g.units[1].hp=0
	var old_hp=g.lead().hp
	assert(g.use_item(86) and g.units[1].hp==ceili(g.db.stat(g.units[1],0)*0.60) and g.lead().hp==old_hp)
	assert(not g.use_item(86))
	g.free()
	await create_timer(0.3).timeout
	print("PASS WORKSHOP all recipes, trades, batch controls, renewals, map supplies")
	quit()
